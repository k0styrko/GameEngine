const std = @import("std");
const engine = @import("engine");
const sdl = @import("sdl");

const SandboxState = struct {
    timer: f64 = 0,
    fixed_updates:u32 = 0,
};

fn onUpdate(e: *engine.Engine, raw_ctx: *anyopaque) void {
    const state: *SandboxState = @ptrCast(@alignCast(raw_ctx));
    state.timer += e.time.dt;

    if (state.timer > 1) {
        engine.logger.info("main.zig", "Fps:{d}", .{e.time.fps});
        engine.logger.info("main.zig", "Fixed Update:{d}", .{state.fixed_updates});
        state.fixed_updates = 0;
        state.timer = 0;
    }
}

fn onRender(_: *engine.Engine, _: *anyopaque) void {
}

fn onFixedUpdate(_: *engine.Engine, raw_ctx: *anyopaque) void {
    const state: *SandboxState = @ptrCast(@alignCast(raw_ctx));
    state.fixed_updates += 1;
}

pub fn main() !void {
    var state = SandboxState{};

    var app = try engine.Engine.init(.{
        .window = .{
            .title = "GameEngine Sandbox",
            .width = 1280,
            .height = 720,
            .resizable = true,
        },
        .input = .{
            .log_events = true,
            .log_mouse_move = false,
        },
    });
    defer app.deinit();

    app.user_ctx = &state;
    app.on_update = &onUpdate;
    app.on_render = &onRender;
    app.on_fixed_update = &onFixedUpdate;
    app.run();
}
