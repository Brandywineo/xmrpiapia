# Main Branch Security/Flow Review

Date: $(date -u +"%Y-%m-%d %H:%M:%SZ")

## Scope reviewed
- Ad creation, ad editing, ad deletion
- PGP messaging and PGP key generation
- Withdrawals and deposits
- Registration and login
- Notification system

## Critical findings

0. **Ad edit/delete runtime failure due to missing DB handle (`$pdo`)**
   - Production logs show `Undefined variable $pdo` and `Call to a member function prepare() on null` during ad edit and delete flows.
   - This is an **availability-breaking defect** (user-visible hard failure / 500 path) in core account actions and should be triaged as **Critical**.
   - The failure pattern aligns with ad flow files invoking DB operations without guaranteeing a valid `$pdo` instance is initialized before use (e.g., include-order/global dependency mismatch).
   - Practical impact: users cannot reliably edit/delete ads, which blocks marketplace operation and trust.

1. **Ad creation POST endpoint does not verify CSRF token**
   - `ads/create.php` form includes `csrf_token`, but `ads/create_submit.php` never calls `csrf_verify()`. This allows CSRF ad creation from a victim session.

2. **Ad deletion endpoint has no CSRF verification**
   - `ads/delete.php` deletes listings directly from POST `id` with no CSRF protection.

3. **Withdraw submission and validation endpoints lack CSRF protection**
   - `wallet/withdraw_submit.php` and `wallet/withdraw_validate.php` process sensitive wallet operations without `csrf_verify()`.

4. **Notifications mutation actions lack CSRF protection**
   - `notifications.php` processes mark-read actions on POST without CSRF validation.

5. **`userads.php` lacks explicit authentication gate**
   - It reads `$_SESSION['user_id']` and renders private ad management UI but does not call `require_login()`.

6. **Legacy ad deletion endpoint targets the wrong table**
   - `ads/user/delete_ad.php` deletes from table `ads`, while the active flow uses table `listings` (`ads/delete.php`). If this endpoint is reachable, deletion will silently fail or affect wrong schema.

## High findings

7. **Ad edit validation is weaker than create validation**
   - `ads/lib/ad_edit_validator.php` does not validate margin bounds (e.g., -50..50), min/max XMR, or payment time limit, unlike `ads/lib/ad_validator.php`.
   - This creates inconsistent business rules and may allow invalid edits.

8. **Withdrawal processor can double-credit on repeated failures**
   - `daemon/withdrawal_processor.php` catches broadcast failures and inserts a compensating credit from the reserved withdrawal debit row, then marks `withdrawals.status='failed'`.
   - If an exception occurs before status update/commit and the daemon retries, multiple credits may be inserted for one debit unless uniqueness/guard exists.

## Medium findings

9. **Login/register rate limiting is session-scoped and easy to bypass**
   - `login.php` limits by User-Agent in session storage.
   - `register.php` limits by IP in session storage.
   - Attacker can reset cookie/session to evade lockouts.

10. **Potential command injection in legacy PGP helper (`includes/gnupg.php`)**
    - Shell commands interpolate `$homedir`, `$username`, and `$batchFile` without `escapeshellarg()`.
    - Even if unused now, this is risky dead code.

## Notes
- Messaging encryption flow appears to encrypt for sender, recipient, and moderators using imported public keys and recipient fingerprints (`messages/helpers/send.php`, `messages/helpers/crypto.php`).
- DB writes for message send are wrapped in a transaction in `messages/send.php`.
