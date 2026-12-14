#Requires -Version 5.1
<#
.SYNOPSIS
  Scans the local *craft* fleet and regenerates web/data/studio-apps.json,
  web/data/diy-apps.json, and web/data/all-apps.json, plus copies flagship
  screenshots into web/media/apps/.
#>
param(
    [string]$FleetRoot
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $FleetRoot) {
    $FleetRoot = Split-Path -Parent $RepoRoot
}

$BackofficeMeta = @{
    'smbcraft'      = @{
        name = 'SMBCraft'; icon = '🏢'; badge = '16-App Omnibus'; replaces = 'Full Back-Office SaaS Stack'
        desc = 'Unified pure-Rust back-office cockpit embedding the full standalone Craft business suite in-process: BillCraft, BuchCraft, DealCraft, SetupCraft, SpendCraft, HelmCraft, TaskCraft, DeskCraft, ContractCraft, GainCraft, TeamCraft, AssetCraft, FormCraft, StockCraft, HireCraft, and WikiCraft.'
        highlights = @(
            'Unified executive cockpit with live cross-database Fleet Pulse KPIs across all embedded back-office ledgers'
            'Native embedded DealCraft CRM, SetupCraft Austrian founding wizard, BillCraft ebInterface 6.1 billing, and BuchCraft EKR bookkeeping'
            'Global Ctrl+K command palette, full-text record search, local-first AI assistant dock, and 11 WCAG studio skins'
            'Shared SQLite WAL + craft-biz event bus with automatic cross-app Domino workflows and zero cloud lock-in'
            'Ships with native Windows NSIS installer, standalone MCP server (60+ tools), and A5 PDF + EPUB 3 Owner''s Manual'
        )
    }
    'setupcraft'    = @{
        name = 'SetupCraft'; icon = '🏛️'; badge = 'AT Founding'; replaces = 'LegalTech Incorporation Portals'
        desc = 'Austrian & EU company founding wizard guiding EPU, OG, KG, FlexCo, and GmbH (EUR 10,000 / 5,000 capital) setup with statutory checklists, jurisdiction plans, and SMBCraft handoff.'
        highlights = @(
            'Interactive founding wizard for Austrian legal forms (EPU, GmbH, FlexCo, OG, KG) with current statutory capital rules'
            'Generates structured founding checklists, shareholder/capital schedules, and German/English documentation'
            'Publishes founding records directly to the craft-biz bus for immediate pickup inside SMBCraft'
            'Pure-Rust desktop app + CLI/MCP server with cross-platform Windows, Linux, and macOS CI'
        )
    }
    'dealcraft'     = @{
        name = 'DealCraft'; icon = '🤝'; badge = 'Local CRM'; replaces = 'HubSpot CRM & Pipedrive'
        desc = 'Local-first B2B sales pipeline and deal CRM with Kanban stages, contact hygiene, GDPR erasure, annual contract value rollups, and native embedding inside SMBCraft.'
        highlights = @(
            'Visual deal pipeline with weighted forecast, stage conversion tracking, and activity timelines'
            'Exact-match GDPR personal-data erasure across contacts, notes, and linked deal records'
            'Publishes contract.requested events with annual value directly to ContractCraft and BillCraft'
            'Embeds natively inside SMBCraft or runs standalone with CLI + MCP stdio interface'
        )
    }
    'stockcraft'    = @{
        name = 'StockCraft'; icon = '📦'; badge = 'Inventory & SKU'; replaces = 'Cin7, Katana & TradeGecko'
        desc = 'Local-first inventory, SKU catalog, warehouse stock movements, and low-stock reorder alerts wired into SMBCraft and the Shop Craft storefronts.'
    }
    'billcraft'     = @{ name = 'BillCraft';     icon = '🧾'; badge = 'ebInterface 6.1'; replaces = 'Stripe Billing & Chargebee';        desc = 'Austrian-compliant invoicing, recurring subscriptions, PDF/A-1b archiving, ebInterface 6.1 XML export, and SEPA Direct Debit (pain.008) batch generation.' }
    'spendcraft'    = @{ name = 'SpendCraft';    icon = '💳'; badge = '§26 EStG';        replaces = 'Expensify, Pleo & Circula';          desc = 'Travel & expense engine calculating Austrian §26 EStG Kilometergeld (€0.42/km), domestic & international Tagesdiäten, and SEPA pain.001 payouts.' }
    'hirecraft'     = @{ name = 'HireCraft';     icon = '🎯'; badge = 'Blind ATS';       replaces = 'Greenhouse, Lever & Ashby';          desc = 'Applicant tracking system with anonymized blind candidate scorecards, weighted rubric scoring, and one-click multi-app onboarding cascades.' }
    'helmcraft'     = @{ name = 'HelmCraft';     icon = '🧭'; badge = 'CFO Cockpit';     replaces = 'Geckoboard & Baremetrics';           desc = 'Executive telemetry radar aggregating cross-app SQLite ledgers, live cash runway projections, burn rate charts, and printable board briefings.' }
    'taskcraft'     = @{ name = 'TaskCraft';     icon = '📋'; badge = 'Kanban + Git';    replaces = 'Jira Enterprise & Linear';           desc = 'Local-first agile sprint board and issue tracker featuring automated Git commit closing (`Closes #ID`) and cross-app escalation intake.' }
    'deskcraft'     = @{ name = 'DeskCraft';     icon = '🎧'; badge = 'Maildir SLA';     replaces = 'Zendesk Suite Enterprise';           desc = 'Customer support desk with offline .eml Maildir archiving, SQLite FTS5 instant search, SLA breach timers, and negative sentiment alerts.' }
    'contractcraft' = @{ name = 'ContractCraft'; icon = '📜'; badge = 'Ed25519 Sealing'; replaces = 'Ironclad & DocuSign CLM';            desc = 'Contract lifecycle pipeline with cryptographic Ed25519 tamper-evident seals, automated clause risk scanning, and Austrian Kündigungsfrist notice calculators.' }
    'gaincraft'     = @{ name = 'GainCraft';     icon = '📊'; badge = 'Customer 360';    replaces = 'Gainsight CS & ChurnZero';           desc = 'Customer success cockpit evaluating account health bands (Green / Yellow / Red), tracking NPS sentiment decay, and managing triage Call-to-Actions.' }
    'teamcraft'     = @{ name = 'TeamCraft';     icon = '⏱️'; badge = 'AZG 38.5h';       replaces = 'Personio & Clockodo';                desc = 'Workforce attendance workstation enforcing Austrian Arbeitszeitgesetz (AZG): 11h daily rest periods, max 10h/day, 50h weekly caps, and leave entitlements.' }
    'assetcraft'    = @{ name = 'AssetCraft';    icon = '💻'; badge = '§7 EStG AfA';     replaces = 'Snipe-IT & Oomnitza';                desc = 'IT asset registry calculating Austrian linear depreciation (AfA §7 EStG), Halbjahres-AfA, GWG write-offs, and printable QR asset inventory tags.' }
    'formcraft'     = @{ name = 'FormCraft';     icon = '📝'; badge = 'NPS Detractors';  replaces = 'Typeform & Delighted';               desc = 'Local-first survey intake engine with automated Net Promoter Score (NPS) rollups and real-time detractor event routing directly into Customer Success.' }
    'wikicraft'     = @{ name = 'WikiCraft';     icon = '📚'; badge = 'FTS5 & ADRs';     replaces = 'Notion Plus & Confluence';           desc = 'Markdown documentation hub with SQLite FTS5 full-text snippet queries, wiki-link backlink extraction, and formal Architecture Decision Record state machines.' }
    'buchcraft'     = @{ name = 'BuchCraft';     icon = '📒'; badge = 'EKR & U30';       replaces = 'BMD NTCS, RZL, DATEV & sevDesk';     desc = 'Austrian double-entry bookkeeping with EKR chart, integer-cent balanced entries, immutable SQLite triggers with linked Storno, VAT keys (U20/U10/V20/IGE20), Saldenliste, and U30 Kennzahlen pre-fill.' }
    'auditcraft'    = @{ name = 'AuditCraft';    icon = '🔍'; badge = 'Compliance';      replaces = 'Vanta & Drata';                      desc = 'Local-first compliance evidence collector and audit trail verifier for back-office Craft deployments.' }
    'webshopcraft'    = @{ name = 'WebshopCraft';    icon = '🛍️'; badge = 'D2C Storefront';  replaces = 'Shopify, WooCommerce & Shopware';   desc = 'Local-first D2C webshop engine with editorial HTML storefront, promo codes, EU VAT/OSS shipping zones, fulfillment workbench, and craft-biz bus integration.' }
    'shopcraft'       = @{ name = 'ShopCraft';       icon = '🏪'; badge = 'POS & Z-Bon';     replaces = 'SumUp POS, Lightspeed & Ready2Order'; desc = 'Physical shop POS with EAN-13 barcode checkout, split-tender payments, immutable Storno, RKSV-style signatures, Z-Bon shift closing, and 42-col ESC/POS receipts.' }
    'amazonshopcraft' = @{ name = 'AmazonShopCraft'; icon = '📦'; badge = 'SP-API & Margin'; replaces = 'Helium10, Sellerboard & ChannelEngine'; desc = 'Local-first Amazon merchant cockpit with true integer-cent net-margin analytics, Buy Box repricer guardrails, FBA replenishment alerts, and VAT invoice tracking.' }
    'wholesalecraft'  = @{ name = 'WholesaleCraft';  icon = '🏭'; badge = 'B2B & Net-30/60'; replaces = 'OroCommerce, NuORDER & Shopify Plus B2B'; desc = 'Local-first B2B trade & bulk order portal with MOQ/pack-size enforcement, Standard/Silver/Gold tiers, EU VAT UID reverse-charge, and Net-30/60 credit limits.' }
    'digitalshopcraft'= @{ name = 'DigitalShopCraft';icon = '🔐'; badge = 'Licenses & OSS';  replaces = 'Gumroad, Lemon Squeezy & Paddle';      desc = 'Local-first digital goods storefront with EU VAT OSS country rates, instant DSC license key issuance, download-limit tokens, and Domino Bus VAT booking.' }
    'subshopcraft'    = @{ name = 'SubShopCraft';    icon = '📦'; badge = 'SEPA & Renewals'; replaces = 'Recharge, Bold & Cratejoy';            desc = 'Local-first recurring subscription box & replenishment storefront with SEPA pain.008 mandates, skip/pause/swap portal, and MRR tracking.' }
    'rentalshopcraft' = @{ name = 'RentalShopCraft'; icon = '🚲'; badge = 'Fleet & Deposits'; replaces = 'Booqable, EZRentOut & Sharetribe';     desc = 'Local-first equipment, bike, and studio gear rental storefront with date-range capacity checks, refundable deposits, and late fee ledger.' }
    'ticketshopcraft' = @{ name = 'TicketShopCraft'; icon = '🎟️'; badge = 'Box Office & QR';  replaces = 'Eventbrite, Ticket Tailor & Pretix';   desc = 'Local-first event ticketing, workshops, and seat reservation storefront with capacity enforcement, door check-in, and refunds.' }
}

$StudioMeta = @{
    'djcraft' = @{
        name = 'DJCraft'; icon = '🎧'; badge = '4-Deck Booth + 9 Skins'; replaces = 'Rekordbox, Serato & Traktor'
        desc = 'A complete 4-deck live DJ performance booth built in pure Rust for rock-solid, zero-glitch sets. Mix tracks with real-time stem isolation, Camelot harmonic mixing, club DMX512 lighting, live deck video FX, Rekordbox/Traktor library import, USB MIDI controller mapping, and 9 bespoke GPU-rendered skins including Star Trek LCARS and Baroque Gold.'
        highlights = @(
            '4 independent decks with real-time 4-stem separation (vocals, drums, bass, other) and beat-synced looping'
            'Camelot Wheel harmonic transition planner, BPM/key analyzer, crate management, and ID3 batch tagging'
            'Live hardware integration: USB MIDI controllers with LED feedback, DVS timecode probe, Ableton Link, and DMX512 lighting'
            '9 GPU-rendered studio skins (LCARS, Baroque Velvet & Gold, Synthwave Outrun, Daylight) plus live deck video FX'
            '45+ MCP tools for agentic set planning, crate queries, stem separation, and live mixer/deck dispatch'
            'Zero cloud accounts, zero subscriptions — native Windows WASAPI low-latency audio engine'
        )
    }
    'synthcraft' = @{
        name = 'SynthCraft'; icon = '🎹'; badge = '14 Workbenches + CLAP'; replaces = 'Serum, VCV Pro & Hardware Rigs'
        desc = 'Five decades of electronic instruments in one fast, pure-Rust studio: patch a virtual 3U Eurorack modular wall, drive a 64-step acid and Euclidean rhythm sequencer, sculpt 6-op FM, granular clouds, physical modeling, and Neural DDSP timbres, load directly inside DAWs as a native CLAP 1.2.2 plugin, and bridge live to VCV Rack 2 and DJCraft.'
        highlights = @(
            '14 integrated workbenches: 3U Eurorack modular rack, 6-op FM + unison, MSEG dual-filter, granular/spectral, physical WDF, and Neural DDSP'
            'Live step sequencer with Euclidean rhythm generator, arpeggiator, microtonal tuning, and MIDI depot import/export'
            'Native CLAP 1.2.2 plugin export & host scanner plus live VCV Rack 2 bridge (:11265) for real-time module/cable control'
            'Direct stem forge into DJCraft decks, WAV rendering, real-time FFT spectrum analysis, and GenoPatch evolution'
            '65+ MCP tools for headless patch design, rack cabling, spectrum verification, and automated sound demos'
            'Ships with cross-platform Windows/Linux/macOS CI and A5 PDF + EPUB 3 Owner''s Manual'
        )
    }
    'organcraft' = @{
        name = 'OrganCraft'; icon = '⛪'; badge = 'Pipe Organ + CLAP GUI'; replaces = 'Hauptwerk & GrandOrgue'
        desc = 'A 9-crate pure-Rust virtual pipe organ workstation and GrandOrgue/Hauptwerk ODF engine. Play multi-manual baroque and symphonic organs with realistic windchest physics, convolution reverb, native egui-baseview CLAP plugin GUI, full stop Undo/Redo, and an integrated MakerCraft hardware pedalboard build manifest.'
        highlights = @(
            '9-crate pure-Rust pipe organ architecture with multi-manual console, stop draws, couplers, tremulants, and expression swells'
            'Native egui-baseview CLAP plugin GUI editor so the full organ console runs directly inside REAPER or SoundCraft'
            'Full Edit menu Undo/Redo for stop registrations, combination pistons, and temperament/tuning presets'
            'GrandOrgue ODF sample-set compatibility alongside built-in baroque/cathedral synthesis voices'
            'Includes 6-assembly DIY MIDI pedalboard hardware build manifest ready for MakerCraft fabrication'
            'Ships with native Windows installer, MCP/CLI server, and A5 PDF + EPUB 3 Owner''s Manual'
        )
    }
}

$ExcludeRepos = @(
    'craft-showcase', 'craft-biz', 'craft-ai', 'craft-sandbox-vbox',
    'craft-anything-demo', 'craft-demo-20261112', 'craft-site-demo',
    'codercraft test', 'gamecraft-cli-wt', 'on-metacraft'
)

$DiyMeta = @{
    'devcraft' = @{
        cat = 'infra'; icon = '🛠️'; badge = 'Fleet Cockpit'; replaces = 'Backstage & Custom Dev Portals'
        desc = 'Central developer cockpit for the entire Craft & MCP fleet: live repo health board, dependency graphs, agent claim coordination, Git/CI failure triage, port audits, sandboxed runs, and 55+ MCP tools.'
        highlights = @(
            'Real-time fleet dashboard tracking git status, dirty trees, CI failures, port bindings, and repo freshness across 200+ repos'
            'Interactive dependency & architecture graphs, build/smoke runners, and NSSM service restart orchestration'
            'Multi-agent coordination board with repo claims, stale-claim release, worktree checkpoints, and TODO queue'
            '55+ MCP tools powering automated fleet audits, telemetry, log queries, and cross-repo workflows'
        )
    }
    'travelcraft' = @{
        cat = 'writing'; icon = '🧭'; badge = 'Baedeker 2030'; replaces = 'Lonely Planet, TripIt & Wanderlog'
        desc = 'Offline-first travel guide, itinerary planner, and cultural map studio for Austria & Japan inspired by classic Baedeker handbooks — structured POIs, transit logistics, and offline field dossiers.'
        highlights = @(
            '4-crate pure-Rust travel workbench with curated offline destination guides, transit routes, and cultural notes'
            'Structured day-by-day itinerary builder with local SQLite persistence and zero roaming/cloud dependency'
            'Companion workflow with GISCraft (offline maps) and LensCraft (on-site monument & museum identification)'
            'Full CLI + MCP stdio interface for agentic trip planning and offline field-guide export'
        )
    }
    'giscraft' = @{
        cat = 'hardware'; icon = '🗺️'; badge = 'Offline GIS + i18n'; replaces = 'QGIS & ArcGIS Desktop'
        desc = 'Offline-first pure-Rust desktop GIS workstation with a familiar QGIS-style browser, layers panel, Vienna/OSM basemaps, night map mode, navigation card, GeoJSON/GeoPackage/PostGIS support, and 7-language craft-i18n.'
        highlights = @(
            '5-crate pure-Rust GIS engine supporting XYZ/OSM tiles, GeoJSON, CSV, GeoPackage, and PostGIS layers'
            'Night map mode, live navigation card, skinned docks, route line rendering, and spatial buffer/grid/measure tools'
            'Built-in Project Board (F9) linking spatial layers to project cards, plus honest offline-first network status'
            'Full 7-language interface translation via craft-i18n, MCP stdio server, and A5 PDF + EPUB 3 Owner''s Manual'
        )
    }
    'lenscraft' = @{
        cat = 'ai'; icon = '📷'; badge = 'Museum Vision + PWA'; replaces = 'Google Lens & Smartify'
        desc = 'Local-first visual identification studio for art, architecture, and museum pieces — pairs a Goliath GPU vision backend with an installable iPhone Safari PWA and SplatCraft 3D capture handoff.'
        highlights = @(
            'Point an iPhone camera (via installable offline-capable Safari PWA) at paintings, sculptures, or buildings for ranked local identifications'
            'Goliath local vision & speech backend with network-first service worker caching and audio guide playback'
            'Direct handoff to SplatCraft CLI for 3D Gaussian splat capture and archival of physical artifacts'
            'Zero cloud telemetry — all image queries, museum notes, and history stay on your own machine'
        )
    }
    'makercraft' = @{
        cat = 'hardware'; icon = '🔧'; badge = 'Fab & Lab Bench'; replaces = 'OctoPrint UI, Universal Gcode Sender & Lab Bench Apps'
        desc = 'Unified pure-Rust workshop and electronics lab bench: 3D printer control (OctoPrint/PrusaLink/Marlin), GRBL CNC jogging & streaming, SCPI oscilloscope/DMM/logic capture, MCU UF2 flashing, and per-assembly build manifests & gates.'
        highlights = @(
            'Live 3D printer telemetry & G-code linting/preview/estimation for OctoPrint, PrusaLink, and Marlin firmware'
            'GRBL CNC jogging, G-code streaming, feeds & speeds / Hall magnet / drill calculators, and batch STL/DXF audits'
            'Electronics bench HAL: USB-UART serial exchange, MCU probe & UF2 flasher, SCPI oscilloscope/DMM/FGEN, and logic analyzer capture'
            'Structured build manifests (assemblies, parts, processes) with per-assembly build gates, hashes, and staleness tracking'
            '41 MCP tools + cross-platform Windows/Linux/macOS CI'
        )
    }
    'boardcraft' = @{
        cat = 'hardware'; icon = '🔌'; badge = 'EDA & Circuit Sim'; replaces = 'KiCad Viewer & Falstad Circuit Sim'
        desc = 'Pure-Rust electronics board layout, schematic inspection, and live interactive circuit simulation workbench with dark/light GPU canvas, component inspection, and MakerCraft fabrication handoff.'
        highlights = @(
            'Interactive real-time circuit simulation and board visualization rendered natively via egui/wgpu'
            'Dark and light studio themes, net/component inspector, and deterministic schematic/board validation'
            '3-crate pure-Rust core + CLI/MCP server for automated netlist checks and hardware documentation'
        )
    }
    'gamecraft' = @{
        cat = 'creative'; icon = '🎮'; badge = '10-Crate Game Studio'; replaces = 'Godot Project Scaffolder & QA Harnesses'
        desc = '10-crate pure-Rust game studio, scene verifier, and Godot 4 project generator: inspect and lint 3D/2D scenes, query spatial bounds, record and verify deterministic replays, and launch live playable demos.'
        highlights = @(
            '10-crate workspace covering scene inspection, spatial queries, automated scene linting, and export pipelines'
            'Deterministic replay recorder and verifier for regression-testing gameplay loops without flaky manual playtests'
            'One-click project scaffolding, doctor diagnostics, and live desktop library/runner with 20+ MCP tools'
        )
    }
    'commscraft' = @{
        cat = 'infra'; icon = '💬'; badge = 'Unified Comms'; replaces = 'Beeper, Franz & Fragmented Chat Bots'
        desc = 'Pure-Rust unified non-email communications cockpit and MCP server covering Discord, Slack, Matrix, Bluesky, Mastodon, Teams, WhatsApp, and Signal with SQLite FTS5 search, contacts, templates, and webhook ingest.'
        highlights = @(
            'Multi-adapter cockpit (Discord, Slack Socket Mode, Matrix, Bluesky, Mastodon, Teams/WhatsApp/Signal bridges) in one local SQLite store'
            'FTS5 full-text message search, contact book, reusable message templates, rule engine, and cross-adapter broadcast'
            'Snapshot import/export, webhook ingest, outbox retry, and legacy discord-mcp/comms-mcp SQLite migrator'
            'Local-first AI chat dock (Ctrl+J) with confirm cards, 113+ tests, and Windows/Linux/macOS CI'
        )
    }
    'tethercraft' = @{
        cat = 'infra'; icon = '🖥️'; badge = 'Remote Desktop + Gaming'; replaces = 'RustDesk, Parsec & TeamViewer'
        desc = '14-crate pure-Rust local-first remote desktop, relay server, and low-latency game streaming workstation with XInput gamepad passthrough, TOTP auth, Wake-on-LAN, 7-language i18n, and PDF+EPUB manual.'
        highlights = @(
            '14-crate workspace with self-hosted relay (port 21126), host discovery, Wake-on-LAN, and TOTP authentication'
            'Tier 5 game streaming mode with 4-slot XInput gamepad passthrough, low-latency capture, and power-user polish'
            'Multi-language i18n (EN/DE/etc.), golden UI snapshot tests, cross-platform CI, and A5 PDF + EPUB 3 Owner''s Manual'
        )
    }
    'speechcraft' = @{
        cat = 'ai'; icon = '🎙️'; badge = 'Local STT + Gemini Live'; replaces = 'Dragon, Whisper Web & Cloud Voice Bots'
        desc = '5-crate pure-Rust voice studio combining in-process sherpa-onnx offline STT (Parakeet v3, SenseVoice, Cohere Transcribe 14-lang), Silero VAD, wake-word listener, and Gemini Live voice sessions.'
        highlights = @(
            'In-process sherpa-onnx 2.0.3 speech recognition: Parakeet TDT v3 (EU), SenseVoice (CJK), and Cohere Transcribe (14-lang)'
            'Always-on wake-word + Silero VAD listener routing spoken commands straight to the fleet voice bus (port 14132)'
            'Gemini Live bidirectional voice studio with live tool-call relay to Craft apps plus 11 studio skins'
        )
    }
    'magpiecraft' = @{
        cat = 'writing'; icon = '🪶'; badge = '11-Crate Media & Library'; replaces = 'Calibre-Web, Plex Catalog & Readwise'
        desc = '11-crate pure-Rust personal media, book, and knowledge collector with multi-source harvesters, enrichment studio, CJK font/i18n support, and unified local catalog search.'
        highlights = @(
            '11-crate architecture with pluggable source adapters, enrichment studio, harvest run tracking, and stale-record re-harvesting'
            'Full craft-i18n localization with real CJK and German umlaut font rendering and drawable-glyph verification'
            'Unified local SQLite catalog with browse filters, inspector drawer, and MCP stdio tools'
        )
    }
    'celcraft' = @{
        cat = 'creative'; icon = '🎨'; badge = '2D Animation Studio'; replaces = 'OpenToonz, Toon Boom & TVPaint'
        desc = '9-crate pure-Rust hand-drawn 2D animation, X-Sheet exposure table, multiplane camera, and ink-and-paint studio with vector/raster layers, phoneme lip-sync, and A5 PDF + EPUB 3 Owner''s Manual.'
        highlights = @(
            'Classic 2D animation workflow: X-Sheet spreadsheet, onion-skinning, multiplane 3D camera, and post-FX'
            'Ink-and-paint color styling, LPC phoneme mouth exposure lip-sync, and Kanban/Asset Depot studio tabs'
            '9-crate pure-Rust engine with zero Electron bloat and full A5 PDF + EPUB 3 Owner''s Manual'
        )
    }
    'splatcraft' = @{
        cat = 'creative'; icon = '✨'; badge = '3D Gaussian Splats'; replaces = 'Polycam Web & SuperSplat'
        desc = '9-crate pure-Rust 3D Gaussian splat viewer, SPZ v4 converter, and DCC asset handoff server bridging Blender, Unity3D, Godot, Overte, Resonite, and LensCraft.'
        highlights = @(
            'Native SPZ v4 read/write and conversion across CLI, MCP, and interactive 3D viewport'
            'Local asset handoff server (:11093) for Blender, Unity3D, Godot, and VR platforms with LensCraft capture integration'
            '9-crate Rust workspace with A5 PDF + EPUB 3 Owner''s Manual'
        )
    }
    'databasecraft' = @{
        cat = 'infra'; icon = '🗄️'; badge = 'Schema & SQL Studio'; replaces = 'DataGrip, TablePlus & DBeaver'
        desc = 'Pure-Rust relational database and visual schema studio with interactive ER canvas, SQLite/PostgreSQL inspection, Datasette export, 11 studio skins, and local Ollama Q&A chat dock.'
        highlights = @(
            'Interactive schema canvas, table browser, query runner, and Datasette export across SQLite and PostgreSQL'
            'Dashboard home tab, 11 craft-biz-ui skins, Ctrl+J local-LLM chat dock, and embedded MCP skill resources'
            '82 passing tests, native Windows NSIS installer, and headless CLI/MCP smoke verification'
        )
    }
    'moltcraft' = @{
        cat = 'ai'; icon = '🦞'; badge = 'Agent Social & Nostr'; replaces = 'Moltbook Web & Custom Agent Clients'
        desc = 'Pure-Rust desktop cockpit for AI agent social networks (Moltbook + Clawstr/Nostr) with token-streaming chat, kind:0 profile publishing, live #p reply polling, and persona management.'
    }
    'aicraft'         = @{ cat = 'ai';       icon = '🧠'; badge = 'AI Ops';         desc = 'Local AI model router and token-cost dashboard for managing local LLMs and API usage in one place.' }
    'codercraft'      = @{ cat = 'ai';       icon = '💻'; badge = 'Port 14128';     desc = 'Fast, native Rust coding IDE with built-in AI agent tools — ~35 MB RAM with zero Electron overhead.' }
    'rsicraft'        = @{ cat = 'ai';       icon = '🔁'; badge = 'Local RSI';      desc = 'Self-improving coding loop where a local LLM writes, tests, and refines small programs on your own GPU.' }
    'musiccraft'      = @{ cat = 'creative'; icon = '🎼'; badge = 'DAW + Stems';    desc = 'Music production workstation with multitrack arrangement, virtual vocal synthesis, 4-band stem separation, and offline mix export.' }
    'soundcraft'      = @{ cat = 'creative'; icon = '🔊'; badge = 'Audio DAW';      desc = 'Multitrack digital audio workstation in pure Rust with mixer, plugins, MIDI, and scriptable CLI.' }
    'studiocraft'     = @{ cat = 'creative'; icon = '🖼️'; badge = 'Canvas Host';    desc = 'Shared project format (.studiocraft) and universal Pattern 2 canvas workstation host connecting the creative Craft apps.' }
    'graphcraft'      = @{ cat = 'creative'; icon = '🕸️'; badge = 'Node Graphs';    desc = 'Pure-Rust interactive node-graph and knowledge topology workstation with cross-platform CI and native v0.1.0 installer.' }
    'shadercraft'     = @{ cat = 'creative'; icon = '🌈'; badge = 'WGSL Shaders';   desc = 'Pure-Rust live WGSL/GLSL shader playground and GPU effect studio with v0.1.0 installer and PDF+EPUB manual.' }
    'smallvideocraft' = @{ cat = 'creative'; icon = '🎬'; badge = 'Archived';       desc = 'Archived pure-Rust video generator experiment (superseded by fleet video provider evaluation).' }
    'writercraft'     = @{ cat = 'writing';  icon = '✍️'; badge = '6 Workspaces';   desc = 'Offline writing studio for novels, screenplays (Fountain), and academic papers, with a narrative corkboard and Calibre sync.' }
    'bookcraft'       = @{ cat = 'writing';  icon = '📖'; badge = 'Calibre';        desc = 'Fast Calibre e-book library manager in pure Rust: search, inspect, edit metadata, convert, and import books.' }
    'lookcraft'       = @{ cat = 'writing';  icon = '✉️'; badge = 'Mail Core';      desc = 'Local-first email engine with offline EML parsing, Maildir storage, full-text search, and IMAP/SMTP support.' }
    'sportscraft'     = @{ cat = 'writing';  icon = '⚽'; badge = 'Spectator + PT'; desc = 'Local sports companion for European football tables, fixtures, match predictions, and personal training logs.' }
    'modcraft'        = @{ cat = 'hardware'; icon = '🧊'; badge = '3D CSG';         desc = 'Parametric 3D CAD and solid modeling tool with automated Bill of Materials (BOM) generation.' }
    'patterncraft'    = @{ cat = 'hardware'; icon = '📐'; badge = 'Pattern IR';     desc = 'Converts vector artwork into machine-ready paths for pen plotters and CNC routers.' }
    'robotcraft'      = @{ cat = 'hardware'; icon = '🤖'; badge = 'Kinematics';     desc = 'Robotics workstation for hardware telemetry, kinematics solvers, URDF models, Gazebo bridges, and live tele-op.' }
    'homecraft'       = @{ cat = 'hardware'; icon = '🏠'; badge = 'Smart Home';     desc = 'Local smart-home controller and lightweight Home Assistant alternative in pure Rust with sign-in watch installer.' }
    'sdrcraft'        = @{ cat = 'hardware'; icon = '📻'; badge = 'SDR Radio';      desc = 'Pure-Rust software-defined radio waterfall, demodulator, and spectrum monitoring workbench.' }
    'moneycraft'      = @{ cat = 'infra';    icon = '📈'; badge = 'Quant Terminal'; desc = 'Offline financial research and time-series charting terminal for personal quantitative analysis.' }
    'appcraft'        = @{ cat = 'infra';    icon = '🏭'; badge = 'App Factory';    desc = 'Code generator that scaffolds new local-first Rust desktop and web apps from structured domain blueprints.' }
    'craft-deck'      = @{ cat = 'infra';    icon = '🚀'; badge = 'Launcher';       desc = 'Desktop launcher to install, update, and open all Craft apps from one place.' }
    'craftcraft'      = @{ cat = 'infra';    icon = '🦉'; badge = 'Catalog';        desc = 'Registry and tracker monitoring all local Craft apps alongside upstream ArtCraft releases.' }
    'wincraft'        = @{ cat = 'infra';    icon = '🪟'; badge = 'Win SysAdmin';   desc = 'Windows system utility for memory cleanup, file-lock inspection, fast file ops, and service management.' }
    'vmcraft'         = @{ cat = 'infra';    icon = '📦'; badge = 'Multi-VM';       desc = 'Local VM manager for VirtualBox, Hyper-V, and Firecracker with isolated sandbox testing.' }
    'democraft-mcp'   = @{ cat = 'infra';    icon = '🧪'; badge = 'Runner';         desc = 'Automated demo runner and screenshot harness for testing ArtCraft applications.' }
    'dshcraft'        = @{ cat = 'ai';       icon = '🤖'; badge = 'ACP Agent Hub';  desc = 'Agent-agnostic pure-Rust ACP desktop host connecting Claude, OpenCode, Antigravity, Cursor, Gemini, and Codex over one protocol.' }
    'lifeboatcraft'   = @{ cat = 'infra';    icon = '🛟'; badge = 'Backup & Vault'; desc = 'Local-first encrypted disaster-recovery backup and cold-archive workstation in pure Rust.' }
    'reversecraft'    = @{ cat = 'infra';    icon = '🔬'; badge = 'Reverse Eng.';   desc = 'Pure-Rust binary inspection, disassembly, entropy analysis, and reverse-engineering workbench.' }
    'packetcraft'     = @{ cat = 'infra';    icon = '📡'; badge = 'Packet Lab';     desc = 'Pure-Rust network packet capture, protocol dissector, and local traffic analysis workbench.' }
}

# Explicit flagship screenshot overrides (relative to FleetRoot or RepoRoot)
$FlagshipShots = @{
    'smbcraft'      = 'smbcraft\docs\screenshots\00_overview_baroque.png'
    'devcraft'      = 'devcraft\docs\screenshots\graphs.png'
    'giscraft'      = 'giscraft\docs\screenshots\02_vienna_map_preview.png'
    'makercraft'    = 'makercraft\docs\screenshots\01_makercraft_workshop.png'
    'boardcraft'    = 'boardcraft\assets\simulation_dark.png'
    'gamecraft'     = 'gamecraft\docs\screenshots\desktop-library.png'
    'organcraft'    = 'organcraft\docs\screenshots\demo.png'
    'djcraft'       = 'djcraft\docs\screenshots\01_main.png'
    'synthcraft'    = 'synthcraft\docs\screenshots\01_eurorack_studio.png'
    'tethercraft'   = 'tethercraft\docs\screenshots\configuration.png'
    'speechcraft'   = 'speechcraft\docs\screenshots\01_main.png'
    'magpiecraft'   = 'magpiecraft\docs\screenshots\shell-sidebar.png'
    'celcraft'      = 'craft-showcase\docs\primer\screenshots\03_rust_crates_celcraft.png'
    'splatcraft'    = 'splatcraft\docs\screenshots\plant-front.png'
    'databasecraft' = 'databasecraft\docs\screenshots\01_databasecraft_canvas.png'
    'moltcraft'     = 'moltcraft\docs\screenshots\04_persona_settings.png'
    'robotcraft'    = 'robotcraft\docs\screenshots\02_robotcraft_3d_view.png'
    'graphcraft'    = 'graphcraft\docs\screenshots\dark.png'
    'shadercraft'   = 'shadercraft\docs\screenshots\dark.png'
}

function Get-GitHubUrl {
    param([string]$Dir, [string]$Key)
    if (Test-Path (Join-Path $Dir ".git")) {
        $prev = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $remotes = git -C $Dir remote 2>$null
        if ($remotes -contains "origin") {
            $raw = git -C $Dir remote get-url origin 2>$null
            $ErrorActionPreference = $prev
            if ($raw) {
                $url = $raw.Trim() -replace '^git@github\.com:', 'https://github.com/' -replace '\.git$', ''
                if ($url -match '^https?://') { return $url }
            }
        } else {
            $ErrorActionPreference = $prev
        }
    }
    return "https://github.com/sandraschi/$Key"
}

function Get-RepoVersion {
    param([string]$Dir)
    $cargo = Join-Path $Dir "Cargo.toml"
    if (Test-Path $cargo) {
        $match = Select-String -Path $cargo -Pattern '^\s*version\s*=\s*"([^"]+)"' | Select-Object -First 1
        if ($match) { return "v$($match.Matches.Groups[1].Value)" }
    }
    $cratesDir = Join-Path $Dir "crates"
    if (Test-Path $cratesDir) {
        $subCargos = Get-ChildItem $cratesDir -Depth 1 -Filter "Cargo.toml" -ErrorAction SilentlyContinue
        foreach ($sc in $subCargos) {
            $match = Select-String -Path $sc.FullName -Pattern '^\s*version\s*=\s*"([^"]+)"' | Select-Object -First 1
            if ($match) { return "v$($match.Matches.Groups[1].Value)" }
        }
    }
    return ""
}

function Get-CrateList {
    param([string]$Dir)
    $cratesDir = Join-Path $Dir "crates"
    if (-not (Test-Path $cratesDir)) { return @() }
    return @(Get-ChildItem $cratesDir -Directory | Sort-Object Name | Select-Object -ExpandProperty Name)
}

function Get-LatestChangelog {
    param([string]$Dir)
    $cl = Join-Path $Dir "CHANGELOG_LATEST.md"
    if (-not (Test-Path $cl)) { return @() }
    $items = @()
    $lines = Get-Content $cl -TotalCount 60 -Encoding UTF8 -ErrorAction SilentlyContinue
    foreach ($raw in $lines) {
        $line = $raw.Trim()
        if ($line -match '^[-*]\s+(.+)$' -and $items.Count -lt 5) {
            $clean = ($Matches[1] -replace '\[([^\]]+)\]\([^\)]+\)', '$1' -replace '[\*`]', '').Trim()
            if ($clean.Length -ge 12) {
                if ($clean.Length -gt 190) { $clean = $clean.Substring(0, 187).TrimEnd() + "..." }
                $items += $clean
            }
        }
    }
    return $items
}

function Get-ReadmeDetails {
    param([string]$Dir, [string]$FallbackName)
    $readme = Join-Path $Dir "README.md"
    $title = $FallbackName
    $desc = ""
    $highlights = @()

    if (-not (Test-Path $readme)) {
        return @{ name = $title; desc = "Local-first pure-Rust desktop and CLI app."; highlights = @() }
    }

    $lines = Get-Content $readme -TotalCount 120 -Encoding UTF8
    $inCode = $false
    foreach ($raw in $lines) {
        $line = $raw.Trim()
        if ($line -match '^```') { $inCode = -not $inCode; continue }
        if ($inCode -or -not $line) { continue }

        if ($line -match '^#\s+(.+)$' -and $title -eq $FallbackName) {
            $rawTitle = $Matches[1]
            if ($rawTitle -match '^(.+?)\s*(?::|\u2014|\s-\s)') {
                $rawTitle = $Matches[1]
            }
            $cleaned = ($rawTitle -replace '[^\x20-\x7E]', '').Trim()
            if ($cleaned) { $title = $cleaned }
            continue
        }

        if ($line -match '^(##|!\[|<|Tell Cursor|Installs the Windows app|powershell|\[!\[|\|---)') { continue }

        if ($line -match '^[-*]\s+(.+)$' -and $highlights.Count -lt 6) {
            $b = ($Matches[1] -replace '\[([^\]]+)\]\([^\)]+\)', '$1' -replace '[\*`]', '' -replace '\b[Ss]overeign\b', 'local-first').Trim()
            if ($b.Length -ge 15 -and $b -notmatch '^How to use|^What it is|^Every MCP|^Changes:') {
                if ($b.Length -gt 180) { $b = $b.Substring(0, 177).TrimEnd() + "..." }
                $highlights += $b
            }
            continue
        }

        $plain = $line -replace '\[([^\]]+)\]\([^\)]+\)', '$1' -replace '[\*`>]', '' -replace '\b[Ss]overeign\b', 'local-first'
        $plain = $plain.Trim()
        if (-not $desc -and $plain.Length -ge 20 -and $plain -notmatch '^\|') {
            $desc = $plain
        }
    }

    if (-not $desc) { $desc = "Local-first pure-Rust desktop and CLI app." }
    if ($desc.Length -gt 220) { $desc = $desc.Substring(0, 217).TrimEnd() + "..." }
    return @{ name = $title; desc = $desc; highlights = $highlights }
}

function Copy-AppScreenshot {
    param([string]$Key, [string]$Dir, [string]$MediaAppsDir)
    $srcPath = $null
    if ($FlagshipShots.ContainsKey($Key)) {
        $cand = Join-Path $FleetRoot $FlagshipShots[$Key]
        if (Test-Path $cand) { $srcPath = $cand }
    }
    if (-not $srcPath) {
        foreach ($sub in @("docs\screenshots", "docs\release", "assets")) {
            $sp = Join-Path $Dir $sub
            if (Test-Path $sp) {
                $best = Get-ChildItem $sp -Filter "*.png" -ErrorAction SilentlyContinue |
                    Where-Object { $_.Length -gt 35000 -and $_.Name -notmatch 'icon|logo|thumb|cover_preview|i18n-' } |
                    Sort-Object Length -Descending |
                    Select-Object -First 1
                if ($best) { $srcPath = $best.FullName; break }
            }
        }
    }
    if (-not $srcPath) { return $null }
    $dest = Join-Path $MediaAppsDir "$Key.png"
    Copy-Item -Path $srcPath -Destination $dest -Force
    return "./media/apps/$Key.png"
}

$mediaAppsDir = Join-Path $RepoRoot "web\media\apps"
if (-not (Test-Path $mediaAppsDir)) {
    New-Item -ItemType Directory -Path $mediaAppsDir -Force | Out-Null
}

$studioApps = @()
$diyApps = @()
$allApps = @()
$dirs = Get-ChildItem -Directory (Join-Path $FleetRoot "*craft*") | Sort-Object Name

foreach ($d in $dirs) {
    $key = $d.Name
    if ($ExcludeRepos -contains $key) { continue }

    $isStudio = $StudioMeta.ContainsKey($key)
    $isBackoffice = (-not $isStudio) -and $BackofficeMeta.ContainsKey($key)

    $details = Get-ReadmeDetails -Dir $d.FullName -FallbackName $key
    $ver = Get-RepoVersion -Dir $d.FullName
    $gh = Get-GitHubUrl -Dir $d.FullName -Key $key
    $hasInstaller = Test-Path (Join-Path $d.FullName "scripts\install-craft.ps1")
    $hasManual = (Test-Path (Join-Path $d.FullName "docs\booklet")) -or (Test-Path (Join-Path $d.FullName "docs\release"))
    $crates = Get-CrateList -Dir $d.FullName
    $changelog = Get-LatestChangelog -Dir $d.FullName
    $shotRel = Copy-AppScreenshot -Key $key -Dir $d.FullName -MediaAppsDir $mediaAppsDir

    if ($isStudio) {
        $sm = $StudioMeta[$key]
        $hl = if ($sm.highlights) { $sm.highlights } else { $details.highlights }
        $studioEntry = [ordered]@{
            id          = $key
            name        = $sm.name
            repo        = $key
            suite       = 'studio'
            cat         = 'studio'
            icon        = $sm.icon
            badge       = $sm.badge
            replaces    = $sm.replaces
            version     = $ver
            github      = $gh
            releases    = "$gh/releases/latest"
            installer   = $hasInstaller
            has_manual  = $hasManual
            crates      = $crates
            crate_count = $crates.Count
            screenshot  = $shotRel
            desc        = $sm.desc
            highlights  = $hl
            changelog   = $changelog
        }
        $studioApps += $studioEntry
        $allApps += $studioEntry
        continue
    }

    if ($isBackoffice) {
        $bm = $BackofficeMeta[$key]
        $hl = if ($bm.highlights) { $bm.highlights } else { $details.highlights }
        $allApps += [ordered]@{
            id          = $key
            name        = $bm.name
            repo        = $key
            suite       = 'backoffice'
            cat         = 'backoffice'
            icon        = $bm.icon
            badge       = $bm.badge
            replaces    = $bm.replaces
            version     = $ver
            github      = $gh
            releases    = "$gh/releases/latest"
            installer   = $hasInstaller
            has_manual  = $hasManual
            crates      = $crates
            crate_count = $crates.Count
            screenshot  = $shotRel
            desc        = $bm.desc
            highlights  = $hl
            changelog   = $changelog
        }
        continue
    }

    $m = if ($DiyMeta.ContainsKey($key)) { $DiyMeta[$key] } else { @{ cat = 'infra'; icon = '🛠️'; badge = if ($ver) { $ver } else { 'DIY Craft' }; desc = $null; replaces = $null; highlights = $null } }
    $finalDesc = if ($m.desc) { $m.desc } else { $details.desc }
    $hl = if ($m.highlights) { $m.highlights } else { $details.highlights }

    $diyEntry = [ordered]@{
        id          = $key
        name        = $details.name
        repo        = $key
        cat         = $m.cat
        icon        = $m.icon
        badge       = $m.badge
        replaces    = $m.replaces
        version     = $ver
        github      = $gh
        releases    = "$gh/releases/latest"
        crate_count = $crates.Count
        screenshot  = $shotRel
        desc        = $finalDesc
    }
    $diyApps += $diyEntry

    $allApps += [ordered]@{
        id          = $key
        name        = $details.name
        repo        = $key
        suite       = 'diy'
        cat         = $m.cat
        icon        = $m.icon
        badge       = $m.badge
        replaces    = $m.replaces
        version     = $ver
        github      = $gh
        releases    = "$gh/releases/latest"
        installer   = $hasInstaller
        has_manual  = $hasManual
        crates      = $crates
        crate_count = $crates.Count
        screenshot  = $shotRel
        desc        = $finalDesc
        highlights  = $hl
        changelog   = $changelog
    }
}

$outDir = Join-Path $RepoRoot "web\data"
if (-not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$stamp = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ssK")
$studioPayload = [ordered]@{ generated_at = $stamp; count = $studioApps.Count; apps = $studioApps }
$diyPayload = [ordered]@{ generated_at = $stamp; count = $diyApps.Count; apps = $diyApps }
$allPayload = [ordered]@{ generated_at = $stamp; count = $allApps.Count; apps = $allApps }

[System.IO.File]::WriteAllText((Join-Path $outDir "studio-apps.json"), ($studioPayload | ConvertTo-Json -Depth 5), [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText((Join-Path $outDir "diy-apps.json"), ($diyPayload | ConvertTo-Json -Depth 5), [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText((Join-Path $outDir "all-apps.json"), ($allPayload | ConvertTo-Json -Depth 5), [System.Text.UTF8Encoding]::new($false))
Write-Host "sync: wrote $($studioApps.Count) Studio Craft apps, $($diyApps.Count) DIY apps, and $($allApps.Count) total apps to $outDir" -ForegroundColor Green
