# workspace-organizer

Hermes skill for keeping a workspace clean and portable: one folder per project
(`project/<YYYY>/<NN>-<Nama> - <ITEMFORMAT>/`), shared engines instead of copies,
one compose project per app directory, and VPS-ready scripts.

## What is here

```
skills/productivity/workspace-organizer/SKILL.md   # the skill (rules)
factory/bin/new-project                           # create/archive/list project bundles (atomic numbering)
factory/bin/workspace-check.sh                    # enforce the rules (exit 1 on FAIL)
tests/smoke.sh                                    # throwaway-workspace test of both tools
```

## Install

1. Copy the skill into your Hermes home:
   `cp -r skills/productivity/workspace-organizer ~/.hermes/skills/productivity/`
2. Make the tools available on PATH (optional but recommended):
   `mkdir -p ~/workspace/factory/bin && cp factory/bin/* ~/workspace/factory/bin/ && chmod +x ~/workspace/factory/bin/*`

## Use

```bash
~/workspace/factory/bin/new-project "100 Hari Berbuat Baik" PDF   # -> project/2026/01-... - PDF/{input,output,notes}
~/workspace/factory/bin/new-project --list 2026
~/workspace/factory/bin/new-project --archive project/2026/01-100 Hari Berbuat Baik - PDF
~/workspace/factory/bin/workspace-check.sh                         # 0 FAIL expected
bash tests/smoke.sh
```

Both tools honour `WORKSPACE_ROOT` (default `~/workspace`), so they work on any host.

## License

MIT
