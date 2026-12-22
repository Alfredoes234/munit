# munit

ngtcp2 [munit](https://github.com/ngtcp2/munit), packaged for [zig](https://ziglang.org/).

## Usage

1. Update `build.zig.zon`:

```
zig fetch --save git+https://github.com/Alfredoes234/munit#main
```

2. Update `build.zig`:

```zig
const munit_dep = b.dependency("munit", .{
    .target = target,
    .optimize = optimize,
});

exe.linkLibrary(munit_dep.artifact("munit"));
// or if you require import
exe.root_module.addImport("munit", munit_dep.module("munit"));
```