const std = @import("std");
const engine = @import("engine");

const SandboxState = struct {
    frame: u64 = 0,
};

fn onTick(_: *engine.Engine, raw_ctx: *anyopaque) void {
    const state: *SandboxState = @ptrCast(@alignCast(raw_ctx));
    state.frame += 1;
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
    app.on_tick = &onTick;
    app.run();
}
