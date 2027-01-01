#! /bin/sh

VASM_VERSION=2.0g
# The URL always serves the latest release: this is the checksum of ${VASM_VERSION}
VASM_SHA256=45a00dd9f97a3a29d63370fdf8cb15e6450539c2ad70d4309ac4e259dd9ced67

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

do_make_bdir

do_http_fetch vasm "http://www.compilers.de/vasm.tar.gz" 'tar xf' "sha256:${VASM_SHA256}"
mkdir -p obj
do_make CPU=m68k SYNTAX=mot
install -s vasmm68k_mot "${ATARI_TOOLCHAIN}/bin"

cd ..

do_clean_bdir

# Cleanup wget HSTS
rm -f $HOME/.wget-hsts
