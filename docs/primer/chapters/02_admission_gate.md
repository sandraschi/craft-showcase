# 2. The Admission Gate: When to Build a New CraftApp

The fastest way to ruin a software fleet is to spin up forty half-finished repositories. Every new CraftApp carries permanent maintenance cost: CI, tests, screenshots, installers, manuals, and dependency updates. Before creating a new repository, run it through the five-part Admission Gate.

![SMBCraft Executive Overview](screenshots/02_admission_smbcraft.png)

## The Five-Part Admission Gate

1. **Why is this not a mode of an existing Craft?** If the feature shares the same data model, user workflow, and crate dependencies as an existing app, make it a workbench or tab inside that app. Cathedral pipe organs fit naturally as Workbench 15 inside `SynthCraft` when sharing the audio graph, while dedicated GrandOrgue sample-set hosting justified `OrganCraft`.
2. **One-paragraph scope**: State in three sentences what the app does today, what its primary file or database format is, and what its explicit non-goals are. If you cannot name the non-goals, the scope is still fuzzy.
3. **Day-one L1/L2/L3 scaffold**: Never start with a single `main.rs` prototype that mixes UI state with business logic. Start on day one with the workspace crates (`*-core`, `*-mcp`, `*-app`), `.gitattributes` (`* text=auto eol=lf`), `.gitignore`, and a passing `cargo test --workspace`.
4. **Clear domain name**: Pick a concrete, memorable `<domain>craft` name (`billcraft`, `boardcraft`, `wikicraft`, `vmcraft`) that tells a human what it does before they read the README.
5. **Standalone vs. Embedded Suite**: Decide early whether the app lives standalone, plugs into the `craft-biz` back-office suite (`SMBCraft`), or both.

## Standalone vs. Omnibus Embedding

`SMBCraft` demonstrates the strongest pattern for business tools: `BillCraft`, `BuchCraft`, `SpendCraft`, `GainCraft`, `ContractCraft`, `AssetCraft`, `StockCraft`, `TaskCraft`, `DeskCraft`, `TeamCraft`, `HireCraft`, `WikiCraft`, and `FormCraft` each compile as a clean standalone desktop app, AND each exposes its `egui` root view as a Rust library crate (`<craft>-app`) so `SMBCraft` embeds all 16 in-process inside one 40 MB executable.

```toml
# Inside smbcraft-app/Cargo.toml: embed real sibling apps in-process
billcraft-app = { path = "../../../billcraft/crates/billcraft-app" }
stockcraft-app = { path = "../../../stockcraft/crates/stockcraft-app" }
wikicraft-app = { path = "../../../wikicraft/crates/wikicraft-app" }
```

## When to Stop and Archive

A CraftApp that stays below 20 tests, has no working `--smoke` run, and duplicates another tool should be merged or archived rather than left half-alive on the front page.
