<?php
ini_set('display_errors', '0');
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

try {
    // Deteksi otomatis nama kolom saldo di tabel savings_goals
    $goalCols = $pdo->query("SHOW COLUMNS FROM savings_goals")->fetchAll(PDO::FETCH_COLUMN);
    $balCol = 'current_amount';
    foreach (['current_amount', 'saved_amount', 'collected_amount', 'balance'] as $candidate) {
        if (in_array($candidate, $goalCols)) {
            $balCol = $candidate;
            break;
        }
    }

    // Pastikan tabel savings_logs tersedia & deteksi nama kolomnya
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS savings_logs (
            id INT AUTO_INCREMENT PRIMARY KEY,
            savings_goal_id INT NOT NULL,
            type VARCHAR(20) NOT NULL,
            amount BIGINT NOT NULL,
            note VARCHAR(255) NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ");

    $colsInfo = $pdo->query("SHOW COLUMNS FROM savings_logs")->fetchAll();
    $cols = array_column($colsInfo, 'Field');
    $fkCol = in_array('savings_goal_id', $cols) ? 'savings_goal_id' : 'goal_id';
    $typeCol = in_array('type', $cols) ? 'type' : (in_array('action_type', $cols) ? 'action_type' : 'mutation_type');
    $noteCol = in_array('note', $cols) ? 'note' : (in_array('description', $cols) ? 'description' : 'reason');

    $withdrawVal = 'withdraw';
    foreach ($colsInfo as $c) {
        if ($c['Field'] === $typeCol && strpos($c['Type'], 'withdrawal') !== false) {
            $withdrawVal = 'withdrawal';
        }
    }

    if ($method === 'GET') {
        $id = isset($_GET['id']) ? (int) $_GET['id'] : 0;

        if ($id > 0) {
            $stmt = $pdo->prepare("SELECT *, $balCol AS current_amount FROM savings_goals WHERE id = :id");
            $stmt->execute([':id' => $id]);
            $goal = $stmt->fetch();

            if (!$goal) {
                sendResponse(["status" => "error", "message" => "Target tabungan tidak ditemukan"], 404);
            }

            $logsStmt = $pdo->prepare("SELECT id, $typeCol AS type, amount, $noteCol AS note, created_at FROM savings_logs WHERE $fkCol = :id ORDER BY id DESC");
            $logsStmt->execute([':id' => $id]);
            $logs = $logsStmt->fetchAll();

            sendResponse([
                "status" => "success",
                "data" => [
                    "goal" => $goal,
                    "logs" => $logs
                ]
            ]);
        }

        $goals = $pdo->query("SELECT *, $balCol AS current_amount FROM savings_goals ORDER BY FIELD(status, 'active', 'completed'), id DESC")->fetchAll();
        sendResponse(["status" => "success", "data" => $goals]);
    }

    if ($method === 'POST') {
        $input = getJsonInput();
        $action = $input['action'] ?? 'create';

        if ($action === 'create') {
            $title = trim($input['title'] ?? '');
            $target = (int) ($input['target_amount'] ?? 0);
            $deadline = !empty($input['deadline']) ? $input['deadline'] : null;
            $color = $input['color_hex'] ?? '#65C9A5';
            $icon = $input['icon_name'] ?? 'savings';

            if ($title === '' || $target <= 0) {
                sendResponse(["status" => "error", "message" => "Nama target dan nominal wajib diisi"], 400);
            }

            $stmt = $pdo->prepare("
                INSERT INTO savings_goals (title, target_amount, $balCol, deadline, status, color_hex, icon_name)
                VALUES (:title, :target, 0, :deadline, 'active', :color, :icon)
            ");
            $stmt->execute([
                ':title' => $title,
                ':target' => $target,
                ':deadline' => $deadline,
                ':color' => $color,
                ':icon' => $icon,
            ]);

            sendResponse(["status" => "success", "message" => "Target tabungan berhasil dibuat"], 201);
        }

        $goalId = (int) ($input['savings_goal_id'] ?? ($input['goal_id'] ?? 0));
        $amount = (int) ($input['amount'] ?? 0);
        $note = trim($input['note'] ?? '');

        if ($goalId <= 0 || $amount <= 0) {
            sendResponse(["status" => "error", "message" => "Nominal harus lebih dari 0"], 400);
        }

        $stmt = $pdo->prepare("SELECT *, $balCol AS current_amount FROM savings_goals WHERE id = :id");
        $stmt->execute([':id' => $goalId]);
        $goal = $stmt->fetch();

        if (!$goal) {
            sendResponse(["status" => "error", "message" => "Target tabungan tidak ditemukan"], 404);
        }

        $current = (int) $goal['current_amount'];
        $target = (int) $goal['target_amount'];

        if ($action === 'withdraw' && $current < $amount) {
            sendResponse(["status" => "error", "message" => "Saldo tabungan tidak mencukupi untuk ditarik"], 400);
        }

        $pdo->beginTransaction();

        if ($action === 'deposit') {
            $newBalance = $current + $amount;
            $newStatus = ($newBalance >= $target) ? 'completed' : 'active';
            $logNote = ($note !== '') ? $note : 'Setoran tabungan';
            $logType = 'deposit';
            $msg = 'Setoran tabungan berhasil dicatat';
        } elseif ($action === 'withdraw') {
            $newBalance = $current - $amount;
            $newStatus = ($newBalance >= $target) ? 'completed' : 'active';
            $logNote = ($note !== '') ? $note : 'Penarikan dana tabungan';
            $logType = $withdrawVal;
            $msg = 'Penarikan tabungan berhasil dicatat';
        } else {
            throw new Exception("Aksi tidak valid");
        }

        $pdo->prepare("UPDATE savings_goals SET $balCol = :bal, status = :st WHERE id = :id")
            ->execute([':bal' => $newBalance, ':st' => $newStatus, ':id' => $goalId]);

        $pdo->prepare("INSERT INTO savings_logs ($fkCol, $typeCol, amount, $noteCol) VALUES (:gid, :type, :amt, :note)")
            ->execute([':gid' => $goalId, ':type' => $logType, ':amt' => $amount, ':note' => $logNote]);

        $pdo->commit();
        sendResponse(["status" => "success", "message" => $msg], 201);
    }
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    sendResponse(["status" => "error", "message" => $e->getMessage()], 400);
}