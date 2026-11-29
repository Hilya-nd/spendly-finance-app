<?php
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $id = isset($_GET['id']) ? (int) $_GET['id'] : 0;

    if ($id > 0) {
        $stmt = $pdo->prepare("SELECT * FROM savings_goals WHERE id = :id");
        $stmt->execute([':id' => $id]);
        $goal = $stmt->fetch();

        $stmtLogs = $pdo->prepare("SELECT * FROM savings_logs WHERE goal_id = :id ORDER BY created_at DESC, id DESC");
        $stmtLogs->execute([':id' => $id]);

        sendResponse(["status" => "success", "goal" => $goal, "logs" => $stmtLogs->fetchAll()]);
    }

    $goals = $pdo->query("SELECT * FROM savings_goals ORDER BY id DESC")->fetchAll();
    $totalCollected = array_sum(array_column($goals, 'collected_amount'));
    sendResponse(["status" => "success", "total_collected" => $totalCollected, "data" => $goals]);
}

if ($method === 'POST') {
    $input = getJsonInput();
    $action = $input['action'] ?? 'create'; // 'create' | 'deposit' | 'withdraw'

    if ($action === 'create') {
        $title = trim($input['title'] ?? '');
        $target = (int) ($input['target_amount'] ?? 0);
        $date = $input['target_date'] ?? date('Y-m-d');
        $icon = trim($input['icon_name'] ?? 'piggy_bank');
        $color = trim($input['color_hex'] ?? '#5B8DEF');

        if ($title === '' || $target <= 0) {
            sendResponse(["status" => "error", "message" => "Nama tujuan dan target nominal wajib diisi"], 400);
        }

        $stmt = $pdo->prepare("
            INSERT INTO savings_goals (title, target_amount, collected_amount, target_date, icon_name, color_hex)
            VALUES (:title, :target, 0, :tdate, :icon, :color)
        ");
        $stmt->execute([':title' => $title, ':target' => $target, ':tdate' => $date, ':icon' => $icon, ':color' => $color]);
        sendResponse(["status" => "success", "message" => "Target tabungan berhasil dibuat"], 201);
    }

    // Setor / Tarik Target Tabungan (Layar N)
    $goalId = (int) ($input['goal_id'] ?? 0);
    $amount = (int) ($input['amount'] ?? 0);
    $note = trim($input['note'] ?? ($action === 'deposit' ? 'Setoran tabungan' : 'Penarikan tabungan'));

    $stmtG = $pdo->prepare("SELECT * FROM savings_goals WHERE id = :id");
    $stmtG->execute([':id' => $goalId]);
    $goal = $stmtG->fetch();

    if (!$goal || $amount <= 0) {
        sendResponse(["status" => "error", "message" => "Target atau nominal tidak valid"], 400);
    }
    if ($action === 'withdraw' && (int) $goal['collected_amount'] < $amount) {
        sendResponse(["status" => "error", "message" => "Saldo terkumpul tidak mencukupi"], 400);
    }

    $pdo->beginTransaction();
    try {
        $newCollected = ($action === 'deposit')
            ? (int) $goal['collected_amount'] + $amount
            : (int) $goal['collected_amount'] - $amount;
        $newStatus = ($newCollected >= (int) $goal['target_amount']) ? 'completed' : 'active';

        $pdo->prepare("UPDATE savings_goals SET collected_amount = :col, status = :st WHERE id = :id")
            ->execute([':col' => $newCollected, ':st' => $newStatus, ':id' => $goalId]);

        $pdo->prepare("INSERT INTO savings_logs (goal_id, type, amount, note) VALUES (:gid, :type, :amt, :note)")
            ->execute([':gid' => $goalId, ':type' => $action, ':amt' => $amount, ':note' => $note]);

        $pdo->commit();
        sendResponse(["status" => "success", "message" => "Mutasi target tabungan berhasil dicatat"]);
    } catch (Exception $e) {
        $pdo->rollBack();
        sendResponse(["status" => "error", "message" => $e->getMessage()], 500);
    }
}