m4_include(`paths.m4')m4_dnl
m4_include(`packages.m4')m4_dnl

m4_dnl Include Debian base preparation steps
m4_dnl This ensures all common steps are shared by all toolchains
m4_include(`debian-toolchain-base.m4')m4_dnl

RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
		7zip \
		bzip2 \
		g++ \
		gcc \
		libgmp-dev \
		nasm \
		patchelf \
		xz-utils && \
	rm -rf /var/lib/apt/lists/*

ENV PREFIX=/usr/local/kolibrios HOST=kos32

# These variables are the ones expected by ScummVM configure
ENV KOS32_AUTOBUILD=${PREFIX} KOS32_SDK_DIR=${PREFIX}/sdk

local_package(toolchain)

ENV \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `ar, as, c++filt, ld, objcopy, strip') \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `gcc, cpp, g++') \
	CC=${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-gcc \
	CXX=${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-g++ \
	PATH=$PATH:${KOS32_AUTOBUILD}/tools/win32/bin

local_package(sdk)

define_aliases(kos32, scummvm-zip, --disable-debug --enable-plugins --default-dynamic --enable-detection-dynamic --with-ogg-prefix=${KOS32_SDK_DIR}/sources/libogg-1.3.5 --with-vorbis-prefix=${KOS32_SDK_DIR}/sources/libvorbis-1.3.7)
