#import <UIKit/UIKit.h>
#import "FCSpringBoardHeaders.h"
#import "FCPromptManager.h"

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{
        [[FCPromptManager sharedManager] startListening];
    });
}

%end

%ctor {
    @autoreleasepool {
        NSLog(@"[FuckClip] SpringBoard UI tweak loaded");
        %init;
        // Fallback start in case tweak loads after applicationDidFinishLaunching
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [[FCPromptManager sharedManager] startListening];
        });
    }
}
