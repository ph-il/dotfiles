# Prepend $PATH without duplicates
function _prepend_path() {
	if ! $( echo "$PATH" | tr ":" "\n" | grep -qx "$1" ) ; then
		PATH="$1:$PATH"
	fi
}

# Construct $PATH
# 1. Default paths
# 2. ./node_modules/.bin - shorcut to run locally installed Node bins
# 3. Custom bin folder for n, Ruby, CoreUtils, dotfiles, etc.
PATH='/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:/.bin'
[ -d ./node_modules ] && _prepend_path "./node_modules"
[ -d /usr/local/opt/ruby/bin ] && _prepend_path "/usr/local/opt/ruby/bin"
[ -d ~/.yarn/bin ] && _prepend_path "$HOME/.yarn/bin"
[ -d ~/.config/yarn/global/node_modules/.bin ] && _prepend_path "$HOME/.config/yarn/global/node_modules/.bin"
[ -d ~/.rbenv/bin ] && _prepend_path "$HOME/.rbenv/bin"
[ -d ~/.composer/vendor/bin ] && _prepend_path "$HOME/.composer/vendor/bin"
[ -d ~/.local/bin ] && _prepend_path "$HOME/.local/bin"
[ -d /usr/local/opt/coreutils/libexec/gnubin ] && _prepend_path "/usr/local/opt/coreutils/libexec/gnubin"
[ -d /opt/homebrew/opt/coreutils/libexec/gnubin ] && _prepend_path "/opt/homebrew/opt/coreutils/libexec/gnubin"
[ -d /opt/homebrew/bin ] && _prepend_path "/opt/homebrew/bin"
[ -d /opt/homebrew/sbin ] && _prepend_path "/opt/homebrew/sbin"
[ -d ~/Projects/dotfiles/bin ] && _prepend_path "$HOME/Projects/dotfiles/bin"
[ -d ~/bin ] && _prepend_path "$HOME/bin"
export PATH
