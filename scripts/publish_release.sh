#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/publish_release.sh <versionName> <versionCode> "<changelog>"
VERSION_NAME="${1:?Missing versionName, e.g. 1.3.2}"
VERSION_CODE="${2:?Missing versionCode, e.g. 10}"
CHANGELOG="${3:-Cập nhật tính năng và cải thiện trải nghiệm ứng dụng.}"
REPO="paven1910-cloud/bsngoc-threads-studio"
APK_PATH="/home/antigravity/bsngoc_threads_studio/build/app/outputs/flutter-apk/app-release.apk"
TMP_DIR="$(mktemp -d)"

cp "${APK_PATH}" "${TMP_DIR}/BSNgoc_Threads_Studio.apk"
cat > "${TMP_DIR}/latest.json" <<EOF
{
  "versionCode": ${VERSION_CODE},
  "versionName": "${VERSION_NAME}",
  "apkUrl": "https://github.com/${REPO}/raw/releases/BSNgoc_Threads_Studio.apk?v=${VERSION_CODE}",
  "changelog": "${CHANGELOG}"
}
EOF

git -C "${TMP_DIR}" init -b releases
git -C "${TMP_DIR}" config user.name "BS Ngoc Studio"
git -C "${TMP_DIR}" config user.email "paven1910-cloud@users.noreply.github.com"
git -C "${TMP_DIR}" add latest.json BSNgoc_Threads_Studio.apk
git -C "${TMP_DIR}" commit -m "Release v${VERSION_NAME} (build ${VERSION_CODE})"
git -C "${TMP_DIR}" remote add origin "https://github.com/${REPO}.git"
git -C "${TMP_DIR}" push -f origin releases

rm -rf "${TMP_DIR}"
echo "Published v${VERSION_NAME} (build ${VERSION_CODE}) to https://raw.githubusercontent.com/${REPO}/releases/latest.json"
