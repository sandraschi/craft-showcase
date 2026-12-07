# 8. Local-First Data, SQLite WAL, and Cross-Craft Buses

One well-structured SQLite file in `%LOCALAPPDATA%\<app>\<app>.db` beats a Dockerized Postgres cluster for 95% of desktop tools. It backs up with a single file copy, needs zero daemon management, and opens in under two milliseconds.

![DatabaseCraft Relational Canvas](screenshots/08_sqlite_bus_databasecraft.png)

## SQLite Settings Every CraftApp Should Apply on Open

```rust
conn.execute_batch(
    "PRAGMA journal_mode = WAL;
     PRAGMA foreign_keys = ON;
     PRAGMA busy_timeout = 5000;
     PRAGMA synchronous = NORMAL;"
)?;
```

- **WAL mode** lets the desktop GUI, a CLI invocation, and a sibling cockpit (`SMBCraft` or `DevCraft`) read the same database concurrently without `SQLITE_BUSY` crashes.
- **FTS5 virtual tables** give you sub-millisecond full-text search with highlighted snippets (`WikiCraft`, `DatabaseCraft`) with zero external search daemon.
- **Migrations**: Version your schema with `PRAGMA user_version` and run idempotent forward migrations inside a transaction on startup.

## Linked Mode and the Craft Event Bus

When multiple CraftApps belong to the same workflow, avoid tight RPC coupling and shared write locks:

1. **Read-Only Live Telemetry**: `SMBCraft` opens sibling SQLite databases (`billcraft.db`, `stockcraft.db`, `taskcraft.db`) in read-only mode to render live KPIs and sidebar badges without stepping on the sibling app.
2. **Atomic Inbox/Outbox Bus (`craft-biz`)**: When `ShopCraft` completes a sale, it drops a typed event (`shop.order.paid`). `BillCraft` drains its own inbox to book the invoice; `StockCraft` drains its own inbox to decrement stock. Every app owns its own writes.
3. **Real-Time Creative Bridges**: For low-latency studio pairing (`DJCraft` <-> `SynthCraft`), use tiny local UDP datagrams (`DJLK`/`DJPD`/`DJFX` for tempo, Camelot key, pad triggers, and stereo aux audio) rather than bloated HTTP polling.
