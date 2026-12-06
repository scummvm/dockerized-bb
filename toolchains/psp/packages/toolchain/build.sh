#! /bin/sh

PSPDEV_VERSION=c7242430ae440f9be6b0cbe2fe2f467cca0b62d0
export PSPTOOLCHAIN_VERSION=57a4fc650324dea4637ea5ef9dfc2fc292c004f8
export PSPSDK_VERSION=36472d406d8428c71247bfeb037b994c0c094750
export PSPLINKUSB_VERSION=609e014a9d271ed6ffda50b00b9cdfe423c7cabf
export EBOOTSIGNER_VERSION=17d6386f034ac922f540ca78200961761b23ecae
export PSPTOOLCHAIN_ALLEGREX_VERSION=f1729ffa96dedcb05a3ecc4c00d1b794131cd6f2
export PSPTOOLCHAIN_EXTRA_VERSION=b5f01b00e428a604832e0dfb4bfbb991d1397e3f
export BINUTILS_VERSION=a8b53fe2b5825fa86337623c743d21a19aeb0daf
export GCC_VERSION=1a33997924916ff5a6f61b64179ff9c8921f46c6
export NEWLIB_VERSION=2a0f1a4496dca7369475764b7955b30ada3df773
export PTHREAD_EMBEDDED_VERSION=47a5f4d2504810f5f61750e06abcc0e5c28b7962
export PSP_PACMAN_VERSION=201bee8b3fbe4cffa2462395fb7cd5ce24ce9b7c

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

do_make_bdir

do_http_fetch pspdev "https://github.com/pspdev/pspdev/archive/${PSPDEV_VERSION}.tar.gz" 'tar xzf'

# Don't install packages (yet)
rm -f scripts/*-psp-packages.sh

# export PATH to please the toolchain.sh
export PATH=$PATH:$PSPDEV/bin

# We use this variable in the patches
export PACKAGE_DIR
# Use -e to stop on error
bash -e ./build-all.sh

do_clean_bdir

# Cleanup wget HSTS
rm -f $HOME/.wget-hsts

# Remove pip cache
rm -rf $HOME/.cache
