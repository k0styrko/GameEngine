const std = @import("std");
const sdl = @import("sdl");
const platform_window = @import("platform/window.zig");
const platform_input = @import("platform/input.zig");
const platform_time = @import("platform/time.zig");
const log = @import("logger/logger.zig");
const memory_manager = @import("memory/memory.zig");

pub const Window = platform_window.Window;
pub const WindowConfig = platform_window.WindowConfig;

pub const Input = platform_input.Input;
pub const InputConfig = platform_input.InputConfig;
pub const MouseButton = platform_input.MouseButton;
pub const Time = platform_time.Time;
pub const Memory = memory_manager.Memory;

pub const UpdateHook = *const fn (*Engine, *anyopaque) void;
pub const RenderHook = *const fn (*Engine, *anyopaque) void;
pub const FixedUpdateHook = *const fn (*Engine, *anyopaque) void;

const MAX_FIXED_UPDATES: u32 = 5;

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
    on_fixed_update: ?FixedUpdateHook = null,
    user_ctx: ?*anyopaque = null,
    time: Time,
    memory: Memory,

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

        const mem = Memory.init();

        return .{
            .window = win,
            .input = inp,
            .sdl_initialized = true,
            .running = true,
            .time = time,
            .memory = mem,
        };
    }

    pub fn deinit(self: *Engine) void {
        self.running = false;
        self.window.deinit();
        self.memory.deinit();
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

                sdl.SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED => {
                    if (win_id != null and event.window.windowID == win_id.?) {
                        self.window.onResizePixel(
                            @intCast(event.window.data1),
                            @intCast(event.window.data2),
                        );
                         std.log.info("{d} {d}", .{self.window.pixel_width, self.window.pixel_height});
                    }
                },

                sdl.SDL_EVENT_WINDOW_RESIZED => {
                    if (win_id != null and event.window.windowID == win_id.?) {
                        self.window.onResize(
                            @intCast(event.window.data1),
                            @intCast(event.window.data2),
                        );
                    }
                    std.log.info("{d} {d}", .{self.window.width, self.window.height});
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

            if (self.on_fixed_update) |fixed_update_fn| {
                if (self.user_ctx) |ctx| {
                    self.time.accumulator += self.time.dt;
                    var fixed_updates: u32 = 0;
                    while(self.time.accumulator >= self.time.fixed_dt and fixed_updates < MAX_FIXED_UPDATES) {
                        fixed_update_fn(self, ctx);
                        fixed_updates += 1;
                        self.time.accumulator -= self.time.fixed_dt;
                    }
                    if (fixed_updates == MAX_FIXED_UPDATES) {
                        self.time.accumulator = @rem(self.time.accumulator, self.time.fixed_dt);
                    }
                    self.time.alpha = self.time.accumulator / self.time.fixed_dt;
                }
            }

            if (self.on_render) |render_fn| {
                if (self.user_ctx) |ctx| {
                    render_fn(self, ctx);
                }
            }
            self.memory.resetFrame();
            sdl.SDL_Delay(1);
        }
    }
};
