# Structify plugins

The Structify plugin bundles a skill that teaches Claude Code how to use the
Structify CLI for projects, workflows, and connectors.

First, [install the Structify CLI](plugins/structify/skills/structify/SKILL.md#install-or-update),
make sure `structify` is on your PATH, and run `structify login` in your terminal.
Then run:

```bash
claude plugin marketplace add StructifyAI/structify-plugins
claude plugin install structify@structify-plugins
```

Start a Claude Code session and ask it to list your Structify projects.
