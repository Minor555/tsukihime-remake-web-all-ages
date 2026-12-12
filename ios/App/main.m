#import <UIKit/UIKit.h>
#import "SaveHandler.h"
#import "GCDWebServer.h"
#import "GCDWebServerFileResponse.h"

static NSString *const origin = @"http://127.0.0.1:18890";

static NSString *documents(void) {
    return NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
}

static GCDWebServerResponse *serve(GCDWebServerRequest *request) {
    if (![request.headers[@"Host"] isEqualToString:@"127.0.0.1:18890"])
        return [GCDWebServerResponse responseWithStatusCode:403];

    NSString *path = request.path;
    if ([path isEqualToString:@"/"]) path = @"/index.html";
    if (![path hasPrefix:@"/"] || [path.pathComponents containsObject:@".."])
        return [GCDWebServerResponse responseWithStatusCode:400];

    NSString *web = [NSBundle.mainBundle.resourcePath stringByAppendingPathComponent:@"web"];
    NSString *file = [web stringByAppendingPathComponent:path];
    // Only expose media subtrees. Keep exported saves outside the web root.
    for (NSString *prefix in @[@"/remake-assets/", @"/remake-config/", @"/remake-voice/",
                               @"/bilingual/", @"/static/jp/", @"/res/flowchart-spritesheets/"]) {
        if (![path hasPrefix:prefix]) continue;
        NSString *root = [documents() stringByAppendingPathComponent:@"Media"];
        NSString *candidate = [root stringByAppendingPathComponent:path].stringByResolvingSymlinksInPath;
        if ([candidate hasPrefix:[documents().stringByResolvingSymlinksInPath stringByAppendingString:@"/Media/"]] &&
            [NSFileManager.defaultManager fileExistsAtPath:candidate]) file = candidate;
        break;
    }
    BOOL directory = NO;
    if (![NSFileManager.defaultManager fileExistsAtPath:file isDirectory:&directory] || directory)
        return [GCDWebServerResponse responseWithStatusCode:404];
    GCDWebServerFileResponse *response = [GCDWebServerFileResponse responseWithFile:file byteRange:request.byteRange];
    if (!response) return [GCDWebServerResponse responseWithStatusCode:404];
    NSDictionary *types = @{@"js":@"text/javascript", @"mjs":@"text/javascript",
                            @"wasm":@"application/wasm", @"webm":@"video/webm",
                            @"ogg":@"audio/ogg", @"opus":@"audio/ogg", @"webp":@"image/webp"};
    NSString *mime = types[file.pathExtension.lowercaseString];
    if (mime) response.contentType = mime;
    [response setValue:@"bytes" forAdditionalHeader:@"Accept-Ranges"];
    return response;
}

@interface App : UIResponder <UIApplicationDelegate, WKNavigationDelegate, WKDownloadDelegate>
@property(nonatomic, strong) UIWindow *window;
@property(nonatomic, strong) GCDWebServer *server;
@property(nonatomic, strong) WKWebView *web;
@end

@implementation App
- (void)notice:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"月姬" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
    [self.window.rootViewController presentViewController:alert animated:YES completion:nil];
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    UIViewController *controller = [UIViewController new];
    self.window.rootViewController = controller;
    controller.view.backgroundColor = UIColor.blackColor;
    [self.window makeKeyAndVisible];

    [NSFileManager.defaultManager createDirectoryAtPath:[documents() stringByAppendingPathComponent:@"Media"]
                           withIntermediateDirectories:YES attributes:nil error:nil];
    self.server = [GCDWebServer new];
    [self.server addDefaultHandlerForMethod:@"GET" requestClass:GCDWebServerRequest.class
        processBlock:^GCDWebServerResponse *(GCDWebServerRequest *request) { return serve(request); }];
    NSError *error = nil;
    if (![self.server startWithOptions:@{GCDWebServerOption_Port:@18890,
                                         GCDWebServerOption_BindToLocalhost:@YES} error:&error]) {
        [self notice:error.localizedDescription ?: @"离线服务启动失败，请重新打开应用。"];
        return YES;
    }
    WKWebViewConfiguration *config = [WKWebViewConfiguration new];
    [config.userContentController addScriptMessageHandlerWithReply:[SaveHandler new] contentWorld:WKContentWorld.pageWorld name:@"tsukiSave"];
    config.allowsInlineMediaPlayback = YES;
    config.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone;
    self.web = [[WKWebView alloc] initWithFrame:CGRectZero configuration:config];
    self.web.navigationDelegate = self;
    self.web.scrollView.bounces = NO;
    self.web.translatesAutoresizingMaskIntoConstraints = NO;
    [controller.view addSubview:self.web];
    UILayoutGuide *area = controller.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [self.web.topAnchor constraintEqualToAnchor:area.topAnchor],
        [self.web.bottomAnchor constraintEqualToAnchor:area.bottomAnchor],
        [self.web.leadingAnchor constraintEqualToAnchor:area.leadingAnchor],
        [self.web.trailingAnchor constraintEqualToAnchor:area.trailingAnchor]]];
    NSString *sample = @"remake-assets/bg/ima_02.webp";
    if (![NSFileManager.defaultManager fileExistsAtPath:[NSBundle.mainBundle.resourcePath stringByAppendingPathComponent:[@"web" stringByAppendingPathComponent:sample]]] &&
        ![NSFileManager.defaultManager fileExistsAtPath:[documents() stringByAppendingPathComponent:[@"Media" stringByAppendingPathComponent:sample]]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self notice:@"未检测到离线背景。请将 Portable 包解压，把影音目录复制到「文件 → 我的 iPhone 或 iPad → 月姬 → Media」，然后重新打开应用。"];
        });
    }
    [self.web loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:origin]]];
    return YES;
}

- (void)webViewWebContentProcessDidTerminate:(WKWebView *)webView {
    [webView reload];
}

- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)action
 decisionHandler:(void (^)(WKNavigationActionPolicy))handler {
    NSString *url = action.request.URL.absoluteString;
    if (action.shouldPerformDownload && [url hasPrefix:[@"blob:" stringByAppendingString:origin]])
        handler(WKNavigationActionPolicyDownload);
    else if ([url hasPrefix:[origin stringByAppendingString:@"/"]])
        handler(WKNavigationActionPolicyAllow);
    else handler(WKNavigationActionPolicyCancel);
}

- (void)webView:(WKWebView *)webView navigationAction:(WKNavigationAction *)action didBecomeDownload:(WKDownload *)download {
    download.delegate = self;
}

- (void)download:(WKDownload *)download decideDestinationUsingResponse:(NSURLResponse *)response
 suggestedFilename:(NSString *)name completionHandler:(void (^)(NSURL *))completionHandler {
    NSString *filename = [NSString stringWithFormat:@"%@-%@", NSUUID.UUID.UUIDString, name.lastPathComponent];
    completionHandler([NSURL fileURLWithPath:[documents() stringByAppendingPathComponent:filename]]);
}

- (void)downloadDidFinish:(WKDownload *)download {
    [self notice:@"已导出到「文件 → 我的 iPhone 或 iPad → 月姬」。"];
}

- (void)download:(WKDownload *)download didFailWithError:(NSError *)error resumeData:(NSData *)data {
    [self notice:error.localizedDescription];
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(App.class));
    }
}
