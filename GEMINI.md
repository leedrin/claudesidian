# Claudesidian Project Context

## Project Overview

**Claudesidian** is a starter kit and configuration suite designed to integrate **Claude Code** (Anthropic's CLI tool) with an **Obsidian** knowledge base. It transforms a standard Obsidian vault into an AI-powered "second brain" by providing structured workflows, pre-configured AI agents, and automation scripts.

The project combines the **PARA** knowledge management method (Projects, Areas, Resources, Archive) with AI assistance for research, synthesis, and content creation.

## Architecture & Directory Structure

The repository serves as both the code for the tools and the template for the user's data (vault).

### Knowledge Management (PARA)
*   **`00_Inbox/`**: Landing zone for new notes and captures.
*   **`01_Projects/`**: Active, time-bound initiatives (e.g., "Q4 Marketing Strategy").
*   **`02_Areas/`**: Ongoing responsibilities with no end date (e.g., "Health", "Finances").
*   **`03_Resources/`**: Reference materials and interests (e.g., "AI Research").
*   **`04_Archive/`**: Completed projects and inactive items.

### System & Configuration
*   **`.claude/`**: Core Claude Code configuration.
    *   `config.json`: Main settings.
    *   `commands/`: Markdown files defining custom slash commands (e.g., `/thinking-partner`, `/daily-review`).
    *   `mcp-servers/`: Model Context Protocol servers (e.g., Gemini Vision integration).
    *   `skills/`: Custom skills for the AI.
*   **`.scripts/`**: Utility scripts (Node.js & Shell) for vault maintenance and automation (e.g., scraping, stats).
*   **`05_Attachments/`**: Storage for images, PDFs, and other binary files.
*   **`06_Metadata/`**: Templates and internal documentation.

## Key Features & Workflows

### 1. Claude Code Integration
The system is designed to be interacted with primarily through the `claude` CLI tool within the vault directory.

*   **Setup:** Run `/init-bootstrap` in Claude Code to initialize the environment.
*   **Slash Commands:**
    *   `/thinking-partner`: Collaborative exploration and brainstorming.
    *   `/research-assistant`: Deep dives into topics using vault data.
    *   `/daily-review`: End-of-day reflection and organization.
    *   `/inbox-processor`: Organizes raw notes from the Inbox.
    *   `/upgrade`: Updates the Claudesidian system files.

### 2. Automation Scripts
Managed via `npm`/`pnpm` scripts in `package.json`.

*   **Attachment Management:**
    *   `pnpm attachments:list`: List unprocessed files.
    *   `pnpm attachments:orphans`: Find unreferenced files.
    *   `pnpm attachments:sizes`: Find large files.
*   **Vault Stats:** `pnpm vault:stats`.

### 3. External Integrations (Optional)
*   **Google Gemini Vision:** Enables image/PDF analysis via MCP. Requires `GEMINI_API_KEY`.
*   **Firecrawl:** Web scraping and archiving. Requires `FIRECRAWL_API_KEY`.

## Development & Maintenance

This project contains code (scripts, config) that should be maintained with standard software engineering practices.

### Prerequisites
*   Node.js & pnpm
*   Claude Code CLI
*   (Optional) `yt-dlp` and `jq` for transcript extraction.

### Code Quality
The project enforces linting and formatting for configuration and script files.

*   **Lint:** `pnpm lint` (ESLint + Prettier)
*   **Format:** `pnpm format` (Prettier)

### Contribution Guidelines
*   **Conventions:** Follow existing code styles.
*   **Commits:** Use clear, descriptive commit messages.
*   **Testing:** Test changes to scripts and commands before submitting.
*   **Documentation:** Update `CHANGELOG.md` and relevant docs when adding features.

## Quick Reference
*   **Install:** `git clone ... && cd ... && claude`
*   **Update:** `/upgrade` (inside Claude Code)
*   **License:** MIT
