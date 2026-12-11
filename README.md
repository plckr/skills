# Agent skills

A personal-first collection of reusable agent skills, shared publicly. Original skills and modified upstream skills live side by side in `skills/`.

## Available skills

- [git-commit](skills/git-commit/SKILL.md) — Stage related changes and create Conventional Commits. Forked from [github/awesome-copilot](skills/git-commit/UPSTREAM.md).
- [product-description](skills/product-description/SKILL.md) — Turn technical context into brief product descriptions for non-technical stakeholders: visible behavior, access rules, and exclusions. Output text for any destination.
- [reflect-and-prevent](skills/reflect-and-prevent/SKILL.md) — Review a user-supplied correction and propose a reusable prevention measure. Persistent changes require explicit approval after a preview. Includes Pi's `/skill:reflect-and-prevent` invocation syntax; other agents may use different invocation conventions.

## Install

Use the existing [skills CLI](https://github.com/vercel-labs/skills) with Node.js and Git installed. No custom installer is needed.

```bash
# Discover available skills without installing
npx skills add plckr/skills --list

# Select skills and agents interactively (project-local by default)
npx skills add plckr/skills

# Or install for your user, across projects
npx skills add plckr/skills --global
```

Choose a subset on each machine; machines do not have to share the same selection. The CLI handles supported agents' installation locations, including Pi. Installation compatibility does not make tool-specific instructions portable.

## Update and recover

Normal installations follow this repository's default branch, `main`. Updates are explicit; there are no releases or per-skill versions for now.

```bash
# Check for available updates (exit code 1 means updates exist)
npx skills check

# Update user-wide skills
npx skills update --global

# Or update project-local skills
npx skills update --project
```

These update commands affect all installed skills in that scope, including other collections. To update only a particular skill, add its name: `npx skills update <skill-name> --global`.

Installed skills are disposable deployments, not working copies. **Updates can overwrite local edits.** Make changes in a Git checkout of this repository, commit and push them, then update installations. Never store credentials or machine-specific configuration in a shared skill.

For a frozen snapshot or recovery to a known revision, reinstall selected skills from a full 40-character commit SHA:

```bash
npx skills add plckr/skills#<full-commit-sha> --global
```

A commit-pinned installation remains pinned during updates. To follow `main` again, reinstall from `plckr/skills` without the SHA. Keep scope and agent choices consistent when reinstalling; do not assume updates preserve every agent or copy-mode preference. This is manual recovery, not an automatic rollback system.

## Add a skill

Every skill has its own directory directly inside `skills/`. Do not create separate categories for original and forked skills.

```text
skills/
├── code-review/
│   └── SKILL.md
└── debugging/
    ├── SKILL.md
    ├── UPSTREAM.md    # Only for a fork
    └── LICENSE        # Preserved upstream license
```

Start with `skills/<skill-name>/SKILL.md`:

```markdown
---
name: skill-name
description: Describe what this skill does and when an agent should use it.
---

# Skill name

Write actionable instructions for the agent here.
```

- Use a unique lowercase name with single hyphens, matching its directory (maximum 64 characters).
- Keep `description` a nonempty string, at most 1,024 characters.
- Add `scripts/`, `references/`, or `assets/` inside a skill only when needed. Use relative Markdown links for local resources.
- Prefer portable instructions. Explicitly document any agent-specific tools, dependencies, permissions, or platform assumptions.
- Do not include secrets, absolute machine paths, or generated installations.
- Before merging, manually review instruction quality, safety, and behavior in the relevant agent. Structural checks cannot prove that a skill works.

### Modified upstream skills

Keep forks beside original skills. Preserve upstream license files and copyright notices, and check that redistribution and modification are permitted before adding a fork.

Include an `UPSTREAM.md` in each fork with:

- Original repository URL and skill path.
- Full upstream commit SHA used as the starting point.
- Applicable license and attribution.
- Why it was forked and what changed.

Review and merge upstream improvements deliberately. Collection updates install our maintained versions; they do not automatically merge changes from original authors.

## Try changes in your harnesses

To use a checkout's skills in your own agents before merging, link them:

```bash
scripts/link-skills.sh           # link every skill in this checkout
scripts/link-skills.sh --unlink  # remove every link into this checkout
scripts/link-skills.sh git-commit           # link only named skills
scripts/link-skills.sh --unlink git-commit  # unlink only named skills
```

The script symlinks each skill into `~/.agents/skills` and `~/.claude/skills`. Run it from the main checkout or from a worktree; links follow whichever checkout ran it last, so switching back is a matter of running it from the main checkout. Links are global: every session uses the linked version, and edits apply when a session next loads skills.

Existing symlinks are replaced. A real directory in the way (for example a copy installed by `npx skills`) is deleted only after you answer the prompt; `npx skills remove <name> -g` is the cleaner alternative because it also updates that tool's records. Relink or unlink before deleting a worktree, or its links break; the script lists broken links.

## Validate locally

Python 3.11+ is required for repository checks, not for installing the collection.

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r scripts/requirements.txt
.venv/bin/python -m unittest discover -s tests
.venv/bin/python scripts/validate_skills.py
```

Validation checks YAML metadata, unique names, the flat directory layout, and local Markdown link/image targets in the README and skill documentation. Link checks verify files and directories, not heading fragments, external URLs, or raw HTML. GitHub Actions runs the same checks on pushes and pull requests.

## License

Original work is [MIT licensed](LICENSE). Third-party material remains subject to its own license and attribution; the root license does not override those terms.
