#! /bin/sh

SDK_VERSION=275c7e281ade5944e600ef6300ad593c70f7bc79

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

do_make_bdir

# The repository contains the whole OS, only fetch what is needed
git clone --filter=blob:none --no-checkout https://git.kolibrios.org/KolibriOS/kolibrios.git kolibrios
cd kolibrios
git sparse-checkout set --no-cone \
	/contrib/sdk/lib/ \
	/contrib/sdk/sources/SDL-1.2.2_newlib/ \
	/contrib/sdk/sources/freetype/ \
	/contrib/sdk/sources/libjpeg/ \
	/contrib/sdk/sources/libogg-1.3.5/ \
	/contrib/sdk/sources/libpng/ \
	/contrib/sdk/sources/libstdc++-v3/ \
	/contrib/sdk/sources/libvorbis-1.3.7/ \
	/contrib/sdk/sources/newlib/ \
	/contrib/sdk/sources/sound/ \
	/contrib/sdk/sources/zlib/
git checkout "${SDK_VERSION}"
mv contrib/sdk "${KOS32_SDK_DIR}"
cd "${KOS32_SDK_DIR}/sources"

# The makefiles define their own CC and other tools, they are found in PATH
LIBDIR=${KOS32_SDK_DIR}/lib

do_make -C newlib/libc shared
cp newlib/libc/libc.dll.a newlib/libc/libdll.a "$LIBDIR"
do_make -C sound
do_make -C zlib INSTALLDIR="$LIBDIR" libz.a
do_make -C libpng INSTALLDIR="$LIBDIR" libpng16.a
do_make -C libjpeg INSTALLDIR="$LIBDIR" libjpeg.a
do_make -C freetype INSTALLDIR="$LIBDIR" libfreetype.a
do_make -C libogg-1.3.5
do_make -C libvorbis-1.3.7
do_make -C SDL-1.2.2_newlib/src NASM="nasm -Ihermes/" LIBNAME=libSDLn libSDLn.a

find . -name '*.o' -delete

do_clean_bdir
