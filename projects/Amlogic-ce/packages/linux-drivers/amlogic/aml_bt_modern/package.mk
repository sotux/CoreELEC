# SPDX-License-Identifier: GPL-2.0+
# Copyright (C) 2025-present Team CoreELEC (https://coreelec.org)

PKG_NAME="aml_bt_modern"
PKG_VERSION="e0cc351c3d9e4c3d9fb9fa71dc3258365b2b93ae"
PKG_SHA256="e863417e434935aff2a4c77c0f075b0e10104d46abfcbd5c6ef5792f48d6e094"
PKG_ARCH="aarch64"
PKG_LICENSE="GPL-2.0+"
PKG_SITE="https://github.com/sotux"
PKG_URL="https://github.com/sotux/aml_bt_modern/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain linux"
PKG_NEED_UNPACK="${LINUX_DEPENDS}"
PKG_LONGDESC="Modern Amlogic BT/WiFi driver stack for W1/W2/W2L chips"
PKG_IS_KERNEL_PKG="yes"
PKG_TOOLCHAIN="manual"

make_target() {
  echo ""
  echo "build aml_bt_modern bluetooth kernel modules..."
  kernel_make -C ${PKG_BUILD} \
    M=${PKG_BUILD} \
    KERNEL_SRC=$(kernel_path) \
    CONFIG_AML_BT_CORE=m \
    CONFIG_AML_BT_HCI_UART=m \
    CONFIG_AML_BT_UART_AM57XX=m \
    CONFIG_AML_BT_SDIO=m \
    CONFIG_AML_BT_USB=m \
    modules

  echo ""
  echo "build aml_bt_modern W1 shared SDIO module..."
  kernel_make -C ${PKG_BUILD}/wifi/w1/vmac \
    M=${PKG_BUILD}/wifi/w1/vmac \
    KERNEL_SRC=$(kernel_path) \
    modules

  echo ""
  echo "build aml_bt_modern W1 mac80211 WiFi module..."
  kernel_make -C ${PKG_BUILD}/wifi/w1/mac80211 \
    M=${PKG_BUILD}/wifi/w1/mac80211 \
    KERNEL_SRC=$(kernel_path) \
    KBUILD_EXTRA_SYMBOLS=${PKG_BUILD}/wifi/w1/vmac/Module.symvers \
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
    aml_bt.conf \
    w1_wifi_fw.bin \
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

  if [ -f ${PKG_BUILD}/wifi/w1/vmac/aml_wifi_drv_cfg_0.conf ]; then
    cp ${PKG_BUILD}/wifi/w1/vmac/aml_wifi_drv_cfg_0.conf ${FWDIR}/
  fi

  for rf in ${PKG_BUILD}/wifi/w1/vmac/aml_wifi_rf*.txt; do
    [ -f "${rf}" ] && cp "${rf}" ${FWDIR}/
  done

  mkdir -p ${INSTALL}/usr/lib/modules-load.d
  cp ${PKG_DIR}/modules-load.d/zz-aml_bt_modern-wifi.conf ${INSTALL}/usr/lib/modules-load.d/

  mkdir -p ${INSTALL}/usr/lib/modprobe.d
  cp ${PKG_DIR}/modprobe.d/aml_bt_modern-wifi.conf ${INSTALL}/usr/lib/modprobe.d/
}

post_install() {
  rm -f ${INSTALL}/usr/lib/coreelec/aml-wifi-modern-loader
  rm -f ${INSTALL}/usr/lib/systemd/system/aml-wifi-modern.service
  rm -f ${INSTALL}/usr/lib/systemd/system/multi-user.target.wants/aml-wifi-modern.service
}
