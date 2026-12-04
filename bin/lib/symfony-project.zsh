# Finds the Symfony project to work on. Sourced by bin/sf, bin/sfhcc and bin/sfcl.
#
# The project is the one set by `devenv` (DEVENV_DIR), else the nearest folder,
# from the current one upwards, that has a bin/console.

function symfony_project_root() {
	if [[ -n "$DEVENV_DIR" && -f "$DEVENV_DIR/bin/console" ]]; then
		echo "${DEVENV_DIR:A}"
		return 0
	fi

	local dir="$PWD"
	while [[ "$dir" != "/" ]]; do
		if [[ -f "$dir/bin/console" ]]; then
			echo "${dir:A}"
			return 0
		fi
		dir="${dir:h}"
	done

	echo "No Symfony project here: no bin/console in this folder or its parents." >&2
	return 1
}
