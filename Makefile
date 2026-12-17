export THEOS_PACKAGE_SCHEME ?= rootless
export TARGET ?= iphone:clang:16.5:14.0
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

# Re-sign staged binaries with clean bundle identifiers and mandatory CS_ADHOC (0x2)
# so iOS 15/16/17+ AMFI / Rootless / RootHide never reject them with code signature invalid.
after-stage::
	$(ECHO_NOTHING)set -e; \
	for pair in \
		"FuckClipDaemon.dylib:com.gainey.fuckclip.daemon" \
		"FuckClipUI.dylib:com.gainey.fuckclip.ui" \
		"FuckClipPrefs:com.gainey.fuckclip.prefs"; do \
		name="$${pair%%:*}"; ident="$${pair#*:}"; \
		for bin in $$(find "$(THEOS_STAGING_DIR)" -type f -name "$$name"); do \
			echo "==> Ad-hoc signing $$bin ($$ident)..."; \
			if [ "$$(uname -s)" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then \
				codesign -f -s - -i "$$ident" "$$bin"; \
			else \
				ldid -Cadhoc -S "-I$$ident" "$$bin"; \
				python3 "$(CURDIR)/scripts/sign_adhoc.py" "$$bin" "$$ident"; \
			fi; \
		done; \
	done$(ECHO_END)
