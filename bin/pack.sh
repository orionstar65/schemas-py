#!/bin/bash

source build-system/set-version.sh
BUILD_VER_ESC=${BUILD_VERSION//./\\.}
msg " BUILD_VER_ESC: ${BUILD_VER_ESC}"

rm -f ./pryon-api-proto.zip pryon-api-proto/setup.py
cp -f setup.py pryon-api-proto/
sed -r "s/0\.1/${BUILD_VER_ESC}/g" > pryon-api-proto/setup.py < ./setup.py
zip -r ./pryon-api-proto.zip pryon-api-proto
