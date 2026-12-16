#ifndef FC_PASTEBOARD_HEADERS_H
#define FC_PASTEBOARD_HEADERS_H

#import <Foundation/Foundation.h>
#import <CoreFoundation/CoreFoundation.h>
#import <mach/mach.h>

// Private NSXPCConnection properties available on iOS 13-18+
@interface NSXPCConnection (FCPrivate)
- (audit_token_t)auditToken;
- (dispatch_queue_t)_queue;
@end

// Private Pasteboard.framework classes (loaded dynamically inside pasted)
@interface FCPBItemRepresentation : NSObject
@property (nonatomic, copy, readonly) NSString *typeIdentifier;
@property (nonatomic, strong, readonly) NSData *data;
@end

@interface FCPBItem : NSObject
@property (nonatomic, copy, readonly) NSArray<NSString *> *availableTypes;
- (id)representationConformingToType:(NSString *)type;
@end

@interface FCPBItemCollection : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSArray *items;
@property (nonatomic, assign) NSInteger changeCount;
@property (nonatomic, readonly) BOOL isGeneralPasteboard;
- (instancetype)initWithItems:(NSArray *)items;
@end

// Private RunningBoardServices classes (resolved via NSClassFromString)
@interface FCRBSProcessIdentifier : NSObject
+ (instancetype)identifierWithPid:(pid_t)pid;
@end

@interface FCRBSProcessBundle : NSObject
@property (nonatomic, readonly, copy) NSString *identifier;
@end

@interface FCRBSProcessIdentity : NSObject
@property (nonatomic, readonly, copy) NSString *embeddedApplicationIdentifier;
@property (nonatomic, readonly) BOOL isApplication;
@end

@interface FCRBSProcessHandle : NSObject
+ (instancetype)handleForIdentifier:(id)identifier error:(NSError **)error;
@property (nonatomic, readonly) FCRBSProcessBundle *bundle;
@property (nonatomic, readonly) FCRBSProcessIdentity *identity;
@property (nonatomic, readonly, copy) NSString *name;
@end

// Private Security.framework SecTask C APIs (loaded via dlsym to avoid SDK .tbd linkage issues)
typedef struct __SecTask *FCSecTaskRef;
typedef FCSecTaskRef (*FCSecTaskCreateWithAuditTokenFunc)(CFAllocatorRef allocator, audit_token_t token);
typedef CFStringRef (*FCSecTaskCopySigningIdentifierFunc)(FCSecTaskRef task, CFErrorRef *error);
typedef CFTypeRef (*FCSecTaskCopyValueForEntitlementFunc)(FCSecTaskRef task, CFStringRef entitlement, CFErrorRef *error);

// Private libproc API (loaded via dlsym)
typedef int (*FCProcPidPathFunc)(int pid, void *buffer, uint32_t buffersize);

// Private CFUserNotification C APIs for Safe-Mode fallback (loaded via dlsym)
typedef struct __CFUserNotification *FCCFUserNotificationRef;
typedef FCCFUserNotificationRef (*FCCFUserNotificationCreateFunc)(
    CFAllocatorRef allocator,
    CFTimeInterval timeout,
    CFOptionFlags flags,
    SInt32 *error,
    CFDictionaryRef dictionary
);
typedef SInt32 (*FCCFUserNotificationReceiveResponseFunc)(
    FCCFUserNotificationRef userNotification,
    CFTimeInterval timeout,
    CFOptionFlags *responseFlags
);

#endif /* FC_PASTEBOARD_HEADERS_H */
