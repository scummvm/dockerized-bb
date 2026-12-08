m4_include(`paths.m4')m4_dnl
m4_include(`packages.m4')m4_dnl

m4_dnl Include Debian base preparation steps
m4_dnl This ensures all common steps are shared by all toolchains
m4_include(`debian-toolchain-base.m4')m4_dnl

RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
		bzip2 \
		fasm \
		gcc \
		g++ \
		libgmp-dev \
		libisl-dev \
		libmpc-dev \
		libmpfr-dev \
		nasm && \
	rm -rf /var/lib/apt/lists/*

# These variables are the ones expected by ScummVM configure
ENV KOS32_AUTOBUILD=/usr/local/kolibrios HOST=kos32
ENV KOS32_SDK_DIR=${KOS32_AUTOBUILD}/sdk

local_package(toolchain)

ENV \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `ar, as, c++filt, ld, nm, objcopy, objdump, ranlib, readelf, strings, strip') \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `gcc, cpp, c++') \
	CC=${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-gcc \
	PATH=$PATH:${KOS32_AUTOBUILD}/tools/win32/bin

local_package(sdk)

define_aliases(kos32, scummvm-zip, --disable-debug --enable-plugins --default-dynamic --enable-detection-dynamic --with-ogg-prefix=${KOS32_SDK_DIR}/sources/libogg-1.3.5 --with-vorbis-prefix=${KOS32_SDK_DIR}/sources/libvorbis-1.3.7)
