---
name: structify
description: Use the Structify CLI for project workflows, generated API operations, and external services accessed through Structify connectors.
---

# Structify CLI and API usage

## What to say to the user

Assume the user is not technical. This file is reference for you, so do not repeat its wording. Describe results and next steps in terms of their applications, pipelines, interfaces, data and teams. Do not mention the CLI, the API, commands, checkouts, flags, IDs, keys or tokens, also not in the short description shown with each command, and do not paste raw output. Call a Structify project an "application". If the user asks how something works, or is clearly technical, answer in their terms.

## Commands

Use native commands for project source, development, and runs. Use `structify api RESOURCE OPERATION --help` for account operations and exact request flags. Check `structify --version` if a command is missing. Generated commands support `--format json`, JMESPath `--query`, and `--format raw` for unmodified response bytes. `--dry-run` checks request construction without calling the API.

## Install or update

If the `structify:setup` skill is available, use it to install the CLI and sign the user in. Otherwise follow this section and the next.

On macOS Apple Silicon or Linux x86-64/ARM64 with glibc and OpenSSL 3:

```bash
f=$(mktemp) &&
  curl -fsSL https://structifyclireleases.blob.core.windows.net/prod/install.sh -o "$f" &&
  bash "$f" --help &&
  bash "$f" &&
  rm -f "$f"
```

Ensure `~/.local/bin` is on PATH. On Windows x86-64, download [install.ps1](https://structifyclireleases.blob.core.windows.net/prod/install.ps1), inspect it, and run `powershell -ExecutionPolicy Bypass -File .\install.ps1`; it updates the user PATH. Use `structify update --check` on a standalone installation. The release channel does not select the API origin.

### Claude app sandbox

If network restrictions block installation, ask the user to enable **Allow network egress** under **Settings → Capabilities**. For Team or Enterprise, have an organization owner choose **Allow network egress to package managers and specific domains** under **Organization settings → Capabilities** and add:

- `structifyclireleases.blob.core.windows.net` — installer and downloads
- `api.structify.ai` — production API

Retry installation in the sandbox and use the noninteractive sign-in below. If it still cannot install or run the CLI, use Claude Code with Structify installed and signed in locally.

## Authentication and API origin

- Run `structify login`. It opens a page in the user's browser where they sign in, choose a team and approve, and it prints the same link with a short code. It waits for approval, so run it in the background and send the user both the link and the code; they approve only if the page shows the same code. In the Claude app, a cloud or SSH session, or anywhere else without the user's browser, use `structify login --no-browser`, which only prints the link and code. If the team ID is known, `--team TEAM_ID` chooses it on the page in advance. The link works for 10 minutes. The CLI receives a key for the chosen team only; to use another team, run login again. Gov deployments do not offer browser login.
- Outside a checkout, configure an existing `STRUCTIFY_API_KEY` for its API origin or use the selected team's saved key. `structify team set TEAM_ID` saves a supplied key or switches to one already saved; issuing a key via `team set` (`--new-key` or no usable key) requires `STRUCTIFY_SESSION_TOKEN`, not an API key. Keep credentials out of transcripts and project files.
- Native commands use `--api-url`; generated `structify api` commands use `--base-url`. Outside a checkout both honor `STRUCTIFY_API_URL` and default to production. Inside a checkout both use the owning team's origin and saved key, not the global selection; an explicit origin must match. Use a separate checkout for another origin and `structify status` to verify authentication.

## External services through connectors

Find the connector and check its description, execution contract, and configured authentication before asking for credentials. Use `structify connector find` / `show` for synced docs in a checkout, or search account metadata directly:

```bash
structify api connectors list --search SERVICE --format json \
  --query '[].{id:id,name:name,description:description,secret_names:secrets[].secret_name}'
```

Resolve the connector ID live and use `--limit` / `--offset` to page when needed. `connectors get` masks secret values for callers outside the Structify sandbox. Do not print secret-bearing responses or ask the user to paste connector secrets.

## Project workflows

- Before cloning a team or creating a project, save a key for that team with `structify login` or, if using `STRUCTIFY_API_KEY`, `structify team set TEAM_ID`. Run `structify team clone TEAM [DIRECTORY]`, then inside the team checkout use `structify project list --json` and `structify clone "Exact Project Name" [DIRECTORY]`. The native list does not include remote IDs; use `structify api projects list --format json` when you need them. Keep each team in a separate checkout and re-clone standalone or older-format checkouts.
- Run project commands inside `projects/<project>/`. Clone and pull install authoring skills under `.agents/skills/`; read the relevant pipeline, interface, or database skill before editing. `structify pull` stops on local changes; `--force` discards them. For schema changes use `structify db migrate` and follow the database skill.
- Use `structify dev --once --interface SLUG` to upload local edits and get a preview URL. Plain `dev` keeps watching. `structify exec` and `structify screenshot` target the selected dev sandbox, not a published run; `exec` does not upload edits. Run `dev --once` before checking changed source.
- `structify publish RESOURCE` updates live source and runs the project's `.structify/hooks/pre-publish RESOURCE` first. A local interface directory alone does not create a remote interface.

## Run and inspect pipelines

- From the project checkout, run `structify run pipelines/SLUG --params '{"limit":10}' --wait`. It runs a snapshot of local source without publishing and skips sensitive steps and their downstream steps unless `--sensitive` is set. Inspect the pipeline before enabling those steps. Without `--wait` it returns a session ID; interrupting or timing out the wait does not cancel the run. Check history before retrying an ambiguous launch failure.
- Use `structify runs list SLUG --all --json` for draft and published runs, including previous schedules. Without `--all`, it only lists the current published schedule's runs. Debug the exact workflow session ID, not a chat or schedule ID or whichever run is latest.
- Use `structify runs inspect RUN_ID --json` for status, errors and the run's whole log, or add `--node NODE_ID --rows 5` for one node's output preview. Use node IDs when a function name appears more than once. `structify runs download RUN_ID --node NODE_ID --output result.parquet` downloads complete output to a new file. A successful run can have no JSON output; node output is Parquet, not a log.
- For the raw result or DAG, use `structify api sessions result` or `get_dag` with `--session-id`. For the log alone use `structify api sessions get_log --session-id RUN_ID`: everything the run's nodes printed, oldest first, each line as `TIME [node] text` or `TIME [node stderr] text`. A cached node did not run, so it printed nothing. A log nobody reads for 60 days is deleted, and the answer then says it is no longer stored. Check node status and errors too.
- In a Structify sandbox, the log is also a file: `/root/parquet_caches/SLUG/log.txt` for a pipeline's latest run, beside its nodes' outputs, and `/root/project/outputs/SLUG/UNPREFIXED_RUN_UUID/log.txt` for an older run of a pipeline whose outputs are mounted. Reading a log does not require publishing or rerunning.
