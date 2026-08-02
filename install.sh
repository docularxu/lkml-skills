#!/bin/sh
# install.sh — symlink every skill in this repo into ~/.claude/skills.
#
# Origin-agnostic: however you got this repo onto the machine (git clone,
# rsync, scp), run this from inside it to finish the install. Idempotent —
# safe to re-run (refreshes the symlinks). POSIX sh; works on Linux + macOS.
#
#   git clone https://github.com/docularxu/kernel-tools.git ~/kernel-tools.git
#   sh ~/kernel-tools.git/install.sh
#
# (No GitHub auth? Copy the repo over instead, then run install.sh:
#   rsync -az <host-that-has-it>:kernel-tools.git/ ~/kernel-tools.git/ )
set -eu

REPO_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SRC="$REPO_DIR/skills"
DEST="$HOME/.claude/skills"

if [ ! -d "$SRC" ]; then
  echo "error: no skills/ dir next to install.sh ($SRC)" >&2
  exit 1
fi

mkdir -p "$DEST"
for d in "$SRC"/*/; do
  [ -d "$d" ] || continue
  name=$(basename "$d")
  target=${d%/}
  ln -sfn "$target" "$DEST/$name"
  echo "linked: $DEST/$name -> $target"
done

# The sashiko skill drives an external binary — warn if the deployment is absent.
if [ -d "$SRC/sashiko" ]; then
  if [ -x "$HOME/sashiko.git/target/release/sashiko" ]; then
    echo "sashiko: binary present"
  else
    echo "WARNING: sashiko binary not built at ~/sashiko.git/target/release/sashiko" >&2
  fi
  [ -f "$HOME/.config/sashiko.toml" ] ||
    echo "WARNING: no ~/.config/sashiko.toml (need provider = \"claude-cli\")" >&2
  command -v claude >/dev/null 2>&1 ||
    echo "WARNING: no 'claude' on \$PATH — sashiko's claude-cli provider needs it." >&2
fi
echo "done. Restart Claude Code to pick up the new skill(s)."
