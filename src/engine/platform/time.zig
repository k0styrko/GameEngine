const sdl = @import("sdl");

pub const Time = struct {
    last_frame: u64 = 0,
    dt: f32 = 0,
    total: f64 = 0,
    frame_count: u64 = 0,
    fps: u32 = 0,
    fixed_dt: f32 = 1.0/60.0,
    accumulator: f32 = 0,
    alpha:f32 = 0,

    fps_timer: f64 = 0,
    fps_frames: u32 = 0,

    pub fn init() Time {
        return .{
            .last_frame = sdl.SDL_GetTicksNS()
        };
    }

    pub fn tick(self: *Time) void {
        const now = sdl.SDL_GetTicksNS();
        const elapsed_frame = now - self.last_frame;
        self.last_frame = now;
        const elapsed = @as(f64, @floatFromInt(elapsed_frame)) / 1_000_000_000;
        self.dt = @floatCast(@min(elapsed, 0.1));


        self.total += elapsed;
        self.frame_count += 1;

        self.fps_timer += elapsed;
        self.fps_frames += 1;
        if (self.fps_timer >= 1.0) {
            const frames: f64 = @floatFromInt(self.fps_frames);
            self.fps = @intFromFloat(@round(frames / self.fps_timer));
            self.fps_timer = 0;
            self.fps_frames = 0;
        }
    }
};
