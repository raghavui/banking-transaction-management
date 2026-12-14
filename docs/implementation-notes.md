# Implementation notes

## Transaction flow

Validate input → begin transaction → acquire request lock → check prior request → lock accounts in ID order → debit/credit → insert ledger row → commit. On error, roll back and rethrow.

## Expected balances after Phase 7

| Account number | Balance |
|---|---:|
| BANK100001 | 2500 |
| BANK100002 | 16000 |
| BANK100003 | 20000 |
| BANK100004 | 13000 |
| BANK100005 | 10000 |
| BANK100006 | 0 |
| BANK100007 | 0 |

The last account identity may have gaps after failed inserts.

## Review changes

- Corrected the invalid account-type test and malformed comment in test 01.
- Restored missing test 05; separated repeated variable declarations in test 07 using GO.
- Added a duplicate-ledger-request rollback check to test 08 for the pre-upgrade procedures. In the final version a conflicting request is rejected before balance updates.
- Removed empty triggers directory. No banking procedure or schema changes were made.
- No screenshots were supplied; no simulated execution evidence is included.

## Concurrency checks

Tests 14/15 use the same request ID: one deposit, one replay. Tests 16/17 use different IDs: one withdrawal succeeds, the other fails for insufficient funds. The expected final account 1 balance is 2500. These manual checks are not a comprehensive stress test.
