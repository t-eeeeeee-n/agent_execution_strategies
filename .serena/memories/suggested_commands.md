# Suggested Commands

## Slack Notification Commands

### Setup Commands
```bash
# Copy environment template and configure
cp .env.example .env
# Edit .env file to add your Slack webhook URL

# Make script executable
chmod +x slack_notify.sh
```

### Testing Commands
```bash
# Test basic notification
./slack_notify.sh

# Test custom notification
./slack_notify.sh "SessionEnd" "Test notification" "success"

# Show help
./slack_notify.sh --help

# Check environment variables
echo $SLACK_WEBHOOK_URL
```

### Git Commands (Standard)
```bash
# Basic git operations
git status
git add .
git commit -m "commit message"
git push
```

## Windows Specific Commands
Since this project runs on Windows/MINGW64:
- Use standard bash commands through MINGW64
- File paths use Windows format (C:\workspace\...)
- UTF-8 encoding is explicitly handled in scripts

## No Build/Test/Lint Commands
This project is documentation-focused and does not have:
- Build processes
- Test suites  
- Linting tools
- Package managers (no package.json, requirements.txt, etc.)