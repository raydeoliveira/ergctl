---
name: ergctl
description: Control and coach Bluetooth SIG FTMS trainers (Wahoo KICKR, Tacx, Schwinn/Stages) and Concept2 PM5 RowErg/SkiErg/BikeErg over macOS/Linux CLI, free interactive TUI, ANT+ FIT export, bidirectional NDJSON AI-coaching stream, or stdio MCP 2024-11-05.
---

# Agent Guide for ergctl

Always inspect capabilities and dry-run before sending live hardware targets:

1. **Discover manifest & machines (Free)**:
   ```bash
   ergctl --describe
   ergctl probe --sim --json        # or --transport ble | usb
   ```
   Check `capabilities.electronic_resistance`, `supports_power_target`, `supports_speed_target`, `supports_incline_target`, `supports_bike_simulation`, and `supported_ranges`. Concept2 PM5 flywheel ergs set `electronic_resistance: false` and `programmable_target_display: true`.

2. **Free Interactive & Manual Control Tier vs. `$29` Pro Automation Tier**:
   - **Free Core**: `probe`, `tui` (interactive raw-mode dashboard, sends nothing until a control key is pressed), manual `control` (`--watts`, `--speed`, `--incline`, `--resistance`, `--pause`, `--resume`, `--stop`, `--reset`), `workout validate`, read-only `stream` and `stream --dry-run --bidirectional`, `export` (JSON/CSV/TCX/FIT, over CLI or `erg_export_session`), `restore`, `dry_run: true` MCP previews, and live `erg_stop` / `erg_pause`.
   - **Pro ($29 perpetual, 3 Macs)**: automated `workout run`, `stream --bidirectional`, bike simulation (`--grade` with `--wind-speed`/`--crr`/`--cw`), wheel circumference and heart-rate targets, and live `dry_run: false` MCP target, resume, simulation, workout and coach-cue tools. `ergctl --describe` lists the gated parts of each command under `pro_features` (empty in the OSS edition).

3. **Safe dry-run before live mutation**:
   Pass `--dry-run --yes --json` on CLI or omit `dry_run: false` on MCP mutating tools (every mutating MCP tool except `erg_connect`/`erg_disconnect` defaults to `dry_run: true`).

4. **Live Bidirectional Coaching Stream (Pro)**:
   Launch `ergctl stream --device <id> --rate-ms 250 --json --bidirectional --watchdog-ms 4000 --max-power 300`.
   - Read NDJSON events (`schema_version: 1`, `seq`, `ts`, `type`, `data`); `seq` starts at 1 and lines arrive in `seq` order.
   - Every stdin command is answered by a `control_ack` event (`command_name`, `accepted`); `accepted: false` means the machine refused it, a limit rejected it, or `--dry-run` is on (`dry_run: true`, nothing sent).
   - Send one-line JSON commands on stdin:
     - `{"command":"set_target_power","watts":220}`
     - `{"command":"set_target_speed","kph":11.5}`
     - `{"command":"set_target_incline","percent":4.0}`
     - `{"command":"set_target_resistance","level":10.0}`
     - `{"command":"set_bike_simulation","wind_speed_mps":0.0,"grade_percent":5.0,"crr":0.004,"cw_kg_per_m":0.51}`
     - `{"command":"coach_cue","text":"Hold 24 spm","urgency":"nudge","ttl_seconds":8}`
     - `{"command":"pause"}` / `{"command":"resume"}` / `{"command":"stop"}`
   - The watchdog is on by default with `--bidirectional` (30 000 ms; `--watchdog-ms` overrides `ERGCTL_WATCHDOG_MS`, `0` turns it off). Send a command or cue before it expires, or `ergctl` reverts to the value measured before your first override (never above the current target) and emits `WATCHDOG_REVERT`.
   - Closing stdin, a broken stdout or `SIGINT`/`SIGTERM`/`SIGHUP` ends the session with Stop (exit 0, 1 or 130); on link loss Stop is attempted and the exit code is 3.

5. **MCP Server (`ergctl mcp`)**:
   Implements JSON-RPC 2.0 `2024-11-05` on stdio (`claude mcp add --transport stdio ergctl -- ergctl mcp`; works on macOS and Linux x86_64 via `--sim` / Docker):
   - **16 tools**: `erg_probe`, `erg_connect`, `erg_disconnect`, `erg_telemetry`, `erg_poll_events`, `erg_set_target_power`, `erg_set_resistance`, `erg_set_speed`, `erg_set_incline`, `erg_set_simulation`, `erg_start_workout`, `erg_pause`, `erg_resume`, `erg_stop`, `erg_coach_cue`, `erg_export_session`.
   - **4 resources**: `erg://device/capabilities`, `erg://telemetry/live`, `erg://workout/active`, `erg://session/summary`.
   - Product page & release binaries: [raymonddeoliveira.com/software#ergctl](https://www.raymonddeoliveira.com/software#ergctl) · [GitHub Releases](https://github.com/raydeoliveira/ergctl/releases).
