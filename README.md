# OpenClaw Workspace - ionosopenclaw

This repository contains the workspace and memory files for an OpenClaw AI assistant.

## Contents

- **Memory files**: Daily memory logs and long-term memory
- **Configuration**: Agent identity, user information, and preferences
- **Projects**: Current work and projects (like the Happy Hours website)
- **Scripts**: Automation and utility scripts

## Structure

```
├── AGENTS.md              # Workspace instructions and guidelines
├── SOUL.md                # Agent personality and behavior
├── USER.md                # User information and preferences
├── IDENTITY.md            # Agent identity
├── HEARTBEAT.md           # Periodic check tasks
├── TOOLS.md               # Local tool configurations
├── MEMORY.md              # Long-term curated memory
├── memory/                # Daily memory files (YYYY-MM-DD.md)
├── deploy_package/        # Project files (e.g., Happy Hours website)
└── *.sh                   # Automation scripts
```

## Projects

### Happy Hours Website
A Flask-based website for finding happy hour deals in various cities.

- **Frontend**: HTML, CSS, JavaScript with Leaflet maps
- **Backend**: Flask API serving JSON data
- **Features**: Business listings, city filters, map integration, search

## Setup

### 1. Initial GitHub Configuration
```bash
./setup_github.sh
```

### 2. Automatic Memory Sync
Run the sync script manually or set up a cron job:

```bash
# Manual sync
./github_sync.sh

# Cron job (runs every hour)
0 * * * * /root/.openclaw/workspace-bot1/github_sync.sh
```

## Memory System

The memory system consists of:

1. **Daily Memory (`memory/YYYY-MM-DD.md`)**: Raw logs of daily activities
2. **Long-term Memory (`MEMORY.md`)**: Curated memories and important information
3. **Agent Memory (`AGENTS.md`, `SOUL.md`, etc.)**: Configuration and identity

## Automation

- `github_sync.sh`: Automatically commits and pushes memory changes to GitHub
- `setup_github.sh`: Interactive script to configure GitHub repository
- Cron jobs can be set up for regular backups

## Notes

- This repository is automatically updated with memory changes
- Sensitive information should not be committed (check `.gitignore`)
- The memory system helps maintain continuity across sessions

## License

This workspace is for personal use. Projects within may have their own licenses.