# Enable aliases to be sudo’ed
alias sudo="sudo "

# Shortcuts
alias d="cd ~/Dropbox"
alias dl="cd ~/Downloads"
alias doc="cd ~/Documents"
alias dt="cd ~/Desktop"
alias p='cd "${PRJ_DIR}"'
alias goprj='cd "${PRJ_DIR}"'
alias h="history"
alias j="jobs"
alias gogd="cd ~/Google\ Drive/"
alias e="$EDITOR"
alias m="$EDITOR"

alias where=which # sometimes i forget

# AFK Lock the screen (when going AFK): sleeps the display, which locks it when a password is required
alias afk="pmset displaysleepnow"

# alias
alias mkalias="$EDITOR ~/.zshlocal"
alias runalias="source ~/.zshrc"
alias godf="source devenv $PRJ_DIR/dotfiles"
alias mkdf="$EDITOR $PRJ_DIR/dotfiles"
alias goto='alias | grep go'

# Bat: https://github.com/sharkdp/bat
command -v bat >/dev/null 2>&1 && alias cat="bat --style=numbers,changes"

# cd - help change directory
# Easier navigation: ..., ...., .....
alias cd...="cd ../.."
alias cd....="cd ../../.."
alias cd.....="cd ../../../.."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."
alias cdf="cdfinder"

# chmod
alias chmox='chmod -x'

# clean all [filename in argument] from one directory and sub-directory
alias clean.err="find . -type f -name php_errors.log -ls -delete"
alias clean.tdb="find . -type f -name Thumbs.db -ls -delete"
# Recursively delete `.DS_Store` files
alias cleanup="find . -type f -name '*.DS_Store' -ls -delete"
alias clean.url="find . -type f -name '*.url' -ls -delete"
# Empty the Trash: see bin/emptytrash

# Flush Directory Service cache
alias flush="dscacheutil -flushcache && killall -HUP mDNSResponder"
# Clean up LaunchServices to remove duplicates in the “Open With” menu
alias lscleanup="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -kill -r -domain local -domain system -domain user && killall Finder"

# Composer
alias cup='composer update --prefer-dist'
alias ci='composer require --prefer-dist'
alias crc='XDEBUG_MODE=off php ~/.composer/vendor/bin/composer-require-checker'

# df - Better display free disk space with "Human-readable" output.
alias df="df -h"

# deployer
alias dep='vendor/bin/dep'

# Directory
# Mkdir with Create intermediate directories and Verbose
alias mkd="mkdir -pv"
# Remove dir (like rm -rf)
alias rmd="rmdir"

# Files mv, rm, cp
alias cp='cp -v'
alias mv='mv -v'
alias rm='rm -i -v'
alias fs='filesize'

# git
alias g="git"
alias gb='git branch'
alias gba='git branch -a'
alias gc='git commit -v'
alias gd='git diff --no-index --color-words "$@"| $EDITOR'
alias gl='git pull'
alias gp='git push'
# git root
alias gr='[ ! -z `git rev-parse --show-cdup` ] && cd `git rev-parse --show-cdup || pwd`'
alias gst='git status'
alias gsp='git submodule foreach git pull'
alias master="git checkout master"
alias main="git checkout main"
alias push="git push"
# Undo a git push`
alias undopush="git push -f origin HEAD^:main"

# GitHub Desktop (`gh` is the GitHub CLI)
alias ghd="github ."

# grep
# Always enable colored `grep` output
# Note: `GREP_OPTIONS="--color=auto"` is deprecated, hence the alias usage.
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# highlight: copy the clipboard back as syntax-highlighted RTF (for slides and documents)
alias hl.php="pbpaste | highlight --syntax=php -O rtf --style candy | pbcopy"
alias hl.html="pbpaste | highlight --syntax=html -O rtf --style candy | pbcopy"
alias hl.js="pbpaste | highlight --syntax=js -O rtf --style candy | pbcopy"

# host names
alias hosts.cfg='sudo $EDITOR /etc/hosts'

# ls alias to help (GNU ls from coreutils comes first in the PATH: -G means --no-group there)
if ls --color=auto / > /dev/null 2>&1; then colorflag='--color=auto'; else colorflag='-G'; fi
alias ls='ls -Fh ${colorflag}'
alias ll='ls -Fhl ${colorflag}'
alias la='ls -FhlaA ${colorflag}'
alias lt='ls -Fhltr ${colorflag}'
alias l.='ls -Fhltrd .* ${colorflag}'
alias dir="lt"
alias dot="l."
alias lsd="ls -lF ${colorflag} | grep --color=never '^d'"

# Memcached
alias mem.restart='brew services restart memcached'
alias mem.start='brew services run memcached'
alias mem.stop='brew services stop memcached'
alias mem.reset="echo 'flush_all' | nc localhost 11211"
alias mem.stats="echo 'stats' | nc localhost 11211"

# Mysql
alias mysql.restart='brew services restart mysql@8.4'
alias mysql.start='brew services run mysql@8.4'
alias mysql.stop='brew services stop mysql@8.4'
alias mysql.cfg="$EDITOR /opt/homebrew/etc/my.cnf"

# Network
# IP addresses
alias ip="dig +short myip.opendns.com @resolver1.opendns.com"
alias localip="ipconfig getifaddr en0"
alias ips="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"
# Show active network interfaces
alias ifactive="ifconfig | pcre2grep -M -o '^[^\t:]+:([^\n]|\n\t)*status: active'"
# View HTTP traffic
alias httpdump="sudo tcpdump -i en0 -n -s 0 -w - | grep -a -o -E \"Host\: .*|GET \/.*\""
# One of @janmoesen’s ProTip™s
for method in GET HEAD POST PUT DELETE TRACE OPTIONS; do
    alias "$method"="lwp-request -m '$method'"
done

# PATH
# Print each PATH entry on a separate line
alias path='echo -e ${PATH//:/\\n}'

# php
alias php.cfg="$EDITOR /opt/homebrew/etc/php"
# Load xdebug Zend extension with php command
# alias php='php -dzend_extension=xdebug.so'
# PHPUnit needs xdebug for coverage. In this case, just make an alias with php command prefix.
#alias phpunit='php $(which phpunit)'

# PhpStorm
alias phpstorm='open -a /Applications/PhpStorm.app "`pwd`"'

# Valkey (replaces Redis)
alias valkey.restart='brew services restart valkey'
alias valkey.start='brew services run valkey'
alias valkey.stop='brew services stop valkey'
alias valkey.flush='valkey-cli flushall'

# sed - Better use RegEx in sed
alias sed='sed -E'

# Services
alias stopall='brew services stop --all'

# Show/hide hidden files in Finder
alias show="defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder"
alias hide="defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder"
# Show/hide desktop icons (useful when presenting)
alias hide.desktop="defaults write com.apple.finder CreateDesktop -bool false && killall Finder"
alias show.desktop="defaults write com.apple.finder CreateDesktop -bool true && killall Finder"

# Spotlight
alias spot.off="sudo mdutil -a -i off"
alias spot.on="sudo mdutil -a -i on"

# symfony 5 and 6 project command (need to use the go function before)
alias sfcc='sf cache:clear --no-warmup'
alias sfcw='sf cache:warmup'
# Clear the cache: see bin/sfhcc
alias sfcl='sudo find "${DEVENV_LOG}" -type f -delete'
alias sfcxh='sudo find "${DEVENV_LOG}xhprof/" -type f -delete'
alias sfddd='sf doctrine:database:drop --force'
alias sfddc='sf doctrine:database:create'
alias sfdsc='sf doctrine:schema:create'
alias sfdsd='sf doctrine:schema:drop --force --full-database'
alias sfdsv='sf doctrine:schema:validate'
alias sfdfl='sf doctrine:fixtures:load'
alias sfdmc='sf doctrine:migrations:generate'
alias sfdmg='sf doctrine:migrations:generate'
alias sfdmm='sf doctrine:migrations:migrate'
alias sfroute='sf debug:router'
alias sfs='symfony serve -d'
alias sfcontainer='sf debug:container'
alias sfdev='sf --env=dev'
alias sfprod='sf --env=prod'
alias sfmc='sf make:controller'
alias sfmcom='sf make:command'
alias sfmm='sf make:migration'

# Terminal
# Ring the terminal bell, and put a badge on Terminal.app’s Dock icon
# (useful when executing time-consuming commands)
alias -g badge="tput bel"

# Timer
# Get week number
alias week='date +%V'
# Stopwatch
alias timer='echo "Timer started. Stop with Ctrl-D." && date && time cat && date'

# Xdebug 3, for this shell: debug every command, turn it off (faster), or measure code coverage
alias xdebug.enable='export XDEBUG_MODE=debug XDEBUG_SESSION=PHPSTORM'
alias xdebug.disable='export XDEBUG_MODE=off; unset XDEBUG_SESSION'
alias xdebug.coverage='export XDEBUG_MODE=coverage; unset XDEBUG_SESSION'

# Suffix Alias
alias -s txt="$EDITOR"
alias -s log="tail -f"
