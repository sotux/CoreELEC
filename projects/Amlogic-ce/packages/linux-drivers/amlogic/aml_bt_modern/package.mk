# SPDX-License-Identifier: GPL-2.0+
# Copyright (C) 2025-present Team CoreELEC (https://coreelec.org)

PKG_NAME="aml_bt_modern"
PKG_VERSION="60d53522c1bff47a5f4ed1d263e4ed77028a598d"
PKG_SHA256="87d4582b5ab8d8848024d78a727ac9350ba7a2faf029c382e962d9e42da9a6c7"
PKG_ARCH="aarch64"
PKG_LICENSE="GPL-2.0+"
PKG_SITE="https://github.com/sotux"
PKG_URL="https://github.com/sotux/aml_bt_modern/archive/${PKG_VERSION}.tar.gz"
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

  FWDIR=${INSTALL}/$(get_full_firmware_dir)/aml
  mkdir -p ${FWDIR}

  if [ ! -d ${PKG_BUILD}/firmware ]; then
    echo "ERROR: missing firmware directory: ${PKG_BUILD}/firmware"
    return 1
  fi

  for fw in \
    w1_bt_fw_uart.bin \
    w1u_bt_fw_uart.bin \
    w1u_bt_fw_usb.bin \
    w2_bt_fw_uart.bin \
    w2_bt_fw_usb.bin \
    w2l_bt_15p4_fw_uart.bin \
    w2l_bt_15p4_fw_usb.bin \
    btd \
    btiw
  do
    if [ ! -f ${PKG_BUILD}/firmware/${fw} ]; then
      echo "ERROR: missing firmware file: ${PKG_BUILD}/firmware/${fw}"
      return 1
    fi
    cp ${PKG_BUILD}/firmware/${fw} ${FWDIR}/
  done
}
