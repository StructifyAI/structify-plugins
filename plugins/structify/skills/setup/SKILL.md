---
name: setup
description: Set up Structify on this computer and sign in. Use when the structify command is missing, when Structify reports no saved key or rejected authentication, or when the user asks to set up, connect, sign in to, or switch teams in Structify.
---

# Set up Structify

Run the commands yourself. The user only approves the install, approves the sign-in in their browser, and picks a team if they have several. Skip any step that is already done.

## What to say to the user

Assume the user is not technical. These steps are notes for you, so do not repeat their wording. Say what is happening for the user and what they need to do, in one or two short sentences, and nothing about how it works.

- Do not mention the CLI, commands, the terminal, packages, PATH, API keys, tokens, IDs, exit codes, or this skill. Call all of it "Structify". This also covers the short description shown with each command you run: "Set up Structify", not "Install the Structify CLI".
- Call a Structify project an "application". Show teams by name, never by ID.
- Do not paste command output or error text. Say what went wrong and what to do next.
- Be open that you are installing something: "I'll install Structify on this computer."
- If the user asks how it works, or is clearly technical, answer in their terms.

For example:

- Signed out: "Structify is installed. You just need to sign in."
- Waiting: "I've opened the Structify sign-in page in your browser. Sign in and click **Yes**, and I'll carry on from there. If it didn't open, use [this link](URL)."
- Several teams: "Which team do you want to use: Acme or Globex?" Then: "The sign-in page will open once more. Click **Yes** again to finish."
- Done: "You're signed in to Structify as part of Acme. You have 3 applications, including Sales Reporting. What would you like to do?"

## 1. Check

```bash
structify --version && structify status
```

- `Authentication: authenticated`: setup is done unless the user wants another team. Go to step 4, or to step 3 to switch teams.
- Command not found: go to step 2.
- `not checked` or `rejected (API key)`: go to step 3. If `STRUCTIFY_API_KEY` is set, the CLI uses it instead of the saved login outside a checkout, so a rejected one has to be replaced or unset by the user; signing in does not override it.
- `not verified`: Structify could not be reached. Check the connection first; signing in again does not help.

## 2. Install

On macOS Apple Silicon, or Linux x86-64 or ARM64 with glibc and OpenSSL 3:

```bash
f=$(mktemp) &&
  curl -fsSL https://structifyclireleases.blob.core.windows.net/prod/install.sh -o "$f" &&
  bash "$f" &&
  rm -f "$f"
```

The installer verifies the download's checksum and writes to `~/.local/bin`. If `structify` is still not found, call it as `~/.local/bin/structify` for this session and offer to add that directory to the user's shell profile.

On Windows x86-64, in PowerShell:

```powershell
$f = Join-Path $env:TEMP "structify-install.ps1"
Invoke-WebRequest https://structifyclireleases.blob.core.windows.net/prod/install.ps1 -OutFile $f
powershell -ExecutionPolicy Bypass -File $f
Remove-Item $f
```

It updates the user PATH for new sessions. In this one, call `$env:LOCALAPPDATA\Structify\bin\structify.exe`.

Intel Macs and Alpine Linux are not supported; tell the user that Structify does not work on this computer yet, and stop. If a sandbox blocks the download, the environment must allow `structifyclireleases.blob.core.windows.net`, `api.structify.ai` and `login.structify.ai`. In the Claude app that is **Settings → Capabilities → Allow network egress**, or **Organization settings → Capabilities** on Team and Enterprise.

## 3. Sign in

At the user's own computer, this opens the sign-in page in their browser:

```bash
structify login
```

In the Claude app, a cloud or SSH session, or anywhere else without the user's browser, use `structify login --no-browser`. It only prints the link, which works on any device.

Add `--team TEAM_ID` if the team is known. The command waits until the user approves, so start it in the background. Within a few seconds its output has a sign-in link. Send it to the user as in the example above. If the output also has a one-time code, give them the code to enter on that page. When the command exits:

- `CLI team: ...`: signed in.
- `Pass --team TEAM_ID ...`: the account has several teams, and nothing was saved. Ask the user which of the listed ones to use, then run login again with that team's ID in `--team TEAM_ID`. It needs one more approval.
- The link or code expired: run it again and send the new one.
- `Could not open a browser`: if the command stopped, run it again with `--no-browser`.
- `Sign-up is disabled` or `User has no memberships`: this email has no Structify team. Accounts are by invitation. If the user has an invitation email, they accept it first; otherwise they ask a team owner to invite them, or sign in with the email that was invited. Then run login again.
- `does not accept CLI logins`: this deployment has no browser sign-in. The user needs help from whoever manages Structify at their company, who has to set `STRUCTIFY_API_KEY` in the environment.

If the shell has no background mode, redirect the output to a file, start the command with `nohup ... &`, and read the file.

Never ask the user to paste an API key or password into the chat. In a cloud session the saved login is lost with the machine, so suggest setting `STRUCTIFY_API_KEY` in the environment's settings if they will use Structify there again.

## 4. Confirm

```bash
structify status && structify team && structify team list && structify project list --json
```

Tell the user which team they are signed in to and name a few of their applications. If they asked for something else before setup, carry on with it.
