#!/bin/bash
# Build the Jekyll site locally and publish only the built output to GitHub Pages.
# Put this file in your Jekyll folder and run:  ./deploy.sh

set -euo pipefail

REPO_URL="https://github.com/nicovanhaastrecht/nicovanhaastrecht.github.io.git"
DEPLOY_DIR="$HOME/Sites/deploy"          # separate folder, not inside the Jekyll folder
DOMAIN="nicovanhaastrecht.com"

# 1. Build
JEKYLL_ENV=production bundle exec jekyll build

# 2. Clone the output repository the first time
if [ ! -d "$DEPLOY_DIR/.git" ]; then
  mkdir -p "$(dirname "$DEPLOY_DIR")"
  git clone "$REPO_URL" "$DEPLOY_DIR"
fi

# 3. Copy the built site (removes old files, keeps .git)
rsync -a --delete --exclude '.git' _site/ "$DEPLOY_DIR/"

# 4. Files GitHub Pages needs
cd "$DEPLOY_DIR"
echo "$DOMAIN" > CNAME
touch .nojekyll

# 5. Publish
git add -A
if git diff --cached --quiet; then
  echo "No changes to publish."
else
  git commit -m "Update site $(date '+%Y-%m-%d %H:%M')"
  git push
  echo "Published. It can take a minute or two to appear on https://$DOMAIN"
fi
