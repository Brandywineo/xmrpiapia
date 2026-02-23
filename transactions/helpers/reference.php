<?php
declare(strict_types=1);

function tx_type_label(string $type): string
{
    return match ($type) {
        'deposit' => 'Deposit',
        'withdrawal' => 'Withdrawal',
        'escrow_lock' => 'Trade Escrow Lock',
        'escrow_release' => 'Trade Escrow Release',
        'fee' => 'Trade Fee',
        default => ucfirst($type),
    };
}

function tx_pretty_reference(string $relatedType, int $relatedId): string
{
    $normalized = max(0, min($relatedId, 99999999)); // up to 8 digits (~10M+)
    $num = str_pad((string)$normalized, 8, '0', STR_PAD_LEFT);

    return match ($relatedType) {
        'deposit' => 'DPXID' . $num,
        'withdrawal' => 'WDXID' . $num,
        default => 'TRXID' . $num,
    };
}
