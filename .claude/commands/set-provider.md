---
allowed-tools: [Read, Write, Bash]
description: Switch the active AI provider (claude, gemini, etc.)
argument-hint: (provider name — omit to list available providers)
---

# Set Provider

Switches the active AI CLI provider used by the `claudesidian` command.
The active provider is stored in `.claude/ai_provider.json`.

## Behavior

- **No argument** (`/set-provider`): Display the current provider and list all
  configured providers with their CLI names. Do not modify anything.
- **With argument** (`/set-provider gemini`): Validate and switch to that
  provider (see steps below).

## Switch Steps

1. Read `.claude/ai_provider.json`.
2. Confirm `$ARGUMENTS` matches a key in the `providers` map. If it does not,
   show the available provider names and stop.
3. Run `command -v <cli>` via Bash to verify the target provider's CLI tool is
   installed on the system. If missing, show an error with the provider name and
   CLI command, and stop — do not switch.
4. Write `.claude/ai_provider.json` back with only `active_provider` changed to
   the new value. All other fields must remain exactly as they are.
5. Print a confirmation: previous provider → new provider, and which CLI will
   now launch.
