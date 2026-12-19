#import <objc/runtime.h>
#import "CRMotion.h"

static const void *kAnimatedRowsKey = &kAnimatedRowsKey;

@implementation CRMotion

+ (BOOL)enabled {
    return !UIAccessibilityIsReduceMotionEnabled();
}

+ (NSMutableSet<NSIndexPath *> *)animatedRowsFor:(UITableView *)tableView {
    NSMutableSet *set = objc_getAssociatedObject(tableView, kAnimatedRowsKey);
    if (!set) {
        set = [NSMutableSet new];
        objc_setAssociatedObject(tableView, kAnimatedRowsKey, set, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return set;
}

+ (void)resetTableView:(UITableView *)tableView {
    [[self animatedRowsFor:tableView] removeAllObjects];
}

+ (void)animateCell:(UITableViewCell *)cell inTableView:(UITableView *)tableView atIndexPath:(NSIndexPath *)indexPath {
    if (![self enabled]) {
        return;
    }
    NSMutableSet *done = [self animatedRowsFor:tableView];
    if ([done containsObject:indexPath]) {
        return;
    }
    [done addObject:indexPath];

    // Only the rows that are on screen at once get a staggered delay
    NSTimeInterval delay = MIN(indexPath.row, 8) * 0.035;
    cell.alpha = 0;
    cell.transform = CGAffineTransformMakeTranslation(0, 14);
    [UIView animateWithDuration:0.42
                          delay:delay
         usingSpringWithDamping:0.86
          initialSpringVelocity:0.2
                        options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
                     animations:^{
        cell.alpha = 1;
        cell.transform = CGAffineTransformIdentity;
    } completion:nil];
}

+ (void)addPressFeedbackTo:(UIControl *)control {
    [control addTarget:self action:@selector(pressDown:) forControlEvents:UIControlEventTouchDown | UIControlEventTouchDragEnter];
    [control addTarget:self action:@selector(pressUp:)
      forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel | UIControlEventTouchDragExit];
}

+ (void)pressDown:(UIControl *)control {
    if (![self enabled]) {
        return;
    }
    [UIView animateWithDuration:0.16 delay:0 options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{
        control.transform = CGAffineTransformMakeScale(0.95, 0.95);
    } completion:nil];
}

+ (void)pressUp:(UIControl *)control {
    if (![self enabled]) {
        control.transform = CGAffineTransformIdentity;
        return;
    }
    [UIView animateWithDuration:0.45 delay:0 usingSpringWithDamping:0.55 initialSpringVelocity:0.8
                        options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
                     animations:^{
        control.transform = CGAffineTransformIdentity;
    } completion:nil];
}

+ (void)crossfadeView:(UIView *)view changes:(void (^)(void))changes {
    if (![self enabled]) {
        changes();
        return;
    }
    [UIView transitionWithView:view
                      duration:0.28
                       options:UIViewAnimationOptionTransitionCrossDissolve | UIViewAnimationOptionAllowAnimatedContent
                    animations:changes
                    completion:nil];
}

+ (void)fadeIn:(UIView *)view {
    if (![self enabled]) {
        return;
    }
    view.alpha = 0;
    [UIView animateWithDuration:0.4 delay:0.05 options:UIViewAnimationOptionCurveEaseOut animations:^{
        view.alpha = 1;
    } completion:nil];
}

@end
