# bootstrap

First step to set up one of my machines. On a new machine, run:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/OliverGilan/bootstrap/main/install.sh)"
```

The script installs Homebrew (macOS) or git and curl (Linux), installs mise, logs in to GitHub,
clones my private environment repo and runs its `bootstrap` script.
