#!/usr/bin/env zsh

# Sets up the a new computer:
# - installs Homebrew, Zsh, PHP, Ruby, GoLang, Rust, all the software;
# - configures XCode command line tools, Node.js, etc.
#
# Author: Philippe Gamache, philippegamache.me
# License: MIT
# https://github.com/ph-il/dotfiles


# Exit on any failed command
#set -e

DOTFILES_DIR="${HOME}/Projects/dotfiles"
cd "$DOTFILES_DIR" || { echo "Clone the dotfiles in $DOTFILES_DIR first."; exit 1; }

# Ask for the administrator password upfront
sudo -v
echo

function header() {
	echo -e "$(tput sgr 0 1)$(tput setaf 6)$1$(tput sgr0)"
}

function print_result() {
	if [ "$1" -eq 0 ]; then
		echo "✅ $2"
	else
		echo "❌ $2"
	fi
}

if ! xcode-select --print-path &> /dev/null; then

    header "🙅🏻‍♂️ Installing XCode command line tools..."
    # Prompt user to install the XCode Command Line Tools
    xcode-select --install &> /dev/null

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # Wait until the XCode Command Line Tools are installed
    until xcode-select --print-path &> /dev/null; do
        sleep 5
    done

    print_result $? 'Install XCode Command Line Tools'

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # Point the `xcode-select` developer directory to
    # the appropriate directory from within `Xcode.app`
    # https://github.com/alrra/dotfiles/issues/13

    if [ -d /Applications/Xcode.app ]; then
        sudo xcode-select -switch /Applications/Xcode.app/Contents/Developer
        print_result $? 'Make "xcode-select" developer directory point to Xcode'

        # Prompt user to agree to the terms of the Xcode license
        # https://github.com/alrra/dotfiles/issues/10
        header "✍🏼 Accepting XCode license..."
        sudo xcodebuild -license
        print_result $? 'Agree with the XCode Command Line Tools licence'
    fi

fi

# Creation local directory
if ! [ -d "/usr/local/bin" ]
then
    sudo mkdir -pv /usr/local/bin
fi;

sudo chown -R $(whoami):staff /usr/local/bin

# Creation Projects directory
if ! [ -d "${HOME}/Projects" ]
then
    mkdir -pv "${HOME}/Projects"
fi;

# Create SSH Key
pub=$HOME/.ssh/id_ed25519.pub
header 'Checking for SSH key, generating one if it does not exist...'
if ! [ -f $pub ]
then
  ssh-keygen -t ed25519 -f "$HOME/.ssh/id_ed25519"
  header 'Copying public key to clipboard. Paste it into your Github account...'
  cat $pub | pbcopy
  open 'https://github.com/settings/keys'
fi

# Install Homebrew
if ! command -v brew > /dev/null 2>&1; then
	header "🫖 Installing Homebrew..."
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make brew available in this shell (Apple Silicon: /opt/homebrew, Intel: /usr/local)
if [ -x /opt/homebrew/bin/brew ]; then
	eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
	eval "$(/usr/local/bin/brew shellenv)"
fi

brew doctor
brew cleanup

# Install dependencies
header "☕️ Installing Homebrew dependencies..."
brew bundle install --file "$DOTFILES_DIR/tilde/Brewfile"

#brew install homebrew-ffmpeg/ffmpeg/ffmpeg $(brew options homebrew-ffmpeg/ffmpeg/ffmpeg | grep -vE '\s' | grep -- '--with-' | grep -vi chromaprint |grep -vi decklink | tr '\n' ' ')

brew cleanup -s

# Install PHP
header "Installing PHP..."
PHP_VERSION="$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')"
PHP_ETC="$(brew --prefix)/etc/php/${PHP_VERSION}"
#ln -s /opt/homebrew/Cellar/pcre2/10.44/include/pcre2.h /opt/homebrew/Cellar/php/$PHP_VERSION/include/php/ext/pcre/pcre2.h
# Homebrew's PHP lives in a prefix owned by the user: no sudo for pecl
pecl channel-update pecl.php.net
pecl install igbinary
pecl install msgpack
yes no | pecl install apcu
pecl install imagick
pecl install xdebug
yes | pecl install redis
yes no | PHP_ZLIB_DIR=$(brew --prefix zlib) pecl install memcached
pecl install ast
PHP_YAML_DIR=$(brew --prefix libyaml) pecl install yaml

# Configure PHP: pecl writes extension= lines into php.ini, the extensions are loaded from conf.d instead
sed -i '' '/extension=/d' "${PHP_ETC}/php.ini"
mkdir -p "${PHP_ETC}/conf.d"
cp "$DOTFILES_DIR"/php/conf.d/*.ini "${PHP_ETC}/conf.d/"
print_result $? "Copy PHP extension configuration to ${PHP_ETC}/conf.d"

# allow mtr to run without sudo
header "Configuring stuff..."
mtrlocation=$(brew --prefix mtr)
for bin in mtr mtr-packet; do
	[ -f "$mtrlocation/sbin/$bin" ] || continue
	sudo chown root "$mtrlocation/sbin/$bin"
	sudo chmod 4755 "$mtrlocation/sbin/$bin"
done
# Update global git config
git lfs install
# Update system git config
sudo git lfs install --system
echo

# Use Touch ID to authorize sudo
if [ ! -f /etc/pam.d/sudo_local ]; then
	header "👆🏼 Enabling Touch ID to authorize sudo commands..."
	echo "auth       sufficient     pam_tid.so" | sudo tee /etc/pam.d/sudo_local
fi

# Node.js
header "🚀 Installing Node.js dependencies..."
npm config set loglevel warn
npm install -g npm-upgrade
npm install
echo

# fzf, fuzzy finder
header "🌁 Configuring fzf..."
$(brew --prefix)/opt/fzf/install
echo

## Configure MySQL
header "Configuring MySQL..."
mysql_secure_installation
[[ -d "/var/mysql" ]] || sudo mkdir -pv /var/mysql
[[ -S "/tmp/mysql.sock" ]] && sudo ln -sf /tmp/mysql.sock /var/mysql/mysql.sock

# Sync dotfiles
header "🐿️ Syncing dotfiles..."
"$DOTFILES_DIR/bin/lib/sync-dotfiles"

# Sync color schemes
header "🦄 Syncing color themes..."
#$HOME/Projects/dotfiles/bin/sync-colors

# Install PHP Tools
header "Installing PHP Tools..."

composer global require pdepend/pdepend
composer global require maglnet/composer-require-checker
composer global require icanhazstring/composer-unused
composer global require "phpunit/phpunit-skeleton-generator=*"
composer global require deployer/deployer

PHIVE_TMP="$(mktemp -d)"
curl -fsSL -o "$PHIVE_TMP/phive.phar" https://phar.io/releases/phive.phar
curl -fsSL -o "$PHIVE_TMP/phive.phar.asc" https://phar.io/releases/phive.phar.asc
gpg --keyserver hkps://keys.openpgp.org --recv-keys 0x9D8A98B29B2D5D79
if gpg --verify "$PHIVE_TMP/phive.phar.asc" "$PHIVE_TMP/phive.phar"; then
	chmod +x "$PHIVE_TMP/phive.phar"
	mv "$PHIVE_TMP/phive.phar" /usr/local/bin/phive
else
	echo "❌ phive signature check failed, not installed"
fi
rm -rf "$PHIVE_TMP"

phive install phploc
phive install phpmd

curl "https://castor.jolicode.com/install" | bash

curl -L https://raw.githubusercontent.com/w00fz/xdebug-osx/master/xdebug-toggle > /usr/local/bin/xdebug-toggle
chmod +x /usr/local/bin/xdebug-toggle

# Configure Blackfire
#open "https://blackfire.io/docs/up-and-running/installation?action=install&mode=full&location=local&os=darwin&language=php&agent=&version=latest"
#blackfire agent:config
#echo


echo
header "🦆 All done! Now, open a new terminal for the changes to take effect."

"$DOTFILES_DIR/bin/nyan"
