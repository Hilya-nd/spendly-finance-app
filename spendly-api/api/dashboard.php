<?php
require_once '../config/database.php';

$month = (int) ($_GET['month'] ?? date('n'));
$year = (int) ($_GET['year'] ?? date('Y'));

// 1. Pengaturan & nama pengguna
$settings = $pdo->query("SELECT * FROM app_settings WHERE id = 1")->fetch();

// 2. Ringkasan saldo dari v_dashboard_summary
$summary = $pdo->query("SELECT * FROM v_dashboard_summary")->fetch();

// 3. Total pemasukan & pengeluaran bulan berjalan
$stmtFlow = $pdo->prepare("
    SELECT
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS total_pemasukan,
        COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_pengeluaran
    FROM transactions
    WHERE MONTH(transaction_date) = :m AND YEAR(transaction_date) = :y
");
$stmtFlow->execute([':m' => $month, ':y' => $year]);
$cashflow = $stmtFlow->fetch();

// 4. Daftar kantong uang
$pockets = $pdo->query("SELECT * FROM pockets ORDER BY id ASC")->fetchAll();

// 5. Peringatan anggaran (status warning atau danger)
$stmtWarn = $pdo->prepare("
    SELECT * FROM v_budget_monitoring
    WHERE month = :m AND year = :y AND status_level IN ('warning', 'danger')
    ORDER BY usage_percent DESC
");
$stmtWarn->execute([':m' => $month, ':y' => $year]);
$budgetWarnings = $stmtWarn->fetchAll();

// 6. 5 transaksi terbaru
$recentTx = $pdo->query("
    SELECT t.*, c.name AS category_name, c.icon_name, c.color_hex, p.name AS pocket_name
    FROM transactions t
    JOIN categories c ON c.id = t.category_id
    LEFT JOIN pockets p ON p.id = t.pocket_id
    ORDER BY t.transaction_date DESC, t.id DESC
    LIMIT 5
")->fetchAll();

sendResponse([
    "status" => "success",
    "data" => [
        "settings" => $settings,
        "summary" => $summary,
        "cashflow" => $cashflow,
        "pockets" => $pockets,
        "budget_warnings" => $budgetWarnings,
        "recent_transactions" => $recentTx,
    ]
]);