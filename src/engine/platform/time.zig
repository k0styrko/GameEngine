const sdl = @import("sdl");

pub const Time = struct {
    last_frame: u64 = 0,
    dt: f32 = 0,

    pub fn init() Time {
        return .{
            .last_frame = sdl.SDL_GetTicksNS()
        };
    }

    pub fn tick(self: *Time) void {
        const now = sdl.SDL_GetTicksNS();
        const elapsed_frame = now - self.last_frame;
        self.last_frame = now;
    }
};
