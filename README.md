# skills

A personal collection of [Claude Code](https://docs.claude.com/en/docs/claude-code) / Agent Skills.

Each skill lives in its own directory with a `SKILL.md` — a Markdown file with YAML
frontmatter (`name` and `description`) followed by the instructions Claude loads when
the skill is invoked.

## Skills

| Skill | Invocation | What it does |
|-------|-----------|--------------|
| [`merge-branch-back`](merge-branch-back/SKILL.md) | manual (`/merge-branch-back`) | Merges or squashes a local git branch back into the branch it was cut from, outside a PR flow. Infers the base branch, warns when the work should really go through a GitHub PR, and runs a `--no-ff` or squash merge. |

## Model vs. manual invocation

By default Claude decides when to trigger a skill from its `description`. A skill with

```yaml
disable-model-invocation: true
```

in its frontmatter is hidden from that automatic matching and only runs when you invoke
it yourself with `/<skill-name>`. `merge-branch-back` is manual-only because it rewrites
git history and should be a deliberate choice, not something the model reaches for on its
own.

## Installing

Run `install.sh` — it symlinks every skill in this repo into the skill directories
that [Claude Code](https://docs.claude.com/en/docs/claude-code), Codex, and
[opencode](https://opencode.ai) read from, and prompts for scope and which tools:

```bash
git clone https://github.com/<your-username>/skills.git
cd skills
./install.sh
```

It asks:

- **Scope** — **user** (all your projects) or **project** (one repo's `.claude/` etc.).
- **Tools** — any of `claude`, `codex`, `opencode` (default: all).

Because installs are symlinks back to this repo, `git pull` here updates every
installed copy at once. Re-running is safe — existing symlinks are refreshed and real
directories are left untouched.

| Tool | User-level | Project-level |
|------|-----------|---------------|
| Claude Code | `~/.claude/skills/` | `<project>/.claude/skills/` |
| Codex | `~/.codex/skills/` | `<project>/.codex/skills/` |
| opencode | `~/.config/opencode/skills/` | `<project>/.opencode/skills/` |

Or link a single skill by hand:

```bash
ln -s "$PWD/merge-branch-back" ~/.claude/skills/merge-branch-back
```

## Layout

```
.
├── README.md
├── install.sh        # symlinks skills into claude / codex / opencode
└── <skill-name>/
    └── SKILL.md      # frontmatter (name, description, …) + instructions
```

A skill directory can also hold supporting files (scripts, references, templates) that
the `SKILL.md` points to.

## License

See [LICENSE](LICENSE).
