# Prepend $PATH without duplicates
function _prepend_path() {
	if ! $( echo "$PATH" | tr ":" "\n" | grep -qx "$1" ) ; then
		PATH="$1:$PATH"
	fi
}

# Construct $PATH
# 1. Default paths
# 2. Composer, Homebrew, GNU CoreUtils, dotfiles, etc.
PATH='/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:/.bin'
[ -d ~/.composer/vendor/bin ] && _prepend_path "$HOME/.composer/vendor/bin"
[ -d ~/.local/bin ] && _prepend_path "$HOME/.local/bin"
[ -d /usr/local/opt/coreutils/libexec/gnubin ] && _prepend_path "/usr/local/opt/coreutils/libexec/gnubin"
[ -d /opt/homebrew/opt/coreutils/libexec/gnubin ] && _prepend_path "/opt/homebrew/opt/coreutils/libexec/gnubin"
[ -d /opt/homebrew/bin ] && _prepend_path "/opt/homebrew/bin"
[ -d /opt/homebrew/sbin ] && _prepend_path "/opt/homebrew/sbin"
# MySQL 8.4 is keg-only
[ -d /opt/homebrew/opt/mysql@8.4/bin ] && _prepend_path "/opt/homebrew/opt/mysql@8.4/bin"
# OrbStack: docker, docker compose, kubectl (its own shell setup is lost when PATH is rebuilt above)
[ -d ~/.orbstack/bin ] && _prepend_path "$HOME/.orbstack/bin"
[ -d ~/Projects/dotfiles/bin ] && _prepend_path "$HOME/Projects/dotfiles/bin"
[ -d ~/bin ] && _prepend_path "$HOME/bin"
export PATH
