# Ran EP11 - GitHub Actions Smoke Test (Public Test Repo)

Public test repository to prove that the setup files can be validated on a
GitHub-hosted Windows runner with GitHub Actions.

This repo is a **test/sandbox copy only**:

- The CFG files here are **examples** for the local `127.0.0.1` setup.
  The SQL password in these examples is the placeholder
  `CHANGE_ME_on_your_PC` - set your own SQL Server `sa` password to match
  your real `.ini` files on your own PC. Never commit a real password here.
- The real setup files (guide + configs) are kept in a separate private
  repository under the same account and are not mirrored here.
- The RAN server `.exe` files, game `Data` folder, client (1.9 GB) and
  database `.bak` files are **not** in this repo, so GitHub Actions cannot
  start the actual game server or let a client connect to play. Actions
  runners are temporary and have no public inbound game ports.
- The workflow in `.github/workflows/smoke-test.yml` only smoke-tests that:
  CFG files point to `127.0.0.1` with ports 3000 / 3003 / 3004 / 8123,
  and the SQL scripts contain `user_register`, `sp_LogAction_Insert`
  and `SwRegion`.

To actually run the server, follow the setup on your own Windows PC
(SQL Server, restore 4 databases, 32-bit ODBC DSN, then start
Session -> Login -> Field -> Agent in that order).
