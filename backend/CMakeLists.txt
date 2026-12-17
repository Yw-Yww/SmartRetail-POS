cmake_minimum_required(VERSION 3.20)
project(SmartRetailPOS LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Crow CONFIG REQUIRED)
find_package(PkgConfig REQUIRED)
pkg_check_modules(MARIADB REQUIRED IMPORTED_TARGET libmariadb)

add_executable(smartretail_server src/main.cpp)
target_link_libraries(smartretail_server PRIVATE Crow::Crow PkgConfig::MARIADB)

target_compile_options(smartretail_server PRIVATE
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall -Wextra -Wpedantic>
)
