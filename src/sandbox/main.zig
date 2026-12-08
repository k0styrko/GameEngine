const std = @import("std");
const engine = @import("engine");

const SandboxState = struct {
    timer: f64 = 0,
};

fn onUpdate(e: *engine.Engine, raw_ctx: *anyopaque) void {
    const state: *SandboxState = @ptrCast(@alignCast(raw_ctx));
    state.timer += e.time.dt;

    if (state.timer > 1) {
        engine.logger.info("main.zig", "Fps:{d}", .{e.time.fps});
        state.timer = 0;
    }
}

fn onRender(_: *engine.Engine, _: *anyopaque) void {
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
    app.run();
}
