<?php
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

// Pastikan kantong 'darurat' selalu tersedia otomatis
$pocket = $pdo->query("SELECT id, balance FROM pockets WHERE code = 'darurat' LIMIT 1")->fetch();
if (!$pocket) {
    $pdo->exec("
        INSERT INTO pockets (code, name, description, balance, allocation_percent, allocation_nominal, color_hex, icon_name)
        VALUES ('darurat', 'Dana Darurat', 'Simpanan khusus kondisi mendesak', 0, 0, 0, '#243B53', 'shield')
    ");
    $pocket = $pdo->query("SELECT id, balance FROM pockets WHERE code = 'darurat' LIMIT 1")->fetch();
}

if ($method === 'GET') {
    $summary = $pdo->query("SELECT saldo_dana_darurat, target_dana_darurat FROM v_dashboard_summary")->fetch();
    $logs = $pdo->query("SELECT * FROM emergency_fund_logs ORDER BY created_at DESC, id DESC")->fetchAll();

    $current = (int) ($summary['saldo_dana_darurat'] ?? 0);
    $target = (int) ($summary['target_dana_darurat'] ?? 0);

    sendResponse([
        "status" => "success",
        "summary" => [
            "current_balance" => $current,
            "target_amount" => $target,
            "progress_percent" => $target > 0 ? round(($current / $target) * 100, 1) : 0
        ],
        "logs" => $logs
    ]);
}

if ($method === 'POST') {
    $input = getJsonInput();
    $action = $input['action'] ?? 'deposit';

    if ($action === 'set_target') {
        $target = (int) ($input['target_amount'] ?? 0);
        $pdo->prepare("UPDATE app_settings SET emergency_target = :t WHERE id = 1")->execute([':t' => $target]);
        sendResponse(["status" => "success", "message" => "Target dana darurat diperbarui"]);
    }

    $amount = (int) ($input['amount'] ?? 0);
    $reason = trim($input['reason'] ?? '');

    if ($amount <= 0 || $reason === '') {
        sendResponse(["status" => "error", "message" => "Nominal dan alasan wajib diisi"], 400);
    }

    if ($action === 'withdraw' && (int) $pocket['balance'] < $amount) {
        sendResponse(["status" => "error", "message" => "Saldo dana darurat tidak mencukupi"], 400);
    }

    $pdo->beginTransaction();
    try {
        $op = ($action === 'deposit') ? '+' : '-';
        $pdo->prepare("UPDATE pockets SET balance = balance $op :amt WHERE id = :id")
            ->execute([':amt' => $amount, ':id' => $pocket['id']]);

        $pdo->prepare("INSERT INTO emergency_fund_logs (type, amount, reason) VALUES (:type, :amt, :reason)")
            ->execute([':type' => $action, ':amt' => $amount, ':reason' => $reason]);

        $pdo->commit();
        sendResponse(["status" => "success", "message" => "Mutasi dana darurat berhasil dicatat"], 201);
    } catch (Exception $e) {
        $pdo->rollBack();
        sendResponse(["status" => "error", "message" => $e->getMessage()], 500);
    }
}