#include "crow.h"
#include <mysql/mysql.h>

#include <cstdlib>
#include <cstring>
#include <cmath>
#include <stdexcept>
#include <fstream>
#include <iostream>
#include <iterator>
#include <utility>
#include <memory>
#include <string>

namespace {
struct MysqlDeleter {
    void operator()(MYSQL* connection) const {
        if (connection) mysql_close(connection);
    }
};
using MysqlPtr = std::unique_ptr<MYSQL, MysqlDeleter>;

std::string envOr(const char* key, const std::string& fallback) {
    const char* value = std::getenv(key);
    return value && *value ? value : fallback;
}

MysqlPtr connectDatabase() {
    MysqlPtr connection(mysql_init(nullptr));
    if (!connection) return nullptr;

    const std::string host = envOr("DB_HOST", "127.0.0.1");
    const std::string user = envOr("DB_USER", "smartretail_app");
    const std::string password = envOr("DB_PASSWORD", "");
    const std::string database = envOr("DB_NAME", "smartretail_pos");
    const unsigned int port = static_cast<unsigned int>(
        std::stoul(envOr("DB_PORT", "3306"))
    );

    if (!mysql_real_connect(connection.get(), host.c_str(), user.c_str(),
                            password.c_str(), database.c_str(), port,
                            nullptr, 0)) {
        std::cerr << "MySQL connection failed: "
                  << mysql_error(connection.get()) << '\n';
        return nullptr;
    }
    return connection;
}

std::string readFile(const std::string& path) {
    std::ifstream file(path, std::ios::binary);
    if (!file) return {};
    return {std::istreambuf_iterator<char>(file),
            std::istreambuf_iterator<char>()};
}

crow::response jsonError(int status, const std::string& message) {
    crow::json::wvalue body;
    body["success"] = false;
    body["message"] = message;
    return crow::response(status, body);
}
} // namespace

int main() {
    crow::SimpleApp app;

    CROW_ROUTE(app, "/")([] {
        const std::string html = readFile("frontend/index.html");
        if (html.empty()) return crow::response(500, "frontend/index.html not found. Run server from repository root.");
        crow::response response(html);
        response.set_header("Content-Type", "text/html; charset=utf-8");
        return response;
    });

    CROW_ROUTE(app, "/products")([] {
        const std::string html = readFile("frontend/pages/products.html");
        if (html.empty()) return crow::response(500, "frontend/pages/products.html not found. Run server from repository root.");
        crow::response response(html);
        response.set_header("Content-Type", "text/html; charset=utf-8");
        return response;
    });

    CROW_ROUTE(app, "/assets/style.css")([] {
        const std::string css = readFile("frontend/assets/css/style.css");
        if (css.empty()) return crow::response(404, "CSS file not found");
        crow::response response(css);
        response.set_header("Content-Type", "text/css; charset=utf-8");
        return response;
    });

    CROW_ROUTE(app, "/assets/app.js")([] {
        const std::string js = readFile("frontend/assets/js/app.js");
        if (js.empty()) return crow::response(404, "JavaScript file not found");
        crow::response response(js);
        response.set_header("Content-Type", "application/javascript; charset=utf-8");
        return response;
    });

    CROW_ROUTE(app, "/api/health").methods(crow::HTTPMethod::GET)([] {
        auto db = connectDatabase();
        crow::json::wvalue body;
        body["success"] = true;
        body["application"] = "SmartRetail POS";
        body["database"] = db ? "connected" : "disconnected";
        return crow::response(db ? 200 : 503, body);
    });

    CROW_ROUTE(app, "/api/products").methods(crow::HTTPMethod::GET)([] {
        auto db = connectDatabase();
        if (!db) return jsonError(503, "Database connection unavailable");

        const char* query =
            "SELECT id, sku, nama, satuan, harga_jual, stok "
            "FROM produk WHERE is_active = TRUE ORDER BY nama ASC";
        if (mysql_query(db.get(), query) != 0) {
            return jsonError(500, "Could not load products");
        }

        MYSQL_RES* rawResult = mysql_store_result(db.get());
        if (!rawResult) return jsonError(500, "Could not read product result");
        std::unique_ptr<MYSQL_RES, decltype(&mysql_free_result)> result(
            rawResult, mysql_free_result
        );

        crow::json::wvalue::list products;
        MYSQL_ROW row;
        while ((row = mysql_fetch_row(result.get())) != nullptr) {
            crow::json::wvalue product;
            product["id"] = row[0] ? std::stoi(row[0]) : 0;
            product["sku"] = row[1] ? row[1] : "";
            product["nama"] = row[2] ? row[2] : "";
            product["satuan"] = row[3] ? row[3] : "";
            product["harga_jual"] = row[4] ? row[4] : "0.00";
            product["stok"] = row[5] ? std::stoi(row[5]) : 0;
            products.push_back(std::move(product));
        }

        crow::json::wvalue body;
        body["success"] = true;
        body["data"] = std::move(products);
        return crow::response(body);
    });

    CROW_ROUTE(app, "/api/products").methods(crow::HTTPMethod::POST)(
        [](const crow::request& request) {
            const auto body = crow::json::load(request.body);
            if (!body || !body.has("sku") || !body.has("nama") ||
                !body.has("satuan") || !body.has("harga_jual")) {
                return jsonError(400, "sku, nama, satuan, dan harga_jual wajib diisi");
            }

            const std::string sku = body["sku"].s();
            const std::string nama = body["nama"].s();
            const std::string satuan = body["satuan"].s();
            const std::string harga = body["harga_jual"].s();
            unsigned int stokMinimum =
                body.has("stok_minimum")
                    ? static_cast<unsigned int>(body["stok_minimum"].i())
                    : 0U;

            if (sku.empty() || nama.empty() || satuan.empty() || harga.empty()) {
                return jsonError(400, "Field tidak boleh kosong");
            }

            try {
                std::size_t parsedLength = 0;
                const double numericPrice = std::stod(harga, &parsedLength);
                if (parsedLength != harga.size() || !std::isfinite(numericPrice) ||
                    numericPrice < 0.0 || stokMinimum > 1000000000U) {
                    return jsonError(400, "Harga atau stok minimum tidak valid");
                }
            } catch (const std::exception&) {
                return jsonError(400, "Harga harus berupa angka yang valid");
            }

            auto db = connectDatabase();
            if (!db) return jsonError(503, "Database connection unavailable");

            MYSQL_STMT* statement = mysql_stmt_init(db.get());
            if (!statement) return jsonError(500, "Could not initialize SQL statement");

            const char* sql =
                "INSERT INTO produk (sku, nama, satuan, harga_jual, stok_minimum) "
                "VALUES (?, ?, ?, ?, ?)";
            if (mysql_stmt_prepare(statement, sql, static_cast<unsigned long>(std::strlen(sql))) != 0) {
                mysql_stmt_close(statement);
                return jsonError(500, "Could not prepare product insert");
            }

            MYSQL_BIND params[5]{};
            unsigned long skuLength = static_cast<unsigned long>(sku.size());
            unsigned long namaLength = static_cast<unsigned long>(nama.size());
            unsigned long satuanLength = static_cast<unsigned long>(satuan.size());
            unsigned long hargaLength = static_cast<unsigned long>(harga.size());

            params[0].buffer_type = MYSQL_TYPE_STRING;
            params[0].buffer = const_cast<char*>(sku.c_str());
            params[0].buffer_length = skuLength;
            params[0].length = &skuLength;

            params[1].buffer_type = MYSQL_TYPE_STRING;
            params[1].buffer = const_cast<char*>(nama.c_str());
            params[1].buffer_length = namaLength;
            params[1].length = &namaLength;

            params[2].buffer_type = MYSQL_TYPE_STRING;
            params[2].buffer = const_cast<char*>(satuan.c_str());
            params[2].buffer_length = satuanLength;
            params[2].length = &satuanLength;

            params[3].buffer_type = MYSQL_TYPE_STRING;
            params[3].buffer = const_cast<char*>(harga.c_str());
            params[3].buffer_length = hargaLength;
            params[3].length = &hargaLength;

            params[4].buffer_type = MYSQL_TYPE_LONG;
            params[4].buffer = &stokMinimum;
            params[4].is_unsigned = true;

            const bool bound = mysql_stmt_bind_param(statement, params) == 0;
            const bool executed = bound && mysql_stmt_execute(statement) == 0;
            mysql_stmt_close(statement);

            if (!executed) {
                return jsonError(400, "Gagal menyimpan produk. Periksa SKU, harga, dan data yang dikirim.");
            }

            crow::json::wvalue responseBody;
            responseBody["success"] = true;
            responseBody["message"] = "Produk berhasil ditambahkan";
            return crow::response(201, responseBody);
        }
    );

    const unsigned short port = static_cast<unsigned short>(
        std::stoul(envOr("APP_PORT", "18080"))
    );
    std::cout << "SmartRetail POS running at http://localhost:" << port << '\n';
    app.port(port).multithreaded().run();
}
