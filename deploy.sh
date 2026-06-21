#!/bin/bash
set -e

REPO="a-private-chronicle"

if [ -z "$GITHUB_TOKEN" ]; then
  echo "Error: GITHUB_TOKEN is not set."
  echo "Run: export GITHUB_TOKEN=your_token_here"
  exit 1
fi

echo "→ Checking GitHub user..."
USER=$(curl -s -H "Authorization: Bearer $GITHUB_TOKEN" \
  https://api.github.com/user | python3 -c \
  "import sys,json; d=json.load(sys.stdin); print(d.get('login',''))" 2>/dev/null)

if [ -z "$USER" ]; then
  echo "Error: Could not authenticate with GitHub. Check your token."
  exit 1
fi
echo "  Authenticated as: $USER"

echo "→ Creating repo $USER/$REPO..."
curl -s -X POST -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user/repos \
  -d "{\"name\":\"$REPO\",\"description\":\"a private chronicle\",\"private\":false}" > /dev/null 2>&1

echo "→ Initializing git and pushing..."
cd "$(dirname "$0")"
git init 2>/dev/null
git config user.email "chronicle@local"
git config user.name "chronicle"
git remote add origin "https://x-access-token:$GITHUB_TOKEN@github.com/$USER/$REPO.git" 2>/dev/null
git branch -M main
git add -A
git commit -m "init: a private chronicle" 2>/dev/null
git push -u origin main 2>&1

echo "→ Enabling GitHub Pages..."
curl -s -X POST -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  "https://api.github.com/repos/$USER/$REPO/pages" \
  -d "{\"source\":{\"branch\":\"main\",\"path\":\"/\"}}" > /dev/null 2>&1

echo ""
echo "✔ Done! Your site will be live at:"
echo "  https://$USER.github.io/$REPO"
echo ""
echo "  (It may take 1–2 minutes to appear)"
