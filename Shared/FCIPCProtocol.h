#import <Foundation/Foundation.h>
#import "FCTypes.h"

NS_ASSUME_NONNULL_BEGIN

/// IPC prompt request payload exchanged between `pasted` (or Settings test button) and `SpringBoard`.
@interface FCPromptRequest : NSObject
@property (nonatomic, assign) uint64_t requestSeq;
@property (nonatomic, copy) NSString *requestID;
@property (nonatomic, copy) NSString *bundleID;
@property (nonatomic, copy, nullable) NSString *fallbackAppName;
@property (nonatomic, assign) FCOperationType operation;
@property (nonatomic, copy) NSString *dataType;
@property (nonatomic, copy, nullable) NSString *preview;
@property (nonatomic, assign) NSInteger timeoutSeconds;
@property (nonatomic, assign) BOOL isTestPrompt;
@property (nonatomic, assign) NSTimeInterval timestamp;

- (NSDictionary *)toDictionary;
+ (nullable instancetype)fromDictionary:(nullable NSDictionary *)dict;
@end

/// IPC prompt response payload returned from `SpringBoard` to `pasted`.
@interface FCPromptResponse : NSObject
@property (nonatomic, assign) uint64_t requestSeq;
@property (nonatomic, copy) NSString *requestID;
@property (nonatomic, assign) FCPromptDecision decision;

- (NSDictionary *)toDictionary;
+ (nullable instancetype)fromDictionary:(nullable NSDictionary *)dict;
@end

/// Low-level sandbox-safe IPC helpers over CFPreferences (`com.apple.Pasteboard`) + Darwin notifications.
@interface FCIPCProtocol : NSObject

+ (void)writePendingRequest:(FCPromptRequest *)request;
+ (nullable FCPromptRequest *)readPendingRequest;

+ (void)writePendingResponse:(FCPromptResponse *)response;
+ (nullable FCPromptResponse *)readPendingResponse;

/// Packs (requestSeq, decision) into a single uint64 for ultra-fast notify_set_state / notify_get_state.
+ (uint64_t)packResponseStateWithSeq:(uint64_t)seq decision:(FCPromptDecision)decision;
+ (void)unpackResponseState:(uint64_t)state outSeq:(uint64_t *)outSeq outDecision:(FCPromptDecision *)outDecision;

@end

NS_ASSUME_NONNULL_END
