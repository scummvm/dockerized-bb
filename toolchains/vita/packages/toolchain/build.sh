#! /bin/sh

# Install VitaSDK with the official bootstrap script from vdpm.
# It installs the toolchain of the given release channel and selects that
# channel, so that the vdpm package client can install packages afterwards.
# See https://vitasdk.org/vitasdk-web/releases.html for available channels.
VITASDK_CHANNEL=2026.08

BOOTSTRAP_URL=https://github.com/vitasdk/vdpm/releases/latest/download/bootstrap-vitasdk.sh

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

do_make_bdir

wget --no-hsts --progress=dot "$BOOTSTRAP_URL" -O bootstrap-vitasdk.sh
chmod +x bootstrap-vitasdk.sh

VITASDK_CHANNEL=$VITASDK_CHANNEL ./bootstrap-vitasdk.sh --install-dir "$VITASDK"

"$VITASDK"/bin/vdpm status

do_clean_bdir
