#!/bin/bash

# Force UTF-8 encoding for Windows environments
export LC_ALL=C.UTF-8
export LANG=C.UTF-8

# Universal Slack notification script for Claude Code
# Usage: ./slack_notify.sh [event_type] [message] [status]
#
# Environment variables:
#   SLACK_WEBHOOK_URL - Your Slack webhook URL (required)
#   CLAUDE_PROJECT_NAME - Override project name detection
#
# Examples:
#   ./slack_notify.sh
#   ./slack_notify.sh "Task completed successfully"
#   ./slack_notify.sh "SessionEnd" "Development session finished" "success"

# Load environment variables from .env file if it exists
load_env_file() {
    # Get the directory where this script is located
    local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    local env_file="$script_dir/.env"
    if [ -f "$env_file" ]; then
        echo "Loading environment variables from $env_file"
        # Export variables from .env file, ignoring comments and empty lines
        export $(grep -v '^#' "$env_file" | grep -v '^$' | xargs)
    fi
}

# Load .env file first
load_env_file

# Configuration
SLACK_WEBHOOK_URL="${SLACK_WEBHOOK_URL:-}"
EVENT_TYPE="${1:-TaskCompleted}"
MESSAGE="${2:-Claude Code task completed}"
STATUS="${3:-success}"
PROJECT_NAME="${CLAUDE_PROJECT_NAME:-$(basename $(pwd))}"

# Status colors
case "$STATUS" in
    "success"|"completed"|"good") COLOR="good" ;;
    "warning"|"pending") COLOR="warning" ;;
    "error"|"failed"|"danger") COLOR="danger" ;;
    *) COLOR="good" ;;
esac

# Event type emojis
case "$EVENT_TYPE" in
    "SessionStart") EMOJI="🚀" ;;
    "SessionEnd") EMOJI="✅" ;;
    "TaskCompleted") EMOJI="🎯" ;;
    "Error") EMOJI="❌" ;;
    "Warning") EMOJI="⚠️" ;;
    *) EMOJI="🤖" ;;
esac

# Function to escape JSON strings and handle UTF-8
escape_json() {
    # For Windows environments, use a simpler approach
    echo "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/\t/\\t/g; s/\r/\\r/g; s/\n/\\n/g'
}

# Function to send notification to Slack
send_slack_notification() {
    if [ -z "$SLACK_WEBHOOK_URL" ]; then
        echo "Error: SLACK_WEBHOOK_URL environment variable not set"
        echo "Please set your Slack webhook URL in one of the following ways:"
        echo "1. Create a .env file with: SLACK_WEBHOOK_URL=https://hooks.slack.com/services/YOUR/WEBHOOK/URL"
        echo "2. Set environment variable: export SLACK_WEBHOOK_URL='https://hooks.slack.com/services/YOUR/WEBHOOK/URL'"
        return 1
    fi

    # Check if curl is available
    if ! command -v curl &> /dev/null; then
        echo "Error: curl is not installed or not available in PATH"
        return 1
    fi

    # Get current working directory for context
    CURRENT_DIR=$(pwd)

    # Escape variables for JSON
    ESCAPED_MESSAGE=$(escape_json "$MESSAGE")
    ESCAPED_PROJECT=$(escape_json "$PROJECT_NAME")
    ESCAPED_DIR=$(escape_json "$CURRENT_DIR")
    ESCAPED_EVENT=$(escape_json "$EVENT_TYPE")
    ESCAPED_STATUS=$(escape_json "$STATUS")

    # Create JSON payload with proper escaping
    PAYLOAD=$(cat <<EOF
{
    "text": "$EMOJI Claude Code Notification",
    "attachments": [
        {
            "color": "$COLOR",
            "fields": [
                {
                    "title": "Event",
                    "value": "$ESCAPED_EVENT",
                    "short": true
                },
                {
                    "title": "Status",
                    "value": "$ESCAPED_STATUS",
                    "short": true
                },
                {
                    "title": "Message",
                    "value": "$ESCAPED_MESSAGE",
                    "short": false
                },
                {
                    "title": "Project",
                    "value": "$ESCAPED_PROJECT",
                    "short": true
                },
                {
                    "title": "Directory",
                    "value": "$ESCAPED_DIR",
                    "short": true
                },
                {
                    "title": "Timestamp",
                    "value": "$(date '+%Y-%m-%d %H:%M:%S')",
                    "short": false
                }
            ]
        }
    ]
}
EOF
)

    # Send notification using curl with UTF-8 encoding
    # Use printf to ensure proper UTF-8 encoding
    printf '%s' "$PAYLOAD" | curl -s -X POST \
        -H 'Content-type: application/json; charset=utf-8' \
        --data-binary @- \
        "$SLACK_WEBHOOK_URL"

    local curl_exit_code=$?

    if [ $curl_exit_code -eq 0 ]; then
        echo "✅ Slack notification sent successfully"
        return 0
    else
        echo "❌ Failed to send Slack notification (curl exit code: $curl_exit_code)"
        return 1
    fi
}

# Help function
show_help() {
    echo "Universal Slack Notification Script for Claude Code"
    echo ""
    echo "Usage: $0 [event_type] [message] [status]"
    echo ""
    echo "Arguments:"
    echo "  event_type    Event type (default: TaskCompleted)"
    echo "  message       Notification message (default: 'Claude Code task completed')"
    echo "  status        Status level: success, warning, error (default: success)"
    echo ""
    echo "Environment Variables:"
    echo "  SLACK_WEBHOOK_URL     Your Slack webhook URL (required, can be set in .env file)"
    echo "  CLAUDE_PROJECT_NAME   Override project name detection"
    echo ""
    echo "Configuration:"
    echo "  Create a .env file in the same directory with:"
    echo "    SLACK_WEBHOOK_URL=https://hooks.slack.com/services/YOUR/WEBHOOK/URL"
    echo "    CLAUDE_PROJECT_NAME=your-project-name  # optional"
    echo ""
    echo "Examples:"
    echo "  $0"
    echo "  $0 'Task completed successfully'"
    echo "  $0 'SessionEnd' 'Development session finished' 'success'"
    echo ""
}

# Main execution
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
    show_help
    exit 0
fi

send_slack_notification