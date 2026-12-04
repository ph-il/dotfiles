#!/usr/bin/env zsh

# PHP versions installed with Homebrew, and the extensions PIE installs in each of them.
# Sourced by setup/install.sh and bin/update. Needs DOTFILES_DIR.
#
# The extensions are built by PIE (https://github.com/php/pie) without enabling them:
# php/conf.d/*.ini is the one place that loads them, copied into each version's conf.d.

# Homebrew formulas: `php` is the current version (8.6), the older one is keg-only.
PHP_FORMULAS=(php@8.5 php)

function php_extensions_install() {
	local formula=$1
	local prefix
	prefix="$(brew --prefix "$formula")"
	local php_bin="$prefix/bin/php"

	if ! [ -x "$php_bin" ]; then
		echo "❌ $formula is not installed (brew install $formula)"
		return 1
	fi

	local version
	version="$("$php_bin" -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')"
	local conf_d="$(brew --prefix)/etc/php/${version}/conf.d"

	echo "🐘 PHP ${version} (${formula})"

	local pie_opts=(
		--with-php-config="$prefix/bin/php-config"
		--with-phpize-path="$prefix/bin/phpize"
		--skip-enable-extension
	)

	# Xdebug 3.5 stops at PHP 8.5; PHP 8.6 needs Xdebug 3.6 (still alpha on 2026-12-03)
	local xdebug='xdebug/xdebug'
	[[ "$version" == "8.6" ]] && xdebug='xdebug/xdebug:^3.6@alpha'

	pie install "${pie_opts[@]}" igbinary/igbinary
	pie install "${pie_opts[@]}" msgpack/msgpack-php
	pie install "${pie_opts[@]}" apcu/apcu
	pie install "${pie_opts[@]}" imagick/imagick --with-imagick="$(brew --prefix imagemagick)"
	pie install "${pie_opts[@]}" "$xdebug"
	pie install "${pie_opts[@]}" phpredis/phpredis # Also the client for Valkey
	pie install "${pie_opts[@]}" php-memcached/php-memcached \
		--with-zlib-dir="$(brew --prefix zlib)" \
		--with-libmemcached-dir="$(brew --prefix libmemcached)"
	pie install "${pie_opts[@]}" nikic/php-ast
	pie install "${pie_opts[@]}" pecl/yaml --with-yaml="$(brew --prefix libyaml)"

	mkdir -p "$conf_d"
	cp "$DOTFILES_DIR"/php/conf.d/*.ini "$conf_d/"
	echo "✅ Extensions enabled in ${conf_d}"
}

function php_extensions_install_all() {
	local formula
	for formula in "${PHP_FORMULAS[@]}"; do
		php_extensions_install "$formula"
	done
}
