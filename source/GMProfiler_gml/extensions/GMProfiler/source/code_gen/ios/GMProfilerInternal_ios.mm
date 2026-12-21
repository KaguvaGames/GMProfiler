// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMProfilerInternal_ios.h"
#import "native/GMProfilerInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMProfilerInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMProfilerInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE__profiler_begin:(char*)name
{
    return __EXT_NATIVE__profiler_begin(name);
}
- (double)__EXT_NATIVE__profiler_begin_at:(char*)function_name arg1:(char*)file arg2:(double)line
{
    return __EXT_NATIVE__profiler_begin_at(function_name, file, line);
}
- (double)__EXT_NATIVE__profiler_end
{
    return __EXT_NATIVE__profiler_end();
}
- (double)__EXT_NATIVE__profiler_end_at:(double)zone
{
    return __EXT_NATIVE__profiler_end_at(zone);
}
- (double)__EXT_NATIVE__profiler_text:(char*)text
{
    return __EXT_NATIVE__profiler_text(text);
}
- (double)__EXT_NATIVE__profiler_value:(double)value
{
    return __EXT_NATIVE__profiler_value(value);
}
- (double)__EXT_NATIVE__profiler_colour:(double)colour
{
    return __EXT_NATIVE__profiler_colour(colour);
}
- (double)__EXT_NATIVE__profiler_frame
{
    return __EXT_NATIVE__profiler_frame();
}
- (double)__EXT_NATIVE__profiler_frame_named:(char*)name
{
    return __EXT_NATIVE__profiler_frame_named(name);
}
- (double)__EXT_NATIVE__profiler_plot:(char*)name arg1:(double)value
{
    return __EXT_NATIVE__profiler_plot(name, value);
}
- (double)__EXT_NATIVE__profiler_info:(char*)text
{
    return __EXT_NATIVE__profiler_info(text);
}
- (double)__EXT_NATIVE__profiler_stop
{
    return __EXT_NATIVE__profiler_stop();
}
- (double)__EXT_NATIVE__profiler_is_running
{
    return __EXT_NATIVE__profiler_is_running();
}
- (double)__EXT_NATIVE__profiler_is_connected
{
    return __EXT_NATIVE__profiler_is_connected();
}
- (double)__EXT_NATIVE__profiler_is_active
{
    return __EXT_NATIVE__profiler_is_active();
}
- (double)__EXT_NATIVE__profiler_get_port
{
    return __EXT_NATIVE__profiler_get_port();
}
- (double)__EXT_NATIVE__profiler_get_depth
{
    return __EXT_NATIVE__profiler_get_depth();
}
- (double)__EXT_NATIVE__profiler_get_memory
{
    return __EXT_NATIVE__profiler_get_memory();
}
- (char*)__EXT_NATIVE__profiler_get_version
{
    return __EXT_NATIVE__profiler_get_version();
}
- (char*)__EXT_NATIVE__profiler_get_tracy_version
{
    return __EXT_NATIVE__profiler_get_tracy_version();
}
- (double)__EXT_NATIVE__profiler_stats_enable:(double)enable
{
    return __EXT_NATIVE__profiler_stats_enable(enable);
}
- (double)__EXT_NATIVE__profiler_stats_enabled
{
    return __EXT_NATIVE__profiler_stats_enabled();
}
- (double)__EXT_NATIVE__profiler_get_zone_ms:(char*)name
{
    return __EXT_NATIVE__profiler_get_zone_ms(name);
}
- (double)__EXT_NATIVE__profiler_get_frame_ms
{
    return __EXT_NATIVE__profiler_get_frame_ms();
}
- (double)__EXT_NATIVE__profiler_get_busy_ms
{
    return __EXT_NATIVE__profiler_get_busy_ms();
}
- (double)__EXT_NATIVE__profiler_record_stop
{
    return __EXT_NATIVE__profiler_record_stop();
}
- (double)__EXT_NATIVE__profiler_record_clear
{
    return __EXT_NATIVE__profiler_record_clear();
}
- (double)__EXT_NATIVE__profiler_is_recording
{
    return __EXT_NATIVE__profiler_is_recording();
}
- (double)__EXT_NATIVE__profiler_record_length
{
    return __EXT_NATIVE__profiler_record_length();
}
- (double)__EXT_NATIVE____profiler_start:(double)network arg1:(double)port
{
    return __EXT_NATIVE____profiler_start(network, port);
}
- (double)__EXT_NATIVE____profiler_define:(char*)name arg1:(double)colour arg2:(char*)group arg3:(double)idle
{
    return __EXT_NATIVE____profiler_define(name, colour, group, idle);
}
- (double)__EXT_NATIVE____profiler_plot_style:(char*)name arg1:(double)kind arg2:(double)look arg3:(double)colour
{
    return __EXT_NATIVE____profiler_plot_style(name, kind, look, colour);
}
- (double)__EXT_NATIVE____profiler_message:(char*)text arg1:(double)colour arg2:(double)severity
{
    return __EXT_NATIVE____profiler_message(text, colour, severity);
}
- (char*)__EXT_NATIVE____profiler_zones:(double)most
{
    return __EXT_NATIVE____profiler_zones(most);
}
- (char*)__EXT_NATIVE____profiler_spans:(double)which
{
    return __EXT_NATIVE____profiler_spans(which);
}
- (char*)__EXT_NATIVE____profiler_problems
{
    return __EXT_NATIVE____profiler_problems();
}
- (double)__EXT_NATIVE____profiler_record_start:(double)seconds
{
    return __EXT_NATIVE____profiler_record_start(seconds);
}
- (double)__EXT_NATIVE____profiler_record_build:(char*)title
{
    return __EXT_NATIVE____profiler_record_build(title);
}
- (char*)__EXT_NATIVE____profiler_record_part:(double)index
{
    return __EXT_NATIVE____profiler_record_part(index);
}
- (double)__EXT_NATIVE____profiler_download:(char*)file
{
    return __EXT_NATIVE____profiler_download(file);
}
- (double)__EXT_NATIVE____profiler_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____profiler_image(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____profiler_reset
{
    return __EXT_NATIVE____profiler_reset();
}
- (double)__EXT_NATIVE__GMProfiler_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMProfiler_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

