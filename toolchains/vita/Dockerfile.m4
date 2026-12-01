m4_include(`paths.m4')m4_dnl
m4_include(`packages.m4')m4_dnl

m4_dnl Include Debian base preparation steps
m4_dnl This ensures all common steps are shared by all toolchains
m4_include(`debian-toolchain-base.m4')m4_dnl

RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
		libc6-i386 \
		lib32stdc++6 \
		lib32gcc-s1 \
		zip && \
	rm -rf /var/lib/apt/lists/*

ENV VITASDK=/usr/local/vitasdk HOST=arm-vita-eabi
ENV PREFIX=$VITASDK/$HOST

local_package(toolchain)

# We add PATH here for *-config and platform specific binaries
ENV \
	def_binaries(`${VITASDK}/bin/${HOST}-', `ar, as, c++filt, ld, nm, objcopy, objdump, ranlib, readelf, strings, strip') \
	def_binaries(`${VITASDK}/bin/${HOST}-', `gcc, cpp, c++') \
	CC=${VITASDK}/bin/${HOST}-gcc \
	def_aclocal(`${PREFIX}') \
	def_pkg_config(`${PREFIX}') \
        PATH=$PATH:${VITASDK}/bin:${PREFIX}/bin \
	VDPM_NONINTERACTIVE=1

RUN vdpm install zlib

RUN vdpm install libpng

RUN vdpm install libjpeg-turbo

helpers_package(giflib)

RUN vdpm install libmad

RUN vdpm install libogg

RUN vdpm install libvorbis

RUN vdpm install libtheora

RUN vdpm install flac

RUN vdpm install libmikmod

helpers_package(faad2)

RUN vdpm install libmpeg2

helpers_package(a52dec)

helpers_package(libmpcdec)

RUN vdpm install libvpx

# curl in VitaSDK 2026.08 is built against OpenSSL 1.1.1, which conflicts
# with the older "openssl" (1.0.2) package
RUN vdpm install openssl-1.1.1

# curl needs zstd
RUN vdpm install zstd
RUN vdpm install curl

# Freetype needs bzip2
RUN vdpm install bzip2
RUN vdpm install freetype

RUN vdpm install fribidi

RUN vdpm install FluidLite

# ScummVM's OpenGL (ES2) for game check needs GLES2/gl2.h, which comes from
# the pib package; vitaGL provides libvitaGL.a used by sdl2_vitagl
RUN vdpm install pib
RUN vdpm install vitaGL
RUN vdpm install sdl2_vitagl

RUN vdpm install sdl2_net

define_aliases(psp2, psp2vpk, --enable-plugins)
