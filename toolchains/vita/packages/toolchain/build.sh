#! /bin/sh

VITA_VERSION=20260825.611.1
VITA_SHA256=09616445bdf8f33ec3452275dccf5191bdc259a4b4c47ccbd9ca2a6f5f61bcae

PACKAGE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HELPERS_DIR=$PACKAGE_DIR/../..
. $HELPERS_DIR/functions.sh

do_make_bdir

BASE_URL="https://github.com/vitasdk/autobuilds/releases/download/sdk-snapshot-${VITA_VERSION}"

# First, fetch the pacman DB
mkdir -p pacman-db && cd pacman-db
do_http_fetch vitasdk-core "${BASE_URL}/x86_64-linux-gnu.db" 'tar xzf' "sha256:${VITA_SHA256}"

CORE_FILENAME=$(sed -n '/%FILENAME%/{n;p}' desc)
CORE_SHA256=$(sed -n '/%SHA256SUM%/{n;p}' desc)
CORE_URL="${BASE_URL}/${CORE_FILENAME}"

cd ../..

wget --no-hsts --progress=dot "${CORE_URL}" -O "${CORE_FILENAME}"

if [ "$(sha256sum "${CORE_FILENAME}" |cut -f1 -d' ')" != "${CORE_SHA256}" ]; then
	error "BUG: Invalid checksum"
fi

mkdir vitasdk-core

tar -C vitasdk-core --no-same-owner --no-same-permissions -xJf "${CORE_FILENAME}"

cd vitasdk-core

do_patch core

rm -f .BUILDINFO .PKGINFO .MTREE
cp -a . "$DESTDIR/$VITASDK"

do_clean_bdir
