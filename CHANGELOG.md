# Changelog

All notable changes to `ergctl` are documented in this file.

## Ergctl Bridge 0.3.2 - 2026-12-23

The first public build of the Mac app. It reads a Bluetooth FTMS machine and rebroadcasts its readings to a training app. It sends no control commands.

## [0.3.2] - 2026-12-20

- The command checks that your Polar key belongs to Ergctl before it asks for a device seat. The free commands still work without a key.

## [0.3.1] - 2026-12-13

- Cross-OS Linux `x86_64` port (`--static-swift-stdlib`) supporting `--sim`, `tui --sim`, `workout validate`, `export` (JSON/CSV/TCX/FIT), `license`, and stdio `mcp` on Ubuntu 22.04+ and Debian 12+ (`libcurl4`) containers; macOS CoreBluetooth and IOKit USB HID remain isolated behind `#if os(macOS)`.
- Portable C POSIX shim (`CErgCtlPOSIX`) and `JSONStrictParse`/`MCPDispatcher` Linux `Bool` handling.
- Enriched all 16 MCP `tools/list` schemas with `annotations` (`title`, `readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`) and clearer tool/parameter descriptions.
- Stripped, ad-hoc signed macOS `arm64` commercial binary: `2,226,688` bytes (`2.12 MiB`, OSS edition `2,210,400` bytes); Linux `x86_64` static-stdlib binary: `61,210,360` bytes (`23,417,496` bytes `.tar.gz`).

## [0.3.0] - 2026-12-06

Safety and correctness release that fixes the defects found by an adversarial QA pass on 0.2.0. Every check below ran against the built-in simulator, a recording fake transport, a stub license server and byte fixtures. **Nothing in this release was verified on a physical trainer, rower, treadmill or PM5**, and the new BLE code paths (range reads, control-point acknowledgement wait, connect timeout, scan-on-connect) have only been exercised through fakes.

### Changed: the machine is told to stop
- Every session that sent a load command ends with Stop: stdin EOF, a closed or broken stdout (writes use `write(2)`, `SIGPIPE` is ignored, exit 1), `SIGINT`/`SIGTERM`/`SIGHUP` (exit 130), a workout error part-way through, MCP `close` or `erg_disconnect` after a live command, and link loss (exit 3, `LINK_LOST` alert and `link_lost` state instead of `stopped_by_user`). A Stop that cannot be delivered raises `STOP_NOT_DELIVERED`.
- `mcp` and `tui` exit 130 on `SIGINT`/`SIGTERM`/`SIGHUP`.
- Stop, pause and reset no longer read or write snapshot storage, and are still sent when Request Control fails.
- `restore` sends Stop and Reset per device, keeps going past a device it cannot reach, keeps that device's snapshot, reports `restored_devices`, `failed_devices` and per-device `stop_sent`/`reset_sent`/`error`, and exits 3 if any device failed. With no snapshots it says that nothing was checked; it no longer claims a "verified clean" state.

### Changed: `stream`
- Nothing is written to the machine unless the session is `--bidirectional`, not `--dry-run`, and (commercial edition) licensed. A read-only stream sends no Request Control, Start, Stop or targets.
- `--dry-run --bidirectional` answers each command with `control_ack` `accepted:false, dry_run:true` and transmits nothing. It needs no license.
- Watchdog: on by default for `--bidirectional` at 30 000 ms. `--watchdog-ms <0-3600000>` (0 = off) overrides `ERGCTL_WATCHDOG_MS`, which overrides the default; an unparsable variable keeps the default. A revert goes to the value measured before the override and never above the current target, does nothing while the machine is paused or stopped, and a refused revert raises `WATCHDOG_REVERT_FAILED` and ends the session with Stop (exit 1).
- Machine acknowledgements and rejections reach stdout as `control_ack` events; a refused command is acknowledged with `accepted:false` under its own command name.
- Lines reach stdout in `seq` order. Before, the telemetry pump and the stdin handler could write concurrently, so a `control_ack` could appear after a line with a higher `seq` (found by the bidirectional e2e test; present in 0.2.0).

### Changed: limits
- New `--max-power`, `--max-speed`, `--max-incline` and `--max-resistance` on `stream`, `tui`, `mcp`, `workout` and `control`.
- BLE connect reads the FTMS supported-range characteristics `0x2AD4`-`0x2AD8` (bounded 3 s wait) and targets are checked against them. When a machine reports no range, scalar targets are accepted only inside conservative caps: power 0-400 W, speed 0-12 km/h, incline 0-10 %, resistance 0-10, heart rate 40-190 bpm.
- `workout run` and `workout validate --device` check the start and end target of every step against the machine's capabilities and the `--max-*` limits before step 1 is sent.

### Changed: structured workouts
- Ramps (`end_value`) are interpolated every tick, distance steps end on telemetry distance, energy steps on telemetry kcal counted from the start of the step, and step timing uses the monotonic clock (a 40 s plan takes 40 s plus or minus one 200 ms tick in the virtual-clock test).
- `pace_per_500m` targets become power targets with the Concept2 formula (watts = 2.80 / (seconds per metre)^3) on FTMS rowers and PM5 RowErg/SkiErg only (60-600 s/500 m). `stroke_rate_spm`, `cadence_rpm` and `heart_rate_zone` targets are rejected at validate time (`CAPABILITY_UNSUPPORTED`) because no machine command exists for them.
- `percent_ftp` needs an explicit FTP: the plan's `ftp_watts`, an `FTP = <W>` line in a `.erg`/`.mrc` header, `--ftp <1-2500>`, or `ftp_watts` on `erg_start_workout`.
- `.erg`/`.mrc` units come from the `MINUTES WATTS|PERCENT` header; the file extension is only a fallback.
- Telemetry is recorded from the transport's telemetry stream on every transport, a refused command aborts the run (`COMMAND_REJECTED`, exit 1) after Stop, and plans are bounded (10 000 steps, durations, targets and FTP) so hostile files are rejected instead of trapping.
- YAML block sequences written without indentation parse.

### Changed: licensing (commercial edition)
- A cache older than 24 h is re-validated online with its stored activation id and the validation time refreshed. The license becomes inactive only on a non-granted answer (or an HTTP 4xx) or when offline past the 14-day grace; network errors, timeouts, HTTP 408/429 and 5xx count as offline.
- Re-activating the key already cached on this machine re-validates the existing activation instead of using a new one.
- The cache counts only with a key and an activation id; a validation time more than 5 minutes in the future is rejected.
- `ERGCTL_POLAR_API_URL` is read only in DEBUG and OSS builds; a release commercial build always talks to `api.polar.sh`.
- `erg_stop` and `erg_pause` never need Pro. Over MCP, `erg_resume`, the target and simulation tools, `erg_start_workout` and `erg_coach_cue` need Pro when `dry_run` is false.
- Spin-down calibration and targeted-goal commands are no longer listed as Pro features: no command, stream message or MCP tool sends them.

### Changed: BLE control acknowledgements and connect
- An FTMS control-point write waits up to 3 s for the `0x2AD9` indication that answers the same op code; a non-success result or no answer is `accepted:false`, which makes `control` exit 1 (`COMMAND_REJECTED`) and MCP return `isError`.
- `--device <id>` without an earlier probe in the same process runs a targeted scan of at most 5 s; BLE connect times out after 10 s.

### Fixed: decoding
- FTMS "data not available" values (`0x7FFF`, `0xFFFF`, heart rate 0) decode to null instead of 32767 W or 655.35 km/h; More Data parts are merged into one record (at most 4 parts); Heart Rate Measurement `0x2A37` fills heart rate missing from machine data; undecodable frames are counted and reported as `UNDECODABLE_FRAME` alerts on the 1st, 10th, 100th ... frame.
- PM5: `0x0033` is reported as average power only, `0x0036` stroke power is the instantaneous power, 16-byte `0x0032` payloads decode, and every CSAFE frame in one notification is decoded. `0x0038`, `0x0039`, `0x003A` and `0x003B` are not streamed.

### Changed: MCP
- `erg_start_workout` runs the whole plan in the background (`erg_pause`/`erg_resume`/`erg_stop` control it, progress in `erg://workout/active`) and returns success only after the machine accepted Start.
- JSON-RPC: batch arrays are answered in order, notifications get no reply, `"id": null` and boolean ids get `-32600`, invalid UTF-8 gets `-32700`, and the line reader is linear with a 1 MiB line limit. The protocol version stays `2024-11-05`.
- `erg_connect` no longer sends Request Control.

### Changed: CLI contract
- `--describe` reports `pro_required: false` for every command (each has Free uses) and a new `pro_features` list naming the gated subcommands, flags and tools. Flags match the parser: `workout --tui` was removed; `--ftp`, `--max-*`, `--watchdog-ms` and `export --force` were added.
- `ergctl <command> --help`, `ergctl --help <command>` and `--help --json`.
- `--yes` skips the terminal confirmation that load-changing `control` commands now ask for on a TTY. Without a TTY, with `--json` or `--dry-run`, and for stop/pause/reset nothing is asked.
- Conflicting flags (`--watts 200 --stop`), unknown flags and extra positional arguments are usage errors (exit 2).
- `tui` starts read-only, `+`/`-` stay inside the machine's power range (or the conservative cap) and `--max-power`, and it sends Stop at exit only if it changed the target.
- `ERGCTL_HARDWARE=off` replaces the Bluetooth/USB adapters with one that reports no hardware (exit 3); the test suites set it.

### Fixed: export
- FIT files are activity files: file_id, timer start/stop events, one record per whole second (sub-second samples no longer share a timestamp), lap, session and activity messages, two-byte global message numbers, and FIT invalid values for missing fields. An independent decoder (`Tests/qa/fitcheck.py`) checks both CRCs and the message walk in the e2e suite.
- TCX carries the ActivityExtension v2 `Speed` and `Watts` values plus `Intensity`, `TriggerMethod` and `AverageHeartRateBpm`.
- `sample_count` is the number of telemetry samples (0 for a log without telemetry).
- An existing output file is not overwritten without `--force`.

### Tests
- XCTest: 56 (0.2.0, commercial) -> 129 in each edition (commercial and `ERGCTL_EDITION=oss`), all passing. Python e2e: 208 -> 218 in each edition, all passing; the new ones include PTY runs of `tui` (quit, signals, read-only launch) and of the `control` confirmation prompt, and `mcp` signal exits. A 32-mutation pass over the fixes (watchdog, Stop on exit, limits, FIT, license gates, grace, decoding, CSAFE, stream line order, calorie steps, TCX heart rate) was killed in full by the commercial suite.
- Test inputs corrected to the 0.3.0 rules: the rower fixtures and the PM5/FTMS rower e2e steps use watts instead of `stroke_rate_spm`, `workout_bike.mrc` carries `FTP = 250`, and the FIT offset in `testSTW014FITOverflowImmunityAndSymlinkParentGuards` now follows the spec layout (file_id definition 18 bytes, not 17).
- XCTest and e2e no longer touch the host's Bluetooth or USB stack, and license HTTP in XCTest goes through a stub port.

### Size and startup
- Stripped, ad-hoc signed commercial release binary: 1,988,416 bytes (0.2.0 rebuilt with Swift 6.4.2) -> 2,224,816 bytes; OSS edition 2,208,528 bytes. `--version` median over 60 interleaved runs at load average ~14: 8.76 ms (0.2.0) -> 8.95 ms (0.3.0).

## [0.2.0] - 2026-11-24

### Added & Improved
- **Generous Free Core Expansion (No License Required)**: Interactive raw-mode ANSI dashboard (`ergctl tui`), manual single-target live control (`ergctl control --watts`, `--speed`, `--incline`, `--resistance`, `--pause`, `--resume`, `--stop`, `--reset`), and MCP session `erg_export_session` (JSON, CSV, TCX, binary `.fit`) are now completely free in commercial builds so every trainer/PM5 owner can test real hardware and record/export workouts out of the box.
- **Focused `$29` Pro Tier**: Automated structured `workout run`, bidirectional AI-coaching loop (`stream --bidirectional`), aerodynamic bike simulation (`--grade`/`--wind-speed`/`--crr`/`--cw`), wheel/HR/spin-down/targeted-goal controls, and live MCP control tools require Pro (`$29` perpetual, 3 Macs), with direct checkout guidance embedded in CLI/MCP `LICENSE_INVALID` hints.
- **Hardware Compatibility Reporting Funnel**: Added GitHub issue template (`.github/ISSUE_TEMPLATE/hardware-report.md`) and compatible open-spec hardware matrix covering Wahoo KICKR, Tacx NEO/Flux, Concept2 RowErg/SkiErg/BikeErg PM5, Schwinn IC4/Bowflex/Stages FTMS, treadmills, and cross trainers.

## [0.1.0] - 2026-11-24

### Added
- **Bluetooth SIG FTMS v1.0 Codecs**: Indoor Bike (`0x2AD2`), Rower (`0x2AD1`), Treadmill (`0x2ACD`), Cross Trainer (`0x2ACE`), Step Climber (`0x2ACF`), Feature (`0x2ACC`), Training Status (`0x2AD3`), Supported Ranges (`0x2AD4..0x2AD8`), Control Point (`0x2AD9`), Machine Status (`0x2ADA`), and Companion GATT (`0x180D`, `0x180F`, `0x180A`).
- **Concept2 PM5 Open Spec Codecs**: BLE GATT `CE060010/0020/0030/0080` (`0031..003C`, `003D` Force Curve w/ legacy 18B/19B support, `HR=255 -> nil`, ATT MTU fragmentation) and USB HID CSAFE (`VID 0x17A4`, Report IDs `0x01/0x04/0x02`, `0xF3` byte stuffing).
- **Live macOS Adapters & Simulator**: `CoreBluetoothErgAdapter` (with TCC pre-check), `IOKitCSAFEAdapter`, and 10-device wire-codec `ProtocolSimulator`.
- **Workout Engine & Multi-Format Export**: Parser for JSON, YAML, `.erg`, and `.mrc` structured workouts plus `json`, `csv`, `tcx`, and binary `.fit` (with CRC-16) session export.
- **Safety, Live AI Stream & MCP Server**: `lstat`-guarded atomic snapshots, `ERGCTL_WATCHDOG_MS` baseline auto-revert, bidirectional NDJSON stream, interactive ANSI TUI (`termios`), and stdio JSON-RPC 2.0 MCP server (`2024-11-05`, 16 tools, 4 `erg://` resources).
- **Dual Edition Build**: Commercial Polar.sh licensing with 14-day offline grace and clean `-DOSS_EDITION` (`ERGCTL_EDITION=oss`) MIT compile seam.
