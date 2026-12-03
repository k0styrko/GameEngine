const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const sdl_dep = b.lazyDependency("sdl", .{
        .target = target,
        .optimize = optimize,
    });

    const engine_mod = b.addModule("engine", .{
        .root_source_file = b.path("src/engine/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    const sandbox_mod = b.createModule(.{
        .root_source_file = b.path("src/sandbox/main.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "engine", .module = engine_mod },
        },
    });
    sandbox_mod.addImport("engine", engine_mod);

    if (sdl_dep) |dep| {
        const sdl_lib = dep.artifact("SDL3");

        const translate_c = b.addTranslateC(.{
            .root_source_file = dep.path("include/SDL3/SDL.h"),
            .target = target,
            .optimize = optimize,
        });
        translate_c.addIncludePath(dep.path("include"));

        const sdl_mod = translate_c.createModule();
        sdl_mod.linkLibrary(sdl_lib);

        engine_mod.addImport("sdl", sdl_mod);
        sandbox_mod.addImport("sdl", sdl_mod);
        engine_mod.linkLibrary(sdl_lib);
        sandbox_mod.linkLibrary(sdl_lib);
    }

    const sandbox_exe = b.addExecutable(.{
        .name = "sandbox",
        .root_module = sandbox_mod,
    });
    b.installArtifact(sandbox_exe);

    const run_cmd = b.addRunArtifact(sandbox_exe);
    run_cmd.step.dependOn(b.getInstallStep());

    const run_step = b.step("run", "Run the sandbox");
    run_step.dependOn(&run_cmd.step);

    const engine_tests = b.addTest(.{
        .root_module = engine_mod,
    });
    const run_engine_tests = b.addRunArtifact(engine_tests);

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_engine_tests.step);
}
