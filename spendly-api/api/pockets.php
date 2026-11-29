<?php
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

// GET: Semua kantong ATAU detail 1 kantong beserta mutasinya (?id=1)
if ($method === 'GET') {
    $id = isset($_GET['id']) ? (int) $_GET['id'] : 0;

    if ($id > 0) {
        $stmt = $pdo->prepare("SELECT * FROM pockets WHERE id = :id");
        $stmt->execute([':id' => $id]);
        $pocket = $stmt->fetch();

        if (!$pocket) {
            sendResponse(["status" => "error", "message" => "Kantong tidak ditemukan"], 404);
        }

        $stmtMut = $pdo->prepare("SELECT * FROM pocket_mutations WHERE pocket_id = :id ORDER BY created_at DESC, id DESC");
        $stmtMut->execute([':id' => $id]);
        $mutations = $stmtMut->fetchAll();

        $stmtSum = $pdo->prepare("
            SELECT
                COALESCE(SUM(CASE WHEN mutation_type IN ('inflow', 'transfer_in') THEN amount ELSE 0 END), 0) AS total_inflow,
                COALESCE(SUM(CASE WHEN mutation_type IN ('outflow', 'transfer_out') THEN amount ELSE 0 END), 0) AS total_outflow
            FROM pocket_mutations WHERE pocket_id = :id
        ");
        $stmtSum->execute([':id' => $id]);

        sendResponse([
            "status" => "success",
            "data" => [
                "pocket" => $pocket,
                "summary" => $stmtSum->fetch(),
                "mutations" => $mutations
            ]
        ]);
    }

    $pockets = $pdo->query("SELECT * FROM pockets ORDER BY id ASC")->fetchAll();
    $settings = $pdo->query("SELECT allocation_mode FROM app_settings WHERE id = 1")->fetch();
    sendResponse([
        "status" => "success",
        "allocation_mode" => $settings['allocation_mode'] ?? 'percentage',
        "data" => $pockets
    ]);
}

// POST: Buat kantong baru | Simpan pengaturan alokasi | Tambah/Transfer dana
if ($method === 'POST') {
    $input = getJsonInput();
    $action = $input['action'] ?? 'create';

    // A. Buat Kantong Baru
    if ($action === 'create') {
        $code = strtolower(trim($input['code'] ?? ''));
        $name = trim($input['name'] ?? '');
        $desc = trim($input['description'] ?? '');
        $color = trim($input['color_hex'] ?? '#5B8DEF');
        $icon = trim($input['icon_name'] ?? 'wallet');

        if ($code === '' || $name === '') {
            sendResponse(["status" => "error", "message" => "Kode dan nama kantong wajib diisi"], 400);
        }

        try {
            $stmt = $pdo->prepare("
                INSERT INTO pockets (code, name, description, balance, allocation_percent, allocation_nominal, color_hex, icon_name)
                VALUES (:code, :name, :desc, 0, 0, 0, :color, :icon)
            ");
            $stmt->execute([':code' => $code, ':name' => $name, ':desc' => $desc, ':color' => $color, ':icon' => $icon]);
            sendResponse(["status" => "success", "message" => "Kantong uang berhasil dibuat"], 201);
        } catch (PDOException $e) {
            sendResponse(["status" => "error", "message" => "Kode kantong sudah digunakan"], 400);
        }
    }

    // B. Simpan Pengaturan Alokasi (Layar J: Otomatis % atau Manual Rp)
    if ($action === 'save_allocation') {
        $mode = $input['allocation_mode'] ?? 'percentage';
        $pockets = $input['pockets'] ?? [];

        if ($mode === 'percentage') {
            $totalPercent = array_sum(array_column($pockets, 'allocation_percent'));
            if (round($totalPercent, 2) !== 100.00 && count($pockets) > 0) {
                sendResponse(["status" => "error", "message" => "Total persentase alokasi harus pas 100%"], 400);
            }
        }

        $pdo->beginTransaction();
        try {
            $pdo->prepare("UPDATE app_settings SET allocation_mode = :mode WHERE id = 1")
                ->execute([':mode' => $mode]);

            $stmtUpd = $pdo->prepare("
                UPDATE pockets
                SET allocation_percent = :pct, allocation_nominal = :nom
                WHERE id = :id
            ");
            foreach ($pockets as $p) {
                $stmtUpd->execute([
                    ':pct' => (float) ($p['allocation_percent'] ?? 0),
                    ':nom' => (int) ($p['allocation_nominal'] ?? 0),
                    ':id' => (int) $p['id'],
                ]);
            }
            $pdo->commit();
            sendResponse(["status" => "success", "message" => "Pengaturan alokasi berhasil disimpan"]);
        } catch (Exception $e) {
            $pdo->rollBack();
            sendResponse(["status" => "error", "message" => $e->getMessage()], 500);
        }
    }

    // C. Tambah Dana Langsung ke Kantong (Layar K)
    if ($action === 'topup') {
        $pocketId = (int) ($input['pocket_id'] ?? 0);
        $amount = (int) ($input['amount'] ?? 0);
        $desc = trim($input['description'] ?? 'Penambahan saldo kantong');

        if ($pocketId <= 0 || $amount <= 0) {
            sendResponse(["status" => "error", "message" => "Kantong dan nominal harus valid"], 400);
        }

        $pdo->beginTransaction();
        try {
            $pdo->prepare("UPDATE pockets SET balance = balance + :amt WHERE id = :id")
                ->execute([':amt' => $amount, ':id' => $pocketId]);

            $pdo->prepare("
                INSERT INTO pocket_mutations (pocket_id, mutation_type, amount, description)
                VALUES (:pid, 'inflow', :amt, :desc)
            ")->execute([':pid' => $pocketId, ':amt' => $amount, ':desc' => $desc]);

            $pdo->commit();
            sendResponse(["status" => "success", "message" => "Dana berhasil ditambahkan ke kantong"]);
        } catch (Exception $e) {
            $pdo->rollBack();
            sendResponse(["status" => "error", "message" => $e->getMessage()], 500);
        }
    }

    // D. Transfer Antar Kantong (Layar K)
    if ($action === 'transfer') {
        $fromId = (int) ($input['from_pocket_id'] ?? 0);
        $toId = (int) ($input['to_pocket_id'] ?? 0);
        $amount = (int) ($input['amount'] ?? 0);

        if ($fromId <= 0 || $toId <= 0 || $fromId === $toId || $amount <= 0) {
            sendResponse(["status" => "error", "message" => "Data transfer antar kantong tidak valid"], 400);
        }

        $stmtCheck = $pdo->prepare("SELECT name, balance FROM pockets WHERE id = :id");
        $stmtCheck->execute([':id' => $fromId]);
        $source = $stmtCheck->fetch();

        if (!$source || (int) $source['balance'] < $amount) {
            sendResponse(["status" => "error", "message" => "Saldo kantong asal tidak mencukupi"], 400);
        }

        $stmtCheck->execute([':id' => $toId]);
        $dest = $stmtCheck->fetch();

        $pdo->beginTransaction();
        try {
            $pdo->prepare("UPDATE pockets SET balance = balance - :amt WHERE id = :id")
                ->execute([':amt' => $amount, ':id' => $fromId]);
            $pdo->prepare("UPDATE pockets SET balance = balance + :amt WHERE id = :id")
                ->execute([':amt' => $amount, ':id' => $toId]);

            $pdo->prepare("INSERT INTO pocket_mutations (pocket_id, mutation_type, amount, description) VALUES (:pid, 'transfer_out', :amt, :desc)")
                ->execute([':pid' => $fromId, ':amt' => $amount, ':desc' => "Transfer ke {$dest['name']}"]);
            $pdo->prepare("INSERT INTO pocket_mutations (pocket_id, mutation_type, amount, description) VALUES (:pid, 'transfer_in', :amt, :desc)")
                ->execute([':pid' => $toId, ':amt' => $amount, ':desc' => "Transfer dari {$source['name']}"]);

            $pdo->commit();
            sendResponse(["status" => "success", "message" => "Transfer antar kantong berhasil"]);
        } catch (Exception $e) {
            $pdo->rollBack();
            sendResponse(["status" => "error", "message" => $e->getMessage()], 500);
        }
    }
}