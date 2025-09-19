# Task Completion Checklist

## For Documentation Changes
- [ ] Review markdown formatting and Japanese text rendering
- [ ] Ensure UTF-8 encoding is preserved
- [ ] Test Slack notifications if configuration was modified

## For Slack Notification Changes
- [ ] Test the notification script: `./slack_notify.sh "Test" "Test message" "success"`
- [ ] Verify environment variables are properly set
- [ ] Check that webhook URL is valid and not exposed in commits

## General
- [ ] Review changes for any sensitive information (webhook URLs, etc.)
- [ ] Ensure `.env` file is not committed (should be in .gitignore)
- [ ] Verify all files maintain proper encoding for Japanese content

## No Standard Development Tasks Required
This project does not require:
- Running tests
- Building/compiling
- Linting
- Dependency installation