ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:12.0
THEOS_PACKAGE_SCHEME =
INSTALL_TARGET_PROCESSES = SpringBoard Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidCC12
LiquidCC12_FILES = Tweak.xm
LiquidCC12_CFLAGS = -fobjc-arc
LiquidCC12_FRAMEWORKS = UIKit QuartzCore AVFoundation
LiquidCC12_LIBRARIES = objc

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += preferences
include $(THEOS_MAKE_PATH)/aggregate.mk
