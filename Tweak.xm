#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>

static NSString *const kChanged = @"com.codex.liquidcc12/preferences.changed";
static NSDictionary *Prefs(void) {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.codex.liquidcc12.plist"];
    return d ?: @{};
}
static BOOL Enabled(NSString *key, BOOL fallback) { return [Prefs()[key] respondsToSelector:@selector(boolValue)] ? [Prefs()[key] boolValue] : fallback; }
static CGFloat Number(NSString *key, CGFloat fallback) { return [Prefs()[key] respondsToSelector:@selector(floatValue)] ? [Prefs()[key] floatValue] : fallback; }

@interface CCUIControlCenterViewController : UIViewController @end

@interface LCCPageController : UIViewController <UIScrollViewDelegate>
@property(nonatomic,strong) UIScrollView *pages;
@property(nonatomic,strong) UIPageControl *dots;
@property(nonatomic,strong) UIButton *editButton;
@property(nonatomic,strong) UIVisualEffectView *glass;
- (void)showPage;
- (void)hidePage;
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
    CGFloat gap = 14, inset = 18;
    CGFloat cardWidth = (self.view.bounds.size.width - inset*2 - gap) / 2;
    NSArray *symbols = @[@"☾", @"☼", @"◉", @"▣", @"⌁", @"◌", @"◷", @"⚙"];
    NSArray *titles = @[@"Odak", @"Parlaklık", @"Fener", @"Kamera", @"Wi-Fi", @"Bluetooth", @"Kayıt", @"Ayarlar"];
    CGFloat tile = Number(@"TileScale", 1.0);
    CGFloat icon = Number(@"IconScale", 1.0);
    NSInteger shown = 0;
    for (NSInteger i = 0; i < titles.count; i++) {
        NSString *key = [NSString stringWithFormat:@"ShowTile%ld", (long)i];
        if (!Enabled(key, YES)) continue;
        NSInteger row = shown / 2, col = shown % 2;
        CGFloat x = inset + col*(cardWidth + gap), y = 72 + row*(106*tile + gap);
        UIButton *card = [UIButton buttonWithType:UIButtonTypeCustom];
        card.frame = CGRectMake(x, y, cardWidth, 106*tile);
        card.tag = i;
        card.backgroundColor = [UIColor colorWithWhite:1 alpha:0.19];
        card.layer.cornerRadius = Number(@"CornerRadius", 30) * 0.72;
        card.layer.borderWidth = 1;
        card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.30].CGColor;
        [card addTarget:self action:@selector(activateCard:) forControlEvents:UIControlEventTouchUpInside];
        UILabel *symbol = [[UILabel alloc] initWithFrame:CGRectMake(0, 14, cardWidth, 45*icon)];
        symbol.text = symbols[i]; symbol.font = [UIFont systemFontOfSize:34*icon weight:UIFontWeightMedium];
        symbol.textAlignment = NSTextAlignmentCenter; symbol.textColor = UIColor.whiteColor;
        [card addSubview:symbol];
        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(8, 61*tile, cardWidth-16, 30)];
        title.text = titles[i]; title.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
        title.textAlignment = NSTextAlignmentCenter; title.textColor = UIColor.whiteColor;
        [card addSubview:title];
        [self.pages addSubview:card];
        shown++;
    }
    self.pages.contentSize = CGSizeMake(self.view.bounds.size.width, 72 + ceil(shown/2.0)*(106*tile + gap) + 24);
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
    [self.editButton addTarget:self action:@selector(openEditor) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.editButton];
}
- (void)openEditor {
    NSURL *url = [NSURL URLWithString:@"prefs:root=LiquidCC12Prefs"];
    UIApplication *app = UIApplication.sharedApplication;
    if ([app canOpenURL:url]) [app openURL:url options:@{} completionHandler:nil];
}
- (void)showPage { self.view.hidden = NO; self.view.alpha = 1; }
- (void)hidePage { self.view.hidden = YES; }
- (void)activateCard:(UIButton *)sender {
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

static void LCCShowPage(CCUIControlCenterViewController *controller, BOOL show) {
    LCCPageController *page = objc_getAssociatedObject(controller, @selector(viewDidLoad));
    if (!page) {
        page = [LCCPageController new];
        page.view.frame = controller.view.bounds;
        page.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        page.view.hidden = YES;
        objc_setAssociatedObject(controller, @selector(viewDidLoad), page, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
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
- (void)viewDidAppear:(BOOL)animated { %orig; LCCShowPage(self, NO); }
%end
%end

%group SwitchLabels
%hook UISwitch
- (void)didMoveToWindow {
    %orig;
    if (!Enabled(@"SwitchLabels", NO)) { self.onImage = nil; self.offImage = nil; return; }
    // iOS 12's native accessibility labels use 1/0. These custom images add the
    // requested ON/OFF text while retaining the system's thumb and hit target.
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(36, 20), NO, 0);
    NSDictionary *attrs = @{NSFontAttributeName:[UIFont systemFontOfSize:9 weight:UIFontWeightBold], NSForegroundColorAttributeName:UIColor.whiteColor};
    [@"ON" drawAtPoint:CGPointMake(2, 5) withAttributes:attrs];
    UIImage *on = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(36, 20), NO, 0);
    [@"OFF" drawAtPoint:CGPointMake(16, 5) withAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:8 weight:UIFontWeightBold], NSForegroundColorAttributeName:[UIColor darkGrayColor]}];
    UIImage *off = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    self.onImage = on;
    self.offImage = off;
}
%end
%end

%ctor {
    if ([[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) %init(LiquidControlCenter);
    %init(SwitchLabels);
}
