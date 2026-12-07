# 5. The L1 / L2 / L3 Three-Tier Command Bus

Every serious CraftApp splits cleanly into three layers. If you respect the dependency arrows (`L3 -> L1` and `L2 -> L1`, never `L1 -> L3`), your desktop app, CLI, and MCP server stay in permanent parity.

![DevCraft Fleet Cockpit](screenshots/05_command_bus_devcraft.png)

## The Three Layers

```text
  [ L3: *-app (egui GUI) ]       [ L2: *-mcp (CLI + MCP stdio) ]
              \                             /
               v                           v
         +---------------------------------------+
         |   L1: *-core (Domain + SQLite Store)  |
         |        Command::dispatch(cmd)         |
         +---------------------------------------+
```

- **L1 (`*-core`)**: Owns domain structs, validation, SQLite persistence, file parsers, DSP/kinematics/gate solvers, and the central `Command` enum + `dispatch()` function. Zero `eframe`/`egui` imports. Zero `clap` or JSON-RPC framing imports.
- **L2 (`*-mcp`)**: Thin adapter crate. Maps `clap` subcommands and MCP `tools/call` requests directly onto L1 `Command` variants and serializes the typed `Result` as JSON.
- **L3 (`*-app`)**: Thin native `egui` workstation. Calls L1 `Command::dispatch` in-process (on a worker thread via `mpsc::channel` for slow operations so the UI never freezes). No hidden localhost HTTP server required.

## Designing `Command::dispatch`

Keep commands small, explicit, and serializable so they can be logged, replayed, and audited:

```rust
#[derive(Debug, Clone, serde::Serialize, serde::Deserialize)]
#[serde(tag = "op", rename_all = "snake_case")]
pub enum Command {
    Status,
    ListItems { filter: Option<String>, limit: Option<usize> },
    DeleteItem { id: String, confirm: bool },
}

pub fn dispatch(store: &Store, cmd: Command) -> Result<serde_json::Value, CoreError> {
    match cmd {
        Command::Status => Ok(serde_json::to_value(store.status()?)?),
        Command::ListItems { filter, limit } => Ok(serde_json::to_value(store.list(filter, limit)?)?),
        Command::DeleteItem { id, confirm } => {
            if !confirm {
                return Err(CoreError::ConfirmRequired("delete_item".into()));
            }
            store.delete(&id)?;
            Ok(serde_json::json!({ "deleted": id }))
        }
    }
}
```

Notice what happens for free: the exact same confirmation check protects the GUI delete button, the CLI command, and an AI agent calling MCP.
