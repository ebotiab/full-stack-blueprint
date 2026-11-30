# Working on the template

For people and agents who change the template itself. Agents start with
[AGENTS.md](https://github.com/ebotiab/full-stack-blueprint/blob/main/AGENTS.md), which has the
rules in full.

## Layout

The template lives in `template/` (Copier's `_subdirectory`). Files ending in `.jinja` are
rendered with the answers, and names like `{% if with_frontend %}frontend{% endif %}` make whole
files or folders conditional. `copier.yml` has the questions.

## Checks

Each script generates projects from the working tree and runs their own checks:

```bash
scripts/check-combination.sh /tmp/fsb-a                 # defaults: make setup + make check
scripts/check-combination.sh /tmp/fsb-b --data api_deploy=railway --data type_checker=ty
scripts/check-update.sh /tmp/fsb-update                 # copier update applies cleanly
python3 scripts/check-commit-style.py                   # both styles, saved answers, legacy updates
scripts/check-name-lengths.sh /tmp/fsb-lengths          # ruff for every name length
scripts/check-github-setup.sh /tmp/fsb-github           # make github-setup against a fake gh
scripts/check-worktree-databases.sh /tmp/fsb-worktrees  # worktree database names and .env, with a fake docker
CLOUD_SESSION=1 scripts/check-combination.sh /tmp/fsb-c # a cloud session's path: CI or a throwaway container
```

The CI (`.github/workflows/ci.yml`) runs five combinations that cover every value of every
option, plus the name-length and update checks, on every pull request and every Monday: a new
release of a dependency can break new projects without any commit here. One more job makes a
runner look like a cloud coding session (Docker stopped, an older npm, the machine's own
PostgreSQL and Chrome) and runs the generated `scripts/cloud-setup.sh` and `make check` there.
`CLOUD_SESSION=1` does the same by hand; it changes the machine it runs on (PostgreSQL's port,
the global npm), so keep it to a throwaway Linux container.

## This site

These pages are the Markdown files in `docs/`, built by [Zensical](https://zensical.org);
`zensical.toml` has the menu and the theme.

```bash
uvx zensical@0.1.4 serve            # live reload on http://localhost:8000
uvx zensical@0.1.4 build --strict   # what the CI runs: fails on a broken link
```

`.github/workflows/docs.yml` publishes the site to GitHub Pages on every push to `main` that
changes it.

## Releases

A release is an annotated tag (`vX.Y.Z`) on `main`, and pushing it runs two workflows:

- `.github/workflows/release.yml` publishes the GitHub Release. Its notes open with the tag's
  message and list the pull requests merged since the previous version.
- `.github/workflows/update-example.yml` runs `scripts/update-example.sh` on a checkout of the
  [example project](https://github.com/ebotiab/full-stack-blueprint-example) and opens a pull
  request there, which merges itself when the example's CI passes.

## Defaults and versions that will change

See [Options and defaults](options.md#defaults-and-versions-that-will-change).
