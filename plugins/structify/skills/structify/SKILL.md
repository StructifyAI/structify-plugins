---
name: structify
description: Use the Structify CLI for project workflows, generated API operations, and external services accessed through Structify connectors.
---

# Structify CLI and API usage

Use native commands for project setup, development, publication, pipeline runs and recorded outputs. Use generated `structify api` commands for API operations. Inspect command help for the installed release; do not invent subcommands, parameters or request fields. No Python SDK or repository helper script is needed.

## Discover commands

```bash
structify --version
structify --help
structify api --help
structify api sessions --help
structify api sessions get-node-logs --help
```

Drill down through resource and operation help before making an unfamiliar API call. Supply IDs returned by discovery commands or the current checkout; distinguish project, chat, schedule, session and node IDs. Use `--format json` on generated API commands for machine-readable responses. `--query` accepts JMESPath; `--format raw` preserves binary response bytes. Use `--dry-run` to validate request construction without sending it; this does not validate server-side business rules or execute a pipeline.

Inspect mutating operations before invoking them. Read-only inspection must not launch workflows, publish files or modify account resources. Avoid printing secret-bearing responses, especially connector details.

## Install or update

On macOS Apple Silicon or Linux x86-64/ARM64 with glibc and OpenSSL 3, download the standalone installer and inspect its options before running it:

```bash
f=$(mktemp) &&
  curl -fsSL https://structifyclireleases.blob.core.windows.net/prod/install.sh -o "$f" &&
  bash "$f" --help &&
  bash "$f" &&
  rm -f "$f" &&
  structify update --check
```

The default install directory is `~/.local/bin`; ensure it is on PATH. On Windows x86-64, download `install.ps1` from the same release channel, inspect it, and run it with `powershell -ExecutionPolicy Bypass -File install.ps1`; it installs under `%LOCALAPPDATA%\Structify\bin`, updates the user `Path`, and enables `structify update`. Use the installer matching the intended release channel and platform. The release channel and API origin are separate settings.

### Claude app sandbox

If the Claude app blocks the installer because of sandbox network restrictions, stop and ask the user to enable **Allow network egress** under **Settings → Capabilities**. On Team or Enterprise, ask an organization owner to go to **Organization settings → Capabilities**, choose **Allow network egress to package managers and specific domains**, and add `structifyclireleases.blob.core.windows.net` (installer and downloads), `api.structify.ai` (production API), and `login.structify.ai` (sign-in). Once access is enabled, retry the installer in the environment that will run the CLI, then have the user complete `structify login --no-browser` using the URL and one-time code shown. If you know the intended team's ID, pass `--team TEAM_ID` to skip the picker. If a noninteractive shell lists multiple teams and exits, ask the user which team to use, then rerun `structify login --no-browser --team TEAM_ID` with the ID shown for that team and have the user approve the new sign-in code. If the sandbox still cannot install or run the CLI, use Claude Code with Structify installed and signed in locally.

## Authentication and API origin

To sign in, run `structify login` in your terminal. It prints a one-time code, opens the Structify sign-in page where the user enters it, and saves a CLI key for the team they pick. `structify login --no-browser` prints the URL instead, for a machine without a browser; `--team TEAM_ID` skips the picker. Gov deployments do not offer login.

Outside a checkout, native account commands use `STRUCTIFY_API_KEY` when set, otherwise the selected team's saved key. Before cloning or creating a project, save a team key with `structify team set TEAM_ID`. With `STRUCTIFY_API_KEY` set, this validates its team and saves that existing key without a session token:

```bash
structify team list
structify team set TEAM_ID
structify status
```

Set the key's API origin explicitly with `--api-url` or `STRUCTIFY_API_URL` when importing from a checkout that uses another origin. Without a supplied API key, team selection reuses a saved key; issuing a missing key requires `STRUCTIFY_SESSION_TOKEN`. `--new-key` always requires that session token.

Later team selection reuses the saved key. Keys live in `~/.config/structify/cli-teams.json`, or under `XDG_CONFIG_HOME`. The owning team's `.structify/team.json` stores its team ID and API URL, not a key; checkout commands use that team's saved key even when the global selection changes. Do not put credentials in project files or print them.

Native commands accept `--api-url`; outside a checkout, `STRUCTIFY_API_URL` selects the origin and defaults to production. Checkout commands use the saved origin unless explicitly overridden. Set the intended origin before saving team keys and clone a separate checkout for another environment. Use `structify status` to verify authentication. Session tokens issue new team keys; importing an existing key does not require one. They are not API keys.

Generated `structify api` commands use the same credentials and origin as native commands, including the owning team's saved key inside a checkout. Their explicit origin flag is `--base-url` and must match the checkout. Outside a checkout, use `STRUCTIFY_API_KEY` or the selected team's saved key, and configure `STRUCTIFY_API_URL`. `STRUCTIFY_API_TOKEN` and `STRUCTIFY_BASE_URL` no longer override authentication. Older releases use separate generated API credentials; update the CLI before using this workflow. A hosted sandbox session token is not a CLI API key.

## External services through connectors

When asked to operate an external service, first use Structify to find its connector and read its description or synced execution contract. Check configured authentication before asking for credentials. Native `structify connector` commands read documents in a cloned checkout; generated `structify api connectors` commands access the account directly.

Inspect `structify api connectors list --help`, then project only matching connector metadata:

```bash
structify api connectors list --format json \
  --query '[?contains(name, `"Statsig"`)].{id:id,name:name,description:description,secret_names:secrets[].secret_name}'
```

Connector lists may be paginated; inspect `--no-extract` for pagination metadata and use the supported `--limit` and `--offset` parameters when needed. Select the connector appropriate to the requested read or write operation. Resolve its ID live instead of storing a credential or relying on an old ID.

`structify api connectors get` returns each secret's value as asterisks of the same length. Connector credentials are only available to code running in a pipeline node; do not ask the user to paste them.

## Project workflows

```bash
structify team clone TEAM
cd TEAM_DIRECTORY
structify project list --json
structify clone "Exact Project Name" my-project
cd projects/my-project
structify pull
structify dev --once --interface dashboard
structify publish interfaces/dashboard
structify run pipelines/my-pipeline --params '{"limit":10}' --wait
structify publish pipelines/my-pipeline
structify db migrate --description "Add notes" migrations/001_notes.sql
```

Clone each team into a separate directory, then clone or create projects inside it. Standalone and older-format checkouts are unsupported and must be re-cloned. Shared handbook and connector docs live at the team root; project source and `notes/`, `db/`, and `auth/` docs live under `projects/<project>/`. Use exact project names and explicit destinations in scripts. Run checkout commands inside that checkout. Clone and pull install skills under `.agents/skills/`; read the pipeline or interface authoring skill when editing those resources.

`structify publish` runs `.structify/hooks/pre-publish RESOURCE` from the checkout root before uploading; pass `--no-verify` to skip it.


Pull refreshes managed source and project context; it stops on local changes. `pull --force` discards those changes. A local interface directory alone does not create a remote interface. Publication changes live source; inspecting logs does not require publishing or rerunning.

Database migrations should include `COMMENT ON TABLE ... IS '...'` when creating or materially reshaping a table, and `COMMENT ON COLUMN ... IS '...'` for columns whose meaning isn't obvious; the database viewer surfaces these descriptions.

`structify dev --once` uploads local interface edits to the dev sandbox, prints the preview URL, and exits; chain checks after it, e.g. `structify dev --once && structify exec -c 'npx tsrs --noEmit'`. Plain `structify dev` keeps watching for a live preview; never background it and wait with a fixed sleep. `structify exec` can connect without dev, but does not upload local edits. Exec accepts a script file, stdin, or `-c` Bash source; use a file or stdin for scripts with nested quoting. It targets the selected dev sandbox, not an arbitrary published run's sandbox. `structify screenshot [--path '/page?q'] [--output FILE]` saves a PNG of the same sandbox's interface, so view it after dev has uploaded your edits.

## Run a pipeline

From its project checkout:

```bash
structify run pipelines/my-pipeline --params '{"limit":10}' --wait
structify run pipelines/my-pipeline --sensitive --params '{"limit":10}' --wait
```

By default, `run` captures the local pipeline files, uploads them to the project's workspace, and runs that snapshot without publishing. It does not require `dev`. A workspace run skips sensitive steps and the steps downstream of them. `--sensitive` executes them too, still from the uploaded local source, so inspect the pipeline before running it that way. No chat reviews a CLI run or repairs its failure; read its result and logs yourself. Without `--wait`, the command returns the launched session ID. A timeout or interrupted wait does not cancel the remote run. If launch fails ambiguously, inspect run history before retrying.

## Inspect workflow runs and logs

Use the exact workflow session ID returned by the trigger or selected in the run UI. A chat ID, schedule ID, and workflow session ID identify different things. Do not keep looking up the latest run while debugging: another trigger can change it.

Inspect the run's status, output, error and step progress, then its DAG to identify the relevant node. Select an exact node ID when a function appears more than once. A successful run can have no JSON output when it has no output-decorated node. Node output data is Parquet, separate from console logs.

Node stdout and stderr are streamed to database storage. The database retains up to 10,000 entries per node. Cached nodes can resolve to the original node's logs, so their timestamps can predate the selected run. Delivery can be interrupted; missing logs do not prove a node never ran. Check its status and error too.

Workers also append runner diagnostics and captured node output to `~/.structify/workflow_runner.log`. Captured output lines include `[node_id/stdout]` or `[node_id/stderr]`. This file belongs to the executing sandbox and is shared by its workers; it is not a per-run archive. A published run can execute in a different sandbox from the hosted chat or CLI interface preview. Use recorded node logs for historical runs; inspect the local file only in the sandbox that executed the work. It may disappear with that sandbox.

Read bounded excerpts. Report the session ID, node ID, observed status, relevant error and timestamped logs. Preserve uncertainty when logs are missing. Reading logs should not trigger another run: rerunning a published workflow can execute sensitive steps again.

## Run inspection commands

List a pipeline's history from its checkout, then inspect one exact run using native authentication:

```bash
structify runs list my-pipeline --limit 10 --json
structify runs list my-pipeline --all --limit 10 --json
structify runs inspect "$session_id" --json
structify runs inspect "$session_id" --node "$node_id" --rows 5 --json
structify runs download "$session_id" --node "$node_id" --output result.parquet
```

Use `--all` to match chat history: draft and published runs, newest first,
including runs from previous schedules. Each row identifies its mode. This view
does not require a current published schedule. The default view retains the
current schedule's runs and initiator emails. Both accept `pipelines/my-pipeline`.

Inspection reports each node's status and error; failed nodes also include their full traceback and recorded stdout/stderr, and `--node` adds the same for any node. Without `--node` no output data is downloaded. Node previews download at most 32 MiB; download streams the complete Parquet file and refuses to overwrite an existing destination. Node selectors accept an exact function name or ID; use an ID for repeated function calls. These commands do not execute nodes.

For the raw session result or DAG, use generated API commands with the same CLI authentication:

```bash
structify api sessions result --session-id "$session_id" --format json
structify api sessions get_dag --session-id "$session_id" --format json
```

Select `node_id` from that DAG, then read the latest 200 recorded log entries in chronological order:

```bash
structify api sessions get_node_logs --node-id "$node_id" \
  --query 'reverse(logs[:200])' --format json
```

Each entry includes its timestamp, content and `is_stderr`. The API returns newest entries first; the query bounds and reverses them. To inspect only stderr, use ``--query 'reverse(logs[?is_stderr == `true`] | [:200])'``.

Download the node's complete Parquet output with raw formatting, which preserves the response bytes:

```bash
structify api sessions get_node_output_data --node-id "$node_id" \
  --format raw > result.parquet
```

Use a new destination: shell redirection overwrites existing files and a failed request can leave a partial file. Check the command's exit status before reading the download.

For local runner diagnostics inside the executing sandbox, use `tail -n 200 ~/.structify/workflow_runner.log`, or select a node with `grep -F '[NODE_ID/' ~/.structify/workflow_runner.log | tail -n 200`. `structify exec` targets the selected dev sandbox, which may not have executed the published run; use the session commands above for those runs.
