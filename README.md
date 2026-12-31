# Structify plugins

The Structify plugin teaches Claude Code how to use the Structify CLI for
projects, workflows, and connectors, and sets the CLI up for you.

```bash
claude plugin install structify --marketplace StructifyAI/structify-plugins
claude "/structify:setup"
```

Claude installs the CLI, opens your browser to sign in, and lists your Structify
projects. The install command needs Claude Code 2.1.292 or later.
