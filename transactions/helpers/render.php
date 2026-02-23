<?php
declare(strict_types=1);

require_once __DIR__ . '/reference.php';

function tx_render_cards(array $rows): string
{
    ob_start();
    foreach ($rows as $r):
        $id = (int)$r['id'];
        $type = (string)$r['related_type'];
        $relatedId = (int)$r['related_id'];
        $direction = (string)$r['direction'];
        $amount = (float)$r['amount'];
        $status = (string)$r['status'];
        $createdAt = (string)$r['created_at'];
        $balance = (float)$r['balance_after'];
        $prettyRef = tx_pretty_reference($type, $relatedId);

        ?>
        <article class="tx-card" data-id="<?= $id ?>">
            <div class="tx-card-head" onclick="toggleTxCard(this.closest('.tx-card'))">
                <div class="tx-card-main">
                    <div class="tx-topline">
                        <span class="tx-time"><?= htmlspecialchars($createdAt) ?></span>
                        <span class="tx-badge <?= htmlspecialchars($status) ?>"><?= htmlspecialchars(strtoupper($status)) ?></span>
                    </div>
                    <div class="tx-subline">
                        <strong><?= htmlspecialchars(tx_type_label($type)) ?></strong>
                        <span class="tx-amount <?= $direction === 'credit' ? 'credit' : 'debit' ?>">
                            <?= $direction === 'credit' ? '+' : '-' ?><?= number_format($amount, 12) ?>
                        </span>
                        <span class="tx-balance-chip">Balance: <?= number_format($balance, 12) ?> XMR</span>
                        <span class="tx-ref"><?= htmlspecialchars($prettyRef) ?></span>
                    </div>
                </div>
            </div>

            <div class="tx-card-body">
                <div class="tx-details-grid">
                    <strong>Timestamp:</strong><span><?= htmlspecialchars($createdAt) ?></span>
                    <strong>Type:</strong><span><?= htmlspecialchars(tx_type_label($type)) ?></span>
                    <strong>Direction:</strong><span><?= htmlspecialchars(strtoupper($direction)) ?></span>
                    <strong>Amount:</strong><span><?= $direction === 'credit' ? '+' : '-' ?><?= number_format($amount, 12) ?> XMR</span>
                    <strong>Balance:</strong><span><?= number_format($balance, 12) ?> XMR</span>
                    <strong>Ledger Status:</strong><span><?= htmlspecialchars(strtoupper($status)) ?></span>
                    <strong>Reference:</strong><code><?= htmlspecialchars($prettyRef) ?></code>
                    <strong>Reference ID:</strong><span><?= $relatedId ?></span>
                    <strong>Ledger ID:</strong><span><?= $id ?></span>

                    <?php if ($type === 'deposit'): ?>
                        <strong>Deposit Status:</strong><span><?= htmlspecialchars(strtoupper((string)($r['deposit_status'] ?? 'pending'))) ?></span>
                        <strong>Deposit TXID:</strong><code><?= htmlspecialchars((string)($r['deposit_txid'] ?? 'N/A')) ?></code>
                        <strong>Subaddress:</strong><code><?= htmlspecialchars((string)($r['deposit_subaddress'] ?? 'N/A')) ?></code>
                        <strong>Confirmations:</strong><span><?= (int)($r['deposit_confirmations'] ?? 0) ?></span>
                        <strong>Credited:</strong><span><?= ((int)($r['deposit_credited'] ?? 0) === 1) ? 'Yes' : 'No' ?></span>
                        <strong>Deposit Amount:</strong><span><?= number_format((float)($r['deposit_amount'] ?? 0), 12) ?> XMR</span>
                        <strong>Height:</strong><span><?= (string)($r['deposit_height'] ?? 'N/A') ?></span>
                        <strong>Unlock Height:</strong><span><?= (string)($r['deposit_unlock_height'] ?? 'N/A') ?></span>
                        <strong>Blocks Left:</strong><span><?= (int)($r['deposit_blocks_left'] ?? 0) ?></span>
                        <strong>Seen At:</strong><span><?= htmlspecialchars((string)($r['deposit_seen_at'] ?? 'N/A')) ?></span>
                    <?php elseif ($type === 'withdrawal'): ?>
                        <strong>Withdrawal Status:</strong><span><?= htmlspecialchars(strtoupper((string)($r['withdrawal_status'] ?? 'pending'))) ?></span>
                        <strong>Destination:</strong><code><?= htmlspecialchars((string)($r['withdrawal_address'] ?? 'N/A')) ?></code>
                        <strong>Priority:</strong><span><?= htmlspecialchars(strtoupper((string)($r['withdrawal_priority'] ?? 'N/A'))) ?></span>
                        <strong>Withdrawal TXID:</strong><code><?= htmlspecialchars((string)($r['withdrawal_txid'] ?? 'pending')) ?></code>
                        <strong>Estimated Fee:</strong><span><?= isset($r['withdrawal_estimated_fee']) ? number_format((float)$r['withdrawal_estimated_fee'], 12) . ' XMR' : 'N/A' ?></span>
                        <strong>Actual Fee:</strong><span><?= isset($r['withdrawal_actual_fee']) ? number_format((float)$r['withdrawal_actual_fee'], 12) . ' XMR' : 'N/A' ?></span>
                        <strong>Confirmations:</strong><span><?= (int)($r['withdrawal_confirmations'] ?? 0) ?></span>
                        <strong>Broadcasted At:</strong><span><?= htmlspecialchars((string)($r['withdrawal_broadcasted_at'] ?? 'N/A')) ?></span>
                        <strong>Confirmed At:</strong><span><?= htmlspecialchars((string)($r['withdrawal_confirmed_at'] ?? 'N/A')) ?></span>
                        <strong>Failed At:</strong><span><?= htmlspecialchars((string)($r['withdrawal_failed_at'] ?? 'N/A')) ?></span>
                        <strong>Failure Reason:</strong><span><?= htmlspecialchars((string)($r['withdrawal_failure_reason'] ?? 'N/A')) ?></span>
                    <?php else: ?>
                        <strong>Trade Reference:</strong><code><?= htmlspecialchars(tx_pretty_reference('trade', $relatedId)) ?></code>
                        <strong>Trade ID:</strong><span><?= (int)($r['trade_id'] ?? 0) ?></span>
                        <strong>Trade Status:</strong><span><?= htmlspecialchars(strtoupper((string)($r['trade_status'] ?? 'N/A'))) ?></span>
                        <strong>Buyer:</strong><span><?= htmlspecialchars((string)($r['trade_buyer_username'] ?? 'User #' . (int)($r['trade_buyer_id'] ?? 0))) ?></span>
                        <strong>Seller:</strong><span><?= htmlspecialchars((string)($r['trade_seller_username'] ?? 'User #' . (int)($r['trade_seller_id'] ?? 0))) ?></span>
                        <strong>Trade Amount:</strong><span><?= isset($r['trade_amount_xmr']) ? number_format((float)$r['trade_amount_xmr'], 12) . ' XMR' : 'N/A' ?></span>
                        <strong>Trade Currency:</strong><span><?= htmlspecialchars(strtoupper((string)($r['trade_currency'] ?? 'N/A'))) ?></span>
                        <strong>Trade Created:</strong><span><?= htmlspecialchars((string)($r['trade_created_at'] ?? 'N/A')) ?></span>
                        <strong>Trade Expires:</strong><span><?= htmlspecialchars((string)($r['trade_expires_at'] ?? 'N/A')) ?></span>
                        <strong>Trade Updated:</strong><span><?= htmlspecialchars((string)($r['trade_updated_at'] ?? 'N/A')) ?></span>
                        <strong>Payment TXID:</strong><code><?= htmlspecialchars((string)($r['trade_payment_txid'] ?? 'N/A')) ?></code>
                    <?php endif; ?>
                </div>
            </div>
        </article>
    <?php
    endforeach;

    return (string)ob_get_clean();
}
