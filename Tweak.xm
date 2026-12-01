#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static NSString *const kLGPrefsPath = @"/var/mobile/Library/Preferences/com.lion19gs.liquidglass26.plist";
static NSString *const kLGNotifyName = @"com.lion19gs.liquidglass26/ReloadPrefs";

static BOOL lgEnabled = YES;
static BOOL lgDockEnabled = YES;
static BOOL lgWidgetsEnabled = YES;
static BOOL lgClockEnabled = YES;
static CGFloat lgGlassIntensity = 0.35;

static void LGLoadPrefs(void) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kLGPrefsPath];
    if (!prefs) {
        lgEnabled = YES;
        lgDockEnabled = YES;
        lgWidgetsEnabled = YES;
        lgClockEnabled = YES;
        lgGlassIntensity = 0.35;
        return;
    }

    id vEnabled = prefs[@"enabled"];
    lgEnabled = vEnabled ? [vEnabled boolValue] : YES;

    id vDock = prefs[@"dockEnabled"];
    lgDockEnabled = vDock ? [vDock boolValue] : YES;

    id vWidgets = prefs[@"widgetsEnabled"];
    lgWidgetsEnabled = vWidgets ? [vWidgets boolValue] : YES;

    id vClock = prefs[@"clockEnabled"];
    lgClockEnabled = vClock ? [vClock boolValue] : YES;

    id vIntensity = prefs[@"glassIntensity"];
    lgGlassIntensity = vIntensity ? [vIntensity floatValue] : 0.35;
}

static void LGPrefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    LGLoadPrefs();
    [[NSNotificationCenter defaultCenter] postNotificationName:@"LGRefreshGlassNotification" object:nil];
}

static void applyLiquidGlassToView(UIView *target, CGFloat radius, CGFloat intensity) {
    if (!target) return;

    target.layer.cornerRadius = radius;
    target.layer.masksToBounds = YES;

    CAGradientLayer *refraction = (CAGradientLayer *)[target.layer valueForKey:@"lgRefractionLayer"];
    if (!refraction) {
        refraction = [CAGradientLayer layer];
        refraction.startPoint = CGPointMake(0.05, 0.0);
        refraction.endPoint = CGPointMake(0.95, 1.0);
        [target.layer insertSublayer:refraction atIndex:0];
        [target.layer setValue:refraction forKey:@"lgRefractionLayer"];
    }
    refraction.frame = target.bounds;
    refraction.cornerRadius = radius;
    refraction.colors = @[
        (id)[UIColor colorWithWhite:1.0 alpha:MIN(0.55, intensity * 1.15)].CGColor,
        (id)[UIColor colorWithWhite:1.0 alpha:MIN(0.18, intensity * 0.35)].CGColor,
        (id)[UIColor colorWithWhite:0.85 alpha:MIN(0.25, intensity * 0.45)].CGColor
    ];

    CAShapeLayer *rim = (CAShapeLayer *)[target.layer valueForKey:@"lgRimLayer"];
    if (!rim) {
        rim = [CAShapeLayer layer];
        rim.fillColor = [UIColor clearColor].CGColor;
        rim.lineWidth = 1.0;
        [target.layer addSublayer:rim];
        [target.layer setValue:rim forKey:@"lgRimLayer"];
    }
    rim.frame = target.bounds;
    rim.strokeColor = [UIColor colorWithWhite:1.0 alpha:MIN(0.85, intensity + 0.30)].CGColor;
    rim.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(target.bounds, 0.5, 0.5) cornerRadius:radius].CGPath;
}

static void removeLiquidGlassFromView(UIView *target) {
    if (!target) return;
    CAGradientLayer *refraction = (CAGradientLayer *)[target.layer valueForKey:@"lgRefractionLayer"];
    if (refraction) {
        [refraction removeFromSuperlayer];
        [target.layer setValue:nil forKey:@"lgRefractionLayer"];
    }
    CAShapeLayer *rim = (CAShapeLayer *)[target.layer valueForKey:@"lgRimLayer"];
    if (rim) {
        [rim removeFromSuperlayer];
        [target.layer setValue:nil forKey:@"lgRimLayer"];
    }
}

@interface SBDockView : UIView
@property (nonatomic, strong, readonly) UIView *backgroundView;
@end

@interface WGWidgetPlatterView : UIView
@end

@interface SBUILegibilityLabel : UIView
@end

%hook SBDockView
- (void)layoutSubviews {
    %orig;
    LGLoadPrefs();
    UIView *bg = [self respondsToSelector:@selector(backgroundView)] ? [self backgroundView] : self;
    if (lgEnabled && lgDockEnabled) {
        applyLiquidGlassToView(bg, 24.0, lgGlassIntensity);
    } else {
        removeLiquidGlassFromView(bg);
    }
}
%end

%hook WGWidgetPlatterView
- (void)layoutSubviews {
    %orig;
    LGLoadPrefs();
    if (lgEnabled && lgWidgetsEnabled) {
        applyLiquidGlassToView(self, 18.0, lgGlassIntensity);
    } else {
        removeLiquidGlassFromView(self);
    }
}
%end

%hook SBUILegibilityLabel
- (void)layoutSubviews {
    %orig;
    LGLoadPrefs();
    if (lgEnabled && lgClockEnabled) {
        if (self.bounds.size.height >= 36.0 && self.bounds.size.width >= 60.0) {
            applyLiquidGlassToView(self, 12.0, lgGlassIntensity * 0.65);
        }
    } else {
        removeLiquidGlassFromView(self);
    }
}
%end

%ctor {
    LGLoadPrefs();
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        LGPrefsChanged,
        (__bridge CFStringRef)kLGNotifyName,
        NULL,
        CFNotificationSuspensionBehaviorCoalesce
    );
}
