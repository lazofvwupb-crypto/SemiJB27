//
//  SemiJBViewController.m
//  SemiJB27 — 半越狱主面板
//

#import "SemiJBViewController.h"
#import "SemiJBManager.h"

@interface SemiJBViewController ()

@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *stateLabel;
@property (nonatomic, strong) UITextView *reportView;
@property (nonatomic, strong) UIButton *activateButton;
@property (nonatomic, strong) UIButton *injectButton;
@property (nonatomic, strong) UIButton *deactivateButton;
@property (nonatomic, strong) UISwitch *autoSwitch;
@property (nonatomic, strong) UIButton *closeButton;

@end

@implementation SemiJBViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    self.title = @"半越狱 · SemiJB27";
    [self buildUI];
    [self refreshStatus];
}

- (void)buildUI {
    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 14;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.topAnchor constant:12],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.trailingAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.bottomAnchor constant:-24],
        [stack.widthAnchor constraintEqualToAnchor:scroll.widthAnchor],
    ]];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"SemiJB27 半越狱";
    self.titleLabel.font = [UIFont boldSystemFontOfSize:26];
    [stack addArrangedSubview:self.titleLabel];

    self.stateLabel = [[UILabel alloc] init];
    self.stateLabel.numberOfLines = 0;
    self.stateLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    [stack addArrangedSubview:self.stateLabel];

    self.activateButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.activateButton setTitle:@"一键启用半越狱" forState:UIControlStateNormal];
    self.activateButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [self.activateButton addTarget:self action:@selector(activateTapped)
                  forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:self.activateButton];

    self.injectButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.injectButton setTitle:@"应用用户空间注入" forState:UIControlStateNormal];
    [self.injectButton addTarget:self action:@selector(injectTapped)
                forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:self.injectButton];

    self.deactivateButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.deactivateButton setTitle:@"关闭半越狱会话" forState:UIControlStateNormal];
    self.deactivateButton.tintColor = [UIColor systemRedColor];
    [self.deactivateButton addTarget:self action:@selector(deactivateTapped)
                    forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:self.deactivateButton];

    UIStackView *autoRow = [[UIStackView alloc] init];
    autoRow.axis = UILayoutConstraintAxisHorizontal;
    autoRow.alignment = UIStackViewAlignmentCenter;
    UILabel *autoLabel = [[UILabel alloc] init];
    autoLabel.text = @"启动时自动激活";
    self.autoSwitch = [[UISwitch alloc] init];
    [self.autoSwitch addTarget:self action:@selector(autoChanged:)
              forControlEvents:UIControlEventValueChanged];
    [autoRow addArrangedSubview:autoLabel];
    [autoRow addArrangedSubview:self.autoSwitch];
    [stack addArrangedSubview:autoRow];

    self.reportView = [[UITextView alloc] init];
    self.reportView.editable = NO;
    self.reportView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.reportView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    self.reportView.layer.cornerRadius = 8;
    self.reportView.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
    [self.reportView.heightAnchor constraintEqualToConstant:260].active = YES;
    [stack addArrangedSubview:self.reportView];

    self.closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.closeButton setTitle:@"进入工具箱（Installer / 文件 / 高级功能）" forState:UIControlStateNormal];
    [self.closeButton addTarget:self action:@selector(closeTapped)
               forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:self.closeButton];
}


- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (![SemiJBManager isActivated] && [SemiJBManager isVulnerableIOS] && [SemiJBManager matchedProfile]) {
        [self activateTapped];
    }
}

- (void)refreshStatus {
    BOOL active = [SemiJBManager isActivated];
    NSDictionary *profile = [SemiJBManager matchedProfile];
    if (active) {
        self.stateLabel.text = @"状态：已激活（内核 R/W 可用，重启后失效）";
        self.stateLabel.textColor = [UIColor systemGreenColor];
    } else if (![SemiJBManager isVulnerableIOS]) {
        self.stateLabel.text = @"状态：系统不受支持（iOS 27.3+ 已修复）";
        self.stateLabel.textColor = [UIColor systemRedColor];
    } else if (!profile) {
        self.stateLabel.text = @"状态：缺少当前机型/build 的精确 profile";
        self.stateLabel.textColor = [UIColor systemOrangeColor];
    } else {
        self.stateLabel.text = @"状态：未激活，点击「一键启用半越狱」";
        self.stateLabel.textColor = [UIColor systemBlueColor];
    }
    self.autoSwitch.on = [SemiJBManager autoActivate];
    self.reportView.text = [SemiJBManager statusReport];
}

- (void)appendLine:(NSString *)line {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSMutableString *t = [self.reportView.text mutableCopy] ?: [NSMutableString string];
        [t appendFormat:@"%@\n", line];
        self.reportView.text = t;
    });
}

- (void)activateTapped {
    self.activateButton.enabled = NO;
    [SemiJBManager activateWithProgress:^(NSString *line) {
        [self appendLine:line];
    } completion:^(BOOL ok, NSString *message) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.activateButton.enabled = YES;
            [self appendLine:message];
            [self refreshStatus];
        });
    }];
}

- (void)injectTapped {
    [SemiJBManager applyInjectionWithCompletion:^(NSString *message) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self appendLine:message];
        });
    }];
}

- (void)deactivateTapped {
    [SemiJBManager deactivate];
    [self appendLine:@"[*] 正在关闭半越狱会话..."];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [self appendLine:@"[+] 已关闭（如需完全恢复请重启设备）"];
        [self refreshStatus];
    });
}

- (void)autoChanged:(UISwitch *)sender {
    [SemiJBManager setAutoActivate:sender.on];
    [self appendLine:[NSString stringWithFormat:@"[*] 启动自动激活已%@",
                      sender.on ? @"开启" : @"关闭"]];
}

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
