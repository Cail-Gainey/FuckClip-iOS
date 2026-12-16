export THEOS_PACKAGE_SCHEME ?= rootless
export TARGET := iphone:clang:latest:14.0
export ARCHS = arm64 arm64e
export INSTALL_TARGET_PROCESSES = SpringBoard pasted Preferences

ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
export FC_SCHEME_CFLAGS = -DFC_SCHEME_ROOTHIDE=1
else ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
export FC_SCHEME_CFLAGS = -DFC_SCHEME_ROOTLESS=1
else
export FC_SCHEME_CFLAGS =
endif

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += TweakDaemon TweakSpringBoard Prefs

include $(THEOS_MAKE_PATH)/aggregate.mk
