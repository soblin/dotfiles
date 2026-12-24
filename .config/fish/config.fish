set -U theme_display_date no
set -U theme_display_cmd_duration no
set -g theme_display_hostname no
set -g theme_display_user no

# NOTE: ~/.profile is linked only on Linux. ~/.bashrc is not sourced because
# it returns early in the non-interactive bash that bass runs. bass turns the
# aliases in ~/.bash_aliases into fish aliases.
for file in ~/.profile ~/.bash_aliases
    if test -f $file
        bass source $file
    end
end
# NOTE: dircolors is GNU coreutils, which macOS lacks
if type -q dircolors
    eval (dircolors -c ~/.dircolors)
end

# NOTE: /etc/paths.d/homebrew puts /opt/homebrew/bin after /usr/bin, so
# /usr/bin/git wins over the Homebrew git. shellenv moves it to the front.
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv fish | source
end

set -g -x PATH /usr/local/bin $PATH
set -g -x PATH ~/.local/bin $PATH

# NOTE: Docker Desktop installs its CLI tools here on macOS
if test (uname) = Darwin; and test -d ~/.docker/bin
    set -g -x PATH $PATH ~/.docker/bin
end

# https://gist.github.com/dfrommi/453f4e2c6635d2965802ac84b88519f5
for file in (find $HOME/.config/fish/configs/ -path "*.fish" -type f -mindepth 1 -maxdepth 1 2> /dev/null)
    builtin source $file 2>/dev/null
end
