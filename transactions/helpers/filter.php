<?php
declare(strict_types=1);

function tx_allowed_filters(): array
{
    return ['all', 'deposits', 'withdrawals', 'trades'];
}

function tx_resolve_filter(array $query): string
{
    $filter = strtolower(trim((string)($query['filter'] ?? 'all')));
    return in_array($filter, tx_allowed_filters(), true) ? $filter : 'all';
}

function tx_resolve_before_id(array $query): int
{
    return (int)($query['before_id'] ?? 0);
}

function tx_is_fragment_request(array $query): bool
{
    return (int)($query['fragment'] ?? 0) === 1;
}
