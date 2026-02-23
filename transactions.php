<?php
declare(strict_types=1);

session_start();

require_once __DIR__ . '/modules/backup_guard.php';
require_once __DIR__ . '/db/database.php';
$pdo = db_get_pdo();

require_once __DIR__ . '/transactions/helpers/filter.php';
require_once __DIR__ . '/transactions/helpers/reference.php';
require_once __DIR__ . '/transactions/helpers/query.php';
require_once __DIR__ . '/transactions/helpers/render.php';

$userId = (int)$_SESSION['user_id'];
$filter = tx_resolve_filter($_GET);
$beforeId = tx_resolve_before_id($_GET);
$isFragment = tx_is_fragment_request($_GET);

$rows = tx_query_rows($pdo, $userId, $filter, $beforeId, 30);
$lastId = $rows ? (int)end($rows)['id'] : 0;
$hasMore = count($rows) === 30;

if ($isFragment) {
    header('Content-Type: application/json');
    echo json_encode([
        'ok' => true,
        'html' => tx_render_cards($rows),
        'last_id' => $lastId,
        'has_more' => $hasMore,
    ]);
    exit;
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
.tx-page-wrap { width:min(1680px, calc(100% - 24px)); max-width:none; margin:18px auto; }
.tx-header { display:flex; justify-content:space-between; align-items:center; gap:10px; flex-wrap:wrap; }
.tx-filters { display:flex; gap:8px; flex-wrap:wrap; }
.tx-filter { padding:7px 12px; border:1px solid #2a2a2a; border-radius:999px; background:#141414; color:#ddd; text-decoration:none; font-size:.86rem; }
.tx-filter.active { border-color:#f6c945; color:#111; background:#f6c945; font-weight:700; }
.tx-list { display:flex; flex-direction:column; gap:10px; margin-top:12px; }
.tx-card { width:100%; border:1px solid #242424; border-radius:10px; background:#0f0f0f; overflow:hidden; transition: border-color .15s ease, background .15s ease; }
.tx-card:hover { border-color:#3a3a3a; background:#121212; }
.tx-card-head { display:flex; justify-content:space-between; gap:10px; align-items:flex-start; padding:12px; cursor:pointer; }
.tx-card-main { display:flex; flex-direction:column; gap:6px; width:100%; }
.tx-topline { display:flex; justify-content:space-between; gap:10px; flex-wrap:wrap; align-items:center; }
.tx-subline { display:flex; gap:10px; flex-wrap:wrap; align-items:center; }
.tx-row { display:flex; justify-content:space-between; align-items:flex-start; gap:10px; }
.tx-row + .tx-row { margin-top:8px; }
.tx-time { color:#a0a0a0; font-size:.82rem; }
.tx-badge { display:inline-block; padding:2px 8px; border-radius:999px; border:1px solid #333; font-size:.72rem; }
.tx-badge.locked { border-color:#c99600; color:#f6c945; }
.tx-badge.unlocked { border-color:#245f3b; color:#81e5a9; }
.tx-row-type strong { font-size:.95rem; }
.tx-row-amount { flex-direction:column; align-items:flex-start; }
.tx-amount { font-size:1.03rem; font-weight:800; letter-spacing:.01em; }
.tx-amount.credit { color:#81e5a9; }
.tx-amount.debit { color:#ff9d9d; }
.tx-row-amount small { color:#a8a8a8; font-size:.75rem; }
.tx-row-balance span { color:#a8a8a8; font-size:.8rem; }
.tx-row-balance strong { font-size:.9rem; }
.tx-row-ref { margin-top:10px; padding-top:8px; border-top:1px dashed #2a2a2a; }
.tx-ref { color:#f0d57a; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size:.82rem; }
.tx-balance-chip { color:#d8d8d8; font-size:.88rem; }
.tx-card-body { display:none; border-top:1px solid #222; padding:12px; background:#111; }
.tx-card.open .tx-card-body { display:block; }
.tx-details { color:#bbb; font-size:.82rem; display:grid; gap:4px; }
.tx-details-grid { display:grid; grid-template-columns: 170px 1fr; gap:6px 10px; font-size:.92rem; }
.tx-details-grid code { word-break: break-all; font-size:.85rem; }
.tx-details > div { word-break: break-word; overflow-wrap: anywhere; }
.tx-empty { margin-top:12px; }
.tx-load-state { text-align:center; margin:12px 0 4px; color:#9a9a9a; font-size:.88rem; }
#txSentinel { height: 16px; }
@media (max-width: 760px){
  .tx-details-grid { grid-template-columns: 1fr; }
}
</style>
</head>
<body>

<?php require __DIR__ . '/assets/header.php'; ?>

<main class="tx-page-wrap">
    <section class="card">
        <div class="tx-header">
            <div>
                <h2 style="margin:0;">Account Transactions</h2>
                <p class="note" style="margin:4px 0 0;text-align:left;">All ledger entries, latest first.</p>
            </div>
            <div class="tx-filters">
                <?php foreach (['all' => 'All', 'deposits' => 'Deposits', 'trades' => 'Trades', 'withdrawals' => 'Withdrawals'] as $key => $label): ?>
                    <a class="tx-filter <?= $filter === $key ? 'active' : '' ?>" href="/transactions.php?filter=<?= urlencode($key) ?>"><?= htmlspecialchars($label) ?></a>
                <?php endforeach; ?>
            </div>
        </div>

        <div id="txList" class="tx-list"><?= tx_render_cards($rows) ?></div>

        <?php if (!$rows): ?>
            <p class="note tx-empty">No transactions yet.</p>
        <?php endif; ?>

        <div id="txLoadState" class="tx-load-state"><?= $hasMore ? 'Loading more when you scroll…' : 'You reached the end.' ?></div>
        <div id="txSentinel"></div>
    </section>
</main>

<script>
let txBeforeId = <?= (int)$lastId ?>;
let txHasMore = <?= $hasMore ? 'true' : 'false' ?>;
let txLoading = false;

function toggleTxCard(card) {
    if (!card) return;
    card.classList.toggle('open');
}

async function loadMoreTransactions() {
    if (!txHasMore || txLoading || txBeforeId <= 0) return;
    txLoading = true;
    const state = document.getElementById('txLoadState');
    if (state) state.textContent = 'Loading…';

    try {
        const url = `/transactions.php?fragment=1&filter=${encodeURIComponent('<?= htmlspecialchars($filter, ENT_QUOTES) ?>')}&before_id=${txBeforeId}`;
        const res = await fetch(url, { headers: { 'X-Requested-With': 'fetch' } });
        if (!res.ok) throw new Error('load failed');
        const data = await res.json();
        if (!data.ok) throw new Error('bad payload');

        if (data.html) {
            const holder = document.createElement('div');
            holder.innerHTML = data.html;
            const list = document.getElementById('txList');
            while (holder.firstElementChild) {
                list.appendChild(holder.firstElementChild);
            }
        }

        txBeforeId = Number(data.last_id || 0);
        txHasMore = Boolean(data.has_more);
        if (state) state.textContent = txHasMore ? 'Loading more when you scroll…' : 'You reached the end.';
    } catch (e) {
        if (state) state.textContent = 'Could not load more transactions right now.';
    } finally {
        txLoading = false;
    }
}

const sentinel = document.getElementById('txSentinel');
if (sentinel && 'IntersectionObserver' in window) {
    const observer = new IntersectionObserver((entries) => {
        entries.forEach((entry) => {
            if (entry.isIntersecting) {
                loadMoreTransactions();
            }
        });
    }, { rootMargin: '300px 0px' });
    observer.observe(sentinel);
}
</script>

</body>
</html>
