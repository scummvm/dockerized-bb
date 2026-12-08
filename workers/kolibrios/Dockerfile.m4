FROM toolchains/kolibrios AS toolchain

m4_include(`paths.m4')m4_dnl

m4_include(`debian-builder-base.m4')m4_dnl

# These variables are the ones expected by ScummVM configure
# There is no real PREFIX with this toolchain
ENV KOS32_AUTOBUILD=/usr/local/kolibrios HOST=kos32
ENV KOS32_SDK_DIR=${KOS32_AUTOBUILD}/sdk

# Add libraries needed by toolchain to run
# Currently libgmp is already installed so don't add it
# That will be simpler when upgrading Debian and not having to adjust versions
RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
		libisl23 \
		libmpc3 \
		libmpfr6 \
		nasm && \
	rm -rf /var/lib/apt/lists/*

COPY --from=toolchain $KOS32_AUTOBUILD $KOS32_AUTOBUILD/

ENV \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `ar, as, c++filt, ld, nm, objcopy, objdump, ranlib, readelf, strings, strip') \
	def_binaries(`${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-', `gcc, cpp, c++') \
	CC=${KOS32_AUTOBUILD}/tools/win32/bin/${HOST}-gcc \
	PATH=$PATH:${KOS32_AUTOBUILD}/tools/win32/bin

m4_include(`run-buildbot.m4')m4_dnl
