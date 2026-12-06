#!/bin/bash
# First step on a new machine. Run it in Terminal with:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/OliverGilan/bootstrap/main/install.sh)"
#
# It installs the tools needed to get the private environment repo, clones it, and runs its bootstrap.
# Each step skips work that is already done, so you can run it again.
set -euo pipefail

dir="$HOME/Development/environment"
mise="$HOME/.local/bin/mise"

step() { printf '\n==> %s\n' "$*"; }

cat <<'EOF'
Setting up this machine. You need:
  - your iPhone, with 1Password and GitHub access
  - your Mac password (the one you use to log in)
  - about 25 minutes. You are needed at the start and at the end; most of the middle runs by itself.
When the script asks for your Mac password, nothing shows while you type. That is normal.
EOF

case "$(uname -s)" in
  Darwin)
    step "Homebrew (also installs the Xcode Command Line Tools)"
    if [ -x /opt/homebrew/bin/brew ]; then
      echo "already installed"
    else
      echo "Homebrew asks you to press Return, then for your Mac password."
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    eval "$(/opt/homebrew/bin/brew shellenv)"
    ;;
  Linux)
    step "git and curl"
    sudo apt-get update -qq
    sudo apt-get install -y -qq git curl
    ;;
  *)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

step "mise"
if [ -x "$mise" ]; then
  echo "already installed"
else
  curl -fsSL https://mise.run | sh
fi

gh() { "$mise" exec github-cli -- gh "$@"; }

step "GitHub login"
if gh auth status --hostname github.com >/dev/null 2>&1; then
  echo "already logged in"
else
  cat <<'EOF'
GitHub CLI shows a one-time code and asks you to press Enter.
  1. Press Enter. A browser opens at github.com/login/device. You can also open that page on your iPhone.
  2. Type the code, then click 'Authorize GitHub CLI'.
  3. If it asks 'Authenticate Git with your GitHub credentials?', answer Y.
EOF
  gh auth login --hostname github.com --git-protocol https --web
fi

step "environment repo"
if [ -d "$dir/.jj" ]; then
  echo "already at $dir"
elif [ -d "$dir" ]; then
  # A plain git clone from an earlier run that stopped early: get the newest version.
  if [ -z "$(git -C "$dir" status --porcelain)" ]; then
    git -C "$dir" pull --ff-only
  else
    echo "$dir has local changes. Leaving it as it is."
  fi
else
  mkdir -p "$(dirname "$dir")"
  gh repo clone OliverGilan/environment "$dir"
fi

exec "$dir/bootstrap"
