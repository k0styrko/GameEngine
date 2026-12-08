const std = @import("std");
const sdl = @import("sdl");
const platform_window = @import("platform/window.zig");
const platform_input = @import("platform/input.zig");
const platform_time = @import("platform/time.zig");
const log = @import("logger/logger.zig");

pub const Window = platform_window.Window;
pub const WindowConfig = platform_window.WindowConfig;

pub const Input = platform_input.Input;
pub const InputConfig = platform_input.InputConfig;
pub const MouseButton = platform_input.MouseButton;
pub const Time = platform_time.Time;

pub const UpdateHook = *const fn (*Engine, *anyopaque) void;
pub const RenderHook = *const fn (*Engine, *anyopaque) void;

pub const EngineConfig = struct {
    window: WindowConfig = .{},
    input: InputConfig = .{},
};

pub const Engine = struct {
    window: Window,
    input: Input,
    sdl_initialized: bool = false,
    running: bool = false,
    on_update: ?UpdateHook = null,
    on_render: ?RenderHook = null,
    user_ctx: ?*anyopaque = null,
    time: Time,

    pub fn init(cfg: EngineConfig) !Engine {
        if (!sdl.SDL_Init(sdl.SDL_INIT_VIDEO)) {
            log.info("engine.zig" ,"SDL_Init(SDL_INIT_VIDEO) failed: {s}", .{sdl.SDL_GetError()});
            return error.SdlInitFailed;
        }
        errdefer sdl.SDL_Quit();

        var win = try Window.init(cfg.window);
        errdefer win.deinit();

        const inp = Input.init(cfg.input);
        const time = Time.init();

        return .{
            .window = win,
            .input = inp,
            .sdl_initialized = true,
            .running = true,
            .time = time,
        };
    }

    pub fn deinit(self: *Engine) void {
        self.running = false;
        self.window.deinit();
        if (self.sdl_initialized) {
            sdl.SDL_Quit();
            self.sdl_initialized = false;
        }
    }

    pub fn pollEvents(self: *Engine) void {
        self.input.beginFrame();

        const win_id = self.window.id();
        var event: sdl.SDL_Event = undefined;

        while (sdl.SDL_PollEvent(&event)) {
            switch (event.type) {
                sdl.SDL_EVENT_QUIT => {
                    self.window.requestClose();
                    self.running = false;
                },
                sdl.SDL_EVENT_WINDOW_CLOSE_REQUESTED => {
                    if (win_id != null and event.window.windowID == win_id.?) {
                        self.window.requestClose();
                        self.running = false;
                    }
                },
                sdl.SDL_EVENT_WINDOW_RESIZED,
                sdl.SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED,
                => {
                    if (win_id != null and event.window.windowID == win_id.?) {
                        self.window.onResize(
                            @intCast(event.window.data1),
                            @intCast(event.window.data2),
                        );
                    }
                },
                else => {
                    self.input.handleEvent(&event);
                },
            }
        }
    }

    pub fn run(self: *Engine) void {
        self.running = true;
        self.time = Time.init();
        while (self.running and !self.window.should_close) {
            self.pollEvents();
            self.time.tick();
            if (!self.running or self.window.should_close) break;

            if (self.on_update) |update_fn| {
                if (self.user_ctx) |ctx| {
                    update_fn(self, ctx);
                }
            }

            if (self.on_render) |render_fn| {
                if (self.user_ctx) |ctx| {
                    render_fn(self, ctx);
                }
            }

            sdl.SDL_Delay(1);
        }
    }
};
