#import "FCRootListController.h"
#import "FCAppListController.h"
#import "FCLogListController.h"
#import "../Shared/FCPaths.h"
#import "../Shared/FCTypes.h"
#import "../Shared/FCConfigStore.h"
#import "../Shared/FCIPCProtocol.h"
#import <notify.h>

@interface FCRootListController ()
@property (nonatomic, assign) int configNotifyToken;
@end

@implementation FCRootListController

- (instancetype)init {
    self = [super init];
    if (self) {
        _configNotifyToken = NOTIFY_TOKEN_INVALID;
    }
    return self;
}

- (void)dealloc {
    if (_configNotifyToken != NOTIFY_TOKEN_INVALID) {
        notify_cancel(_configNotifyToken);
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"FuckClip";
    [self setupBannerHeader];

    __weak typeof(self) weakSelf = self;
    notify_register_dispatch(FCNotifyConfigChanged, &_configNotifyToken, dispatch_get_main_queue(), ^(int token) {
        [[FCConfigStore sharedStore] reload];
        [weakSelf reloadSpecifiers];
    });
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [[FCConfigStore sharedStore] reload];
    [self reloadSpecifiers];
}

- (void)setupBannerHeader {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 118.0)];

    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.10];
    card.layer.cornerRadius = 18.0;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    [header addSubview:card];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    titleLabel.text = @"FuckClip";
    titleLabel.font = [UIFont systemFontOfSize:26.0 weight:UIFontWeightHeavy];
    titleLabel.textColor = [UIColor labelColor];

    UILabel *subtitleLabel = [[UILabel alloc] init];
    subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    subtitleLabel.text = @"系统级剪贴板读写拦截 · 支持 iOS 14-16+";
    subtitleLabel.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightMedium];
    subtitleLabel.textColor = [UIColor secondaryLabelColor];

    UILabel *badgeLabel = [[UILabel alloc] init];
    badgeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    badgeLabel.text = [NSString stringWithFormat:@" %@ · v1.0.0 ", FCJailbreakSchemeName()];
    badgeLabel.font = [UIFont monospacedSystemFontOfSize:11.5 weight:UIFontWeightBold];
    badgeLabel.textColor = [UIColor systemBlueColor];
    badgeLabel.backgroundColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.15];
    badgeLabel.layer.cornerRadius = 7.0;
    badgeLabel.layer.cornerCurve = kCACornerCurveContinuous;
    badgeLabel.layer.masksToBounds = YES;

    [card addSubview:titleLabel];
    [card addSubview:subtitleLabel];
    [card addSubview:badgeLabel];

    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:header.topAnchor constant:12.0],
        [card.bottomAnchor constraintEqualToAnchor:header.bottomAnchor constant:-8.0],
        [card.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:16.0],
        [card.trailingAnchor constraintEqualToAnchor:header.trailingAnchor constant:-16.0],

        [titleLabel.topAnchor constraintEqualToAnchor:card.topAnchor constant:16.0],
        [titleLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18.0],

        [badgeLabel.centerYAnchor constraintEqualToAnchor:titleLabel.centerYAnchor],
        [badgeLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18.0],
        [badgeLabel.heightAnchor constraintEqualToConstant:24.0],

        [subtitleLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:6.0],
        [subtitleLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18.0],
        [subtitleLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18.0],
    ]];

    self.table.tableHeaderView = header;
}

#pragma mark - Specifiers

- (PSSpecifier *)switchSpecifierWithName:(NSString *)name key:(NSString *)key {
    PSSpecifier *spec = [PSSpecifier preferenceSpecifierNamed:name
                                                       target:self
                                                          set:@selector(setPreferenceValue:specifier:)
                                                          get:@selector(readPreferenceValue:)
                                                       detail:Nil
                                                         cell:PSSwitchCell
                                                         edit:Nil];
    [spec setProperty:key forKey:@"key"];
    spec.identifier = key;
    return spec;
}

- (PSSpecifier *)listSpecifierWithName:(NSString *)name
                                   key:(NSString *)key
                                values:(NSArray *)values
                                titles:(NSArray<NSString *> *)titles {
    Class listItemsCls = NSClassFromString(@"PSListItemsController");
    PSSpecifier *spec = [PSSpecifier preferenceSpecifierNamed:name
                                                       target:self
                                                          set:@selector(setPreferenceValue:specifier:)
                                                          get:@selector(readPreferenceValue:)
                                                       detail:listItemsCls
                                                         cell:PSLinkListCell
                                                         edit:Nil];
    [spec setProperty:key forKey:@"key"];
    spec.identifier = key;
    [spec setValues:values titles:titles];
    return spec;
}

- (PSSpecifier *)buttonSpecifierWithName:(NSString *)name action:(SEL)action destructive:(BOOL)destructive {
    PSSpecifier *spec = [PSSpecifier preferenceSpecifierNamed:name
                                                       target:self
                                                          set:NULL
                                                          get:NULL
                                                       detail:Nil
                                                         cell:PSButtonCell
                                                         edit:Nil];
    spec.buttonAction = action;
    if (destructive) {
        [spec setProperty:@(1) forKey:@"alignment"];
    }
    return spec;
}

- (NSArray<PSSpecifier *> *)specifiers {
    if (!_specifiers) {
        FCConfigStore *store = [FCConfigStore sharedStore];
        [store reload];
        NSUInteger ruleCount = [store allConfiguredRules].count;

        NSMutableArray<PSSpecifier *> *specs = [NSMutableArray array];

        // Section 1: Master Switch
        PSSpecifier *gMaster = [PSSpecifier groupSpecifierWithName:@"总开关"];
        [gMaster setProperty:@"通过拦截系统 pasted 守护进程实现全局监控，即使在 RootHide 下屏蔽插件注入的应用（如微信、支付宝、银行类）也同样生效。" forKey:@"footerText"];
        [specs addObject:gMaster];
        [specs addObject:[self switchSpecifierWithName:@"启用剪贴板读写拦截" key:@"enabled"]];

        // Section 2: Global Default Policy
        PSSpecifier *gDefault = [PSSpecifier groupSpecifierWithName:@"全局默认策略（未单独配置的应用）"];
        [gDefault setProperty:@"默认策略支持「询问 / 始终允许 / 始终拦截」；在应用单独配置中还支持「允许一次」与「拦截」一次性规则。" forKey:@"footerText"];
        [specs addObject:gDefault];

        NSArray *defaultPolicyValues = @[@(FCPolicyAsk), @(FCPolicyAlwaysAllow), @(FCPolicyAlwaysBlock)];
        NSArray *defaultPolicyTitles = @[@"询问（弹窗确认）", @"始终允许", @"始终拦截"];
        [specs addObject:[self listSpecifierWithName:@"默认读取策略 (Read)"
                                                 key:@"defaultReadPolicy"
                                              values:defaultPolicyValues
                                              titles:defaultPolicyTitles]];
        [specs addObject:[self listSpecifierWithName:@"默认写入策略 (Write)"
                                                 key:@"defaultWritePolicy"
                                              values:defaultPolicyValues
                                              titles:defaultPolicyTitles]];

        // Section 3: Per-App Rules & Activity Logs
        PSSpecifier *gApps = [PSSpecifier groupSpecifierWithName:@"应用配置与日志"];
        [specs addObject:gApps];

        NSString *appsTitle = [NSString stringWithFormat:@"应用单独配置（已配置 %lu 个）", (unsigned long)ruleCount];
        PSSpecifier *appsSpec = [self buttonSpecifierWithName:appsTitle action:@selector(openAppList) destructive:NO];
        appsSpec.cellType = PSLinkCell;
        appsSpec.identifier = @"fc_open_apps";
        [specs addObject:appsSpec];

        PSSpecifier *logsSpec = [self buttonSpecifierWithName:@"剪贴板拦截记录" action:@selector(openLogList) destructive:NO];
        logsSpec.cellType = PSLinkCell;
        logsSpec.identifier = @"fc_open_logs";
        [specs addObject:logsSpec];

        // Section 4: Popup & Interception Behavior
        PSSpecifier *gBehavior = [PSSpecifier groupSpecifierWithName:@"弹窗与行为设置"];
        [gBehavior setProperty:@"防刷屏冷却窗口用于合并单个粘贴动作触发的连续多次子查询，避免重复弹窗。" forKey:@"footerText"];
        [specs addObject:gBehavior];

        [specs addObject:[self switchSpecifierWithName:@"弹窗显示内容预览" key:@"showContentPreview"]];
        [specs addObject:[self listSpecifierWithName:@"弹窗自动拦截倒计时"
                                                 key:@"promptTimeoutSeconds"
                                              values:@[@10, @15, @20, @30]
                                              titles:@[@"10 秒", @"15 秒", @"20 秒", @"30 秒"]]];
        [specs addObject:[self listSpecifierWithName:@"临时决策防刷屏窗口"
                                                 key:@"onceGraceWindowSeconds"
                                              values:@[@0, @1, @3, @5, @10]
                                              titles:@[@"关闭", @"1 秒", @"3 秒（推荐）", @"5 秒", @"10 秒"]]];
        [specs addObject:[self switchSpecifierWithName:@"锁屏时自动拦截待询问请求" key:@"autoBlockWhenLocked"]];
        [specs addObject:[self switchSpecifierWithName:@"允许后尝试跳过 iOS 16 原生弹窗" key:@"bypassIOS16NativeAlert"]];
        [specs addObject:[self switchSpecifierWithName:@"放行用户主动点击的「粘贴」(iOS 16+)" key:@"allowAuthenticatedPaste"]];
        [specs addObject:[self switchSpecifierWithName:@"严格拦截（隐藏剪贴板存在性）" key:@"strictBlockMetadata"]];
        [specs addObject:[self switchSpecifierWithName:@"忽略系统后台守护进程" key:@"ignoreSystemDaemons"]];
        [specs addObject:[self switchSpecifierWithName:@"记录剪贴板访问日志" key:@"enableLogs"]];

        // Section 5: Tools & Reset
        PSSpecifier *gTools = [PSSpecifier groupSpecifierWithName:@"测试与重置"];
        [gTools setProperty:@"所有修改即时生效，无需注销 SpringBoard。" forKey:@"footerText"];
        [specs addObject:gTools];
        [specs addObject:[self buttonSpecifierWithName:@"测试 SpringBoard 拦截弹窗" action:@selector(triggerTestPopup) destructive:NO]];
        [specs addObject:[self buttonSpecifierWithName:@"重置所有应用单独配置" action:@selector(confirmResetAllRules) destructive:YES]];

        _specifiers = [specs copy];
    }
    return _specifiers;
}

#pragma mark - Read / Write Backed by FCConfigStore

- (nullable id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    FCConfigStore *store = [FCConfigStore sharedStore];
    if ([key isEqualToString:@"enabled"])                 return @(store.enabled);
    if ([key isEqualToString:@"defaultReadPolicy"])       return @(store.defaultReadPolicy);
    if ([key isEqualToString:@"defaultWritePolicy"])      return @(store.defaultWritePolicy);
    if ([key isEqualToString:@"showContentPreview"])      return @(store.showContentPreview);
    if ([key isEqualToString:@"promptTimeoutSeconds"])    return @(store.promptTimeoutSeconds);
    if ([key isEqualToString:@"onceGraceWindowSeconds"])  return @(store.onceGraceWindowSeconds);
    if ([key isEqualToString:@"autoBlockWhenLocked"])     return @(store.autoBlockWhenLocked);
    if ([key isEqualToString:@"bypassIOS16NativeAlert"])  return @(store.bypassIOS16NativeAlert);
    if ([key isEqualToString:@"allowAuthenticatedPaste"]) return @(store.allowAuthenticatedPaste);
    if ([key isEqualToString:@"strictBlockMetadata"])     return @(store.strictBlockMetadata);
    if ([key isEqualToString:@"ignoreSystemDaemons"])     return @(store.ignoreSystemDaemons);
    if ([key isEqualToString:@"enableLogs"])              return @(store.enableLogs);
    return nil;
}

- (void)setPreferenceValue:(nullable id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    FCConfigStore *store = [FCConfigStore sharedStore];
    if ([key isEqualToString:@"enabled"])                 store.enabled = [value boolValue];
    else if ([key isEqualToString:@"defaultReadPolicy"])       store.defaultReadPolicy = (FCPolicy)[value integerValue];
    else if ([key isEqualToString:@"defaultWritePolicy"])      store.defaultWritePolicy = (FCPolicy)[value integerValue];
    else if ([key isEqualToString:@"showContentPreview"])      store.showContentPreview = [value boolValue];
    else if ([key isEqualToString:@"promptTimeoutSeconds"])    store.promptTimeoutSeconds = [value integerValue];
    else if ([key isEqualToString:@"onceGraceWindowSeconds"])  store.onceGraceWindowSeconds = [value integerValue];
    else if ([key isEqualToString:@"autoBlockWhenLocked"])     store.autoBlockWhenLocked = [value boolValue];
    else if ([key isEqualToString:@"bypassIOS16NativeAlert"])  store.bypassIOS16NativeAlert = [value boolValue];
    else if ([key isEqualToString:@"allowAuthenticatedPaste"]) store.allowAuthenticatedPaste = [value boolValue];
    else if ([key isEqualToString:@"strictBlockMetadata"])     store.strictBlockMetadata = [value boolValue];
    else if ([key isEqualToString:@"ignoreSystemDaemons"])     store.ignoreSystemDaemons = [value boolValue];
    else if ([key isEqualToString:@"enableLogs"])              store.enableLogs = [value boolValue];

    [store saveAndNotify];
}

#pragma mark - Navigation & Actions

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    PSSpecifier *spec = [self specifierAtIndexPath:indexPath];
    if ([spec.identifier isEqualToString:@"fc_open_apps"]) {
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        [self openAppList];
        return;
    }
    if ([spec.identifier isEqualToString:@"fc_open_logs"]) {
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        [self openLogList];
        return;
    }
    [super tableView:tableView didSelectRowAtIndexPath:indexPath];
}

- (void)openAppList {
    FCAppListController *vc = [[FCAppListController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)openLogList {
    FCLogListController *vc = [[FCLogListController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)triggerTestPopup {
    FCPromptRequest *req = [[FCPromptRequest alloc] init];
    req.requestSeq      = (uint64_t)[[NSDate date] timeIntervalSince1970];
    req.requestID       = [[NSUUID UUID] UUIDString];
    req.bundleID        = @"com.apple.mobilesafari";
    req.fallbackAppName = @"Safari 浏览器";
    req.operation       = FCOperationRead;
    req.dataType        = @"纯文本";
    req.preview         = @"这是一条用于验证 FuckClip 弹窗样式与 4 按钮交互的测试剪贴板内容";
    req.timeoutSeconds  = [FCConfigStore sharedStore].promptTimeoutSeconds;
    req.isTestPrompt    = YES;
    req.timestamp       = [[NSDate date] timeIntervalSince1970];

    [FCIPCProtocol writePendingRequest:req];
    notify_post(FCNotifyPromptRequest);
}

- (void)confirmResetAllRules {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"重置所有应用配置"
                                                                   message:@"将清除所有已单独配置的应用读写规则，恢复为跟随全局默认。"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定重置" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        [[FCConfigStore sharedStore] resetAllAppRules];
        [self reloadSpecifiers];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
