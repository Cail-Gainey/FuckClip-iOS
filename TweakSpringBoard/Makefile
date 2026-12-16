include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FuckClipUI

FuckClipUI_FILES = \
	Tweak.xm \
	FCPromptViewController.m \
	FCPromptManager.m \
	../Shared/FCConfigStore.m \
	../Shared/FCIPCProtocol.m

FuckClipUI_CFLAGS = -fobjc-arc -I.. $(FC_SCHEME_CFLAGS)
FuckClipUI_FRAMEWORKS = UIKit Foundation CoreFoundation QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
