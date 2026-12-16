#import <Foundation/Foundation.h>
#import "../Shared/FCTypes.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^FCDecisionCallback)(BOOL allowed, FCLogOutcome outcome);

/// Daemon-side coordinator in `pasted`:
/// - Evaluates per-app & global rules (including single-use AllowOnce/BlockOnce auto-revert)
/// - Coalesces concurrent requests from the same app + operation onto a single popup
/// - Caches short-lived "once" grace/cooldown windows to prevent multi-representation popup spam
/// - Communicates asynchronously with SpringBoard (never blocking pasted's XPC queue!)
/// - Falls back to CFUserNotification if SpringBoard does not ACK (e.g. Safe Mode)
@interface FCDaemonIPC : NSObject

+ (instancetype)sharedIPC;

/// Evaluates an incoming clipboard operation asynchronously.
/// `callback` may be invoked immediately (sync) for fast-path Allow/Block rules,
/// or asynchronously on a background queue once the user answers the popup.
- (void)evaluateOperation:(FCOperationType)operation
                 bundleID:(NSString *)bundleID
          fallbackAppName:(nullable NSString *)fallbackAppName
            isApplication:(BOOL)isApplication
           pasteboardUUID:(nullable NSString *)pasteboardUUID
                 dataType:(nullable NSString *)dataType
                  preview:(nullable NSString *)preview
          isAuthenticated:(BOOL)isAuthenticated
               completion:(FCDecisionCallback)callback;

/// Caches the most recent allowed write text preview in memory for subsequent Read prompts.
- (void)updateLastClipboardPreview:(nullable NSString *)preview dataType:(nullable NSString *)dataType;
- (nullable NSString *)cachedClipboardPreview;

/// Tracks a brief read-approval token for iOS 16 native paste prompt de-duplication.
- (BOOL)hasRecentReadApprovalForPID:(pid_t)pid;
- (void)markRecentReadApprovalForPID:(pid_t)pid;

@end

NS_ASSUME_NONNULL_END
