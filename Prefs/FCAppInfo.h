#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface FCAppInfo : NSObject
@property (nonatomic, copy) NSString *bundleID;
@property (nonatomic, copy) NSString *displayName;
@property (nonatomic, assign) BOOL isSystemApp;

+ (NSArray<FCAppInfo *> *)loadInstalledApplications;
+ (nullable UIImage *)iconForBundleID:(NSString *)bundleID;
@end

NS_ASSUME_NONNULL_END
