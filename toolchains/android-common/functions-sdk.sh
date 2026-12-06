CLI_VERSION=1.1.17123800
CLI_CHECKSUM="fb2d7340b3169e54e456b44ad332dbb9295a6d47128db87d0f9810e729d23d3d"

do_sdk_install () {
	local pkg=$1
	local host_tag

	host_tag=$(echo "${HOST_TAG}" | tr '-' '_')

	wget --no-hsts --progress=dot \
		"https://dl.google.com/android/cli/${CLI_VERSION}/${host_tag}/android" \
		-O android

	if [ "$(sha256sum android |cut -f1 -d' ')" != "${CLI_CHECKSUM}" ]; then
		error "BUG: Invalid checksum"
	fi

	chmod +x android

	mkdir home
	mkdir sdk

	# Install requested package
	HOME="$(pwd)/home" ./android --no-metrics sdk install --sdk="$(pwd)/sdk" "$pkg"

	# Fixup executable rights for executables
	chmod -R go+X .
}
