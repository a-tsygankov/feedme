# Migrations

Since 2026-12-20 the backend runs on the shared D1 `feedme2-db` (see
`../wrangler.toml`). Wrangler applies the numbered `.sql` files at this
level in order and records them in `feedme1_d1_migrations`:

```sh
npm run db:migrate:local    # Miniflare
npm run db:migrate:remote   # feedme2-db (CI does this on push to main)
```

Rules:

- Every table, index and trigger is prefixed `feedme1_`: feedme2-db also
  holds feedme2's own tables (`cats`, `devices`, ...) and other apps'.
- Never edit an applied migration; add the next number.
- `0012_shared_db_baseline.sql` is the whole schema as of the move.

`legacy/` holds `schema.sql` and 0001-0011, which built the old `feedme`
database by hand or through a tolerant loop in CI. They are history only;
wrangler never reads subfolders. Their notes are in `legacy/README.md`.
