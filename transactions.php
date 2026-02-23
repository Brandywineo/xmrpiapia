<?php
declare(strict_types=1);

session_start();

require_once __DIR__ . '/modules/backup_guard.php';
require_once __DIR__ . '/db/database.php';
$pdo = db_get_pdo();

$userId = (int)$_SESSION['user_id'];
$page = max(1, (int)($_GET['page'] ?? 1));
$perPage = 50;
$offset = ($page - 1) * $perPage;

$stmt = $pdo->prepare("SELECT COUNT(*) FROM balance_ledger WHERE user_id = ?");
$stmt->execute([$userId]);
$totalRows = (int)$stmt->fetchColumn();
$totalPages = max(1, (int)ceil($totalRows / $perPage));
if ($page > $totalPages) {
    $page = $totalPages;
    $offset = ($page - 1) * $perPage;
}

$stmt = $pdo->prepare("\n    SELECT\n        bl.id,\n        bl.related_type,\n        bl.related_id,\n        bl.amount,\n        bl.direction,\n        bl.status,\n        bl.balance_after,\n        bl.created_at,\n        d.txid AS deposit_txid,\n        w.txid AS withdrawal_txid,\n        w.address AS withdrawal_address,\n        t.id AS trade_id\n    FROM balance_ledger bl\n    LEFT JOIN deposits d\n        ON bl.related_type = 'deposit' AND d.id = bl.related_id\n    LEFT JOIN withdrawals w\n        ON bl.related_type = 'withdrawal' AND w.id = bl.related_id\n    LEFT JOIN trades t\n        ON bl.related_type IN ('escrow_lock','escrow_release','fee')\n       AND t.id = bl.related_id\n    WHERE bl.user_id = ?\n    ORDER BY bl.id DESC\n    LIMIT ? OFFSET ?\n");
$stmt->bindValue(1, $userId, PDO::PARAM_INT);
$stmt->bindValue(2, $perPage, PDO::PARAM_INT);
$stmt->bindValue(3, $offset, PDO::PARAM_INT);
$stmt->execute();
$rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

function tx_type_label(string $type): string
{
    return match ($type) {
        'deposit' => 'Deposit',
        'withdrawal' => 'Withdrawal',
        'escrow_lock' => 'Trade Escrow Lock',
        'escrow_release' => 'Trade Escrow Release',
        'fee' => 'Fee',
        default => ucfirst($type),
    };
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Transactions | MoneroMarket</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="/assets/global.css">
<link rel="stylesheet" href="/assets/dashboard.css">
<style>
.tx-page-wrap { max-width: 1100px; margin: 20px auto; }
.tx-table-wrap { overflow:auto; }
.tx-table { width:100%; border-collapse: collapse; font-size:.92rem; }
.tx-table th, .tx-table td { border-bottom:1px solid #222; padding:10px 8px; text-align:left; vertical-align:top; }
.tx-badge { display:inline-block; padding:2px 8px; border-radius:999px; border:1px solid #333; font-size:.75rem; }
.tx-badge.locked { border-color:#c99600; color:#f6c945; }
.tx-badge.unlocked { border-color:#245f3b; color:#81e5a9; }
.tx-amt.credit { color:#81e5a9; font-weight:700; }
.tx-amt.debit { color:#ff9d9d; font-weight:700; }
.tx-ref { color:#a8a8a8; font-size:.82rem; }
.tx-pagination { display:flex; justify-content:space-between; align-items:center; gap:10px; margin-top:12px; }
.tx-pagination a { text-decoration:none; }
</style>
</head>
<body>

<?php require __DIR__ . '/assets/header.php'; ?>

<main class="container tx-page-wrap">
    <section class="card">
        <h2 style="margin-top:0;">Account Transactions</h2>
        <p class="note" style="text-align:left;">All fund movements in your account (latest first).</p>

        <?php if (!$rows): ?>
            <p class="note" style="text-align:left;">No transactions yet.</p>
        <?php else: ?>
            <div class="tx-table-wrap">
                <table class="tx-table" aria-label="Account transaction history">
                    <thead>
                        <tr>
                            <th>Time</th>
                            <th>Type</th>
                            <th>Amount</th>
                            <th>Status</th>
                            <th>Reference</th>
                            <th>Balance After</th>
                        </tr>
                    </thead>
                    <tbody>
                    <?php foreach ($rows as $r): ?>
                        <?php
                            $dir = (string)$r['direction'];
                            $amt = (float)$r['amount'];
                            $type = (string)$r['related_type'];
                            $ref = '';
                            if ($type === 'deposit' && !empty($r['deposit_txid'])) {
                                $ref = 'TXID: ' . (string)$r['deposit_txid'];
                            } elseif ($type === 'withdrawal') {
                                $parts = [];
                                if (!empty($r['withdrawal_txid'])) {
                                    $parts[] = 'TXID: ' . (string)$r['withdrawal_txid'];
                                }
                                if (!empty($r['withdrawal_address'])) {
                                    $parts[] = 'Address: ' . (string)$r['withdrawal_address'];
                                }
                                $ref = implode(' · ', $parts);
                            } elseif (in_array($type, ['escrow_lock', 'escrow_release', 'fee'], true) && !empty($r['trade_id'])) {
                                $ref = 'Trade #' . (int)$r['trade_id'];
                            }
                        ?>
                        <tr>
                            <td><?= htmlspecialchars((string)$r['created_at']) ?></td>
                            <td><?= htmlspecialchars(tx_type_label($type)) ?></td>
                            <td class="tx-amt <?= $dir === 'credit' ? 'credit' : 'debit' ?>">
                                <?= $dir === 'credit' ? '+' : '-' ?><?= number_format($amt, 12) ?> XMR
                            </td>
                            <td>
                                <span class="tx-badge <?= htmlspecialchars((string)$r['status']) ?>"><?= htmlspecialchars(strtoupper((string)$r['status'])) ?></span>
                            </td>
                            <td><span class="tx-ref"><?= htmlspecialchars($ref !== '' ? $ref : ('Ref #' . (int)$r['related_id'])) ?></span></td>
                            <td><?= number_format((float)$r['balance_after'], 12) ?> XMR</td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>

            <div class="tx-pagination">
                <div>Page <?= $page ?> / <?= $totalPages ?></div>
                <div>
                    <?php if ($page > 1): ?>
                        <a class="btn" href="/transactions.php?page=<?= $page - 1 ?>">← Newer</a>
                    <?php endif; ?>
                    <?php if ($page < $totalPages): ?>
                        <a class="btn" href="/transactions.php?page=<?= $page + 1 ?>">Older →</a>
                    <?php endif; ?>
                </div>
            </div>
        <?php endif; ?>
    </section>
</main>

</body>
</html>
