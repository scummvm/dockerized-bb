#! /bin/sh

# Prebuilt GCC 5.4.0 for KolibriOS
TOOLCHAIN_VERSION=53689f64a52d4613a360f4a3352722441f6d7e8e
TOOLCHAIN_SHA256=7ded2eafac38362fd51bcf15b721657edf57e3f9789bf3adb1387094128c92c6

# The prebuilt GCC needs older host libraries than the Debian ones
ISL_VERSION=0.12.2
ISL_SHA256=f4b3dbee9712850006e44f0db2103441ab3d13b406f77996d1df19ee89d11fb4
MPFR_VERSION=3.1.6
MPFR_SHA256=7a62ac1a04408614fccdc506e4844b10cf0ad2c2b1677097f8f35d3a1344a950
MPC_VERSION=1.0.3
MPC_SHA256=617decc6ea09889fb08ede330917a00b16809b8db88c29c31bfbb49cbf88ecc3

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

do_make_bdir

# Use the native compiler for the host libraries
unset CC CXX

do_http_fetch isl "https://libisl.sourceforge.io/isl-${ISL_VERSION}.tar.bz2" 'tar xjf' "sha256:${ISL_SHA256}"
./configure --prefix=$PREFIX --disable-static
do_make
do_make install
cd ..

do_http_fetch mpfr "https://ftp.gnu.org/gnu/mpfr/mpfr-${MPFR_VERSION}.tar.xz" 'tar xJf' "sha256:${MPFR_SHA256}"
./configure --prefix=$PREFIX --disable-static
do_make
do_make install
cd ..

do_http_fetch mpc "https://ftp.gnu.org/gnu/mpc/mpc-${MPC_VERSION}.tar.gz" 'tar xzf' "sha256:${MPC_SHA256}"
./configure --prefix=$PREFIX --disable-static --with-mpfr=$PREFIX
do_make
do_make install
cd ..

extract_toolchain () {
	7z x -y -okos32-gcc "$1"
}

do_http_fetch kos32-gcc "https://github.com/Egor00f/KolibriOS-gcc-toolchain-data/raw/${TOOLCHAIN_VERSION}/x86_64-linux-kos32-5.4.0.7z" extract_toolchain "sha256:${TOOLCHAIN_SHA256}"
mkdir -p "${KOS32_AUTOBUILD}/tools"
mv win32 "${KOS32_AUTOBUILD}/tools/"
cd ..

# The archive restricts some files to their owner
chmod -R u+rwX,go+rX "${KOS32_AUTOBUILD}/tools"
chmod a+x "${KOS32_AUTOBUILD}"/tools/win32/bin/* "${KOS32_AUTOBUILD}"/tools/win32/mingw32/bin/*

for f in cc1 cc1plus lto1; do
	patchelf --force-rpath --set-rpath "$PREFIX/lib" "${KOS32_AUTOBUILD}/tools/win32/libexec/gcc/mingw32/5.4.0/$f"
done

do_clean_bdir
