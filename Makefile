#
# Copyright (C) 2013-2016 OpenWrt.org
# Copyright (C) 2017 Yousong Zhou
#
# This is free software, licensed under the GNU General Public License v2.
# See /LICENSE for more information.
#

include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/kernel.mk

PKG_VERSION:=2024.10
PKG_HASH:=b28daf4ac17e43156363078bf510297584137f6df50fced9b12df34f61a92fb0
PKG_MAINTAINER:=Atol Hub-19 project

UBOOT_USE_INTREE_DTC:=1

include $(INCLUDE_DIR)/u-boot.mk
include $(INCLUDE_DIR)/package.mk

define U-Boot/Default
  BUILD_TARGET:=sunxi
  UBOOT_IMAGE:=u-boot-sunxi-with-spl.bin
  UENV:=default
  HIDDEN:=1
endef

define U-Boot/atol_hub-19-r1
  NAME:=ATOL HUB-19 R1
  UENV:=atol-hub-19
  BUILD_SUBTARGET:=cortexa7
  BUILD_DEVICES:=atol_hub-19-r1
  UBOOT_IMAGE:=u-boot-dtb.img
endef

UBOOT_TARGETS := \
	atol_hub-19-r1

UBOOT_CONFIGURE_VARS += USE_PRIVATE_LIBGCC=yes

UBOOT_MAKE_FLAGS += \
	BL31=$(STAGING_DIR_IMAGE)/bl31_sunxi-$(ATF).bin SCP=/dev/null

ifeq ($(BUILD_VARIANT),atol_hub-19-r1)
  define Build/Prepare
		$(call Build/Prepare/Default)
		$(INSTALL_DIR) $(PKG_BUILD_DIR)/configs
		$(CP) ./files/configs/* $(PKG_BUILD_DIR)/configs/
		$(CP) ./files/dts/*.dts $(PKG_BUILD_DIR)/arch/arm/dts/
		$(CP) ./files/vscode $(PKG_BUILD_DIR)/.vscode
  endef
endif

define Build/InstallDev
	$(INSTALL_DIR) $(STAGING_DIR_IMAGE)
	$(CP) $(PKG_BUILD_DIR)/$(UBOOT_IMAGE) $(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-u-boot-with-spl.bin
	mkimage -C none -A arm -T script -d uEnv-$(UENV).txt \
		$(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-boot.scr
endef

#	$(CP) $(PKG_BUILD_DIR)/$(UBOOT_IMAGE) $(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-u-boot-with-spl.bin
ifeq ($(BUILD_VARIANT),atol_hub-19-r1)
  define Build/InstallDev
	$(INSTALL_DIR) $(STAGING_DIR_IMAGE)
	$(CP) $(PKG_BUILD_DIR)/u-boot-sunxi-with-spl.bin $(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-u-boot-with-spl.bin
	mkimage -C none -A arm -T script -d uEnv-$(UENV).txt \
		$(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-boot.scr
	$(CP) $(PKG_BUILD_DIR)/spl/sunxi-spl-with-ecc.bin \
		$(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-sunxi-spl-with-ecc.bin
	$(CP) $(PKG_BUILD_DIR)/u-boot-dtb.img \
		$(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-u-boot-dtb.img
  endef

  define Package/u-boot/install
	$(call Package/u-boot/install/default,$(1))
	$(CP) $(STAGING_DIR_IMAGE)/$(BUILD_DEVICES)-sunxi-spl-with-ecc.bin \
		$(1)/sunxi-spl-with-ecc.bin
  endef
endif

$(eval $(call BuildPackage/U-Boot))
