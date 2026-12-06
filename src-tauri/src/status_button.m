#import <Cocoa/Cocoa.h>

// A standard status button works for both physical clicks and AXPress.
// Do not attach an NSMenu to the item: AppKit can present it instead of
// delivering a click to tray-icon's custom subview on newer macOS releases.
@interface ReplyStatusAction : NSObject
@property(nonatomic,weak) NSWindow *panel;
@property(nonatomic,strong) NSMenu *context;
@end
@implementation ReplyStatusAction
- (void)clicked:(NSStatusBarButton *)button {
    NSEvent *e = NSApp.currentEvent;
    if (e.type == NSEventTypeRightMouseUp || (e.modifierFlags & NSEventModifierFlagControl)) {
        [self.context popUpMenuPositioningItem:nil atLocation:NSMakePoint(0, -2) inView:button];
        return;
    }
    NSWindow *w = self.panel;
    if (!w) return;
    if (w.visible && w.onActiveSpace && w.keyWindow) { [w orderOut:nil]; return; }
    NSRect anchor = [button.window convertRectToScreen:[button convertRect:button.bounds toView:nil]];
    NSScreen *screen = button.window.screen ?: NSScreen.mainScreen;
    NSRect bounds = screen.visibleFrame;
    CGFloat x = MAX(NSMinX(bounds), MIN(NSMidX(anchor) - NSWidth(w.frame)/2, NSMaxX(bounds) - NSWidth(w.frame)));
    [w setFrameTopLeftPoint:NSMakePoint(x, NSMaxY(bounds))];
    [NSApp activateIgnoringOtherApps:YES];
    [w makeKeyAndOrderFront:nil];
}
@end
void reply_install_status_action(void *rawItem, void *rawWindow) {
    NSStatusItem *item = (__bridge NSStatusItem *)rawItem;
    NSStatusBarButton *button = item.button;
    static ReplyStatusAction *target;
    target = [ReplyStatusAction new];
    target.panel = (__bridge NSWindow *)rawWindow;
    target.context = item.menu;
    item.menu = nil;
    for (NSView *view in [button.subviews copy]) {
        if ([NSStringFromClass(view.class) isEqualToString:@"TaoTrayTarget"]) [view removeFromSuperview];
    }
    button.target = target;
    button.action = @selector(clicked:);
    [button sendActionOn:NSEventMaskLeftMouseUp | NSEventMaskRightMouseUp];
    NSWindow *w = target.panel;
    if (!(w.collectionBehavior & NSWindowCollectionBehaviorCanJoinAllSpaces))
        w.collectionBehavior |= NSWindowCollectionBehaviorMoveToActiveSpace;
}
