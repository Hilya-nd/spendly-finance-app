<?php
require_once '../config/database.php';

$periodYm = $_GET['period'] ?? date('Y-m'); // Contoh: '2026-11'

// 1. Diagram pengeluaran per kategori (dari VIEW v_category_expense_report)
$stmtCat = $pdo->prepare("SELECT * FROM v_category_expense_report WHERE period_ym = :ym ORDER BY total_expense DESC");
$stmtCat->execute([':ym' => $periodYm]);

// 2. Grafik pemasukan vs pengeluaran 4 bulan terakhir
$trend = $pdo->query("
    SELECT
        DATE_FORMAT(transaction_date, '%Y-%m') AS period_ym,
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_expense
    FROM transactions
    GROUP BY period_ym
    ORDER BY period_ym DESC
    LIMIT 4
")->fetchAll();

sendResponse([
    "status" => "success",
    "category_breakdown" => $stmtCat->fetchAll(),
    "monthly_trend" => array_reverse($trend)
]);