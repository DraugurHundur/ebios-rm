#!/usr/bin/env bash
# Clones the same content from a SHA-1 and a SHA-256 repository. Expected: both work.
# Usage: PHARO=/path/to/pharo reproduire.sh /path/to/Pharo.image     Needs: git 2.29 or later.
set -eu
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
for f in sha1 sha256; do
  git init -q --object-format=$f -b main "$T/$f"; echo hello > "$T/$f/a.txt"; git -C "$T/$f" add a.txt
  git -C "$T/$f" -c user.name=test -c user.email=test@example.invalid commit -q -m test
  echo "$f: $("$PHARO" --headless "$1" eval "[ IceGitLibGitClone new url: 'file://$T/$f'; location: '$T/clone-$f' asFileReference; execute. 'OK' ] on: Error do: [ :e | 'BUG ', e messageText ]" 2>/dev/null | tail -1)"
done
