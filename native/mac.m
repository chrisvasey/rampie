// The few things that need AppKit: asking an app to quit the way Cmd+Q does, so it can offer to
// save, and the overlay's own right-click menu and minimising.
#import <AppKit/AppKit.h>
#include <stdint.h>

// 1: asked. 0: `pid` is not an app macOS knows, so the caller should use SIGTERM.
int32_t rampie_ask_to_quit(int32_t pid) {
    @autoreleasepool {
        NSRunningApplication *app = [NSRunningApplication runningApplicationWithProcessIdentifier:pid];
        return app != nil && [app terminate] ? 1 : 0;
    }
}

@interface RampiePick : NSObject
@property(nonatomic) NSInteger tag;
@end
@implementation RampiePick
- (void)pick:(NSMenuItem *)item { self.tag = item.tag; }
@end

static NSMenuItem *add(NSMenu *menu, NSString *title, NSInteger tag, BOOL on, id target) {
    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:title action:@selector(pick:) keyEquivalent:@""];
    item.target = target;
    item.tag = tag;
    item.state = on ? NSControlStateValueOn : NSControlStateValueOff;
    [menu addItem:item];
    return item;
}

// Shows the menu at the pointer and waits. `themes` is their names, one to a line.
// 0: dismissed, 1: stay on top, 2: minimise, 3: quit, 100 and up: that theme.
int32_t rampie_menu(int32_t on_top, const uint8_t *themes, int32_t len, int32_t theme) {
    @autoreleasepool {
        RampiePick *target = [RampiePick new];
        NSMenu *menu = [NSMenu new];
        add(menu, @"Stay on Top", 1, on_top != 0, target);
        NSMenu *sub = [NSMenu new];
        NSString *names = [[NSString alloc] initWithBytes:themes length:(NSUInteger)len encoding:NSUTF8StringEncoding];
        NSInteger n = 0;
        for (NSString *name in [names componentsSeparatedByString:@"\n"]) {
            add(sub, name, 100 + n, n == theme, target);
            n++;
        }
        add(menu, @"Theme", 0, NO, target).submenu = sub;
        add(menu, @"Minimise", 2, NO, target);
        [menu addItem:NSMenuItem.separatorItem];
        add(menu, @"Quit Rampie", 3, NO, target);
        [menu popUpMenuPositioningItem:nil atLocation:NSEvent.mouseLocation inView:nil];
        return (int32_t)target.tag;
    }
}

// The overlay is the app's only panel with a title.
static NSWindow *overlay(void) {
    for (NSWindow *w in NSApp.windows) {
        if ([w isKindOfClass:NSPanel.class] && [w.title isEqualToString:@"Rampie"]) return w;
    }
    return nil;
}

int32_t rampie_minimise(void) {
    @autoreleasepool {
        NSWindow *w = overlay();
        if (!w) return 0;
        // Borderless windows ignore `miniaturize:` without this.
        w.styleMask |= NSWindowStyleMaskMiniaturizable;
        [w miniaturize:nil];
        return 1;
    }
}

int32_t rampie_is_minimised(void) {
    @autoreleasepool { return overlay().miniaturized ? 1 : 0; }
}

// Brings the overlay back from the Dock, or from behind other windows.
void rampie_raise(void) {
    @autoreleasepool {
        NSWindow *w = overlay();
        if (w.miniaturized) [w deminiaturize:nil];
        [w orderFrontRegardless];
    }
}

// Whether other windows hide the overlay completely.
int32_t rampie_is_covered(void) {
    @autoreleasepool {
        NSWindow *w = overlay();
        return w.visible && !(w.occlusionState & NSWindowOcclusionStateVisible) ? 1 : 0;
    }
}
