<?php
require_once '../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $type = $_GET['type'] ?? null;
    $search = trim($_GET['search'] ?? '');

    $sql = "SELECT t.*, c.name AS category_name, c.icon_name, c.color_hex, p.name AS pocket_name
            FROM transactions t
            JOIN categories c ON c.id = t.category_id
            LEFT JOIN pockets p ON p.id = t.pocket_id
            WHERE 1=1";
    $params = [];

    if ($type && in_array($type, ['income', 'expense'])) {
        $sql .= " AND t.type = :type";
        $params[':type'] = $type;
    }
    if ($search !== '') {
        $sql .= " AND (t.title LIKE :search_title OR t.note LIKE :search_note)";
        $params[':search_title'] = "%$search%";
        $params[':search_note'] = "%$search%";
    }

    $sql .= " ORDER BY t.transaction_date DESC, t.id DESC";
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    sendResponse(["status" => "success", "data" => $stmt->fetchAll()]);
}

if ($method === 'POST') {
    $input = getJsonInput();
    $title = trim($input['title'] ?? '');
    $amount = (int) ($input['amount'] ?? 0);
    $type = $input['type'] ?? '';
    $categoryId = (int) ($input['category_id'] ?? 0);
    $pocketId = !empty($input['pocket_id']) ? (int) $input['pocket_id'] : null;
    $date = $input['transaction_date'] ?? date('Y-m-d');
    $note = $input['note'] ?? null;

    if ($title === '' || $amount <= 0 || !in_array($type, ['income', 'expense']) || $categoryId <= 0) {
        sendResponse(["status" => "error", "message" => "Judul, nominal, dan kategori wajib diisi"], 400);
    }

    // Pastikan minimal ada 1 kantong utama jika user belum pernah membuat kantong sama sekali
    $countPockets = (int) $pdo->query("SELECT COUNT(*) FROM pockets")->fetchColumn();
    if ($countPockets === 0) {
        $pdo->exec("
            INSERT INTO pockets (code, name, description, balance, allocation_percent, allocation_nominal, color_hex, icon_name)
            VALUES ('utama', 'Dompet Utama', 'Kantong saldo utama', 0, 100, 0, '#5B8DEF', 'wallet')
        ");
    }

    if ($type === 'expense') {
        if ($pocketId === null) {
            sendResponse(["status" => "error", "message" => "Pilih sumber kantong uang untuk pengeluaran"], 400);
        }
        $stmtBal = $pdo->prepare("SELECT balance FROM pockets WHERE id = :pid");
        $stmtBal->execute([':pid' => $pocketId]);
        $pocket = $stmtBal->fetch();
        if (!$pocket || (int) $pocket['balance'] < $amount) {
            sendResponse(["status" => "error", "message" => "Saldo kantong sumber tidak mencukupi"], 400);
        }
    }

    $pdo->beginTransaction();
    try {
        $isAutoAllocated = ($type === 'income' && $pocketId === null) ? 1 : 0;

        $stmt = $pdo->prepare("
            INSERT INTO transactions (title, amount, type, category_id, pocket_id, transaction_date, note, is_auto_allocated)
            VALUES (:title, :amount, :type, :cat, :pocket, :tdate, :note, :auto)
        ");
        $stmt->execute([
            ':title' => $title,
            ':amount' => $amount,
            ':type' => $type,
            ':cat' => $categoryId,
            ':pocket' => $pocketId,
            ':tdate' => $date,
            ':note' => $note,
            ':auto' => $isAutoAllocated,
        ]);
        $txId = $pdo->lastInsertId();

        if ($type === 'expense') {
            $pdo->prepare("UPDATE pockets SET balance = balance - :amt WHERE id = :pid")
                ->execute([':amt' => $amount, ':pid' => $pocketId]);
            $pdo->prepare("INSERT INTO pocket_mutations (pocket_id, transaction_id, mutation_type, amount, description) VALUES (:pid, :txid, 'outflow', :amt, :desc)")
                ->execute([':pid' => $pocketId, ':txid' => $txId, ':amt' => $amount, ':desc' => $title]);
        } else {
            if ($pocketId !== null) {
                $pdo->prepare("UPDATE pockets SET balance = balance + :amt WHERE id = :pid")
                    ->execute([':amt' => $amount, ':pid' => $pocketId]);
                $pdo->prepare("INSERT INTO pocket_mutations (pocket_id, transaction_id, mutation_type, amount, description) VALUES (:pid, :txid, 'inflow', :amt, :desc)")
                    ->execute([':pid' => $pocketId, ':txid' => $txId, ':amt' => $amount, ':desc' => $title]);
            } else {
                $mode = $pdo->query("SELECT allocation_mode FROM app_settings WHERE id = 1")->fetchColumn();
                $pockets = $pdo->query("SELECT id, name, allocation_percent, allocation_nominal FROM pockets")->fetchAll();
                $totalPct = array_sum(array_column($pockets, 'allocation_percent'));

                // Jika persentase belum diatur (masih 0%), masukkan seluruhnya ke kantong pertama
                if ($mode === 'percentage' && $totalPct <= 0 && count($pockets) > 0) {
                    $firstId = $pockets[0]['id'];
                    $pdo->prepare("UPDATE pockets SET balance = balance + :amt WHERE id = :pid")
                        ->execute([':amt' => $amount, ':pid' => $firstId]);
                    $pdo->prepare("INSERT INTO pocket_mutations (pocket_id, transaction_id, mutation_type, amount, description) VALUES (:pid, :txid, 'inflow', :amt, :desc)")
                        ->execute([':pid' => $firstId, ':txid' => $txId, ':amt' => $amount, ':desc' => $title]);
                } else {
                    foreach ($pockets as $p) {
                        $share = ($mode === 'nominal')
                            ? (int) $p['allocation_nominal']
                            : (int) round($amount * ((float) $p['allocation_percent'] / 100));

                        if ($share > 0) {
                            $pdo->prepare("UPDATE pockets SET balance = balance + :share WHERE id = :pid")
                                ->execute([':share' => $share, ':pid' => $p['id']]);
                            $pdo->prepare("INSERT INTO pocket_mutations (pocket_id, transaction_id, mutation_type, amount, description) VALUES (:pid, :txid, 'inflow', :share, :desc)")
                                ->execute([
                                    ':pid' => $p['id'],
                                    ':txid' => $txId,
                                    ':share' => $share,
                                    ':desc' => "Alokasi • $title",
                                ]);
                        }
                    }
                }
            }
        }

        $pdo->commit();
        sendResponse(["status" => "success", "message" => "Transaksi berhasil disimpan", "id" => $txId], 201);
    } catch (Exception $e) {
        $pdo->rollBack();
        sendResponse(["status" => "error", "message" => $e->getMessage()], 500);
    }
}