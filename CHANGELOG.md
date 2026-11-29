# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres
to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.5.0] - 2026-11-29

### Added
- `hooks/remember-nudge.sh`, a `Stop` hook. Once per session, after real work (≥15 tool calls by default; override with `BEADWORK_NUDGE_MIN_TOOLS`), it asks Claude to save anything non-obvious it learned with `bd remember` before finishing. It never loops (honours `stop_hook_active`) and exits silently without `bd`/`jq`.

## [2.4.1] - 2026-10-31

### Changed
- Docs: the README and CLAUDE.md now say the marketplace and this repo are public, so installing needs no GitHub SSH access.

## [2.4.0] - 2026-10-19

### Added
- `openOnStart` plugin option (`/config` → beadwork, or `pluginConfigs.beadwork.options.openOnStart` in settings): opens the pane at session start instead of waiting for `/beadwork`. Off by default; skipped where no terminal or desktop surface can draw a pane (headless, remote).

## [2.3.0] - 2026-10-16

### Added
- Pane is interactive: every heading (Claude tasks, Beads, each tracker, each epic) is a button that collapses/expands its section (`▾`/`▸`), kept in `$.state` so folds survive a hot reload; rows a fold frees (a tracker or an epic) go to the trackers still cut short — each tracker gets lines by its post-fold demand, smallest first. Pressing a bead copies its id. A `↻ refresh` button (hotkey `r`) re-probes tasks and beads.

## [2.2.0] - 2026-10-05

### Changed
- Pane: no longer opens itself at session start — run `/beadwork` to open it. Until it's open nothing probes: the 10 s `bd list` poll, the startup refresh, and the refreshes after `bd` / task-tool calls all check `$.ui.panes()` first and skip when the pane isn't up. A pane kept open across a hot reload or resume keeps refreshing.

## [2.1.0] - 2026-10-04

### Added
- Pane: beads nest under their epic inside each tracker group — loose beads first, then each epic as a `▾` sub-heading with its open children indented beneath. Any open bead with open children heads its own group; a bead whose parent isn't open in that tracker shows loose. An epic with nothing open under it says so. The tracker summary now counts work beads and epics separately (`1 active, 3 open, 2 epics`).

## [2.0.6] - 2026-10-04

### Fixed
- Parent-epic hook never fired for multi-segment ids like `ws-fwr-f14`: the id regex matched only the first two segments (`ws-fwr`, the epic itself), which has no parent. It now matches any number of `-segment`s.

## [2.0.5] - 2026-10-04

### Changed
- Docs: CLAUDE.md layout lists the CI and release workflows, and notes that pane helpers taking `$` must be top-level (the validator refuses closures).

## [2.0.4] - 2026-10-04

### Added
- `.github/workflows/release.yml`: on a version change on `main`, sends `plugin-released` to `avegancafe-marketplace`, which updates the `beadwork` entry itself. Needs the `MARKETPLACE_DISPATCH_TOKEN` secret.

### Fixed
- Pane: beads went blank (*No beads tracker above this folder*) after a shell `cd` moved the session's cwd outside the project (e.g. into `~/.config/...`). The `.beads` walk now also starts from the session's project root, which a shell `cd` doesn't move; results are deduped, cwd's trackers first.

## [2.0.3] - 2026-10-04

### Added
- Pane: **beads grouped by tracker.** The pane walks up from the session's cwd, collects every `.beads` on the way, and shows one group per tracker (nearest first, labelled by folder, e.g. `~/workspace/<repo>` above `~/workspace`), each with its own active/open counts and an even share of the rows. `bd` runs per tracker with `BEADS_DIR` pinned and `--readonly`, so an exported `BEADS_DIR` can't merge them.

### Fixed
- Pane: beads showed *no beads database found* when the session's cwd was a nested git repo (e.g. `~/workspace/<repo>` under `~/workspace/.beads`) — `bd` stops searching at the git root. Covered by the walk above.
- `.beads` folders that aren't trackers (e.g. `~/.beads`, bd's machine-wide state) are skipped instead of shown as errors.

## [2.0.2] - 2026-10-04

### Added
- CI (`.github/workflows/ci.yml`): `claude plugin validate`, shellcheck on the hook, a check that the hook stays silent for non-`bd` commands, and plugin.json ↔ CHANGELOG version sync.

## [2.0.1] - 2026-10-04

### Fixed
- Pane: a refresh triggered while a `TaskList` or `bd list` probe is in flight now queues one follow-up probe instead of being dropped, so the pane can't stick on a stale list.
- Pane: a `TaskList` call that returns an error now shows *unavailable here* rather than *none*.

## [2.0.0] - 2026-10-04

### Changed
- **Renamed the plugin `avegancafe` → `beadwork`** (repo `avegancafe/avegancafe-plugin` → `avegancafe/beadwork`). Everything in it was beads tooling, so it's now a dedicated beads plugin instead of a grab-bag. Reinstall as `beadwork@avegancafe-marketplace`.
- Skills renamed to one scheme, `<gerund>-<object>` under the `beadwork:` namespace: `beads-capture-logging` → `logging-captures`, `writing-bead-titles` → `writing-titles`. Hook script `bd-epic-parent-reminder.sh` → `epic-parent-reminder.sh`.

### Added
- **Beadwork pane** (`hooks/register.tsx`, `/beadwork`): a Claude Code mod showing Claude's task list (via `TaskList`, with explicit none/unavailable states) and open + in-progress beads (`bd list --json`, refreshed every 10 s and after `bd` commands).

## [1.0.4] - 2026-06-30

### Changed
- Switched repo documentation to first person ("my"/"I") throughout — README, CLAUDE.md, CONTRIBUTING.md, and the plugin description. Contents unchanged.

## [1.0.3] - 2026-06-30

### Changed
- Reframed the plugin as a portable **grab-bag** of personal tooling (a catch-all carried across machines) rather than a beads-specific toolkit. Updated description, README, CLAUDE.md, and keywords; contents unchanged.

## [1.0.2] - 2026-06-30

### Removed
- `dinner-rush` skill — moved to the `kitchen-brigade` plugin (it's a concurrency posture that fits the brigade's parallel-agent model). Drop the "concurrency-aware" framing from the plugin description/keywords.

## [1.0.1] - 2026-06-30

### Added
- Standard OSS community files: `CONTRIBUTING.md`, `CHANGELOG.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`.
- `.claude/patterns/` pattern library with a table of contents maintained in `CLAUDE.md`.

### Changed
- `CLAUDE.md` rewritten to lead with critical rules (version bumping, hook fail-safety) and serve as the pattern-library ToC.

## [1.0.0] - 2026-06-30

### Added
- Initial release. Skills: `beads-capture-logging`, `writing-bead-titles`, `dinner-rush`.
- `PostToolUse(Bash)` hook `bd-epic-parent-reminder.sh` — surfaces a touched issue's parent epic after `bd update`/`close`/`reopen`.
