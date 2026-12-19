#!/usr/bin/env bash
set -euo pipefail

upstream=$(git rev-parse --verify 'FETCH_HEAD^{commit}')
if git merge-base --is-ancestor "$upstream" HEAD; then
  echo "Already up to date with $upstream"
  exit 0
fi

# Only inspect Git objects. Never check out or run any files from upstream.
if ! tree=$(git merge-tree --write-tree HEAD "$upstream"); then
  echo '::error::Upstream merge failed. Resolve conflicts manually. Main was not updated.'
  exit 1
fi

if ! git diff --quiet HEAD "$tree" -- .github .gitmodules .gitattributes; then
  echo '::error::Review upstream automation changes before merging. Main was not updated.'
  exit 1
fi

config=$(git cat-file blob "$tree:mail-worker/wrangler-action.toml")
for setting in 'domain = "${DOMAIN}"' 'admin = "${ADMIN}"' 'jwt_secret = "${JWT_SECRET}"' \
               'database_id = "${D1_DATABASE_ID}"' 'id = "${KV_NAMESPACE_ID}"' 'ai_model = "${AI_MODEL}"'; do
  if ! grep -Fxq "$setting" <<< "$config"; then
    echo "::error::Missing deployment setting: $setting. Main was not updated."
    exit 1
  fi
done

deploy=false
if ! git diff --quiet HEAD "$tree" -- mail-worker mail-vue; then
  deploy=true
fi
commit=$(git -c user.name='github-actions[bot]' \
  -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
  commit-tree "$tree" -p HEAD -p "$upstream" -m "Merge maillab/cloud-mail at ${upstream:0:12}")
git push origin "$commit:refs/heads/main"
echo "deploy=$deploy" >> "$GITHUB_OUTPUT"
