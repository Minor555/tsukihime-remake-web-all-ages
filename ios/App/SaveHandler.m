#import "SaveHandler.h"

static BOOL validSave(NSData *data) {
    return data && [[NSJSONSerialization JSONObjectWithData:data options:0 error:nil] isKindOfClass:NSDictionary.class];
}

static NSString *saveRequest(NSString *method, NSString *payload, NSError **error) {
    NSFileManager *fm = NSFileManager.defaultManager;
    NSURL *dir = [fm URLForDirectory:NSApplicationSupportDirectory inDomain:NSUserDomainMask
                  appropriateForURL:nil create:YES error:error];
    if (!dir) return nil;
    NSURL *primary = [dir URLByAppendingPathComponent:@"autosave.thfull"];
    NSURL *backup = [dir URLByAppendingPathComponent:@"autosave.previous.thfull"];
    if ([method isEqualToString:@"DELETE"]) {
        for (NSURL *file in @[backup, primary]) {
            if ([fm fileExistsAtPath:file.path] && ![fm removeItemAtURL:file error:error]) return nil;
        }
        return @"";
    }
    NSData *current = nil;
    if ([fm fileExistsAtPath:primary.path]) {
        current = [NSData dataWithContentsOfURL:primary options:0 error:error];
        if (!current) return nil;
    }
    if ([method isEqualToString:@"GET"]) {
        NSString *source = @"P";
        if (!validSave(current)) {
            if (![fm fileExistsAtPath:backup.path]) return @"";
            current = [NSData dataWithContentsOfURL:backup options:0 error:error];
            if (!validSave(current)) return nil;
            source = @"B";
        }
        return [source stringByAppendingString:[[NSString alloc] initWithData:current encoding:NSUTF8StringEncoding]];
    }
    if (![method isEqualToString:@"POST"]) return nil;
    NSData *data = [payload dataUsingEncoding:NSUTF8StringEncoding];
    if (!validSave(data)) return nil;
    if (validSave(current) && ![current writeToURL:backup options:NSDataWritingAtomic error:error]) return nil;
    return [data writeToURL:primary options:NSDataWritingAtomic error:error] ? @"" : nil;
}

@implementation SaveHandler {
    dispatch_queue_t _queue;
}

- (instancetype)init {
    if ((self = [super init])) _queue = dispatch_queue_create("org.tsukiweb.save", DISPATCH_QUEUE_SERIAL);
    return self;
}

- (void)userContentController:(WKUserContentController *)controller
      didReceiveScriptMessage:(WKScriptMessage *)message
                 replyHandler:(void (^)(id, NSString *))reply {
    WKSecurityOrigin *site = message.frameInfo.securityOrigin;
    if (!message.frameInfo.isMainFrame || ![site.protocol isEqualToString:@"http"] ||
        ![site.host isEqualToString:@"127.0.0.1"] || site.port != 18890 ||
        ![message.body isKindOfClass:NSDictionary.class]) {
        reply(nil, @"Invalid save request");
        return;
    }
    NSString *method = message.body[@"method"];
    NSString *payload = message.body[@"payload"];
    if (![method isKindOfClass:NSString.class] || ![payload isKindOfClass:NSString.class]) {
        reply(nil, @"Invalid save data");
        return;
    }
    dispatch_async(_queue, ^{
        NSError *error = nil;
        NSString *result = saveRequest(method, payload, &error);
        dispatch_async(dispatch_get_main_queue(), ^{
            reply(result, result ? nil : (error.localizedDescription ?: @"Disk save failed"));
        });
    });
}
@end
