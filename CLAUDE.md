# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a documentation repository focused on AI agent execution strategies with integrated Slack notification capabilities. The primary content is in Japanese and covers 12 different agent execution patterns and strategies.

## Key Files and Structure

- `doc.md` - Main documentation of agent execution strategies (Japanese)
- `slides.html` - Reveal.js presentation of agent execution strategies
- `slack_notify.sh` - Universal Slack notification script for Claude Code integration
- `SLACK_NOTIFICATION_SETUP.md` - Comprehensive setup guide for Slack notifications
- `.env.example` - Environment variable template (copy to `.env` for actual config)
- `.claude/settings.local.json` - Claude Code hooks configuration with Slack integration

## Essential Commands

### Slack Notification Setup
```bash
# Initial setup
cp .env.example .env
# Edit .env to add your SLACK_WEBHOOK_URL

# Make script executable
chmod +x slack_notify.sh

# Test notification
bash slack_notify.sh "Test" "Test message" "success"
```

### Environment Requirements
- Windows/MINGW64 environment
- UTF-8 encoding support for Japanese content
- curl required for Slack notifications
- Bash shell for script execution

## Development Guidelines

### File Encoding
- All files use UTF-8 encoding to support Japanese content
- The `slack_notify.sh` script explicitly sets UTF-8 environment variables

### Security
- Never commit `.env` files (already in .gitignore)
- Slack webhook URLs are sensitive and should remain in `.env` only
- Use `.env.example` as a template for sharing configuration structure

### Claude Code Integration
- Automatic Slack notifications are configured for SessionEnd and Stop events
- MCP server (Serena) is enabled for enhanced functionality
- Hooks are pre-configured in `.claude/settings.local.json`

## Notification Events

The repository is configured to send Slack notifications for:
- **SessionEnd**: When Claude Code session finishes
- **Stop**: When Claude Code task completes

Custom notifications can be sent manually:
```bash
bash slack_notify.sh "EventType" "Custom message" "status"
```

### Viewing Slides

To view the agent execution strategies presentation:
```bash
python -m http.server 8000
# Open browser to http://localhost:8000/slides.html
```

## No Build/Test Requirements

This is a documentation project with no:
- Build processes
- Test suites
- Linting requirements
- Package dependencies
- Compilation steps

## Working with Japanese Content

When editing `doc.md` or other Japanese content:
- Ensure your editor supports UTF-8
- Preserve existing formatting and structure
- Test that Japanese characters display correctly after changes