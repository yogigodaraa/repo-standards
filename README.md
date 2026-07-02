# Repo Standards

Branch rules and workflow that every new repository in this account should follow.
This repo is the single source of truth — when creating a new repo, apply these
rules before the first PR.

## Branch model

```
feature/<name>  ──PR──▶  dev  ──PR──▶  main (production)
```

- `main` — production. Deploys automatically (Vercel or equivalent).
- `dev` — integration branch. All feature work lands here first via PR.
- `feature/<name>` — short-lived branches off `dev`. Deleted automatically after merge.
- Optional third branch (`preview`, `prod`, `staging`) protected the same way as `dev`.

Never commit directly to `main` or `dev`. Everything moves by pull request.

## Rules to apply

Two repository rulesets plus one repo setting.

### Ruleset 1: `protect-main`

Targets the default branch.

| Rule | Effect |
| --- | --- |
| Restrict deletions | `main` cannot be deleted |
| Block force pushes | history on `main` is immutable |
| Require a pull request | no direct pushes; 0 approvals required (solo account); merge, squash and rebase all allowed |

No bypass actors — the rules apply to everyone, including the repo owner.

### Ruleset 2: `protect-dev` (and any other long-lived branches)

Identical rules, targeting `refs/heads/dev` plus any extra long-lived branches
the repo uses (`preview`, `prod`, `staging`, ...).

### Repo setting: auto-delete merged branches

Settings → General → "Automatically delete head branches" — ON.
This is what removes the feature branch after its PR merges.

## How to apply to a new repo

### Option A — script (fastest)

```sh
./apply-rules.sh <owner>/<repo> [extra-branch ...]
# example:
./apply-rules.sh yogigodaraa/new-project prod
```

Requires the GitHub CLI (`gh`) authenticated with `repo` scope.

### Option B — import in the GitHub UI

1. Repo → Settings → Rules → Rulesets → New ruleset → Import a ruleset.
2. Upload `rulesets/protect-main.json`, save.
3. Upload `rulesets/protect-dev.json`, edit the target branches if the repo
   uses different long-lived branch names, save.
4. Settings → General → enable "Automatically delete head branches".

## Repos already following this standard

- [ccs](https://github.com/yogigodaraa/ccs) (`main`, `dev`, `preview`)
- [eoi-radar](https://github.com/yogigodaraa/eoi-radar) (`main`, `dev`, `prod`)

Add each new repo to this list when the rules are applied.
