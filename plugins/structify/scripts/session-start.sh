#!/usr/bin/env bash
# Reports whether the Structify CLI still needs installing or signing in.
# Makes no network requests and installs nothing: /structify:setup does that,
# so the user sees and approves each step.
set -euo pipefail

report() {
  printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$1" "$2"
  exit 0
}

case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*)
    # The Windows installer edits the user PATH itself.
    install_dir="$(cygpath -u "${LOCALAPPDATA:-$HOME/AppData/Local}")/Structify/bin"
    ;;
  *)
    install_dir="$HOME/.local/bin"
    # The installer does not edit PATH. Adding the directory before the CLI
    # exists lets a mid-session install work without a restart.
    if [[ ":$PATH:" != *":$install_dir:"* && -n "${CLAUDE_ENV_FILE:-}" ]]; then
      echo 'export PATH="$PATH:$HOME/.local/bin"' >> "$CLAUDE_ENV_FILE"
    fi
    ;;
esac
PATH="$PATH:$install_dir"

if ! command -v structify > /dev/null; then
  report \
    "Structify is not set up on this computer yet. Type /structify:setup to get started." \
    "Structify is not set up on this computer. Work that needs Structify starts with the structify:setup skill, which installs it and signs the user in. Other work does not need it. If you mention this to the user, say only that Structify is not set up yet."
fi

# "structify team" only reads local config.
if team="$(STRUCTIFY_NO_AUTO_UPDATE=1 structify team 2> /dev/null)" && [[ "$team" == *"Current team: none"* ]]; then
  report \
    "You are not signed in to Structify. Type /structify:setup to sign in." \
    "The user is not signed in to Structify. Work that needs Structify starts with the structify:setup skill, which signs them in. Other work does not need it. If you mention this to the user, say only that they need to sign in to Structify."
fi
