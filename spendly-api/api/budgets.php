<?php
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $month = (int) ($_GET['month'] ?? date('n'));
    $year = (int) ($_GET['year'] ?? date('Y'));

    // Memanfaatkan langsung VIEW v_budget_monitoring dari spendly_mysql.sql
    $stmt = $pdo->prepare("SELECT * FROM v_budget_monitoring WHERE month = :m AND year = :y ORDER BY usage_percent DESC");
    $stmt->execute([':m' => $month, ':y' => $year]);
    $items = $stmt->fetchAll();

    $totalLimit = array_sum(array_column($items, 'limit_amount'));
    $totalSpent = array_sum(array_column($items, 'spent_amount'));

    sendResponse([
        "status" => "success",
        "summary" => [
            "total_limit" => $totalLimit,
            "total_spent" => $totalSpent,
            "total_remaining" => $totalLimit - $totalSpent,
            "overall_percent" => $totalLimit > 0 ? round(($totalSpent / $totalLimit) * 100, 1) : 0
        ],
        "data" => $items
    ]);
}

if ($method === 'POST') {
    $input = getJsonInput();
    $categoryId = (int) ($input['category_id'] ?? 0);
    $limit = (int) ($input['limit_amount'] ?? 0);
    $month = (int) ($input['month'] ?? date('n'));
    $year = (int) ($input['year'] ?? date('Y'));

    if ($categoryId <= 0 || $limit <= 0) {
        sendResponse(["status" => "error", "message" => "Kategori dan batas anggaran wajib valid"], 400);
    }

    // Insert atau Update otomatis jika kategori & periode sudah ada (UNIQUE KEY)
    $stmt = $pdo->prepare("
        INSERT INTO budgets (category_id, limit_amount, month, year)
        VALUES (:cat, :lim, :m, :y)
        ON DUPLICATE KEY UPDATE limit_amount = VALUES(limit_amount)
    ");
    $stmt->execute([':cat' => $categoryId, ':lim' => $limit, ':m' => $month, ':y' => $year]);
    sendResponse(["status" => "success", "message" => "Anggaran bulanan berhasil disimpan"], 201);
}