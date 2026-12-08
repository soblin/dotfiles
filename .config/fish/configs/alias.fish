function psgrep
    ps aux | grep $argv[1] | grep -v grep
end

# NOTE: macOS has pbcopy, so define it only on Linux
if test (uname) = Linux
    function pbcopy
        set temp_file $(mktemp)
        tmux save-buffer $temp_file
        xsel -i -b <$temp_file
        rm -rf $temp_file
    end
end

function e
    # NOTE: --alternate-editor='' starts a daemon only when none is running
    emacsclient -nw --alternate-editor='' $argv
end

function egui # // cspell:disable-line
    # NOTE: --alternate-editor='' starts a daemon only when none is running
    emacsclient --create-frame --alternate-editor='' $argv &
end

function kill-emacs
    emacsclient -e "(kill-emacs)"
end

function del
    if test (uname) = Darwin
        mv $argv ~/.Trash
    else
        mv $argv ~/.local/share/Trash/files
    end
end

function update
    if test (uname) = Darwin
        brew update
        brew upgrade
        brew cleanup
    else
        sudo apt update
        sudo apt upgrade
        sudo apt dist-upgrade
        sudo apt autoremove
        sudo apt clean
    end
end

function apt-unlock
    sudo rm /var/lib/dpkg/lock
    sudo rm /var/lib/dpkg/lock-frontend
    sudo rm -rf /var/lib/apt/lists/lock
end

# NOTE: macOS has no CLI to disable the built-in trackpad
function _set-touchpad
    if test (uname) = Darwin
        echo "touchpad: not supported on macOS"
    else
        gsettings set org.gnome.desktop.peripherals.touchpad send-events $argv[1]
    end
end

function padon
    _set-touchpad enabled
end

function padoff
    _set-touchpad disabled
end

function git-time
    set current_time $(LANG=C date)
    set commit "$argv ($current_time)"
    git commit -m "$commit"
end
