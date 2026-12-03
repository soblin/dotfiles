# ~/.zprofile: executed by zsh for login shells (macOS)
# NOTE: set PATH here, not in ~/.zshenv, because /etc/zprofile runs
# path_helper after ~/.zshenv and moves the system directories to the front

# set PATH for Homebrew on Apple silicon macOS
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# set PATH for the Docker Desktop CLI tools (docker-credential-desktop etc.)
if [ -d "$HOME/.docker/bin" ]; then
    PATH="$PATH:$HOME/.docker/bin"
fi

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/.local/bin" ]; then
    PATH="$HOME/.local/bin:$PATH"
fi
