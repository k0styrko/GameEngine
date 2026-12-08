const std = @import("std");
const sdl = @import("sdl");
const log = @import("../logger/logger.zig");


const KEY_CAPACITY: usize = 512;
const MOUSE_CAPACITY: usize = 8;

pub const MouseButton = enum(u8) {
    left = 1,
    middle = 2,
    right = 3,
};

pub const InputConfig = struct {
    log_events: bool = true,
    log_mouse_move: bool = false,
};

pub const Input = struct {
    log_events: bool = true,
    log_mouse_move: bool = false,

    mouse_x: f32 = 0,
    mouse_y: f32 = 0,
    mouse_dx: f32 = 0,
    mouse_dy: f32 = 0,
    wheel_x: f32 = 0,
    wheel_y: f32 = 0,

    mouse_down: [MOUSE_CAPACITY]bool = @splat(false),
    mouse_pressed: [MOUSE_CAPACITY]bool = @splat(false),
    mouse_released: [MOUSE_CAPACITY]bool = @splat(false),

    key_down: [KEY_CAPACITY]bool = @splat(false),
    key_pressed: [KEY_CAPACITY]bool = @splat(false),
    key_released: [KEY_CAPACITY]bool = @splat(false),

    pub fn init(cfg: InputConfig) Input {
        return .{
            .log_events = cfg.log_events,
            .log_mouse_move = cfg.log_mouse_move,
        };
    }

    pub fn beginFrame(self: *Input) void {
        self.mouse_dx = 0;
        self.mouse_dy = 0;
        self.wheel_x = 0;
        self.wheel_y = 0;

        @memset(&self.mouse_pressed, false);
        @memset(&self.mouse_released, false);
        @memset(&self.key_pressed, false);
        @memset(&self.key_released, false);
    }

    fn keyIndex(scancode: sdl.SDL_Scancode) ?usize {
        const idx: usize = @intCast(scancode);
        if (idx >= KEY_CAPACITY) return null;
        return idx;
    }

    fn mouseIndex(button: u8) ?usize {
        const idx: usize = @intCast(button);
        if (idx >= MOUSE_CAPACITY) return null;
        return idx;
    }

    pub fn handleEvent(self: *Input, event: *const sdl.SDL_Event) void {
        switch (event.type) {
            sdl.SDL_EVENT_KEY_DOWN => {
                const ev = event.key;
                if (keyIndex(ev.scancode)) |idx| {
                    const was_down = self.key_down[idx];
                    self.key_down[idx] = true;
                    if (!was_down and !ev.repeat) {
                        self.key_pressed[idx] = true;
                    }
                    if (self.log_events) {
                        log.info(
                            "input.zig",
                            "[INPUT] KEY DOWN scancode={d} repeat={}",
                            .{ @as(usize, @intCast(ev.scancode)), ev.repeat },
                        );
                    }
                }
            },
            sdl.SDL_EVENT_KEY_UP => {
                const ev = event.key;
                if (keyIndex(ev.scancode)) |idx| {
                    self.key_down[idx] = false;
                    self.key_released[idx] = true;
                    if (self.log_events) {
                        log.info(
                            "input.zig",
                            "[INPUT] KEY UP   scancode={d}",
                            .{@as(usize, @intCast(ev.scancode))},
                        );
                    }
                }
            },
            sdl.SDL_EVENT_MOUSE_MOTION => {
                const ev = event.motion;
                self.mouse_x = ev.x;
                self.mouse_y = ev.y;
                self.mouse_dx += ev.xrel;
                self.mouse_dy += ev.yrel;
                if (self.log_events and self.log_mouse_move) {
                    log.info(
                        "input.zig",
                        "[INPUT] MOUSE MOVE x={d:.1} y={d:.1} dx={d:.1} dy={d:.1}",
                        .{ ev.x, ev.y, ev.xrel, ev.yrel },
                    );
                }
            },
            sdl.SDL_EVENT_MOUSE_BUTTON_DOWN => {
                const ev = event.button;
                if (mouseIndex(ev.button)) |idx| {
                    self.mouse_x = ev.x;
                    self.mouse_y = ev.y;
                    if (!self.mouse_down[idx]) {
                        self.mouse_pressed[idx] = true;
                    }
                    self.mouse_down[idx] = true;
                    if (self.log_events) {
                        log.info(
                            "input.zig",
                            "[INPUT] MOUSE DOWN btn={d} x={d:.1} y={d:.1} clicks={d}",
                            .{ ev.button, ev.x, ev.y, ev.clicks },
                        );
                    }
                }
            },
            sdl.SDL_EVENT_MOUSE_BUTTON_UP => {
                const ev = event.button;
                if (mouseIndex(ev.button)) |idx| {
                    self.mouse_x = ev.x;
                    self.mouse_y = ev.y;
                    self.mouse_down[idx] = false;
                    self.mouse_released[idx] = true;
                    if (self.log_events) {
                        log.info(
                            "input.zig",
                            "[INPUT] MOUSE UP   btn={d} x={d:.1} y={d:.1}",
                            .{ ev.button, ev.x, ev.y },
                        );
                    }
                }
            },
            sdl.SDL_EVENT_MOUSE_WHEEL => {
                const ev = event.wheel;
                self.wheel_x += ev.x;
                self.wheel_y += ev.y;
                if (self.log_events) {
                    log.info(
                        "input.zig",
                        "[INPUT] MOUSE WHEEL x={d:.2} y={d:.2}",
                        .{ ev.x, ev.y },
                    );
                }
            },
            else => {},
        }
    }

    pub fn isKeyDown(self: *const Input, scancode: sdl.SDL_Scancode) bool {
        const idx = keyIndex(scancode) orelse return false;
        return self.key_down[idx];
    }

    pub fn isKeyPressed(self: *const Input, scancode: sdl.SDL_Scancode) bool {
        const idx = keyIndex(scancode) orelse return false;
        return self.key_pressed[idx];
    }

    pub fn isKeyReleased(self: *const Input, scancode: sdl.SDL_Scancode) bool {
        const idx = keyIndex(scancode) orelse return false;
        return self.key_released[idx];
    }

    pub fn isMouseDown(self: *const Input, button: MouseButton) bool {
        const idx = mouseIndex(@backingInt(button)) orelse return false;
        return self.mouse_down[idx];
    }

    pub fn isMousePressed(self: *const Input, button: MouseButton) bool {
        const idx = mouseIndex(@backingInt(button)) orelse return false;
        return self.mouse_pressed[idx];
    }

    pub fn isMouseReleased(self: *const Input, button: MouseButton) bool {
        const idx = mouseIndex(@backingInt(button)) orelse return false;
        return self.mouse_released[idx];
    }
};
