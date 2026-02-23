<?php
declare(strict_types=1);

session_start();

require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/db/database.php';
$pdo = db_get_pdo();
require_once __DIR__ . '/includes/user.php';
require_once __DIR__ . '/includes/staff.php';
require_once __DIR__ . '/includes/flash.php';
require_login();

function notification_destination(PDO $pdo, int $userId, array $n): ?string
{
    $entityType = (string)($n['entity_type'] ?? '');
    $entityId = (int)($n['entity_id'] ?? 0);

    if ($entityType === '' || $entityId <= 0) {
        return null;
    }

    switch ($entityType) {
        case 'message_thread':
            $stmt = $pdo->prepare('SELECT 1 FROM message_threads WHERE id = ? AND (user_a_id = ? OR user_b_id = ?) LIMIT 1');
            $stmt->execute([$entityId, $userId, $userId]);
            return $stmt->fetchColumn() ? ('/messages.php?thread_id=' . $entityId) : null;

        case 'withdrawal':
            $stmt = $pdo->prepare('SELECT 1 FROM withdrawals WHERE id = ? AND user_id = ? LIMIT 1');
            $stmt->execute([$entityId, $userId]);
            return $stmt->fetchColumn() ? ('/wallet/withdraw.php#withdraw-' . $entityId) : null;

        case 'deposit':
            $stmt = $pdo->prepare('SELECT 1 FROM deposits WHERE id = ? AND user_id = ? LIMIT 1');
            $stmt->execute([$entityId, $userId]);
            return $stmt->fetchColumn() ? '/dashboard.php#tx-container' : null;

        case 'trade':
            $stmt = $pdo->prepare('SELECT 1 FROM trades WHERE id = ? AND (buyer_id = ? OR seller_id = ?) LIMIT 1');
            $stmt->execute([$entityId, $userId, $userId]);
            if ($stmt->fetchColumn()) {
                return '/trade/view.php?id=' . $entityId;
            }

            if (staff_is_moderator($pdo, $userId)) {
                return '/trade/disputes.php?trade_id=' . $entityId;
            }
            return null;

        case 'trade_dispute':
            if (staff_is_moderator($pdo, $userId)) {
                return '/trade/disputes.php#dispute-' . $entityId;
            }

            $stmt = $pdo->prepare("\n                SELECT 1\n                FROM trade_disputes d\n                JOIN trades t ON t.id = d.trade_id\n                WHERE d.id = ? AND (t.buyer_id = ? OR t.seller_id = ?)\n                LIMIT 1\n            ");
            $stmt->execute([$entityId, $userId, $userId]);
            return $stmt->fetchColumn() ? ('/trade/disputes.php#dispute-' . $entityId) : null;

        default:
            return null;
    }
}

$userId = (int)$_SESSION['user_id'];
$user = get_current_user_data($userId, $pdo);
if (!$user) {
    session_destroy();
    header('Location: /login.php');
    exit;
}

$flash = null;
$error = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        if (isset($_POST['mark_all_read'])) {
            $stmt = $pdo->prepare("UPDATE notifications SET is_read = 1, read_at = NOW() WHERE user_id = ? AND is_read = 0");
            $stmt->execute([$userId]);
            $flash = 'All notifications marked as read.';
        }
    } catch (Throwable $e) {
        $error = 'Notifications action failed.';
    }
}

$openId = (int)($_GET['open'] ?? 0);
if ($openId > 0) {
    try {
        $stmt = $pdo->prepare('SELECT id, entity_type, entity_id FROM notifications WHERE id = ? AND user_id = ? LIMIT 1');
        $stmt->execute([$openId, $userId]);
        $openNotification = $stmt->fetch(PDO::FETCH_ASSOC) ?: null;

        if (!$openNotification) {
            flash_set('error', 'That notification is no longer available.');
            header('Location: /notifications.php');
            exit;
        }

        $stmt = $pdo->prepare('UPDATE notifications SET is_read = 1, read_at = NOW() WHERE id = ? AND user_id = ?');
        $stmt->execute([$openId, $userId]);

        $destination = notification_destination($pdo, $userId, $openNotification);
        if ($destination === null) {
            flash_set('error', 'Destination unavailable for this notification.');
            header('Location: /notifications.php');
            exit;
        }

        header('Location: ' . $destination);
        exit;
    } catch (Throwable $e) {
        flash_set('error', 'Unable to open notification destination right now.');
        header('Location: /notifications.php');
        exit;
    }
}

$notifications = [];
$unreadCount = 0;

try {
    $stmt = $pdo->prepare("\n        SELECT id, type, title, body, entity_type, entity_id, is_read, created_at\n        FROM notifications\n        WHERE user_id = ?\n        ORDER BY created_at DESC\n        LIMIT 200\n    ");
    $stmt->execute([$userId]);
    $notifications = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $stmt = $pdo->prepare("SELECT COUNT(*) FROM notifications WHERE user_id = ? AND is_read = 0");
    $stmt->execute([$userId]);
    $unreadCount = (int)$stmt->fetchColumn();
} catch (Throwable $e) {
    $error = 'Notifications are not available yet. Ensure notification tables are migrated.';
}

foreach (flash_take_all() as $item) {
    if (!is_array($item)) {
        continue;
    }
    $msg = trim((string)($item['message'] ?? ''));
    if ($msg === '') {
        continue;
    }
    if (($item['type'] ?? 'error') === 'success') {
        $flash = $msg;
    } else {
        $error = $msg;
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Notifications | MoneroMarket</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="/assets/dashboard.css">
<style>
.notifications-wrap { display:flex; flex-direction:column; gap:10px; }
.notifications-tools { display:flex; justify-content:space-between; align-items:center; gap:12px; flex-wrap:wrap; }
.notifications-list { display:flex; flex-direction:column; gap:10px; }
.notification-item { display:block; border:1px solid #222; border-radius:8px; padding:12px; background:#0f0f0f; color:inherit; text-decoration:none; }
.notification-item:hover { border-color:#383838; }
.notification-item.unread { border-color:#f6c945; background:#14120b; }
.notification-meta { color:#8f8f8f; font-size:.84rem; margin-bottom:6px; }
.notification-title { font-weight:700; margin-bottom:4px; }
.notification-body { margin-bottom:0; color:#ddd; }
.notice { padding:8px 10px; border-radius:6px; font-size:.9rem; }
.notice.ok { background:#12351f; color:#7ff7a7; border:1px solid #1f6a3f; }
.notice.err { background:#3a1515; color:#ff9898; border:1px solid #7a2424; }
</style>
</head>
<body>

<?php include __DIR__ . '/partials/header.php'; ?>
<?php include __DIR__ . '/partials/sidebar.php'; ?>

<main class="dashboard">
    <section class="card notifications-wrap">
        <div class="notifications-tools">
            <h2>Notifications <?= $unreadCount > 0 ? '(' . $unreadCount . ' unread)' : '' ?></h2>
            <form method="post">
                <button type="submit" class="btn" name="mark_all_read" value="1" <?= $unreadCount <= 0 ? 'disabled' : '' ?>>Mark all as read</button>
            </form>
        </div>

        <?php if ($flash): ?><div class="notice ok"><?= htmlspecialchars($flash) ?></div><?php endif; ?>
        <?php if ($error): ?><div class="notice err"><?= htmlspecialchars($error) ?></div><?php endif; ?>

        <div class="notifications-list">
            <?php if (!$notifications): ?>
                <p class="note" style="text-align:left;">No notifications yet.</p>
            <?php else: ?>
                <?php foreach ($notifications as $n): ?>
                    <a class="notification-item <?= (int)$n['is_read'] === 0 ? 'unread' : '' ?>" id="n<?= (int)$n['id'] ?>" href="/notifications.php?open=<?= (int)$n['id'] ?>">
                        <div class="notification-meta">
                            <?= htmlspecialchars((string)$n['created_at']) ?>
                            <?php if (!empty($n['type'])): ?> · <?= htmlspecialchars((string)$n['type']) ?><?php endif; ?>
                            <?php if (!empty($n['entity_type']) && !empty($n['entity_id'])): ?> · <?= htmlspecialchars((string)$n['entity_type']) ?> #<?= (int)$n['entity_id'] ?><?php endif; ?>
                        </div>
                        <div class="notification-title"><?= htmlspecialchars((string)$n['title']) ?></div>
                        <div class="notification-body"><?= nl2br(htmlspecialchars((string)$n['body'])) ?></div>
                    </a>
                <?php endforeach; ?>
            <?php endif; ?>
        </div>
    </section>
</main>

<?php include __DIR__ . '/partials/footer.php'; ?>

</body>
</html>
