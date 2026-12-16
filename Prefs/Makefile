include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = FuckClipPrefs

FuckClipPrefs_FILES = \
	FCAppInfo.m \
	FCRootListController.m \
	FCAppListController.m \
	FCAppDetailController.m \
	FCLogListController.m \
	../Shared/FCConfigStore.m \
	../Shared/FCIPCProtocol.m

FuckClipPrefs_CFLAGS = -fobjc-arc -I.. $(FC_SCHEME_CFLAGS)
FuckClipPrefs_FRAMEWORKS = UIKit Foundation CoreFoundation QuartzCore
FuckClipPrefs_PRIVATE_FRAMEWORKS = Preferences
FuckClipPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p "$(THEOS_STAGING_DIR)$(THEOS_PACKAGE_INSTALL_PREFIX)/Library/PreferenceLoader/Preferences"$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist "$(THEOS_STAGING_DIR)$(THEOS_PACKAGE_INSTALL_PREFIX)/Library/PreferenceLoader/Preferences/FuckClipPrefs.plist"$(ECHO_END)
