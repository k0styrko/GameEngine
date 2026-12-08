const std = @import("std");
const sdl = @import("sdl");

pub const GPU = struct {
    device: *sdl.SDL_GPUDevice,
    window: *sdl.SDL_Window,

    pub fn init(window: *sdl.SDL_Window) !GPU {
        const device = sdl.SDL_CreateGPUDevice(sdl.SDL_GPU_SHADERFORMAT_SPIRV | sdl.SDL_GPU_SHADERFORMAT_DXIL, true, null) orelse return error.GPUDeviceCreationFailed;
        return .{
            .device = device,
            .window = window,
        };
    }
};
