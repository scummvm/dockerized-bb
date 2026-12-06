VDPM_VERSION=2026.08-snapshot-20261118.73.1
VDPM_SHA256=c17bb22ef55be1c5471026481490003b31d5ca814b3c17437f1b2a36cde4958a

do_vdpm_fetch () {
	local base_url d desc pkg_filename pkg_sha256 pkg_url
	base_url="https://github.com/vitasdk/vitasdk-autobuild/releases/download/packages-${VDPM_VERSION}"

	if ! [ -d pacman-db ]; then
		# First, fetch the pacman DB
		mkdir -p pacman-db && cd pacman-db
		do_http_fetch "" "${base_url}/vita.db" 'tar xzf' "sha256:${VDPM_SHA256}"
		cd ../..
	fi

	for d in pacman-db/"$1"*/desc; do
		if [ "$(sed -n '/%NAME%/{n;p}' "$d")" = "$1" ]; then
			desc="$d"
		fi
	done
	if [ -z "$desc" ]; then
		error "Unknown package $1"
	fi

	pkg_filename=$(sed -n '/%FILENAME%/{n;p}' "$desc")
	pkg_sha256=$(sed -n '/%SHA256SUM%/{n;p}' "$desc")
	pkg_url="${base_url}/${pkg_filename}"

	wget --no-hsts --progress=dot "${pkg_url}" -O "${pkg_filename}"

	if [ "$(sha256sum "${pkg_filename}" |cut -f1 -d' ')" != "${pkg_sha256}" ]; then
		error "BUG: Invalid checksum"
	fi

	if [ -d "$1" ]; then
		rm -r "$1"
	fi
	mkdir "$1"

	tar -C "$1" --no-same-owner --no-same-permissions -xJf "${pkg_filename}"
	cd "$1"

	do_patch
	rm -f .BUILDINFO .PKGINFO .MTREE
}

do_vdpm_install () {
	cp -a . "$DESTDIR/$VITASDK/"
}
