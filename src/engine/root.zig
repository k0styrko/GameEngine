const engine_mod = @import("engine.zig");
pub const GPU = @import("gfx/gpu.zig").GPU;

pub const Engine = engine_mod.Engine;
pub const UpdateHook = engine_mod.UpdateHook;
pub const RenderHook = engine_mod.RenderHook;
pub const Window = engine_mod.Window;
pub const WindowConfig = engine_mod.WindowConfig;

pub const logger = @import("logger/logger.zig");
pub const platform = struct {
    pub const window = @import("platform/window.zig");
};

test {
    _ = engine_mod;
}
