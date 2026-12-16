#import <UIKit/UIKit.h>
#import "../Shared/FCTypes.h"
#import "../Shared/FCIPCProtocol.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^FCPromptCompletion)(FCPromptDecision decision);

@interface FCPromptViewController : UIViewController

- (instancetype)initWithRequest:(FCPromptRequest *)request
                        appName:(NSString *)appName
                        appIcon:(nullable UIImage *)appIcon
                     completion:(FCPromptCompletion)completion;

- (void)presentAnimated;

@end

NS_ASSUME_NONNULL_END
