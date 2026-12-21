"""Makes extensions/GMProfiler/GMProfiler.js from tools/web/profiler.js: one function for each one in spec.gmidl.

    python tools/web/make_web.py         writes GMProfiler.js, and puts it back into GMProfiler.yy (extgen's output has no HTML5)
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[2]
EXT = ROOT / 'source/GMProfiler_gml/extensions/GMProfiler'
# GML name -> function of GMProfiler_web, where it is not the name without its beginning
OTHER = {'profiler_stop': 'stop', 'profiler_is_running': 'running', 'profiler_is_active': 'active', 'profiler_get_depth': 'depth',
         'profiler_get_memory': 'memory', 'profiler_get_zone_ms': 'zone_ms', 'profiler_get_frame_ms': 'frame_ms',
         'profiler_get_busy_ms': 'busy_ms', 'profiler_is_recording': 'recording'}
FIXED = {'profiler_is_connected': '0', 'profiler_get_port': '0', 'profiler_info': '0', '__profiler_image': '0'}


def make():
    js = (ROOT / 'tools/web/profiler.js').read_text(encoding='utf-8')
    native = (EXT / 'source/src/native/GMProfiler_native.cpp').read_text(encoding='utf-8')
    version = lambda key: re.search(rf'#define {key} "(.+?)"', native)[1]
    FIXED['profiler_get_version'] = f"'GMProfiler {version('GMPROFILER_VERSION')}'"
    FIXED['profiler_get_tracy_version'] = f"'{version('TRACY_LIBRARY_VERSION')}'"
    has = set(re.findall(r'^        (\w+): function', js, re.M))
    for name, args in re.findall(r'^function (\w+)\((.*?)\)', (EXT / 'source/spec.gmidl').read_text(encoding='utf-8'), re.M):
        if name in FIXED:
            js += f'function __EXT_NATIVE__{name}() {{ return {FIXED[name]}; }}\n'
            continue
        to = OTHER.get(name) or re.sub(r'^_*profiler_', '', name)
        assert to in has, f'{name}: no {to} in profiler.js'
        letters = ', '.join('abcd'[:len([a for a in args.split(',') if a.strip()])])
        js += f'function __EXT_NATIVE__{name}({letters}) {{ return GMProfiler_web.{to}({letters}); }}\n'
    js += 'function __EXT_NATIVE__GMProfiler_invocation_handler() { return 0; }\nfunction __EXT_NATIVE__GMProfiler_queue_buffer() { return 0; }\n'
    (EXT / 'GMProfiler.js').write_text(js, encoding='utf-8', newline='\n')
    print(f'GMProfiler.js: {len(js) / 1024:.0f} KB')


def yy():
    path = EXT / 'GMProfiler.yy'
    text = path.read_text(encoding='utf-8')
    if '"GMProfiler.js"' in text:
        return
    entry = '''
        {
          "$GMProxyFile": "",
          "%Name": "GMProfiler.js",
          "name": "GMProfiler.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },'''
    assert '"ProxyFiles": [' in text
    path.write_text(text.replace('"ProxyFiles": [', '"ProxyFiles": [' + entry, 1), encoding='utf-8', newline='\n')
    print('GMProfiler.js added to GMProfiler.yy')


if __name__ == '__main__':
    make()
    yy()
