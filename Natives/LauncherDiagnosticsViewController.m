#import <sys/utsname.h>
#import "CRMotion.h"
#import "LauncherDiagnosticsViewController.h"
#import "LauncherPreferences.h"
#import "utils.h"

@interface LauncherDiagnosticsViewController ()
// Each section: @{@"title": NSString, @"rows": @[@[label, value, @(ok: 1 good, 0 bad, -1 neutral)]]}
@property(nonatomic) NSArray<NSDictionary *> *sections;
@end

@implementation LauncherDiagnosticsViewController

- (id)init {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    self.title = localize(@"launcher.menu.diagnostics", nil);
    return self;
}

- (NSString *)imageName {
    return @"stethoscope";
}

#pragma mark - Data

static NSArray *diagRow(NSString *label, NSString *value, int ok) {
    return @[label, value ?: @"-", @(ok)];
}

static NSString *yesNo(BOOL b) {
    return b ? @"Evet" : @"Hayır";
}

- (NSString *)machineName {
    struct utsname u;
    uname(&u);
    return @(u.machine);
}

// Last lines of the newest game log, so a crash can be reported without hunting for files
- (NSString *)logTail {
    const char *home = getenv("POJAV_HOME");
    if (!home) {
        return @"(log klasörü bulunamadı)";
    }
    NSFileManager *fm = NSFileManager.defaultManager;
    NSString *current = [@(home) stringByAppendingPathComponent:@"latestlog.txt"];
    NSString *old = [@(home) stringByAppendingPathComponent:@"latestlog.old.txt"];
    NSString *path = [fm fileExistsAtPath:current] ? current : old;
    NSString *text = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil];
    if (text.length == 0) {
        return @"(henüz oyun logu yok)";
    }
    NSArray<NSString *> *lines = [text componentsSeparatedByString:@"\n"];
    NSUInteger keep = MIN((NSUInteger)60, lines.count);
    NSArray *tail = [lines subarrayWithRange:NSMakeRange(lines.count - keep, keep)];
    return [tail componentsJoinedByString:@"\n"];
}

- (void)rebuild {
    NSMutableArray *sections = [NSMutableArray new];
    NSDictionary *info = NSBundle.mainBundle.infoDictionary;

    // --- Signature and JIT: the usual reasons for a black screen or an instant crash
    BOOL taskAllow = getEntitlementValue(@"get-task-allow");
    BOOL jitOn = isJITEnabled(false);
    BOOL txm = DeviceHasJITFlags(JIT_FLAG_HAS_TXM);
    BOOL mirrored = DeviceHasJITFlags(JIT_FLAG_FORCE_MIRRORED);
    NSString *jitHint = jitOn ? @"Açık" : (taskAllow ? @"Kapalı: JIT uygulamasıyla açılmalı" : @"Kapalı");
    [sections addObject:@{
        @"title": @"İmza ve JIT",
        @"rows": @[
            diagRow(@"Hata ayıklama izni (get-task-allow)", yesNo(taskAllow), taskAllow),
            diagRow(@"JIT şu an", jitHint, jitOn),
            diagRow(@"iOS 26 / TXM cihazı", yesNo(txm || mirrored), -1),
            diagRow(@"Genişletilmiş bellek izni", yesNo(getEntitlementValue(@"com.apple.developer.kernel.extended-virtual-addressing")), -1),
            diagRow(@"Artırılmış bellek sınırı", yesNo(getEntitlementValue(@"com.apple.developer.kernel.increased-memory-limit")), -1),
        ],
        @"footer": taskAllow ? @"" : @"get-task-allow yok: uygulama dağıtım sertifikasıyla imzalanmış. JIT bu durumda açılamaz. SideStore, AltStore veya TrollStore ile yükle."
    }];

    // --- Java runtimes bundled in the app
    NSString *bundled = [NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:@"java_runtimes"];
    NSArray *names = [[NSFileManager.defaultManager contentsOfDirectoryAtPath:bundled error:nil]
                      sortedArrayUsingSelector:@selector(localizedStandardCompare:)];
    NSMutableArray *javaRows = [NSMutableArray new];
    BOOL has25 = NO;
    for (NSString *name in names) {
        if ([name hasPrefix:@"java-"]) {
            [javaRows addObject:diagRow(name, @"Yüklü", 1)];
            has25 |= [name hasPrefix:@"java-25"];
        }
    }
    if (javaRows.count == 0) {
        [javaRows addObject:diagRow(@"Uygulama içi Java", @"Bulunamadı", 0)];
    }
    NSString *javaFooter = @"";
    if (javaRows.count && !has25) {
        javaFooter = @"Java 25 uygulamanın içinde yok. Yeni Minecraft sürümleri Java 25 ister.";
    }
    [sections addObject:@{@"title": @"Java", @"rows": javaRows, @"footer": javaFooter}];

    // --- Device and app
    NSString *renderer = getPrefObject(@"video.renderer");
    [sections addObject:@{
        @"title": @"Cihaz ve uygulama",
        @"rows": @[
            diagRow(@"Sürüm", [NSString stringWithFormat:@"%@ (%@)", info[@"CFBundleShortVersionString"] ?: @"?", NSBundle.mainBundle.bundleIdentifier], -1),
            diagRow(@"Cihaz", [self machineName], -1),
            diagRow(@"iOS", UIDevice.currentDevice.systemVersion, -1),
            diagRow(@"RAM", [NSByteCountFormatter stringFromByteCount:(long long)NSProcessInfo.processInfo.physicalMemory
                                                       countStyle:NSByteCountFormatterCountStyleMemory], -1),
            diagRow(@"Grafik", [renderer isKindOfClass:NSString.class] ? renderer : @"auto", -1),
        ]
    }];

    [sections addObject:@{
        @"title": @"Son oyun logu (son 60 satır)",
        @"rows": @[diagRow([self logTail], @"", -1)],
        @"log": @YES
    }];
    self.sections = sections;
}

- (NSString *)reportText {
    NSMutableString *out = [NSMutableString new];
    for (NSDictionary *section in self.sections) {
        [out appendFormat:@"== %@ ==\n", section[@"title"]];
        for (NSArray *r in section[@"rows"]) {
            if ([section[@"log"] boolValue]) {
                [out appendFormat:@"%@\n", r[0]];
            } else {
                [out appendFormat:@"%@: %@\n", r[0], r[1]];
            }
        }
        [out appendString:@"\n"];
    }
    return out;
}

#pragma mark - UI

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:localize(@"diagnostics.copy", nil)
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(copyReport)];
    [self rebuild];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // JIT state and the log change while the app is in use
    [CRMotion resetTableView:self.tableView];
    [self rebuild];
    [self.tableView reloadData];
}

- (void)copyReport {
    UIPasteboard.generalPasteboard.string = [self reportText];
    self.navigationItem.rightBarButtonItem.title = localize(@"diagnostics.copied", nil);
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        weakSelf.navigationItem.rightBarButtonItem.title = localize(@"diagnostics.copy", nil);
    });
}

#pragma mark - Table view

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.sections.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.sections[section][@"rows"] count];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section][@"title"];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    NSString *footer = self.sections[section][@"footer"];
    return footer.length ? footer : nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *section = self.sections[indexPath.section];
    NSArray *r = section[@"rows"][indexPath.row];
    BOOL isLog = [section[@"log"] boolValue];

    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.imageView.image = nil;

    if (isLog) {
        cell.textLabel.text = r[0];
        cell.textLabel.numberOfLines = 0;
        cell.textLabel.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
        return cell;
    }

    cell.textLabel.text = r[0];
    cell.textLabel.numberOfLines = 0;
    cell.detailTextLabel.text = r[1];
    cell.detailTextLabel.numberOfLines = 0;
    int ok = [r[2] intValue];
    if (ok == 1) {
        cell.imageView.image = [UIImage systemImageNamed:@"checkmark.circle.fill"];
        cell.imageView.tintColor = UIColor.systemGreenColor;
    } else if (ok == 0) {
        cell.imageView.image = [UIImage systemImageNamed:@"exclamationmark.triangle.fill"];
        cell.imageView.tintColor = UIColor.systemOrangeColor;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    [CRMotion animateCell:cell inTableView:tableView atIndexPath:indexPath];
}

@end
