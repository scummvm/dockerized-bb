#! /bin/sh

VASM_VERSION=2.0f
# Commit of release ${VASM_VERSION} in the vasm-mirror repository
VASM_COMMIT=a13e7e728a3dd5a9ba468bf479119e0bc23e70fd

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

do_make_bdir

do_http_fetch vasm "https://github.com/StarWolf3000/vasm-mirror/archive/${VASM_COMMIT}.tar.gz" 'tar xf'
do_make CPU=m68k SYNTAX=mot
install -s vasmm68k_mot "${ATARI_TOOLCHAIN}/bin"

cd ..

do_clean_bdir

# Cleanup wget HSTS
rm -f $HOME/.wget-hsts
