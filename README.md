# Structify plugins

The Structify plugin teaches Claude Code how to use the Structify CLI for
projects, workflows, and connectors, and sets the CLI up for you.

```bash
claude plugin marketplace add StructifyAI/structify-plugins
claude plugin install structify@structify-plugins
```

Start a Claude Code session and run `/structify:setup`. Claude installs the CLI,
signs you in through your browser, and lists your Structify projects.
