---
name: workspace-organizer
version: "2.0.0"
author: "Hermes"
license: "MIT"
description: Use when saving files or tidying a root; keeps VPS-ready.
metadata:
  hermes:
    tags: ["workspace", "organization", "cleanup"]
    related_skills: ["skill-builder"]
---

## When to Use
Use when creating, moving, or organizing files in the workspace, or when changing
host, deps, ports, services, or paths (keep the host restore-able on a VPS).

## Cleanup pass

When asked to tidy a root:

1. `ls -A <root>` (plus `find -maxdepth 2`) and classify every entry: dotfile/system dir (leave), live service (leave or stop first), loose artifact (move), junk (delete).
2. Confirm the move/delete plan with the user when it touches anything running or irreversible; otherwise proceed.
3. Move with `mv` into the matching domain folder, then re-list the root to prove it is clean.

## Incoming files (uploads, attachments)

`~/.hermes/uploads/` and `~/.hermes/attachments/` are landing zones owned by Hermes, not the workspace.

1. **Do not work on them in place.** When a file is needed for a project, copy (not move) it into that bundle's `input/`, keeping the original name recognizable, then work from the copy.
2. **Keep the original** until the project is done: the chat may still reference it and Hermes may prune its own copies.
3. **Categorize by content**, not by extension alone: `reference/user-uploads/{pdf,images,docs,data}/` for reusable material, the project bundle for project-specific material.
4. **Never store secrets or huge media there**: secrets belong in `~/.hermes/.env`; big media goes to the project's `output/`.
5. **Clean periodically**: after a project finishes, delete stale upload copies (they are cache-like), and report what was removed.

## Project lifecycle

A project moves through these states; the folder stays the same, only its location changes.

1. **Active**: `workspace/project/<YYYY>/<NN>-<Nama> - <ITEMFORMAT>/` with `input/`, `src/` (optional), `output/`, `notes/`.
2. **Delivered**: output finalized, `notes/` records what was decided, and the bundle must be readable without the chat.
3. **Archived**: when finished, `mv` the bundle to `workspace/project/.archive/<YYYY>/` (same name) - never delete it.
4. **Reopened**: move it back to its original year folder, bump the internal version (`v2`), keep old output.

Rule: a bundle is self-contained at every state - it can be moved, backed up, or handed to another agent without breaking.

## Portability (VPS-ready) — applies to every change

1. **No absolute home paths** in your own scripts: `os.path.expanduser("~/...")` /
   `${HOME}`, plus env overrides for data locations (e.g. `NINEROUTER_DB`).
2. **No WSL-only deps in the critical path** (`/mnt/c`, `powershell.exe`, `wslview`,
   WSL gateway IPs). Browser openers may be best-effort only.
3. **Bind loopback** (`127.0.0.1`); ports live in config, not code.
4. **Secrets only in `~/.hermes/.env`** (chmod 600) — never inline in units, scripts, skills, or compose.
5. **One compose file per project** — `compose.yaml` + `docker-compose.yml` diverge silently; keep the one matching running containers, archive the other under `.archive/`.
6. **Declare it in `~/.hermes/usage/MIGRATION-VPS.md`** (payload, excludes, restore commands) in the same change that adds a unit/timer/script/service.
7. **After `hermes update`, re-check for resurrected bundled skills** (`~/.hermes/skills/.bundled_manifest`); merged duplicates can reappear and inflate the index.

After any such change:

```bash
~/.hermes/bin/portability-check.sh   # must be 0 FAIL, ideally 0 WARN
hermes -z "Balas: OK"
```

Restore model (VPS): install Hermes fresh → restore payload tarball (config/.env/
skills/plugins/profiles/state.db/usage/bin + workspace/factory) →
`loginctl enable-linger $USER` → `docker compose up -d` in `~/workspace/factory` →
`hermes gateway restart` → `portability-check.sh`. Never copy `~/.hermes/hermes-agent`
or `~/.hermes/cache`.

# Workspace Organization Standards

Enforce strict folder hygiene and clean directory structures for all user deliverables and agent outputs.

## Principles
1. **Never clutter workspace root.** Keep root clean (only core config like `USER.md` or major top-level domain folders).
   `$HOME` itself counts as a root: dotfiles and system dirs (`.cache`, `.config`, `.local`, `snap`) are fine, but
   loose files, `__pycache__`, rendered media and service folders belong under `~/workspace/`.
2. **Domain-driven categorization:**
   - `workspace/factory/`: All code factories, workflows, generated documents (`outputs/videos/`, `outputs/images/`, `outputs/worksheets/`, `outputs/mockups/`, `outputs/docs/`, `scripts/`, `services/`, `data/`).
   - `workspace/scrapper/`: All web scrapers, crawler engines, and downloaded site archives.
   - `workspace/reference/`: Shared root reference folder for all domains.
     - `workspace/reference/user-uploads/`: Uploaded by user (`[owner:user]`, categorized by `pdf/`, `images/`, `docs/`, `data/`).
     - `workspace/reference/agent-discovered/`: Discovered by agent (`[owner:agent]`, categorized by `pdf/`, `images/`, `docs/`, `data/`).
   - `workspace/scratch/`: Temporary volatile files (auto-pruned).
   - `workspace/project/`: one folder per project bundle, dated (see principle 6).
   - `workspace/scripts/`: cross-project helper scripts.
3. **Structured outputs:** When generating files (PDF, HTML, Excel, assets), always put them in dedicated subfolders (`outputs/worksheets/`, `outputs/mockups/`, etc.) instead of dropping them in root.
   Generated video projects get one folder per project: `outputs/videos/<project>/` for the final mp4 plus its render media
   (manim `media/`), with the source script in `scripts/<project>/`.
4. **One home per artifact.** Move, do not copy; delete build junk (`__pycache__`, `partial_movie_files`) once the artifact exists elsewhere.
5. **Live services stay where compose runs.** Never move a folder backing running containers (`docker compose` binds the project path);
   keep it, or stop the stack first and move it as one unit.
6. **One folder per project, named `<NN>-<Nama Project> - <ITEMFORMAT>`, inside `workspace/project/<YYYY>/`.**
   Every project gets its own bundle, containing both the files used (input) and the files produced (output):

   ```
   ~/workspace/project/2026/01-100 Hari Berbuat Baik - PDF/
     input/      # source files the project consumes (images, data, drafts, references specific to it)
     src/        # optional: project-specific scripts/code (not shared)
     output/     # deliverables (final pdf/mp4/html/xlsx...), grouped per format if more than one
     notes/      # optional: prompts, log, decisions
   ```

   - The date folder is the project's creation **year** only: `<YYYY>` (no month - a month folder turns into
     renumber/rename churn for anything that crosses a month boundary).
   - `<NN>` is the running number inside that year folder, zero-padded, starting at `01`
     (`01-...`, `02-...`); claimed by `new-project` (atomic `mkdir`), never reused. Past 99 the new entries use
     3 digits (`100-...`) and every listing must be sorted with `sort -V`, not plain `ls`.
   - `ITEMFORMAT` is the primary deliverable, uppercase: `PDF`, `VIDEO`, `IMAGE`, `HTML`, `XLSX`, `DOCX`, `PPTX`, `SLIDES`, `AUDIO`, `CODE`, `DATA`, `ARCHIVE`.
   - Separator before the format is exactly ` - ` (space hyphen space); the name is human-readable Title Case.
   - Strip `/ \ : * ? " < > |` from names; keep it readable without abbreviating.
   - Multi-format project: one folder, named by the primary deliverable; other formats live under `output/<format>/`.
   - Files only used by this project go in its `input/`, not in `reference/`; shared reusable material stays in `reference/`.
   - Versioning/repeat runs: add a suffix ` v2` or ` (YYYY-MM)` inside the same bundle instead of a new top-level folder.
   - Code projects: the repo itself is the bundle (`04-Workflow Demo - CODE/`), so it is self-contained and movable.

   **Projects spanning years** (created in one year, still worked on in the next):

   - The bundle stays in the year folder where it was created. It is not moved and not renumbered.
   - Record the real activity dates in `notes/` (start and last-touched date) and bump the internal version.
   - A follow-up that is really new work gets a new number in the current year (`2027/06-... - PDF`) and links
     back in `notes/` (`follow-up of 2026/05-...`); a continuation of the same deliverable stays in the old bundle as `v2`.
   - When in doubt, prefer a new number over renaming: numbers are never reused, so history stays unambiguous.
7. **Shared engines, no duplication.** Reusable engines (python tools, plugins, CLIs, node packages) live once in
   `workspace/factory/engine/<domain>/` (e.g. `engine/pdf/`), each with its own `.venv/` and a README naming the entrypoint.
   Projects call the engine by path (`$E/.venv/bin/python $E/<tool>.py ...`); they never copy it into their bundle.
   A general improvement goes back into the engine, a one-off tweak stays in the project. Check the engine folder before writing new tooling.

## New project checklist

Do this as soon as a project starts, without being asked:

1. Create the bundle with the helper - it claims the next number atomically (never hand-count):

   ```bash
   ~/workspace/factory/bin/new-project "<Nama Project>" <ITEMFORMAT>   # -> project/<YYYY>/<NN>-<Nama> - <ITEMFORMAT>/{input,output,notes}
   ~/workspace/factory/bin/new-project --list [YYYY]
   ~/workspace/factory/bin/new-project --archive <bundle path>          # -> project/.archive/<YYYY>/
   ```
2. Put every source file the project uses into `input/` (move it out of root, Downloads-like dirs, or scratch).
3. Look in `workspace/factory/engine/<domain>/` for an existing engine; reuse it, only create one when missing.
4. Write deliverables to `output/` (subfolder per format when several).
5. Leave nothing project-related loose in `~`, `~/.hermes/cache/scratch` or the workspace root. `ls -A ~` must stay clean.
6. Run `~/workspace/factory/bin/workspace-check.sh` before finishing - it must be 0 FAIL.

## Where code goes

Gate attaches to what it gates; script attaches to who owns it.

| Kind | Location |
|---|---|
| Shared ops script (backup, restore, migrate, dashboard) | `workspace/factory/scripts/` |
| Thin CLI entrypoint run often | `workspace/factory/bin/` |
| Project-specific script | the bundle: `src/` |
| Reusable engine/library | `workspace/factory/engine/<domain>/` (own `.venv`, README) |
| Machine-run workflow (langgraph/n8n) | code in `services/<svc>/app/`, config in `config/<tool>/` |
| Agent-scheduled workflow | script in `factory/scripts/`, schedule in `~/.hermes/cron` |
| Repo gate (lint, test, typecheck, build) | in the repo: `Makefile` targets, `tests/`, pre-commit config |
| Deploy gate (service healthy after `compose up`) | `workspace/factory/deploy/checks/<svc>.sh` |
| Host gate (portability, config drift) | `~/.hermes/bin/portability-check.sh` |
| Auto-running hook (pre-commit, pre-push) | hook config in repo root, script body in repo `scripts/` |

## Apps and containers

An app is anything long-running: a compose stack, a web UI, a daemon, a bot.

1. **One app = one directory = one compose project**, under `workspace/factory/services/<app>/`
   (or the app's own bundle when it is a standalone tool): `compose.yaml` + its `config/` and data dirs.
   Never park an app folder loose in `$HOME`.
2. **One compose file.** Keep `compose.yaml` (the file the running containers were started from) and an optional
   `compose.dev.yaml` override (explicit `-f`); archive any other variant under `.archive/`. Two equivalent files
   (`docker-compose.yml` + `compose.yaml`) diverge silently.
3. **Name and pin.** `name: <app>` at the top of the compose file, images pinned to a version (not `latest`),
   ports bound to loopback, data/config as relative bind mounts inside the app directory.
4. **A compose directory is furniture.** Moving or renaming it breaks `docker compose` for the existing containers:
   run `docker compose down` first, then move, then `up -d` from the new path. Never move a live stack.
5. **Every running container must resolve to an existing compose file.** A stack whose project directory no longer
   exists is an orphan: either recreate its directory or `docker compose down` it on purpose. Check with
   `docker ps --format '{{.Names}}\t{{.Label "com.docker.compose.project.working_dir"}}'`.
6. **Leftover containers are cleaned, not ignored.** After a move/merge: `docker compose ls -a` shows exited projects;
   remove them deliberately (`docker compose -p <name> down --remove-orphans`) once their data is safe.
7. **Secrets in `~/.hermes/.env`**, injected via `env_file`/environment, never inline in compose or committed files.
8. **Healthcheck + restart policy** (`unless-stopped`) for anything meant to stay up; logs capped (`max-size`, `max-file`).

## Shared data across projects

Share a **service**, never a **data directory**.

1. **One container per data dir.** Postgres locks its data dir; two containers on one volume corrupt it. Same for Redis dump/AOF.
2. **Shared service, isolated tenants.** To reuse Postgres across projects: one instance, one database `pg_<project>` + role per project. That saves RAM and gives one backup, without shared state.
3. **Never share owner-state volumes**: n8n data (DB + encryption key + credentials), app SQLite files, anything holding identity. Two instances on one volume = locks, corruption, leaked credentials.
4. **Version lock.** One data dir = one server version. A major upgrade (postgres 17 → 18) refuses or corrupts an old data dir: upgrade in place or migrate the data out.
5. **One `down -v` must not wipe everything.** Keep each project's data in its own volume; a generic name is for stability across renames, not for multi-tenancy.
6. **Declare external volumes explicitly** and document the owner:

   ```yaml
   volumes:
     pg_data:
       name: ext-postgres-data   # owner: <app>, see services/<app>/README.md
       external: true
   ```

   The owning app's README says what lives there, its version and how it is backed up.
7. **Cache may be shared with namespacing** (Redis key prefix or DB index per project); never share data that assumes exclusive ownership.

## Scaling rules

1. **Bundles are self-contained.** Year folders (`<YYYY>`) group them chronologically; never nest deeper than that.
   When a bundle is finished, move it to `project/.archive/<YYYY>/` (same name) instead of deleting it.
2. **No cross-bundle imports.** Shared code is promoted to an engine, never imported from another project's `src/`.
3. **Engines are single-source.** One engine per domain; deps pinned in its `.venv` (keep `requirements.txt` next to it); improvement goes back to the engine, one-off tweak stays in the project.
4. **Derived data is never hand-maintained.** Indexes (e.g. `workspace_index.json/.db`) are regenerated by their script; treat them as cache, exclude from backup payloads.
5. **Names are stable within a year.** `<NN>-<Nama> - <ITEMFORMAT>`; versions go inside the bundle (`v2`, `(YYYY-MM)`) so links and notes never break. The number is assigned once and never renumbered.
6. **Big files live with their project.** Media/renders under the bundle's `output/`; engine folders stay small (no models, no datasets).
7. **Scripts must be portable.** Use `os.path.expanduser`/`$HOME` plus env overrides (`WORKSPACE_ROOT`, `NINEROUTER_DB`) even for one-off helper scripts; a hard-coded home path is a FAIL, since the host may be restored on a VPS.