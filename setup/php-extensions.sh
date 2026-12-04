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

	# igbinary has only release candidates on Packagist (3.2.17RC1 on 2026-12-03)
	pie install "${pie_opts[@]}" 'igbinary/igbinary:^3.2@RC'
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

	# Enable only what PIE could build: on a PHP too new for an extension (8.6 in late 2026), the build fails
	# and a leftover .ini would print a startup warning on every `php` call.
	local ext_dir
	ext_dir="$("$php_bin" -n -r 'echo ini_get("extension_dir");')"
	mkdir -p "$conf_d"
	local ini name
	for ini in "$DOTFILES_DIR"/php/conf.d/ext-*.ini; do
		name="${${ini:t:r}#ext-}"
		if [ -f "$ext_dir/$name.so" ]; then
			cp "$ini" "$conf_d/"
			echo "✅ $name enabled"
		else
			rm -f "$conf_d/${ini:t}"
			echo "⚠️  $name not built for PHP ${version}, left disabled"
		fi
	done
}

function php_extensions_install_all() {
	local formula
	for formula in "${PHP_FORMULAS[@]}"; do
		php_extensions_install "$formula"
	done
}
