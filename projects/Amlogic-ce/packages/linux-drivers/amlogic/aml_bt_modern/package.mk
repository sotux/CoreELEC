# SPDX-License-Identifier: GPL-2.0+
# Copyright (C) 2025-present Team CoreELEC (https://coreelec.org)

PKG_NAME="aml_bt_modern"
PKG_VERSION="master"
PKG_SHA256=""
PKG_ARCH="aarch64"
PKG_LICENSE="GPL-2.0+"
PKG_SITE="https://github.com/sotux"
PKG_URL="https://github.com/sotux/aml_bt_modern.git"
PKG_GIT_CLONE_BRANCH="master"
PKG_DEPENDS_TARGET="toolchain linux"
PKG_NEED_UNPACK="${LINUX_DEPENDS}"
PKG_LONGDESC="Modern Amlogic Bluetooth Driver - Replaces aml_bt/w1-aml/w2-aml with unified implementation (Phase 4 Complete)"
PKG_IS_KERNEL_PKG="yes"
PKG_TOOLCHAIN="manual"

make_target() {
  echo ""
  echo "build aml_bt_modern kernel modules..."
  kernel_make -C ${PKG_BUILD} \
    M=${PKG_BUILD} \
    KERNEL_SRC=$(kernel_path) \
    CONFIG_AML_BT_CORE=m \
    CONFIG_AML_BT_HCI_UART=m \
    CONFIG_AML_BT_UART_AM57XX=m \
    CONFIG_AML_BT_SDIO=m \
    CONFIG_AML_BT_USB=m \
    modules
}

makeinstall_target() {
  mkdir -p ${INSTALL}/$(get_full_module_dir)/aml
  
  # Install all kernel modules
  find ${PKG_BUILD} -name "*.ko" -type f -not -path '*/\.*' -exec cp {} ${INSTALL}/$(get_full_module_dir)/aml \;

  mkdir -p ${INSTALL}/$(get_full_firmware_dir)/aml
  
  # Install firmware if present
  if [ -d ${PKG_BUILD}/firmware ]; then
    find ${PKG_BUILD}/firmware -type f \( -name "*.bin" -o -name "*.conf" \) \
      -not -path '*/\.*' -exec cp {} ${INSTALL}/$(get_full_firmware_dir)/aml \; 2>/dev/null || true
  fi
}
