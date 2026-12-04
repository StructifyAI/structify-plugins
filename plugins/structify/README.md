# Structify

Use the Structify CLI from Claude Code to find your projects, develop and run
workflows, and work with external services through Structify connectors. The
bundled skill shows Claude how to discover the commands supported by your CLI
version and inspect unfamiliar operations before running them.

Before using the skill, [install the Structify CLI](skills/structify/SKILL.md#install-or-update),
make sure `structify` is on your PATH, and sign in from your terminal with
`structify login`. Installing the plugin does not install the CLI or sign you in.

Run this in a Claude Code session to install the plugin:

```text
/plugin install structify --marketplace StructifyAI/structify-plugins
```

## Claude app

In Claude chat on desktop or web, the skill can load even when the sandbox
cannot install the Structify CLI. If the installer is blocked by network
restrictions:

1. Enable **Allow network egress** in **Settings → Capabilities**. On Team or
   Enterprise, an organization owner can go to **Organization settings →
   Capabilities**, choose **Allow network egress to package managers and specific
   domains**, and add the production hosts:
   - `structifyclireleases.blob.core.windows.net` — installer and downloads
   - `api.structify.ai` — Structify API
   - `login.structify.ai` — Structify sign-in
2. Retry the [CLI installer](skills/structify/SKILL.md#install-or-update) in the
   environment that will run the CLI.
3. Run `structify login --no-browser` there and complete sign-in in your browser
   using the displayed URL and one-time code.

If the sandbox still cannot install or run the CLI, use Claude Code with
Structify installed and signed in locally. See
[Claude's network egress settings](https://support.claude.com/en/articles/12111783-create-and-edit-files-with-claude).
