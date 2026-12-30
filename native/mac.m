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

// Shows the menu at the pointer and waits. 0: dismissed, 1: stay on top, 2: minimise, 3: quit.
int32_t rampie_menu(int32_t on_top) {
    @autoreleasepool {
        RampiePick *target = [RampiePick new];
        NSMenu *menu = [NSMenu new];
        menu.autoenablesItems = NO;
        NSArray<NSString *> *titles = @[ @"Stay on Top", @"Minimise", @"Quit Rampie" ];
        for (NSUInteger i = 0; i < titles.count; i++) {
            if (i == 2) [menu addItem:NSMenuItem.separatorItem];
            NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:titles[i] action:@selector(pick:) keyEquivalent:@""];
            item.target = target;
            item.tag = (NSInteger)i + 1;
            if (i == 0 && on_top) item.state = NSControlStateValueOn;
            [menu addItem:item];
        }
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
