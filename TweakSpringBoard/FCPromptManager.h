#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// Coordinates incoming clipboard prompt IPC requests inside SpringBoard,
/// presents the native 4-button alert window cleanly on the active UIWindowScene,
/// handles lockscreen auto-block, logs results, and replies back to `pasted`.
@interface FCPromptManager : NSObject

+ (instancetype)sharedManager;
- (void)startListening;

@end

NS_ASSUME_NONNULL_END
