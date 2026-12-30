// The one thing that needs AppKit: asking an app to quit the way Cmd+Q does, so it can offer to
// save. A plain SIGTERM would end most Mac apps without asking.
#import <AppKit/AppKit.h>
#include <stdint.h>

// 1: asked. 0: `pid` is not an app macOS knows, so the caller should use SIGTERM.
int32_t rampie_ask_to_quit(int32_t pid) {
    @autoreleasepool {
        NSRunningApplication *app = [NSRunningApplication runningApplicationWithProcessIdentifier:pid];
        return app != nil && [app terminate] ? 1 : 0;
    }
}
