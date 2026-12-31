# Structify

Use the Structify CLI from Claude Code to find your projects, develop and run
workflows, and work with external services through Structify connectors. The
bundled skill shows Claude how to discover the commands supported by your CLI
version and inspect unfamiliar operations before running them.

Run this in your terminal:

```bash
claude plugin install structify --marketplace StructifyAI/structify-plugins
claude "/structify:setup"
```

Claude installs the [Structify CLI](skills/structify/SKILL.md#install-or-update)
if it is missing, opens your browser to sign in, and lists your projects to
confirm that it works. In a session that is already open, run `/structify:setup`.
The install command needs Claude Code 2.1.292 or later; run `claude update` if
yours is older.

When a session starts, the plugin checks whether the CLI is installed and signed
in, and tells you if setup is still needed. The check reads only local files. The
plugin never installs anything without you asking for it.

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
3. Ask Claude to set up Structify, and complete sign-in in your browser using the
   link it gives you.

If the sandbox still cannot install or run the CLI, use Claude Code with
Structify installed and signed in locally. See
[Claude's network egress settings](https://support.claude.com/en/articles/12111783-create-and-edit-files-with-claude).
