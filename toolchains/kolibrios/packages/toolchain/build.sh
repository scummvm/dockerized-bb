#! /bin/sh

BINUTILS_VERSION=2.26
BINUTILS_SHA256=c2ace41809542f5237afc7e3b8f32bb92bc7bc53c6232a84463c423b0714ecd9
GCC_VERSION=5.4.0
GCC_SHA256=608df76dec2d34de6558249d8af4cbee21eceddbcb580d666f7a5a583ca3303a

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

target=mingw32
prefix="${KOS32_AUTOBUILD}/tools/win32"

do_make_bdir

# Add our (to be built) tools to path
export PATH="${PATH}:${prefix}/bin"

# Binutils
do_http_fetch binutils "https://ftp.gnu.org/gnu/binutils/binutils-${BINUTILS_VERSION}.tar.bz2" 'tar xjf' "sha256:${BINUTILS_SHA256}"

./configure --target=${target} --program-prefix=${HOST}- --prefix="${prefix}" --with-sysroot="${prefix}" \
	--disable-nls --disable-werror CFLAGS="-O2 -fcommon"
do_make
do_make install

cd ..

# GCC
do_http_fetch gcc "https://ftp.gnu.org/gnu/gcc/gcc-${GCC_VERSION}/gcc-${GCC_VERSION}.tar.bz2" 'tar xjf' "sha256:${GCC_SHA256}"

# Do off tree build
GCC_DIR=$(pwd)

cd ..

mkdir gcc-build
cd gcc-build

# fixincludes needs this directory, KolibriOS headers come from the SDK
mkdir -p "${prefix}/mingw/include"

# Like the original KolibriOS GCC, write .eh_frame without assembler CFI directives
export gcc_cv_as_cfi_directive=no

"${GCC_DIR}"/configure \
	--target=${target} \
	--program-prefix=${HOST}- \
	--prefix="${prefix}" \
	--with-sysroot="${prefix}" \
	--without-isl \
	--without-cloog \
	--disable-shared \
	--enable-static \
	--enable-lto \
	--disable-multilib \
	--disable-nls \
	--enable-languages=c,c++ \
	--disable-sjlj-exceptions \
	--with-dwarf2 \
	--disable-win32-registry \
	--enable-version-specific-runtime-libs \
	--with-gnu-ld \
	--with-gnu-as \
	--with-arch=i686 \
	--with-cpu=generic \
	--disable-bootstrap \
	--disable-werror \
	CFLAGS="-O2" CXXFLAGS="-O2 -std=gnu++98"
do_make all-gcc
do_make install-gcc

unset gcc_cv_as_cfi_directive

# libgcc is built with the KolibriOS SDK, install its unwind.h here as GCC would
cp "${GCC_DIR}/libgcc/unwind-generic.h" "$(${HOST}-gcc -print-file-name=include)/unwind.h"

do_clean_bdir

# Cleanup wget HSTS
rm -f $HOME/.wget-hsts
