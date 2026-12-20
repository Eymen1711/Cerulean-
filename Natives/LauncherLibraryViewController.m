#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import "LauncherLibraryViewController.h"
#import "CRMotion.h"
#import "ios_uikit_bridge.h"
#import "utils.h"

typedef NS_ENUM(NSInteger, LibrarySection) {
    LibrarySectionShaders = 0,
    LibrarySectionTextures,
    LibrarySectionMods,
    LibrarySectionCount
};

@interface LauncherLibraryViewController () <UIDocumentPickerDelegate>
@property(nonatomic) NSMutableArray<NSMutableArray<NSString *> *> *items;
@property(nonatomic) LibrarySection pickingSection;
@end

@implementation LauncherLibraryViewController

- (id)init {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    self.title = localize(@"launcher.menu.library", nil);
    return self;
}

- (NSString *)imageName {
    return @"square.stack.3d.up";
}

#pragma mark - Section metadata

- (NSString *)folderNameForSection:(NSInteger)section {
    switch (section) {
        case LibrarySectionShaders:  return @"shaderpacks";
        case LibrarySectionTextures: return @"resourcepacks";
        default:                     return @"mods";
    }
}

- (NSString *)titleForSection:(NSInteger)section {
    switch (section) {
        case LibrarySectionShaders:  return localize(@"library.shaderpacks", nil);
        case LibrarySectionTextures: return localize(@"library.texturepacks", nil);
        default:                     return localize(@"library.mods", nil);
    }
}

- (NSArray<UTType *> *)allowedTypesForSection:(NSInteger)section {
    UTType *zip = UTTypeZIP;
    UTType *jar = [UTType typeWithFilenameExtension:@"jar"];
    if (section == LibrarySectionMods) {
        return jar ? @[jar, zip] : @[zip];
    }
    return @[zip];
}

- (NSString *)directoryForSection:(NSInteger)section {
    const char *gameDir = getenv("POJAV_GAME_DIR");
    if (!gameDir) {
        return nil;
    }
    return [@(gameDir) stringByAppendingPathComponent:[self folderNameForSection:section]];
}

#pragma mark - Lifecycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.items = [NSMutableArray new];
    for (int i = 0; i < LibrarySectionCount; i++) {
        [self.items addObject:[NSMutableArray new]];
    }
    [self reloadAll];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // GAME_DIR changes when the account switches between demo and full mode
    [CRMotion resetTableView:self.tableView];
    [self reloadAll];
}

- (void)reloadAll {
    NSFileManager *fm = NSFileManager.defaultManager;
    for (NSInteger i = 0; i < LibrarySectionCount; i++) {
        NSString *dir = [self directoryForSection:i];
        NSArray<NSString *> *names = dir ? [fm contentsOfDirectoryAtPath:dir error:nil] : nil;
        NSMutableArray<NSString *> *visible = [NSMutableArray new];
        for (NSString *name in names) {
            if (![name hasPrefix:@"."]) {
                [visible addObject:name];
            }
        }
        [visible sortUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
        self.items[i] = visible;
    }
    [self.tableView reloadData];
}

#pragma mark - Table view

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return LibrarySectionCount;
}

// Row 0 of every section is the import button, the rest are the installed files
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1 + self.items[section].count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return [self titleForSection:section];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (self.items[section].count == 0) {
        return localize(@"library.empty", nil);
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"libraryCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"libraryCell"];
    }
    cell.detailTextLabel.text = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;

    if (indexPath.row == 0) {
        cell.textLabel.text = localize(@"library.import", nil);
        cell.textLabel.textColor = self.view.tintColor;
        cell.imageView.image = [UIImage systemImageNamed:@"square.and.arrow.down"];
        cell.imageView.tintColor = self.view.tintColor;
        return cell;
    }

    NSString *name = self.items[indexPath.section][indexPath.row - 1];
    NSString *path = [[self directoryForSection:indexPath.section] stringByAppendingPathComponent:name];
    NSDictionary *attrs = [NSFileManager.defaultManager attributesOfItemAtPath:path error:nil];
    cell.textLabel.text = name;
    cell.textLabel.textColor = UIColor.labelColor;
    cell.imageView.image = [UIImage systemImageNamed:@"shippingbox"];
    cell.imageView.tintColor = UIColor.secondaryLabelColor;
    if (attrs) {
        cell.detailTextLabel.text = [NSByteCountFormatter stringFromByteCount:attrs.fileSize
                                                                   countStyle:NSByteCountFormatterCountStyleFile];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    [CRMotion animateCell:cell inTableView:tableView atIndexPath:indexPath];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row != 0) {
        return;
    }
    self.pickingSection = indexPath.section;
    UIDocumentPickerViewController *picker =
        [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:[self allowedTypesForSection:indexPath.section]
                                                                    asCopy:YES];
    picker.allowsMultipleSelection = YES;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return indexPath.row != 0;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle
 forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle != UITableViewCellEditingStyleDelete) {
        return;
    }
    NSString *name = self.items[indexPath.section][indexPath.row - 1];
    NSString *path = [[self directoryForSection:indexPath.section] stringByAppendingPathComponent:name];
    NSError *error = nil;
    if ([NSFileManager.defaultManager removeItemAtPath:path error:&error]) {
        [self.items[indexPath.section] removeObjectAtIndex:indexPath.row - 1];
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
        // Footer text depends on whether the section is empty
        [tableView reloadSections:[NSIndexSet indexSetWithIndex:indexPath.section]
                 withRowAnimation:UITableViewRowAnimationNone];
    } else {
        showDialog(localize(@"Error", nil), error.localizedDescription);
    }
}

#pragma mark - Import

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSString *dir = [self directoryForSection:self.pickingSection];
    if (!dir) {
        showDialog(localize(@"Error", nil), localize(@"library.error.no_game_dir", nil));
        return;
    }

    NSFileManager *fm = NSFileManager.defaultManager;
    NSError *error = nil;
    if (![fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:&error]) {
        showDialog(localize(@"Error", nil), error.localizedDescription);
        return;
    }

    for (NSURL *url in urls) {
        NSString *dest = [dir stringByAppendingPathComponent:url.lastPathComponent];
        // Replace an older copy with the same name instead of failing
        if ([fm fileExistsAtPath:dest]) {
            [fm removeItemAtPath:dest error:nil];
        }
        // asCopy:YES gives us a temporary copy inside our own sandbox, so a move is enough
        if (![fm moveItemAtURL:url toURL:[NSURL fileURLWithPath:dest] error:&error]) {
            showDialog(localize(@"Error", nil), error.localizedDescription);
            break;
        }
    }
    [self reloadAll];
}

@end
