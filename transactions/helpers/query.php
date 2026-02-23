<?php
declare(strict_types=1);

function tx_query_rows(PDO $pdo, int $userId, string $filter, int $beforeId, int $limit = 30): array
{
    $where = ['bl.user_id = :uid'];
    $params = [':uid' => $userId];

    if ($beforeId > 0) {
        $where[] = 'bl.id < :before_id';
        $params[':before_id'] = $beforeId;
    }

    if ($filter === 'deposits') {
        $where[] = "bl.related_type = 'deposit'";
    } elseif ($filter === 'withdrawals') {
        $where[] = "bl.related_type = 'withdrawal'";
    } elseif ($filter === 'trades') {
        $where[] = "bl.related_type IN ('escrow_lock','escrow_release','fee')";
    }

    $sql = "
        SELECT
            bl.id,
            bl.related_type,
            bl.related_id,
            bl.amount,
            bl.direction,
            bl.status,
            bl.balance_after,
            bl.created_at,
            d.txid AS deposit_txid,
            d.amount AS deposit_amount,
            d.confirmations AS deposit_confirmations,
            d.credited AS deposit_credited,
            d.height AS deposit_height,
            d.unlock_height AS deposit_unlock_height,
            d.blocks_left AS deposit_blocks_left,
            d.status AS deposit_status,
            d.seen_at AS deposit_seen_at,
            sa.address AS deposit_subaddress,
            w.txid AS withdrawal_txid,
            w.address AS withdrawal_address,
            w.priority AS withdrawal_priority,
            w.estimated_fee AS withdrawal_estimated_fee,
            w.actual_fee AS withdrawal_actual_fee,
            w.status AS withdrawal_status,
            w.confirmations AS withdrawal_confirmations,
            w.failure_reason AS withdrawal_failure_reason,
            w.broadcasted_at AS withdrawal_broadcasted_at,
            w.confirmed_at AS withdrawal_confirmed_at,
            w.failed_at AS withdrawal_failed_at,
            t.id AS trade_id,
            t.buyer_id AS trade_buyer_id,
            t.seller_id AS trade_seller_id,
            ub.username AS trade_buyer_username,
            us.username AS trade_seller_username,
            t.xmr_amount AS trade_amount_xmr,
            t.crypto_pay AS trade_currency,
            t.status AS trade_status,
            t.created_at AS trade_created_at,
            t.expires_at AS trade_expires_at,
            t.updated_at AS trade_updated_at,
            tp.txid AS trade_payment_txid
        FROM balance_ledger bl
        LEFT JOIN deposits d
            ON bl.related_type = 'deposit' AND d.id = bl.related_id
        LEFT JOIN subaddresses sa
            ON d.subaddress_id = sa.id
        LEFT JOIN withdrawals w
            ON bl.related_type = 'withdrawal' AND w.id = bl.related_id
        LEFT JOIN trades t
            ON bl.related_type IN ('escrow_lock','escrow_release','fee')
           AND t.id = bl.related_id
        LEFT JOIN users ub
            ON t.buyer_id = ub.id
        LEFT JOIN users us
            ON t.seller_id = us.id
        LEFT JOIN trade_payments tp
            ON t.id = tp.trade_id
        WHERE " . implode(' AND ', $where) . "
        ORDER BY bl.id DESC
        LIMIT " . (int)$limit;

    $stmt = $pdo->prepare($sql);
    foreach ($params as $k => $v) {
        $stmt->bindValue($k, $v, PDO::PARAM_INT);
    }
    $stmt->execute();

    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}
