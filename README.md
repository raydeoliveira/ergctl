# Ergctl

[![raydeoliveira/ergctl MCP server](https://glama.ai/mcp/servers/raydeoliveira/ergctl/badges/score.svg)](https://glama.ai/mcp/servers/raydeoliveira/ergctl)

> **Product Hub:** [raymonddeoliveira.com/software#ergctl](https://www.raymonddeoliveira.com/software#ergctl) · **Buy Ergctl Pro ($29):** [Polar Checkout](https://buy.polar.sh/polar_cl_yZX7OxANm5KpsXGmC233dm9mMCtARhSPMuFjw0XfvhT?utm_source=github&utm_medium=listing&utm_campaign=ergctl&utm_content=readme&utm_term=en) · **Releases & Checksums:** [GitHub Releases](https://github.com/raydeoliveira/ergctl/releases) · **Verified MCP:** [Glama](https://glama.ai/mcp/servers/raydeoliveira/ergctl) · **Official MCP Registry:** [io.github.raydeoliveira/ergctl](https://registry.modelcontextprotocol.io/v0.1/servers/io.github.raydeoliveira%2Fergctl/versions/latest) · **Free Core:** `brew install raydeoliveira/tap/ergctl`

Ergctl reads a Bluetooth FTMS trainer or Concept2 PM5 on an Apple Silicon Mac. Watch power and heart rate in the terminal, set a target by hand and export a `.fit` file for free.

A structured workout can change the target at each interval. Check your file with `workout validate` for free. Pro ($29 once) runs the steps for you. On Linux x86_64 you can use the simulator, validate workouts and export logs. Live control requires macOS.

Want to use your trainer's numbers in a second app? [Ergctl Bridge](#ergctl-bridge-mac-app) is a free Mac app that shares them over Bluetooth.

## Try the simulator without a trainer

```bash
brew install raydeoliveira/tap/ergctl

# Free Core: launch interactive TUI dashboard against the built-in 10-machine simulator
ergctl tui --sim

# Or run deterministic agent/MCP simulation offline (macOS & Linux):
ergctl probe --sim --json
ergctl control --watts 200 --yes --sim --json
```

## Measured Footprint

Measured for 0.3.1 on Apple Silicon (`arm64-apple-macos14.0`, Swift 6.4):

| Metric | Measured Value |
|---|---|
| Stripped binary (`arm64`, `strip -x` + ad-hoc signature) | `2,226,688 bytes` (`2.12 MiB`); Linux `x86_64` static-stdlib binary `61,210,360 bytes` (`23.4 MB` `.tar.gz`) |
| Compressed release tarball (`.tar.gz`) | `~865 KB` (`0.82 MiB`, binary + LICENSE, README, SKILL, SECURITY, `server.json`; built out of tree with the `package_release.sh` staging) |
| Claude Desktop bundle (`.mcpb`) | `868,916 bytes` (`~869 KB`; 0.2.0: `~757 KB`) |
| External runtime dependencies | `0` (Swift stdlib, Foundation, CoreBluetooth, IOKit, Darwin) |
| `--version` latency (60 interleaved runs, load average ~14) | `8.95 ms` median (p25–p75 `8.40–10.02 ms`, min `7.59 ms`; 0.2.0 in the same run: `8.76 ms`) |
| Automated verification | `129` XCTests + `218` Python e2e tests |

## Ergctl Bridge (Mac app)

Ergctl Bridge reads a Bluetooth FTMS bike, treadmill or rower, including compatible PM5 monitors, and broadcasts the readings again from your Mac. Another FTMS receiver can then show speed, cadence, stroke count or power. The app is free. It never controls the machine, and heart rate stays private.

[Download Ergctl Bridge 0.3.2](https://github.com/raydeoliveira/ergctl/releases/download/v0.3.2/ErgctlBridge-macOS-arm64.zip) (1.8 MB). It needs an Apple Silicon Mac with macOS 14 or later. The interface comes in English, Spanish, Brazilian Portuguese, French, Japanese, Simplified Chinese and Arabic. Press **Play demo** to see simulated readings with Bluetooth off. We've tested the app with that demo, not with a physical trainer or receiver. While it broadcasts, nearby Bluetooth devices can read the shared numbers without pairing.

Homebrew users can run `brew install --cask raydeoliveira/tap/ergctl-bridge` instead.

macOS blocks the first launch because the app is not notarized by Apple. If you downloaded the ZIP, check it before you extract it. The result should be `d1662cce1fb6e088f2b4445b646d4b3572c149e7ef3c86df26db56d349d8e4a4`.

```sh
shasum -a 256 ErgctlBridge-macOS-arm64.zip
```

Open the app once, then choose **Open Anyway** under **System Settings → Privacy & Security**.

## Free features and the $29 Pro license

| Capability | Included In |
|---|---|
| `probe` — Discover BLE FTMS (5 machine classes), Concept2 PM5 BLE & USB HID, or 10-machine `--sim` | **Free Core** |
| `tui` — Interactive raw-mode ANSI dashboard (live watts, sparklines, HR zones, `+/−/Space/p/r/q/Esc`) | **Free Core** |
| Manual `control` — Live `--watts`, `--speed`, `--incline`, `--resistance`, `--pause`, `--resume`, `--stop`, `--reset` | **Free Core** |
| `workout validate` — Schema & hardware capability check for `.json`, `.yaml`, `.erg`, `.mrc` | **Free Core** |
| `export` — Export NDJSON logs to JSON, CSV, TCX, or binary ANT+ `.fit` (CRC-16) via CLI or MCP | **Free Core** |
| Read-only `stream` (`--json`), `--dry-run` previews (including `stream --dry-run --bidirectional`), `restore`, dry-run MCP tools, and MCP `erg_stop` / `erg_pause` | **Free Core** |
| Automated `workout run` engine (`.json`, `.yaml`, `.erg`, `.mrc` hands-free step control) | [Pro ($29 one-time)](https://buy.polar.sh/polar_cl_yZX7OxANm5KpsXGmC233dm9mMCtARhSPMuFjw0XfvhT?utm_source=github&utm_medium=listing&utm_campaign=ergctl&utm_content=readme&utm_term=en) |
| Bidirectional AI-coaching `stream --bidirectional` (live `stdin` target/cue commands; watchdog on by default at 30 s, `--watchdog-ms` / `ERGCTL_WATCHDOG_MS`) | [Pro ($29 one-time)](https://buy.polar.sh/polar_cl_yZX7OxANm5KpsXGmC233dm9mMCtARhSPMuFjw0XfvhT?utm_source=github&utm_medium=listing&utm_campaign=ergctl&utm_content=readme&utm_term=en) |
| Bike simulation (`control --grade` with `--wind-speed`/`--crr`/`--cw`), `--wheel-circ`, and live (`dry_run: false`) MCP target, resume, simulation, workout and coach-cue tools | [Pro ($29 one-time)](https://buy.polar.sh/polar_cl_yZX7OxANm5KpsXGmC233dm9mMCtARhSPMuFjw0XfvhT?utm_source=github&utm_medium=listing&utm_campaign=ergctl&utm_content=readme&utm_term=en) |

## Open-Spec Compatible Hardware Matrix

Implemented strictly from published **Bluetooth SIG FTMS v1.0** (`0x1826`) and **Concept2 PM5 BLE/CSAFE** specifications:

| Category | Representative Equipment Using These Open Specs | Spec & Transport | Status |
|---|---|---|---|
| Smart Bike Trainers & Smart Bikes | Wahoo KICKR / CORE / SNAP / BIKE, Tacx NEO / Flux, Elite Direto / Suito, Stages SB20, Schwinn IC4 / Bowflex C6 | FTMS Indoor Bike (`0x2AD2` + `0x2AD9`) BLE | Open-spec implemented · [Submit hardware report](https://github.com/raydeoliveira/ergctl/issues/new?template=hardware-report.md) |
| Concept2 PM5 Ergs | Concept2 RowErg, SkiErg, BikeErg (PM5 firmware) | PM5 BLE (`CE06xxxx`) + USB HID (`0x17A4` CSAFE) | Open-spec implemented · [Submit hardware report](https://github.com/raydeoliveira/ergctl/issues/new?template=hardware-report.md) |
| FTMS Rowers, Treadmills & Steppers | WaterRower / FTMS Rowers (`0x2AD1`), FTMS Treadmills (`0x2ACD`), Cross Trainers (`0x2ACE`), Step Climbers (`0x2ACF`) | FTMS Data + `0x2AD9` Control Point BLE | Open-spec implemented · [Submit hardware report](https://github.com/raydeoliveira/ergctl/issues/new?template=hardware-report.md) |

**Explicit Non-Goals & Honest Verification Disclosure:**
- **macOS Apple Silicon (`arm64`, macOS 14+) and Linux (`x86_64`, Ubuntu 22.04+ / Debian 12+) release binaries.** Live BLE (CoreBluetooth) and USB HID (IOKit) require macOS; Linux binaries support `--sim`, `workout validate`, `export` (JSON/CSV/TCX/FIT), `license`, and `mcp`. Zero proprietary vendor SDKs, kernel extensions, or DriverKit bridges. Concept2 PM5 flywheel ergs expose `electronic_resistance: false` and `programmable_target_display: true`.
- **Headless macOS Bluetooth TCC note**: Unbundled terminal scans require macOS Bluetooth permission (`Privacy & Security > Bluetooth`) or `NSBluetoothAlwaysUsageDescription`; denied TCC exits deterministically (`exit 4`, `PERMISSION_DENIED`) instead of aborting (`--transport usb` and `--sim` do not require Bluetooth TCC).
- **Verification disclosure**: The FTMS & PM5 wire codecs, BLE GATT routing (`0021`/`0022`/`0031`–`003D`/`0080`), USB HID CSAFE framing, FIT encoding (checked by an independent decoder, `Tests/qa/fitcheck.py`), `lstat`-guarded `0600` snapshots, Polar licensing against a stub server, PTY `termios` raw-mode `tui` recovery, the MCP `2024-11-05` stdio transport, `129` XCTests and `218` e2e tests (each edition) ran on Apple Silicon macOS against the simulator, fake transports and byte fixtures. **Nothing has been verified on a physical machine**: no third-party BLE trainer and no Concept2 PM5 has been attached to the build host, and the 0.3.0 BLE paths (supported-range reads, control-point acknowledgement wait, connect timeout, scan on connect) have only run against fakes. Try your hardware with `probe`, `tui` (it sends nothing until you press `+`, `-`, Space, `p` or `r`) and `--dry-run` first.

## Install & Uninstall

### Homebrew (macOS & Linux)
```bash
brew install raydeoliveira/tap/ergctl
ergctl --version
```

### Release Tarball & SHA-256 Verification
```bash
# macOS arm64:
tar -xzf ergctl-0.3.2-macos-arm64.tar.gz
shasum -a 256 -c SHA256SUMS.txt
install -m 755 ergctl-0.3.2-macos-arm64/ergctl /usr/local/bin/ergctl

# Linux x86_64 (static Swift stdlib; requires glibc 2.35+ and libcurl4):
tar -xzf ergctl-0.3.2-linux-x86_64.tar.gz
sha256sum -c SHA256SUMS.txt
install -m 755 ergctl-0.3.2-linux-x86_64/ergctl /usr/local/bin/ergctl
ergctl --version
```

### Claude Desktop (One-Click `.mcpb`) & MCP Clients (Claude Code / Codex / Cursor)

**Linux and Docker.** On Linux, start the server with `ergctl mcp --sim`. For an MCP client, set `"args": ["mcp", "--sim"]`. Docker uses the simulator by default. Call `erg_probe` to list the ten simulated machines.

**macOS.** For a real trainer, run `ergctl mcp` on your Mac. Download `ergctl-0.3.2-macos-arm64.mcpb` from [GitHub Releases](https://github.com/raydeoliveira/ergctl/releases) and open it in Claude Desktop, register it in Claude Code (`claude mcp add --transport stdio ergctl -- ergctl mcp`), or configure an MCP client as follows.

```json
{
  "mcpServers": {
    "ergctl": {
      "command": "ergctl",
      "args": ["mcp"],
      "env": {
        "ERGCTL_LICENSE_KEY": "<optional-polar-pro-key>"
      }
    }
  }
}
```

Install the companion AI agent skill (`SKILL.md`):
```bash
npx skills add raydeoliveira/ergctl
```

### Uninstall
```bash
rm -f /usr/local/bin/ergctl
rm -rf ~/.config/ergctl
```

## Quick Start

### 1. Discover Machines & Control Manually (Free Core)
```bash
ergctl probe --sim --json
ergctl control --sim --device sim-ftms-bike-1 --watts 200 --yes --json
ergctl tui --sim
```

### 2. Validate, Run Workouts & Export `.fit`
```bash
# Free Core validation & export:
demo=$(mktemp -d)
pm5=sim-pm5-ble-v2-row-1
cat > "$demo/row.json" <<'JSON'
{"schema_version":1,"id":"pm5","name":"500m Target Pace Piece","machine_hint":"pm5_row_erg",
 "steps":[{"id":"row-500m-piece","name":"500m Target Pace Piece","kind":"interval_work",
           "duration":{"kind":"meters","value":500},"target":{"unit":"pace_per_500m","value":115}}]}
JSON
ergctl workout validate "$demo/row.json" --sim --device "$pm5" --json
ergctl workout run "$demo/row.json" --sim --device "$pm5" --dry-run --json

sleep 3 | ergctl stream --sim --device "$pm5" --bidirectional --dry-run --json > "$demo/stream.ndjson"
ergctl export "$demo/stream.ndjson" --format fit --out "$demo/workout.fit" --json
```

```bash
# Pro automated interval execution:
ergctl workout run "$demo/row.json" --sim --device "$pm5" --out "$demo/row.ndjson" --yes --json
```

### 3. Simulated AI-Coaching Loop & Safety Rollback

Homebrew installs the CLI. Save the [coaching script](examples/ai_coach_loop.py) in an `examples` folder before you run this command.

```bash
# Pro coaching loop on a simulated bike (3 s watchdog, ERGCTL_WATCHDOG_MS=3000)
python3 examples/ai_coach_loop.py --bin "$(command -v ergctl)" --ticks 8 --watts 210

# Stop hardware & roll back snapshots cleanly (Free Core):
ergctl restore --sim --yes --json
```

## Safety, Watchdog & Exit Codes

Every load-changing control path does, in order: capability and range check (the machine's FTMS supported ranges, or conservative caps of 0-400 W, 0-12 km/h, 0-10 % incline and resistance 0-10 when it reports none) -> `--max-power` / `--max-speed` / `--max-incline` / `--max-resistance` reject any target above the limit -> `--dry-run` stops here and writes nothing -> `lstat`-verified `0600` baseline snapshot -> the command is sent. With `--bidirectional`, a watchdog (30 s by default) reverts to the measured baseline when the controller goes quiet. Sessions that sent a load command (`stream --bidirectional`, `workout run`, `tui`, MCP) end with Stop on every exit, including stdin EOF, a broken stdout and `SIGINT`/`SIGTERM`/`SIGHUP` (`exit 130`); a one-shot `control` leaves the target it set in place. `control` asks for confirmation on a TTY unless `--yes`, `--json` or `--dry-run` is given; Stop, pause and reset never ask.

| Code | Meaning |
|---|---|
| `0` | Success (`"ok": true`) |
| `1` | Runtime error, decode/encode error, a command the machine rejected (`COMMAND_REJECTED`), a closed or broken stdout, or a watchdog revert the machine refused |
| `2` | Invalid CLI syntax (unknown or conflicting flags, extra arguments), out-of-range target, a target above a `--max-*` limit, or non-TTY `tui` |
| `3` | No matching FTMS/PM5 hardware, a capability the machine does not support, or a link lost mid-session (Stop was attempted) |
| `4` | macOS Bluetooth TCC / USB HID permission denied or symlink output path rejected |
| `5` | Pro automation license required or invalid/expired |
| `130` | Interrupted by `SIGINT`/`SIGTERM`/`SIGHUP` after Stop was sent |

## License & Support

- Commercial binary distribution is licensed under `COMMERCIAL_LICENSE.md` in the public GitHub repository (Generous Free Core + `$29` one-time Perpetual Pro license via [Polar.sh](https://buy.polar.sh/polar_cl_yZX7OxANm5KpsXGmC233dm9mMCtARhSPMuFjw0XfvhT?utm_source=github&utm_medium=listing&utm_campaign=ergctl&utm_content=readme&utm_term=en), up to 3 personal Macs, 14-day offline cache grace, zero telemetry), where `LICENSE` is the MIT license for documentation, manifests, and skill files.
- Hardware compatibility reports: [Open a Hardware Report](https://github.com/raydeoliveira/ergctl/issues/new?template=hardware-report.md).
- Security policy: [SECURITY.md](SECURITY.md) · Changelog: [CHANGELOG.md](CHANGELOG.md) · AI Agent Guide: [SKILL.md](SKILL.md) · MCP Manifest: [server.json](server.json).
