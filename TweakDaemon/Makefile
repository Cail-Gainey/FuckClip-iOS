include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FuckClipDaemon

FuckClipDaemon_FILES = \
	Tweak.xm \
	FCBlockHelper.m \
	FCDaemonIPC.m \
	../Shared/FCConfigStore.m \
	../Shared/FCIPCProtocol.m

FuckClipDaemon_CFLAGS = -fobjc-arc -I.. $(FC_SCHEME_CFLAGS)
# Strictly headless frameworks only (NEVER link UIKit into pasted daemon)
FuckClipDaemon_FRAMEWORKS = Foundation CoreFoundation Security

include $(THEOS_MAKE_PATH)/tweak.mk
