async function checkServer() {
  const status = document.getElementById("serverStatus");
  const database = document.getElementById("databaseStatus");
  const dot = document.getElementById("statusDot");
  if (!status) return;

  try {
    const response = await fetch("/api/health");
    const result = await response.json();
    status.textContent = response.ok ? "Server aktif" : "Server bermasalah";
    database.textContent = result.database === "connected"
      ? "Database MySQL terhubung."
      : "Server berjalan, tetapi database belum terhubung.";
    dot.classList.toggle("online", response.ok && result.database === "connected");
  } catch (error) {
    status.textContent = "Tidak dapat terhubung";
    database.textContent = "Pastikan backend C++ sedang dijalankan.";
  }
}

function rupiah(value) {
  const number = Number(value);
  return Number.isFinite(number)
    ? new Intl.NumberFormat("id-ID", { style: "currency", currency: "IDR", maximumFractionDigits: 0 }).format(number)
    : value;
}

async function loadProducts() {
  const rows = document.getElementById("productRows");
  if (!rows) return;
  rows.innerHTML = '<tr><td colspan="4">Memuat data...</td></tr>';

  try {
    const response = await fetch("/api/products");
    const result = await response.json();
    if (!response.ok || !result.success) throw new Error(result.message || "Gagal mengambil produk");

    if (!result.data.length) {
      rows.innerHTML = '<tr><td colspan="4">Belum ada produk. Tambahkan produk melalui formulir di atas.</td></tr>';
      return;
    }

    rows.replaceChildren();
    for (const product of result.data) {
      const tr = document.createElement("tr");
      for (const value of [product.sku, product.nama, rupiah(product.harga_jual), product.stok]) {
        const td = document.createElement("td");
        td.textContent = value;
        tr.appendChild(td);
      }
      rows.appendChild(tr);
    }
  } catch (error) {
    rows.innerHTML = '<tr><td colspan="4">Gagal memuat data. Periksa koneksi backend dan MySQL.</td></tr>';
  }
}

function setupProductForm() {
  const form = document.getElementById("addProductForm");
  if (!form) return;
  const message = document.getElementById("formMessage");

  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    message.textContent = "Menyimpan produk...";
    message.classList.remove("error");

    const formData = new FormData(form);
    const payload = {
      sku: String(formData.get("sku")).trim(),
      nama: String(formData.get("nama")).trim(),
      satuan: String(formData.get("satuan")).trim(),
      harga_jual: String(formData.get("harga_jual")).trim(),
      stok_minimum: Number(formData.get("stok_minimum") || 0)
    };

    try {
      const response = await fetch("/api/products", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload)
      });
      const result = await response.json();
      if (!response.ok || !result.success) throw new Error(result.message || "Produk gagal disimpan");

      message.textContent = "Produk berhasil ditambahkan.";
      form.reset();
      form.elements.satuan.value = "pcs";
      form.elements.stok_minimum.value = "0";
      await loadProducts();
    } catch (error) {
      message.textContent = error.message;
      message.classList.add("error");
    }
  });
}

document.addEventListener("DOMContentLoaded", () => {
  checkServer();
  loadProducts();
  setupProductForm();
  const refresh = document.getElementById("refreshProducts");
  if (refresh) refresh.addEventListener("click", loadProducts);
});
