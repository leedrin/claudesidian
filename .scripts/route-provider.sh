#!/bin/bash
# AI Provider router — dispatches to the CLI tool configured as active_provider
# in .claude/ai_provider.json. Called by the claudesidian alias after cd'ing
# into the vault root.
#
# Backward compatible: if ai_provider.json is missing, falls back to claude.

CONFIG=".claude/ai_provider.json"

if [ ! -f "$CONFIG" ]; then
  claude --resume 2>/dev/null || claude
  exit $?
fi

# Parse config with node (the project already requires Node.js).
# Outputs: provider_name<TAB>cli_command<TAB>resume_flag
PARSED=$(node -e "
const config = JSON.parse(require('fs').readFileSync('.claude/ai_provider.json', 'utf8'));
const active = config.active_provider;
const provider = config.providers[active];
if (!provider) {
  process.stderr.write('Error: provider ' + active + ' is not defined in ai_provider.json\n');
  process.exit(1);
}
if (!provider.cli) {
  process.stderr.write('Error: provider ' + active + ' is missing the cli field\n');
  process.exit(1);
}
console.log([active, provider.cli, provider.resume_flag || ''].join('\t'));
") || exit 1

IFS=$'\t' read -r PROVIDER CLI RESUME_FLAG <<< "$PARSED"

# Verify the CLI tool is installed
if ! command -v "$CLI" &>/dev/null; then
  echo "Error: '$CLI' (provider: $PROVIDER) is not installed."
  echo "  Install $CLI, or switch with: /set-provider claude"
  exit 1
fi

# Launch: try resume if the provider supports it, then fall back to fresh session
if [ -n "$RESUME_FLAG" ]; then
  if $CLI $RESUME_FLAG 2>/dev/null; then
    exit 0
  fi
fi
exec $CLI
