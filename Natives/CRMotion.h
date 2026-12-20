#import <UIKit/UIKit.h>

// Small motion toolkit used across the launcher. Every helper respects the
// system "Reduce Motion" setting and turns into a no-op when it is on.
@interface CRMotion : NSObject

+ (BOOL)enabled;

// Fades and slides a table cell in the first time its row is shown after a reload.
// Call from -tableView:willDisplayCell:forRowAtIndexPath:.
+ (void)animateCell:(UITableViewCell *)cell inTableView:(UITableView *)tableView atIndexPath:(NSIndexPath *)indexPath;

// Forget which rows were already animated, so the next reload animates again.
+ (void)resetTableView:(UITableView *)tableView;

// Spring "press" feedback for buttons.
+ (void)addPressFeedbackTo:(UIControl *)control;

// Cross-dissolves whatever changes inside `changes` on `view`.
+ (void)crossfadeView:(UIView *)view changes:(void (^)(void))changes;

// Fades a view in (used for the first screen after launch).
+ (void)fadeIn:(UIView *)view;

@end
