<?php
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $settings = $pdo->query("SELECT * FROM app_settings WHERE id = 1")->fetch();
    sendResponse(["status" => "success", "data" => $settings]);
}

if ($method === 'POST') {
    $input = getJsonInput();
    $action = $input['action'] ?? 'update';

    // Reset seluruh data aplikasi kembali ke kondisi awal (Layar Q)
    if ($action === 'reset_all') {
        $pdo->exec("SET FOREIGN_KEY_CHECKS = 0");
        $tables = ['savings_logs', 'savings_goals', 'emergency_fund_logs', 'budgets', 'pocket_mutations', 'transactions', 'categories', 'pockets'];
        foreach ($tables as $t) {
            $pdo->exec("TRUNCATE TABLE $t");
        }
        $pdo->exec("UPDATE app_settings SET user_name = 'Pengguna', emergency_target = 0, allocation_mode = 'percentage', is_dark_mode = 0, onboarding_completed = 0 WHERE id = 1");
        $pdo->exec("SET FOREIGN_KEY_CHECKS = 1");

        sendResponse(["status" => "success", "message" => "Seluruh data berhasil direset"]);
    }

    // Update profil / tema / onboarding
    $stmt = $pdo->prepare("
        UPDATE app_settings SET
            user_name = COALESCE(:name, user_name),
            is_dark_mode = COALESCE(:dark, is_dark_mode),
            onboarding_completed = COALESCE(:onb, onboarding_completed)
        WHERE id = 1
    ");
    $stmt->execute([
        ':name' => $input['user_name'] ?? null,
        ':dark' => isset($input['is_dark_mode']) ? (int) $input['is_dark_mode'] : null,
        ':onb' => isset($input['onboarding_completed']) ? (int) $input['onboarding_completed'] : null,
    ]);
    sendResponse(["status" => "success", "message" => "Pengaturan disimpan"]);
}