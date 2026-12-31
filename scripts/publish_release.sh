#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/publish_release.sh <versionName> <versionCode> "<changelog>"
VERSION_NAME="${1:?Missing versionName, e.g. 1.3.2}"
VERSION_CODE="${2:?Missing versionCode, e.g. 10}"
CHANGELOG="${3:-Cập nhật tính năng và cải thiện trải nghiệm ứng dụng.}"
REPO="paven1910-cloud/bsngoc-threads-studio"
TAG="v${VERSION_NAME}"
APK_PATH="/home/antigravity/bsngoc_threads_studio/build/app/outputs/flutter-apk/app-release.apk"
TMP_DIR="$(mktemp -d)"

cp "${APK_PATH}" "${TMP_DIR}/BSNgoc_Threads_Studio.apk"
cat > "${TMP_DIR}/latest.json" <<EOF
{
  "versionCode": ${VERSION_CODE},
  "versionName": "${VERSION_NAME}",
  "apkUrl": "https://github.com/${REPO}/releases/download/${TAG}/BSNgoc_Threads_Studio.apk",
  "changelog": "${CHANGELOG}"
}
EOF

gh release create "${TAG}" \
  "${TMP_DIR}/BSNgoc_Threads_Studio.apk" \
  "${TMP_DIR}/latest.json" \
  --repo "${REPO}" \
  --title "BS. Ngọc Studio ${TAG}" \
  --notes "${CHANGELOG}" \
  --latest

rm -rf "${TMP_DIR}"
echo "Published ${TAG} to https://github.com/${REPO}/releases/tag/${TAG}"
