// adds a display that has twice the pixels, because the machines at github only have a small one.
// it's there for as long as this runs. macos has no public way to do this
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@interface CGVirtualDisplayDescriptor : NSObject
@property(retain) dispatch_queue_t queue;
@property(copy) NSString *name;
@property unsigned int maxPixelsWide, maxPixelsHigh, serialNum, productID, vendorID;
@property CGSize sizeInMillimeters;
@end

@interface CGVirtualDisplayMode : NSObject
- (instancetype)initWithWidth:(unsigned int)width height:(unsigned int)height refreshRate:(double)rate;
@end

@interface CGVirtualDisplaySettings : NSObject
@property unsigned int hiDPI;
@property(retain) NSArray<CGVirtualDisplayMode *> *modes;
@end

@interface CGVirtualDisplay : NSObject
@property(readonly) CGDirectDisplayID displayID;
- (instancetype)initWithDescriptor:(CGVirtualDisplayDescriptor *)descriptor;
- (BOOL)applySettings:(CGVirtualDisplaySettings *)settings;
@end

int main(void) {
  CGVirtualDisplayDescriptor *about = [CGVirtualDisplayDescriptor new];
  about.queue = dispatch_get_main_queue();
  about.name = @"movie";
  about.maxPixelsWide = 2560;
  about.maxPixelsHigh = 1600;
  about.sizeInMillimeters = CGSizeMake(300, 188);
  about.serialNum = 1;
  about.productID = 0x1234;
  about.vendorID = 0x3456;
  CGVirtualDisplay *display = [[CGVirtualDisplay alloc] initWithDescriptor:about];
  CGVirtualDisplaySettings *settings = [CGVirtualDisplaySettings new];
  settings.hiDPI = 1;
  settings.modes = @[ [[CGVirtualDisplayMode alloc] initWithWidth:1280 height:800 refreshRate:60] ];
  printf("display %u, settings %d\n", display.displayID, [display applySettings:settings]);
  sleep(1);
  // makes it the main one
  CGDirectDisplayID old = CGMainDisplayID();
  CGDisplayConfigRef config;
  CGBeginDisplayConfiguration(&config);
  CGConfigureDisplayOrigin(config, display.displayID, 0, 0);
  CGConfigureDisplayOrigin(config, old, 1280, 0);
  printf("main: %d\n", CGCompleteDisplayConfiguration(config, kCGConfigureForSession));
  fflush(stdout);
  dispatch_main();
}
