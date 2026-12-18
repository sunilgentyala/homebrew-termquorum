#!/usr/bin/env bash
# Point Casks/termquorum.rb at the newest published TermQuorum release,
# pre-releases included. Drafts and tags that are not vX.Y.Z are ignored.
set -euo pipefail

repo="sunilgentyala/termquorum"
cask="Casks/termquorum.rb"

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")"
latest="$(gh api "repos/$repo/releases?per_page=100" \
  --jq '.[] | select(.draft | not) | .tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("v")' |
  sort -V | tail -n 1)"

if [ -z "$current" ] || [ -z "$latest" ]; then
  echo "could not read the cask version or find a release" >&2
  exit 1
fi

# Never move the cask backwards.
if [ "$current" = "$latest" ] || [ "$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -n 1)" = "$current" ]; then
  echo "cask is up to date ($current)"
  exit 0
fi

dmg="TermQuorum_${latest}_aarch64.dmg"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
gh release download "v$latest" --repo "$repo" --dir "$tmp" --pattern "$dmg" --pattern SHA256SUMS.txt

sha="$(sha256sum "$tmp/$dmg" | cut -d ' ' -f 1)"
listed="$(awk -v f="$dmg" '{ sub(/\r$/, ""); n = $2; sub(/^\*/, "", n); if (n == f) print $1 }' "$tmp/SHA256SUMS.txt")"
if [ "$sha" != "$listed" ]; then
  echo "checksum mismatch: downloaded $sha, SHA256SUMS.txt says '$listed'" >&2
  exit 1
fi

sed -i -e "s/^  version \".*\"$/  version \"$latest\"/" -e "s/^  sha256 \".*\"$/  sha256 \"$sha\"/" "$cask"
grep -q "^  version \"$latest\"$" "$cask"
grep -q "^  sha256 \"$sha\"$" "$cask"
echo "updated the cask from $current to $latest"
