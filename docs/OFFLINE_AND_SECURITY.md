# Offline operation, synchronization and security

[Architecture](ARCHITECTURE.md) · [Schema](DATABASE.md) · [Risk register](RISKS.md) · [Owner review](OWNER_REVIEW.md)

**One active phone owns the working records.** The cloud holds recoverable copies. If a phone is lost, changes after the last successful upload may be lost. Show the last confirmed backup time, pending changes and any action needed. Never claim a queued sale is backed up.

## Availability and authentication

| Situation | Proposed behavior |
| --- | --- |
| POS-001 through internal trading day | No cloud account or live data. Keep catalog, calculations, language resources, search, scanning and reports local as their milestones arrive. Simulate plans. |
| POS-021 local lock | Default to optional owner locking. When enabled, unlock offline by PIN or supported platform biometrics with PIN fallback. No staff roles. |
| Commercial first use, POS-025 | Explain why connectivity is needed. Propose a verified email sign-in through Supabase Auth. Bind the verified owner, store and installation online. Offer cloud recovery for an existing store before creating empty data. Sign-in method remains a recommendation. |
| Routine reopening | Read the local registration binding and unlock locally. An expired network session pauses cloud actions only. Refresh when connected or request sign-in for recovery and uploads. Never erase data on refresh failure. |
| Replacement phone | Require fresh online owner sign-in and a verified store match. Keep other accounts out of the local file. Cloud recovery is the only supported transfer path. |

## Proposed storage contract

Add cloud work in phases 5 and 6 after local integrity and the simulated day pass. Keep cloud metadata small. Use private objects for versioned logical snapshots, images and incremental change files. A snapshot is a consistent export of business tables with stable IDs, original sequence and schema version. Exclude PINs, credentials, local queue state and device keys. Include referenced product images by content hash.

| Location | Proposed records and keys |
| --- | --- |
| Local | recovery_state(store_id primary key, generation, acknowledged_seq, last_success_at, last_version_id). Derive pending activity from the highest committed sequence and acknowledged position. |
| Premium local | outbox(operation_id primary key, generation, seq, payload, digest, attempts, retry_at, last_error_code). Unique generation and sequence within this store. Capture immutable changed rows and deleted IDs in the same transaction as the edit. |
| Server | stores(id primary key, owner_id, active_generation, head_version, head_seq), entitlements(store_id primary key, setup_completed_at, paid_until, verified_at). Server owns access and time decisions. |
| Server recovery | versions(id, store_id, generation, through_seq, parent_id, schema_version, manifest_hash, published_at), uploads(store_id, generation, operation_id, seq, digest, version_id), daily_points(store_id, store_date, version_id). Unique upload per store, generation and operation. One point per store date. |

Every restorable mutation, including catalog edits and deletions, gets a sequence. Keep local sync bookkeeping outside that sequence to avoid triggering recursive uploads. Never let a restored snapshot overwrite account ownership, billing or session state.

## Free manual backup · POS-026

1. Remind the owner and offer Back Up Now. Capture a consistent local snapshot through sequence N. New sales may continue while it uploads. Changes after N remain pending.
2. Upload under a unique staging ID. Check ownership, generation, file completeness, schema and hashes. Publish a manifest and update the latest pointer in one server database transaction only after all required objects are present. Reject stale publication over a newer head. Retry the same request safely.
3. Acknowledge through N locally only after server confirmation. On timeout query publication status. A failed upload leaves the previous successful copy available. Show the last success and a retry action.
4. Keep only the latest successful free backup, subject to paid transition rules. Remove unreferenced staged files separately. PDF and CSV cannot restore records.

## Premium upload worker · POS-027

- Establish a verified base snapshot when enabling automatic uploads. Include earlier free-period changes. Queue concurrent writes after that snapshot boundary. Each subsequent commit wakes one worker when online. Also wake on startup, resume, reconnection and retry deadlines. Never require background execution for checkout.
- Send pending operations in sequence. The server checks authenticated store, active generation and predecessor. Record the unique operation ID, digest and new version atomically with the head update. The same ID and digest returns its prior acknowledgement even after a lost response. A mismatch or gap stops advancement and triggers reconciliation.
- Advance the local cursor and clear acknowledged queue entries together. Back off temporary failures with jitter and a cap. Pause on authorization errors. Preserve unsent data and surface persistent failures. Never silently discard a paid-period backlog on expiry. Reconcile via the next authorized snapshot before resuming incrementals.
- Keep the latest state and 30 most recent daily recovery points. Update one daily pointer as uploads arrive that store day. Propose using successful publication day for late uploads. Periodically consolidate long chains into verified snapshots. Retain every file needed by any surviving version. Test restoration before pruning dependencies.
- On downgrade stop automatic publication when premium access ends. Keep manual backup available. Preserve existing premium points for 30 days after **paid expiry**, then apply free retention without renewal. Trial-only version retention and account closure require owner decisions.

## Restore and conflicts

1. After online authentication, display authorized versions, timestamps and scope of possible loss. Warn about local unsaved work. Require explicit confirmation before replacing any store. Do not merge two histories automatically.
2. Download into a temporary store. Verify the manifest, hashes, owner binding, sequence continuity and supported schema. Apply each change set once in order to its base. Migrate the result and check foreign keys, row counts, stock, debt and financial totals. Failure leaves the working store untouched.
3. Pause writes for cutover. Recheck for intervening activity. Use a durable restore ID and journal to resume across interruption. Activate a new server generation tied to the selected version, then switch the local file and cursor together with a recoverable fallback. Record one restore event. Resume uploads only on the new generation.
4. Reject old-generation uploads. A disconnected former phone cannot be remotely stopped from recording local changes. Warn on reconnect, preserve those records for review and prevent silent overwrites. Restoring an older point deliberately branches history. Never reapply the superseded queue.

**Future POS-030 and POS-031.** Before allowing concurrent phones define rules for overselling, competing repayments, duplicate corrections and order-dependent inventory costs. Retain unique operation IDs, add per-device sequences and a server ordering cursor. Deduplicate, validate against current state and route financial conflicts for explicit resolution. Never choose a financial balance by latest timestamp. Only then build store-scoped reporting views for web and compare them with the phone at the same cursor.

## Trial and plan access · POS-028

Start the 60-day full trial once at initial setup completion. Registration, first sale, edits and restore cannot reset it. Persist completion locally if setup finishes offline and reconcile the original timestamp with the server on reconnect. Cache verified expiry and last trusted time. Calculate the offline grace deadline from expiry plus seven days, never from the last restart. Detect clock rollback and seek verification without blocking free operations. Offline time cannot fully prevent tampering.

Apply verified renewal or expiry when online. Finish any in-progress checkout once. Free report start is the first day of the previous calendar month through today inclusive. Intersect every report and export range with that window. Keep full transaction lookup, balances, product and customer creation, collections and manual recovery available. Premium reports cover all available history.

## Security requirements before live use

These are proposed controls and verification targets. Use the [OWASP mobile security standard](https://mas.owasp.org/MASVS/) as the review checklist.

- **Local exposure.** Use app-private storage and device-backed key protection through Android Keystore or iOS Keychain. Require encrypted sensitive records and backups before real customer use. Validate an encrypted SQLite option, migration, key loss and replacement-phone recovery on both platforms. Keep local keys separate from recoverable cloud encryption. Exclude sensitive files from general device backups.
- **Unlock.** Store a salted, slow PIN verifier protected by platform key storage. Rate-limit attempts across restarts. Use platform biometric prompts without storing biometric data. Hide sensitive screens in app previews. Resolve PIN length, reset and automatic lock timing with the owner. Never present a short PIN as sufficient database encryption.
- **Cloud isolation.** Use TLS, verified sessions and server checks on every store operation. Enforce [Postgres row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security) and [private object policies](https://supabase.com/docs/guides/storage/security/access-control) for listing, reading and writing. Deny by default. Derive ownership from authenticated identity. Restrict publication, retention and plan changes to trusted server logic. Keep privileged credentials off phones.
- **Privacy.** Collect only required fields. Use fictional data throughout internal validation. Omit names, debts, wallet references, tokens and payloads from logs and crash reports. Ask for camera access only when scanning. Store no wallet credentials. All payments and external refunds are simulated during testing.
- **Sharing.** Preview report scope, require explicit sharing, protect CSV text fields against spreadsheet formula interpretation and clean up temporary exports. Explain that shared copies leave app protection. Keep correction history visible without claiming device records are tamper-proof.
- **Release review.** Test isolation and recovery with fictional accounts. Review data handling, retention, account closure, support and receipt obligations before live use. No external testing or compliance claim is implied.
