#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${RUNNER_TEMP:-/tmp}/lede-custom-luci-apps"
ISTORE_REF="${ISTORE_REF:-main}"
OPENLIST_REF="${OPENLIST_REF:-main}"
# The 25.12 feed dropped TurboACC. Keep the FW3-compatible app from our
# previous build, including its translations, without downgrading LuCI.
TURBOACC_REF="9f2b84adca16c07a32c13cf27c1614331890cef3"
LUCI_DIR="${ROOT_DIR}/feeds/luci"

rm -rf "${WORK_DIR}"
mkdir -p "${WORK_DIR}"

if [[ ! -f "${LUCI_DIR}/applications/luci-app-turboacc/Makefile" ]]; then
  echo "Restoring luci-app-turboacc from coolsnowwolf/luci@${TURBOACC_REF}"
  git -C "${LUCI_DIR}" fetch --depth 1 --no-tags origin "${TURBOACC_REF}"
  git -C "${LUCI_DIR}" archive "${TURBOACC_REF}" applications/luci-app-turboacc |
    tar -x -C "${LUCI_DIR}"
  (cd "${ROOT_DIR}" && ./scripts/feeds update -i luci)
fi

echo "Fetching luci-app-store from linkease/istore@${ISTORE_REF}"
git clone --depth 1 --branch "${ISTORE_REF}" https://github.com/linkease/istore.git "${WORK_DIR}/istore"

mkdir -p "${ROOT_DIR}/package/custom"
for package_name in luci-app-store luci-lib-taskd luci-lib-xterm taskd; do
  rm -rf "${ROOT_DIR}/package/custom/${package_name}"
  cp -a "${WORK_DIR}/istore/luci/${package_name}" "${ROOT_DIR}/package/custom/"
done

echo "Fetching luci-app-openlist2 from sbwml/luci-app-openlist2@${OPENLIST_REF}"
git clone --depth 1 --branch "${OPENLIST_REF}" https://github.com/sbwml/luci-app-openlist2.git "${WORK_DIR}/openlist2"

for package_name in openlist2 luci-app-openlist2; do
  rm -rf "${ROOT_DIR}/package/custom/${package_name}"
  cp -a "${WORK_DIR}/openlist2/${package_name}" "${ROOT_DIR}/package/custom/"
done

echo "Custom LuCI packages are ready."
