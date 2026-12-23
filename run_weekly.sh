#!/bin/zsh
# Weekly review update — fetch + classify + push
cd /Users/daniela.herreno/Developer/app-review-intel

echo "=== $(date) === Starting weekly review update ==="

# Step 1: Fetch new reviews (commits locally)
/usr/bin/python3 fetch_reviews.py

# Step 2: Classify any unclassified reviews
/Users/daniela.herreno/.local/bin/claude -p "run /update-reviews" \
  --allowedTools "Bash,Read,Edit,Write" \
  --dangerously-skip-permissions

# Step 3: Push (reads token from keychain so this file is safe to commit)
TOKEN=$(security find-generic-password -a "daniherreno-huge" -s "app-review-intel-push" -w 2>/dev/null)
if [ -n "$TOKEN" ]; then
  git push https://daniherreno-huge:${TOKEN}@github.com/daniherreno-huge/app-review-intel.git main
  echo "  Pushed to GitHub."
else
  echo "  WARNING: Could not retrieve push token from keychain."
fi

echo "=== $(date) === Done ==="
