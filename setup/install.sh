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

# Ask for the administrator password upfront
sudo -v
echo

function header() {
	echo -e "$(tput sgr 0 1)$(tput setaf 6)$1$(tput sgr0)"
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

    sudo xcode-select -switch /Applications/Xcode.app/Contents/Developer
    print_result $? 'Make "xcode-select" developer directory point to Xcode'

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # Prompt user to agree to the terms of the Xcode license
    # https://github.com/alrra/dotfiles/issues/10
    header "✍🏼 Accepting XCode license..."
    sudo xcodebuild -license
    print_result $? 'Agree with the XCode Command Line Tools licence'

fi

# Creation local directory
if ! [ -d "/usr/local/bin" ]
then
    mkdir -pv /usr/local/bin
fi;

sudo chown -R $(whoami):staff /usr/local/bin

# Creation Projects directory
if ! [ -d "${HOME}/Projects" ]
then
    mkdir -pv Projects
fi;

# Create SSH Key
pub=$HOME/.ssh/id_ed25519.pub
header 'Checking for SSH key, generating one if it does not exist...'
if ! [ -f $pub ]
then
  ssh-keygen -t ed25519fi;
  header 'Copying public key to clipboard. Paste it into your Github account...'
  cat $pub | pbcopy
  open 'https://github.com/account/ssh'
fi

# Install Homebrew
if ! command -v brew > /dev/null 2>&1; then
	header "🫖 Installing Homebrew..."
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

brew doctor
brew cleanup

# Install dependencies
header "☕️ Installing Homebrew dependencies..."
#brew bundle install --file tilde/Brewfile

#brew install homebrew-ffmpeg/ffmpeg/ffmpeg $(brew options homebrew-ffmpeg/ffmpeg/ffmpeg | grep -vE '\s' | grep -- '--with-' | grep -vi chromaprint |grep -vi decklink | tr '\n' ' ')

# Extend global $PATH
echo -e "setenv PATH $HOME/Projects/dotfiles/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" | sudo tee /etc/launchd.conf

brew cleanup -s

# Install PHP
header "Installing PHP..."
PHP_VERSION="`php -r \"error_reporting(0); echo phpversion();\"`"
#ln -s /opt/homebrew/Cellar/pcre2/10.44/include/pcre2.h /opt/homebrew/Cellar/php/$PHP_VERSION/include/php/ext/pcre/pcre2.h
sudo pecl channel-update pecl.php.net
sudo pecl install igbinary
sudo pecl install msgpack
yes no | sudo pecl install apcu
sudo pecl install imagick
sudo pecl install xdebug
yes | sudo pecl install redis
yes no | sudo PHP_ZLIB_DIR=$(brew --prefix zlib) pecl install memcached
sudo pecl install ast
sudo PHP_YAML_DIR=$(brew --prefix libyaml) pecl install yaml

# Configure PHP
sed -i '' '/extension=/d' /opt/homebrew/etc/php/8.3/php.ini

sudo chmod -R guo+rw /opt/homebrew/etc/php/8.3/conf.d

# allow mtr to run without sudo
header "Configuring stuff..."
mtrlocation=$(brew info mtr | grep Cellar | sed -e 's/ (.*//')
sudo chmod 4755 $mtrlocation/sbin/mtr
sudo chown root $mtrlocation/sbin/mtr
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
[[ -d "/var/mysql" ]] || mkdir -pv /var/mysql
[[ -f "/tmp/mysql.sock" ]] && sudo ln -s /tmp/mysql.sock /var/mysql/mysql.sock

# Sync dotfiles
header "🐿️ Syncing dotfiles..."
$HOME/Projects/dotfiles/bin/lib/sync-dotfiles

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

wget -O phive.phar https://phar.io/releases/phive.phar
wget -O phive.phar.asc https://phar.io/releases/phive.phar.asc
gpg --keyserver hkps://keys.openpgp.org --recv-keys 0x9D8A98B29B2D5D79
gpg --verify phive.phar.asc phive.phar
chmod +x phive.phar
sudo mv phive.phar /usr/local/bin/phive

phive install phploc
phive install phpmd

curl "https://castor.jolicode.com/install" | bash

curl -L https://raw.githubusercontent.com/w00fz/xdebug-osx/master/xdebug-toggle > /usr/local/bin/xdebug-toggle

# Configure Blackfire
#open "https://blackfire.io/docs/up-and-running/installation?action=install&mode=full&location=local&os=darwin&language=php&agent=&version=latest"
#blackfire agent:config
#echo


echo
header "🦆 All done! Now, open a new terminal for the changes to take effect."

$HOME/Projects/dotfiles/bin/nyan