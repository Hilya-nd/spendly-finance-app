<?php
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $type = $_GET['type'] ?? null;
    $sql = "SELECT c.*, COUNT(t.id) AS transaction_count
            FROM categories c
            LEFT JOIN transactions t ON t.category_id = c.id";
    $params = [];

    if ($type && in_array($type, ['income', 'expense'])) {
        $sql .= " WHERE c.type = :type";
        $params[':type'] = $type;
    }

    $sql .= " GROUP BY c.id ORDER BY c.id ASC";
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    sendResponse(["status" => "success", "data" => $stmt->fetchAll()]);
}

if ($method === 'POST') {
    $input = getJsonInput();
    $name = trim($input['name'] ?? '');
    $type = $input['type'] ?? '';
    $icon = trim($input['icon_name'] ?? 'wallet');
    $color = trim($input['color_hex'] ?? '#5B8DEF');

    if ($name === '' || !in_array($type, ['income', 'expense'])) {
        sendResponse(["status" => "error", "message" => "Nama dan tipe kategori wajib diisi"], 400);
    }

    try {
        $stmt = $pdo->prepare("
            INSERT INTO categories (name, type, icon_name, color_hex, is_default)
            VALUES (:name, :type, :icon, :color, 0)
        ");
        $stmt->execute([':name' => $name, ':type' => $type, ':icon' => $icon, ':color' => $color]);
        sendResponse(["status" => "success", "message" => "Kategori berhasil ditambahkan", "id" => $pdo->lastInsertId()], 201);
    } catch (PDOException $e) {
        sendResponse(["status" => "error", "message" => "Kategori sudah ada atau gagal disimpan"], 400);
    }
}

if ($method === 'PUT') {
    $input = getJsonInput();
    $id = (int) ($input['id'] ?? 0);
    $name = trim($input['name'] ?? '');
    $icon = trim($input['icon_name'] ?? 'wallet');
    $color = trim($input['color_hex'] ?? '#5B8DEF');

    if ($id <= 0 || $name === '') {
        sendResponse(["status" => "error", "message" => "ID dan nama kategori wajib diisi"], 400);
    }

    $stmt = $pdo->prepare("UPDATE categories SET name = :name, icon_name = :icon, color_hex = :color WHERE id = :id");
    $stmt->execute([':name' => $name, ':icon' => $icon, ':color' => $color, ':id' => $id]);
    sendResponse(["status" => "success", "message" => "Kategori berhasil diperbarui"]);
}

if ($method === 'DELETE') {
    $id = (int) ($_GET['id'] ?? 0);
    if ($id <= 0) {
        sendResponse(["status" => "error", "message" => "ID kategori tidak valid"], 400);
    }

    try {
        $stmt = $pdo->prepare("DELETE FROM categories WHERE id = :id");
        $stmt->execute([':id' => $id]);
        sendResponse(["status" => "success", "message" => "Kategori berhasil dihapus"]);
    } catch (PDOException $e) {
        sendResponse(["status" => "error", "message" => "Kategori tidak bisa dihapus karena masih digunakan di transaksi"], 400);
    }
}