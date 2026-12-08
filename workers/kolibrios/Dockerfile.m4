FROM toolchains/kolibrios AS toolchain

m4_include(`paths.m4')m4_dnl

m4_include(`debian-builder-base.m4')m4_dnl

# ScummVM configure needs strings, which the toolchain lacks, and GCC needs libgmp
RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
		binutils \
		libgmp10 && \
	rm -rf /var/lib/apt/lists/*

ENV PREFIX=/usr/local/kolibrios HOST=kos32

COPY --from=toolchain $PREFIX $PREFIX/

# These variables are the ones expected by ScummVM configure
ENV KOS32_AUTOBUILD=${PREFIX} KOS32_SDK_DIR=${PREFIX}/sdk

ENV \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `ar, as, c++filt, ld, objcopy, strip') \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `gcc, cpp, g++') \
	CC=${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-gcc \
	CXX=${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-g++ \
	PATH=$PATH:${KOS32_AUTOBUILD}/tools/win32/bin

m4_include(`run-buildbot.m4')m4_dnl
