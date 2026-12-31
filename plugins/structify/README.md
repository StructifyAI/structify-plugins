# Structify

Ask Claude to find your Structify applications, build and run pipelines, and work
with other services through your Structify connectors.

Run this in your terminal:

```bash
claude plugin install structify --marketplace StructifyAI/structify-plugins
claude "/structify:setup"
```

Claude installs Structify on your computer, opens your browser to sign in, and
shows your applications to confirm that it works. In a session that is already open, run `/structify:setup`.
The install command needs Claude Code 2.1.292 or later; run `claude update` if
yours is older.

When a session starts, the plugin checks whether Structify is installed and you
are signed in, and tells you if setup is still needed. The check reads only local files. The
plugin never installs anything without you asking for it.

## Claude app

In Claude chat on desktop or web, network settings can stop Claude from
installing Structify. If that happens:

1. Enable **Allow network egress** in **Settings → Capabilities**. On Team or
   Enterprise, an organization owner can go to **Organization settings →
   Capabilities**, choose **Allow network egress to package managers and specific
   domains**, and add the production hosts:
   - `structifyclireleases.blob.core.windows.net` — installer and downloads
   - `api.structify.ai` — Structify API
   - `login.structify.ai` — Structify sign-in
2. Ask Claude to set up Structify again, and sign in with the link it gives you.

If that still does not work, use Claude Code on your computer instead. See
[Claude's network egress settings](https://support.claude.com/en/articles/12111783-create-and-edit-files-with-claude).
