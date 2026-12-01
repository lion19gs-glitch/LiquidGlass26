TARGET := iphone:clang:12.2:12.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidGlass26
LiquidGlass26_FILES = Tweak.xm
LiquidGlass26_CFLAGS = -fobjc-arc
LiquidGlass26_FRAMEWORKS = UIKit CoreGraphics QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
