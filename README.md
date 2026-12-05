# Ph-il’s (Philoupedia) dotfiles

## Installation

**Warning:** If you want to give these dotfiles a try, you should first fork this repository, review the code,
and remove things you don’t want or need. Don’t blindly use my settings unless you know what that entails.
Use at your own risk!

### Using Git and the sync script

You can clone the repository wherever you want. I like to keep it in `~/Projects/dotfiles`.
The sync script will pull in the latest version and copy the files to your home folder.

```bash
git clone https://github.com/ph-il/dotfiles.git ~/Projects/dotfiles && ~/Projects/dotfiles/bin/lib/sync-dotfiles
```

### Update to zsh from bash

MacOS now use zsh as the default shell. In you updated your version, you might still be on bash. Then new version of
this dotfiles is using bash.

```bash
chsh -s /bin/zsh
```
### Every step to install on a new mac

Just run those command one by one.

```bash
# Base installation - Required
./setup/install.sh
# Setup Mac - Recommended
./setup/macos.sh
# Install lot of fonts. - Not required
./setup/fonts.sh
```

### Specify the `$PATH`

If `~/dotfiles/zsh/path.zsh` exists, it will be sourced along with the other files.

Here’s an example `~/dotfiles/zsh/path.zsh` file that adds `/usr/local/bin` to the `$PATH`:

```bash
[ -d /usr/local/bin ] && _prepend_path "/usr/local/bin"
```

### Add custom commands without creating a new fork

If `~/.zshlocal` exists, it will be sourced along with the other files. You can use this to add a few custom commands
without the need to fork this entire repository, or to add commands you don’t want to commit to a public repository.

My `~/.zshlocal` looks something like this:

```bash
##### PROJECTS ALIAS #####

# goto a specific project
alias godf='devenv $PRJ_DIR/dotfiles'

##### ALIAS #####

##### CONFIG #####

```

You could also use `~/.zshlocal` to override settings, functions and aliases from my dotfiles repository.
It’s probably better to [fork this repository](https://github.com/ph-il/dotfiles/fork) instead, though.

### Git credentials

Not in the repository, to prevent people from accidentally committing under my name

You should create a .gitconfig.local to add your own local configuration and your personnal informations.

```bash
git config -f ~/.gitconfig.local user.email "author@email.com"
git config -f ~/.gitconfig.local user.name "Author Name"
```

### Sensible macOS defaults

When setting up a new Mac, you may want to set some sensible macOS defaults and Applications:

```bash
./maxos.sh
```

## Updates

### Update Tools

Get macOS software updates, update Homebrew, Composer, the PHP extensions (PIE), dotfiles and some other software

* Execute:
```sh
update
```

### Update sensible macOS defaults

```bash
./macos.sh
```

### Add new applications you'll want to keep

When some application need to be add, put it in the Brewfile, save in your git, then run:

```bash
update
```

## Testing

### Test PHP 8

* Execute
```sh
php -i "(command-line 'phpinfo()')"
```

* Make sure that everyting is working

### Test Exakat

* You may call check that the server has GremlinPlugin available with

```sh
curl -s -G http://localhost:7474/tp/gremlin/execute
```

* Result should be :

```json
    {
       "success": true
    }
```

* You can check Exakat Installation
```sh
go.exakat
exakat doctor
```

## Some usefull commands

### Setup Hosts

* To update your .hosts file, execute:
```sh
cfg.hosts
```

### Setup PHP

* PHP 8.5 is linked as `php`: it is the version our projects require. Switch with `sphp 8.6`, and back with `sphp 8.5`.
* The settings in `php/conf.d/` (extensions, Xdebug, `zz-personal.ini`: time zone, errors) are copied into the
  `conf.d` of PHP 8.5 and 8.6 by `setup/install.sh` and `bin/update`. To copy them again:
```sh
source setup/php-extensions.sh && php_extensions_install_all && php_default_link
```

### Start PHP Server

* Execute:
```sh
phpserver
```

## Feedback

Suggestions/improvements
[welcome](https://github.com/ph-il/dotfiles/issues)!

## Author

[Follow @philoupedia on Twitter](http://twitter.com/philopedia/) |
--- |
[Philippe Gamache](https://ph-il.ca/) |
[Gnome Archivist](https://gnomearchiviste.ca/) |

## VERSION

* Latest version now using zsh (default in MacOS) instead of bash


## Thanks to…

* [Mathias Bynens](https://mathiasbynens.be/) and his [dotfiles repository](https://github.com/mathiasbynens/dotfiles)
    for the base code and readme. Look at all his own thanks.
* [Paul Irish](https://paulirish.com) and his [dotfiles repository](https://github.com/paulirish/dotfiles)
* [Artem Sapegin](https:/sapegin.me) and his [dotfiles repository](https://github.com/sapegin/dotfiles)
* [Jean-Christophe Lauffer](https://github.com/jclauffer) for lots of the code in my original .function and .profile

???
https://github.com/paulmillr/dotfiles
https://github.com/holman/dotfiles
