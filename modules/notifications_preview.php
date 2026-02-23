<?php
$latestNotification = null;

try {
    $stmt = $pdo->prepare("\n        SELECT id, title, body, is_read, created_at\n        FROM notifications\n        WHERE user_id = ? AND is_read = 0\n        ORDER BY created_at DESC\n        LIMIT 1\n    ");
    $stmt->execute([(int)$_SESSION['user_id']]);
    $latestNotification = $stmt->fetch(PDO::FETCH_ASSOC) ?: null;
} catch (Throwable $e) {
    $latestNotification = null;
}
?>

<?php if ($latestNotification): ?>
    <a class="card notification-latest-card unread"
       href="/notifications.php"
       title="View all notifications"
       style="display:block; color:inherit; text-decoration:none;">
        <div style="font-weight:700; margin-bottom:4px;"><?= htmlspecialchars((string)$latestNotification['title']) ?></div>
        <div class="note" style="text-align:left; margin:0;"><?= htmlspecialchars((string)$latestNotification['body']) ?></div>
        <small style="color:#9a9a9a; display:block; margin-top:8px;"><?= htmlspecialchars((string)$latestNotification['created_at']) ?></small>
    </a>
<?php endif; ?>
