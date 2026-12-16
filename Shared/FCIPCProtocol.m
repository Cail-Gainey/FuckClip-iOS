#import "FCIPCProtocol.h"
#import <CoreFoundation/CoreFoundation.h>

@implementation FCPromptRequest

- (NSDictionary *)toDictionary {
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:10];
    d[@"seq"]            = @(self.requestSeq);
    d[@"requestID"]      = self.requestID ?: [[NSUUID UUID] UUIDString];
    d[@"bundleID"]       = self.bundleID ?: @"";
    d[@"operation"]      = @(self.operation);
    d[@"dataType"]       = self.dataType ?: @"";
    d[@"timeoutSeconds"] = @(self.timeoutSeconds > 0 ? self.timeoutSeconds : 15);
    d[@"isTestPrompt"]   = @(self.isTestPrompt);
    d[@"timestamp"]      = @(self.timestamp);
    if (self.fallbackAppName.length > 0) {
        d[@"fallbackAppName"] = self.fallbackAppName;
    }
    if (self.preview.length > 0) {
        d[@"preview"] = self.preview;
    }
    return [d copy];
}

+ (nullable instancetype)fromDictionary:(nullable NSDictionary *)dict {
    if (![dict isKindOfClass:[NSDictionary class]]) return nil;
    NSString *reqID = dict[@"requestID"];
    NSString *bid   = dict[@"bundleID"];
    if (![reqID isKindOfClass:[NSString class]] || ![bid isKindOfClass:[NSString class]]) {
        return nil;
    }
    FCPromptRequest *req = [[FCPromptRequest alloc] init];
    req.requestSeq      = [dict[@"seq"] isKindOfClass:[NSNumber class]] ? [dict[@"seq"] unsignedLongLongValue] : 0;
    req.requestID       = reqID;
    req.bundleID        = bid;
    req.fallbackAppName = [dict[@"fallbackAppName"] isKindOfClass:[NSString class]] ? dict[@"fallbackAppName"] : nil;
    req.operation       = [dict[@"operation"] isKindOfClass:[NSNumber class]] ? (FCOperationType)[dict[@"operation"] integerValue] : FCOperationRead;
    req.dataType        = [dict[@"dataType"] isKindOfClass:[NSString class]] ? dict[@"dataType"] : @"";
    req.preview         = [dict[@"preview"] isKindOfClass:[NSString class]] ? dict[@"preview"] : nil;
    req.timeoutSeconds  = [dict[@"timeoutSeconds"] isKindOfClass:[NSNumber class]] ? [dict[@"timeoutSeconds"] integerValue] : 15;
    req.isTestPrompt    = [dict[@"isTestPrompt"] isKindOfClass:[NSNumber class]] ? [dict[@"isTestPrompt"] boolValue] : NO;
    req.timestamp       = [dict[@"timestamp"] isKindOfClass:[NSNumber class]] ? [dict[@"timestamp"] doubleValue] : 0;
    return req;
}

@end

@implementation FCPromptResponse

- (NSDictionary *)toDictionary {
    return @{
        @"seq": @(self.requestSeq),
        @"requestID": self.requestID ?: @"",
        @"decision": @(self.decision),
    };
}

+ (nullable instancetype)fromDictionary:(nullable NSDictionary *)dict {
    if (![dict isKindOfClass:[NSDictionary class]]) return nil;
    NSString *reqID = dict[@"requestID"];
    if (![reqID isKindOfClass:[NSString class]]) return nil;
    FCPromptResponse *resp = [[FCPromptResponse alloc] init];
    resp.requestSeq = [dict[@"seq"] isKindOfClass:[NSNumber class]] ? [dict[@"seq"] unsignedLongLongValue] : 0;
    resp.requestID  = reqID;
    resp.decision   = [dict[@"decision"] isKindOfClass:[NSNumber class]] ? (FCPromptDecision)[dict[@"decision"] integerValue] : FCPromptDecisionTimeout;
    return resp;
}

@end

@implementation FCIPCProtocol

+ (void)writePrefKey:(NSString *)key dict:(NSDictionary *)dict {
    CFStringRef domain = (__bridge CFStringRef)FCPreferencesDomain;
    CFPreferencesSetValue((__bridge CFStringRef)key,
                          (__bridge CFPropertyListRef)dict,
                          domain,
                          kCFPreferencesCurrentUser,
                          kCFPreferencesAnyHost);
    CFPreferencesSynchronize(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
}

+ (nullable NSDictionary *)readPrefKey:(NSString *)key {
    CFStringRef domain = (__bridge CFStringRef)FCPreferencesDomain;
    CFPreferencesSynchronize(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    CFPropertyListRef val = CFPreferencesCopyValue((__bridge CFStringRef)key,
                                                   domain,
                                                   kCFPreferencesCurrentUser,
                                                   kCFPreferencesAnyHost);
    if (!val) return nil;
    id obj = CFBridgingRelease(val);
    return [obj isKindOfClass:[NSDictionary class]] ? (NSDictionary *)obj : nil;
}

+ (void)writePendingRequest:(FCPromptRequest *)request {
    if (!request) return;
    [self writePrefKey:FCPendingRequestPrefKey dict:[request toDictionary]];
}

+ (nullable FCPromptRequest *)readPendingRequest {
    return [FCPromptRequest fromDictionary:[self readPrefKey:FCPendingRequestPrefKey]];
}

+ (void)writePendingResponse:(FCPromptResponse *)response {
    if (!response) return;
    [self writePrefKey:FCPendingResponsePrefKey dict:[response toDictionary]];
}

+ (nullable FCPromptResponse *)readPendingResponse {
    return [FCPromptResponse fromDictionary:[self readPrefKey:FCPendingResponsePrefKey]];
}

+ (uint64_t)packResponseStateWithSeq:(uint64_t)seq decision:(FCPromptDecision)decision {
    return ((seq & 0x00FFFFFFFFFFFFFFULL) << 8) | ((uint64_t)decision & 0xFFULL);
}

+ (void)unpackResponseState:(uint64_t)state outSeq:(uint64_t *)outSeq outDecision:(FCPromptDecision *)outDecision {
    if (outSeq) *outSeq = (state >> 8) & 0x00FFFFFFFFFFFFFFULL;
    if (outDecision) *outDecision = (FCPromptDecision)(state & 0xFFULL);
}

@end
