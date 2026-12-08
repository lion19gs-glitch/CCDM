#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>

static NSString *const kChanged = @"com.codex.liquidcc12/preferences.changed";
static NSDictionary *Prefs(void) {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.codex.liquidcc12.plist"];
    return d ?: @{};
}
static void SetPref(NSString *key, id value) {
    NSMutableDictionary *d = [Prefs() mutableCopy];
    d[key] = value;
    [d writeToFile:@"/var/mobile/Library/Preferences/com.codex.liquidcc12.plist" atomically:YES];
    CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, CFSTR("com.codex.liquidcc12"));
    CFPreferencesAppSynchronize(CFSTR("com.codex.liquidcc12"));
}
static BOOL Enabled(NSString *key, BOOL fallback) { return [Prefs()[key] respondsToSelector:@selector(boolValue)] ? [Prefs()[key] boolValue] : fallback; }
static CGFloat Number(NSString *key, CGFloat fallback) { return [Prefs()[key] respondsToSelector:@selector(floatValue)] ? [Prefs()[key] floatValue] : fallback; }

@interface CCUIControlCenterViewController : UIViewController @end
@interface SBControlCenterController : UIViewController @end

@interface LCCPageController : UIViewController <UIScrollViewDelegate>
@property(nonatomic,strong) UIScrollView *pages;
@property(nonatomic,strong) UIPageControl *dots;
@property(nonatomic,strong) UIButton *editButton;
@property(nonatomic,strong) UIButton *addButton;
@property(nonatomic,weak) UIButton *launcher;
@property(nonatomic,strong) UIVisualEffectView *glass;
@property(nonatomic,strong) NSMutableArray<UIButton *> *cards;
@property(nonatomic,assign,getter=isEditing) BOOL editing;
- (void)showPage;
- (void)hidePage;
- (void)launchEditor;
- (void)rebuildCards;
@end

@implementation LCCPageController
- (void)loadView {
    self.view = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;
    self.pages = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    self.pages.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.pages.pagingEnabled = NO;
    self.pages.alwaysBounceVertical = YES;
    self.pages.showsVerticalScrollIndicator = NO;
    self.pages.delegate = self;
    [self.view addSubview:self.pages];
    self.glass = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleLight]];
    self.glass.frame = self.pages.bounds;
    self.glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.glass.userInteractionEnabled = NO;
    if (Enabled(@"LiquidGlass", YES)) [self.view insertSubview:self.glass atIndex:0];
    self.pages.backgroundColor = [UIColor colorWithWhite:1 alpha:0.10];
    self.pages.layer.cornerRadius = Number(@"CornerRadius", 30);
    self.pages.layer.borderWidth = 1;
    self.pages.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.28].CGColor;
    self.pages.layer.masksToBounds = YES;
    [self rebuildCards];
    self.dots = [[UIPageControl alloc] initWithFrame:CGRectMake(0, self.view.bounds.size.height - 38, self.view.bounds.size.width, 24)];
    self.dots.numberOfPages = 2;
    self.dots.currentPage = 1;
    self.dots.userInteractionEnabled = NO;
    [self.view addSubview:self.dots];
    self.editButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.editButton.frame = CGRectMake(self.view.bounds.size.width - 58, 12, 46, 46);
    self.editButton.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin;
    [self.editButton setTitle:@"✎" forState:UIControlStateNormal];
    self.editButton.titleLabel.font = [UIFont systemFontOfSize:27 weight:UIFontWeightMedium];
    [self.editButton addTarget:self action:@selector(toggleEditMode) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.editButton];
    self.addButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.addButton.frame = CGRectMake(14, 12, 46, 46);
    self.addButton.hidden = YES;
    [self.addButton setTitle:@"+" forState:UIControlStateNormal];
    self.addButton.titleLabel.font = [UIFont systemFontOfSize:29 weight:UIFontWeightMedium];
    [self.addButton addTarget:self action:@selector(showAddMenu) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.addButton];
}
- (void)toggleEditMode {
    self.editing = !self.editing;
    [self.editButton setTitle:self.editing ? @"✓" : @"✎" forState:UIControlStateNormal];
    self.addButton.hidden = !self.editing;
    self.editButton.backgroundColor = self.editing ? [UIColor colorWithWhite:1 alpha:0.20] : UIColor.clearColor;
    for (UIButton *card in self.cards) card.alpha = self.editing ? 0.72 : 1.0;
}
- (void)launchEditor {
    [self showPage];
    if (!self.editing) [self toggleEditMode];
}
- (void)showAddMenu {
    NSArray *names = @[@"Odak", @"Parlaklık", @"Fener", @"Kamera", @"Wi-Fi", @"Bluetooth", @"Ekran Kaydı", @"Ayarlar"];
    UIAlertController *menu = [UIAlertController alertControllerWithTitle:@"Kart ekle" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSInteger i = 0; i < names.count; i++) {
        NSString *key = [NSString stringWithFormat:@"ShowTile%ld", (long)i];
        if (Enabled(key, YES)) continue;
        [menu addAction:[UIAlertAction actionWithTitle:names[i] style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *a) { SetPref(key, @YES); [self rebuildCards]; }]];
    }
    [menu addAction:[UIAlertAction actionWithTitle:@"Vazgeç" style:UIAlertActionStyleCancel handler:nil]];
    menu.popoverPresentationController.sourceView = self.addButton;
    menu.popoverPresentationController.sourceRect = self.addButton.bounds;
    [self presentViewController:menu animated:YES completion:nil];
}
- (void)rebuildCards {
    for (UIView *view in self.pages.subviews) [view removeFromSuperview];
    self.cards = [NSMutableArray array];
    CGFloat gap = 14, inset = 18;
    CGFloat cardWidth = (self.view.bounds.size.width - inset*2 - gap) / 2;
    NSArray *symbols = @[@"☾", @"☼", @"◉", @"▣", @"⌁", @"◌", @"◷", @"⚙"];
    NSArray *titles = @[@"Odak", @"Parlaklık", @"Fener", @"Kamera", @"Wi-Fi", @"Bluetooth", @"Kayıt", @"Ayarlar"];
    CGFloat tile = Number(@"TileScale", 1.0), icon = Number(@"IconScale", 1.0);
    NSInteger shown = 0;
    for (NSInteger i = 0; i < titles.count; i++) {
        NSString *key = [NSString stringWithFormat:@"ShowTile%ld", (long)i];
        if (!Enabled(key, YES)) continue;
        NSInteger row = shown / 2, col = shown % 2;
        CGFloat x = inset + col*(cardWidth + gap), y = 72 + row*(106*tile + gap);
        UIButton *card = [UIButton buttonWithType:UIButtonTypeCustom];
        card.frame = CGRectMake(x, y, cardWidth, 106*tile); card.tag = i;
        card.backgroundColor = [UIColor colorWithWhite:1 alpha:0.19];
        card.layer.cornerRadius = Number(@"CornerRadius", 30) * 0.72;
        card.layer.borderWidth = 1; card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.30].CGColor;
        [card addTarget:self action:@selector(activateCard:) forControlEvents:UIControlEventTouchUpInside];
        UILabel *symbol = [[UILabel alloc] initWithFrame:CGRectMake(0, 14, cardWidth, 45*icon)];
        symbol.text = symbols[i]; symbol.font = [UIFont systemFontOfSize:34*icon weight:UIFontWeightMedium];
        symbol.textAlignment = NSTextAlignmentCenter; symbol.textColor = UIColor.whiteColor; [card addSubview:symbol];
        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(8, 61*tile, cardWidth-16, 30)];
        title.text = titles[i]; title.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
        title.textAlignment = NSTextAlignmentCenter; title.textColor = UIColor.whiteColor; [card addSubview:title];
        [self.pages addSubview:card]; [self.cards addObject:card]; shown++;
    }
    self.pages.contentSize = CGSizeMake(self.view.bounds.size.width, 72 + ceil(shown/2.0)*(106*tile + gap) + 24);
    for (UIButton *card in self.cards) card.alpha = self.editing ? 0.72 : 1.0;
}
- (void)showPage { self.view.hidden = NO; self.view.alpha = 1; self.launcher.hidden = YES; }
- (void)hidePage { self.view.hidden = YES; self.launcher.hidden = NO; }
- (void)activateCard:(UIButton *)sender {
    if (self.editing) {
        SetPref([NSString stringWithFormat:@"ShowTile%ld", (long)sender.tag], @NO);
        [self rebuildCards];
        return;
    }
    NSArray *urls = @[@"App-prefs:root=DO_NOT_DISTURB", @"App-prefs:root=DISPLAY", @"", @"camera://", @"App-prefs:root=WIFI", @"App-prefs:root=Bluetooth", @"App-prefs:root=ControlCenter", @"App-prefs:"];
    NSInteger i = sender.tag;
    if (i == 2) {
        AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
        if ([device hasTorch] && [device lockForConfiguration:nil]) {
            // AVCaptureTorchMode uses 0 = Off and 1 = On. Numeric enum values
            // avoid SDKs whose AVFoundation headers omit the named constants.
            device.torchMode = (AVCaptureTorchMode)(device.torchMode == (AVCaptureTorchMode)1 ? 0 : 1);
            [device unlockForConfiguration];
        }
        return;
    }
    if (i < urls.count && [urls[i] length]) {
        NSURL *url = [NSURL URLWithString:urls[i]];
        [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
    }
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    self.dots.currentPage = 1;
}
@end

static char kLCCPageKey;
static char kLCCLauncherKey;
static BOOL LCCHasControlCenterParent(UIViewController *controller) {
    UIViewController *parent = controller.parentViewController;
    while (parent) {
        if ([NSStringFromClass(parent.class) isEqualToString:@"SBControlCenterController"]) return YES;
        parent = parent.parentViewController;
    }
    return NO;
}
static void LCCShowPage(UIViewController *controller, BOOL show) {
    LCCPageController *page = objc_getAssociatedObject(controller, &kLCCPageKey);
    if (!page) {
        page = [LCCPageController new];
        page.view.frame = controller.view.bounds;
        page.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        page.view.hidden = YES;
        objc_setAssociatedObject(controller, &kLCCPageKey, page, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [controller addChildViewController:page];
        [controller.view addSubview:page.view];
        [page didMoveToParentViewController:controller];
        UISwipeGestureRecognizer *down = [[UISwipeGestureRecognizer alloc] initWithTarget:page action:@selector(showPage)];
        down.direction = UISwipeGestureRecognizerDirectionDown;
        [controller.view addGestureRecognizer:down];
        UISwipeGestureRecognizer *up = [[UISwipeGestureRecognizer alloc] initWithTarget:page action:@selector(hidePage)];
        up.direction = UISwipeGestureRecognizerDirectionUp;
        [page.view addGestureRecognizer:up];
    }
    UIButton *launcher = objc_getAssociatedObject(controller, &kLCCLauncherKey);
    if (!launcher) {
        launcher = [UIButton buttonWithType:UIButtonTypeSystem];
        launcher.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin;
        [launcher setTitle:@"✎" forState:UIControlStateNormal];
        [launcher setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        launcher.titleLabel.font = [UIFont systemFontOfSize:25 weight:UIFontWeightMedium];
        launcher.backgroundColor = [UIColor colorWithWhite:0 alpha:0.28];
        launcher.layer.cornerRadius = 22;
        launcher.frame = CGRectMake(controller.view.bounds.size.width - 56, controller.view.safeAreaInsets.top + 8, 44, 44);
        [launcher addTarget:page action:@selector(launchEditor) forControlEvents:UIControlEventTouchUpInside];
        [controller.view addSubview:launcher];
        page.launcher = launcher;
        objc_setAssociatedObject(controller, &kLCCLauncherKey, launcher, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    launcher.hidden = show;
    if (show) [page showPage]; else [page hidePage];
}

%group LiquidControlCenter
%hook CCUIControlCenterViewController
- (void)viewDidLoad {
    %orig;
    if (!Enabled(@"Enabled", YES)) return;
    // Keep Apple's existing Control Center and its real controls intact. The glass
    // treatment is applied to its module surfaces; page navigation remains native.
    if (Enabled(@"LiquidGlass", YES)) {
        for (UIView *v in self.view.subviews) {
            NSString *name = NSStringFromClass(v.class);
            if ([name containsString:@"Module"] || [name containsString:@"Container"]) {
                v.layer.cornerRadius = Number(@"CornerRadius", 28.0);
                v.layer.masksToBounds = YES;
                v.layer.borderWidth = 1.0;
                v.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.24].CGColor;
                v.backgroundColor = [UIColor colorWithWhite:1 alpha:0.10];
            }
        }
    }
}
- (void)viewDidAppear:(BOOL)animated { %orig; if (!LCCHasControlCenterParent(self)) LCCShowPage(self, NO); }
%end
%hook SBControlCenterController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    if (!LCCHasControlCenterParent(self)) LCCShowPage(self, NO);
}
%end
%end

static const void *kOnLabelKey = &kOnLabelKey;
static const void *kOffLabelKey = &kOffLabelKey;
static void LCCUpdateSwitchLabels(UISwitch *sw) {
    UILabel *onLabel = objc_getAssociatedObject(sw, kOnLabelKey);
    UILabel *offLabel = objc_getAssociatedObject(sw, kOffLabelKey);
    if (!Enabled(@"SwitchLabels", YES)) {
        [onLabel removeFromSuperview]; [offLabel removeFromSuperview];
        objc_setAssociatedObject(sw, kOnLabelKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(sw, kOffLabelKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return;
    }
    if (!onLabel) {
        onLabel = [UILabel new]; onLabel.text = @"ON";
        onLabel.font = [UIFont systemFontOfSize:8 weight:UIFontWeightBold];
        onLabel.textColor = UIColor.whiteColor; onLabel.textAlignment = NSTextAlignmentCenter;
        onLabel.userInteractionEnabled = NO; onLabel.backgroundColor = UIColor.clearColor;
        [sw addSubview:onLabel]; objc_setAssociatedObject(sw, kOnLabelKey, onLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (!offLabel) {
        offLabel = [UILabel new]; offLabel.text = @"OFF";
        offLabel.font = [UIFont systemFontOfSize:8 weight:UIFontWeightBold];
        offLabel.textColor = [UIColor colorWithWhite:0.32 alpha:1]; offLabel.textAlignment = NSTextAlignmentCenter;
        offLabel.userInteractionEnabled = NO; offLabel.backgroundColor = UIColor.clearColor;
        [sw addSubview:offLabel]; objc_setAssociatedObject(sw, kOffLabelKey, offLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    CGSize onSize = [onLabel sizeThatFits:CGSizeMake(CGFLOAT_MAX, sw.bounds.size.height)];
    CGSize offSize = [offLabel sizeThatFits:CGSizeMake(CGFLOAT_MAX, sw.bounds.size.height)];
    CGFloat y = (sw.bounds.size.height - MAX(onSize.height, offSize.height)) / 2.0;
    onLabel.frame = CGRectMake(2, y, onSize.width + 2, onSize.height);
    offLabel.frame = CGRectMake(sw.bounds.size.width - offSize.width - 3, y, offSize.width + 1, offSize.height);
    onLabel.hidden = !sw.on; offLabel.hidden = sw.on;
    onLabel.layer.zPosition = 3; offLabel.layer.zPosition = 3;
}
%group SwitchLabels
%hook UISwitch
- (void)layoutSubviews { %orig; LCCUpdateSwitchLabels(self); }
- (void)setOn:(BOOL)on animated:(BOOL)animated { %orig; LCCUpdateSwitchLabels(self); }
- (void)didMoveToWindow {
    %orig;
    LCCUpdateSwitchLabels(self);
}
%end
%end

%ctor {
    if ([[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) %init(LiquidControlCenter);
    %init(SwitchLabels);
}
