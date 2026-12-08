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
	/contrib/sdk/sources/zlib/ \
	/contrib/toolchain/gcc/5x/
git checkout "${SDK_VERSION}"

SOURCE_SDK="$(pwd)/contrib/sdk"

# The makefiles define their own CC and other tools, they are found in PATH
LIBDIR="${SOURCE_SDK}/lib"

# GCC runtime libraries, ported to KolibriOS, go to the toolchain like in the makefiles
cd contrib/toolchain/gcc/5x
GCC_LIBDIR=${KOS32_AUTOBUILD}/tools/win32/mingw32/lib

# The C sources need ansidecl.h, GCC installs it with its plugin headers
export C_INCLUDE_PATH="$(${HOST}-gcc -print-file-name=plugin)/include"
do_make -C libgcc INSTALLDIR="$GCC_LIBDIR" install
do_make -C libstdc++-v3/libsupc++ INSTALLDIR="$GCC_LIBDIR"
unset C_INCLUDE_PATH

do_make -C libstdc++-v3 INSTALLDIR="$GCC_LIBDIR"
cp -r libstdc++-v3/include "$(${HOST}-gcc -print-file-name=include)/c++"

# The SDK has prebuilt copies of them, which would come first in the library path
rm "$LIBDIR/libgcc.a" "$LIBDIR/libstdc++.a" "$LIBDIR/libsupc++.a"

cd "${SOURCE_SDK}/sources"

do_make -C newlib/libc shared
mv newlib/libc/libc.dll.a newlib/libc/libdll.a "$LIBDIR"
do_make -C sound
do_make -C zlib INSTALLDIR="$LIBDIR" libz.a
do_make -C libpng INSTALLDIR="$LIBDIR" libpng16.a
do_make -C libjpeg INSTALLDIR="$LIBDIR" libjpeg.a
do_make -C freetype INSTALLDIR="$LIBDIR" libfreetype.a
do_make -C libogg-1.3.5
do_make -C libvorbis-1.3.7
do_make -C SDL-1.2.2_newlib/src NASM="nasm -Ihermes/" LIBNAME=libSDLn libSDLn.a

# Cleanup source tree before moving it to have libs and includes
find . '(' -name '*.o' -o -name '*.obj' -o -name '*.dll' ')' -delete

# Move the SDK where it's expected
mv "${SOURCE_SDK}" "${KOS32_SDK_DIR}"

do_clean_bdir
