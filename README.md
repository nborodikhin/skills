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

Skills are discovered from a few locations Claude Code scans:

- **Personal** — copy or symlink a skill directory into `~/.claude/skills/`.
- **Project** — place it under `.claude/skills/` in a repo to share it with collaborators.

For example, to install a skill personally:

```bash
git clone https://github.com/<your-username>/skills.git
ln -s "$PWD/skills/merge-branch-back" ~/.claude/skills/merge-branch-back
```

## Layout

```
.
├── README.md
└── <skill-name>/
    └── SKILL.md      # frontmatter (name, description, …) + instructions
```

A skill directory can also hold supporting files (scripts, references, templates) that
the `SKILL.md` points to.

## License

See [LICENSE](LICENSE).
