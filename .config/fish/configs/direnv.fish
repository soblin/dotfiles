set -x EDITOR (which emacs)
direnv hook fish | source
# NOTE: the fish hook runs only after a command (fish_postexec), so a shell that
# starts inside an .envrc directory (e.g. a pane restored by tmux-resurrect)
# does not load it until the first command. Load it once at startup.
if status is-interactive
    __direnv_export_eval
end
