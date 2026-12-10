#!/data/data/com.termux/files/usr/bin/bash
set -e
MSG="${1:-Trail update $(date +%Y-%m-%d)}"
git add .
git commit -m "$MSG"
git push
echo "✓ Pushed live to GitHub!"
