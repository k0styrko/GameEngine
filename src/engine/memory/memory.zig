const std = @import("std");

pub const Memory = struct {
    persistent_allocator: std.mem.Allocator,
    frame_arena: std.heap.ArenaAllocator,

    pub fn init() Memory {
        return .{
            .persistent_allocator = std.heap.smp_allocator,
            .frame_arena = std.heap.ArenaAllocator.init(std.heap.smp_allocator),
        };
    }

    pub fn deinit(self: *Memory) void {
        self.frame_arena.deinit();
    }

    pub fn persistent(self: *Memory) std.mem.Allocator {
        return self.persistent_allocator;
    }

    pub fn frame(self: *Memory) std.mem.Allocator {
        return self.frame_arena.allocator();
    }

    pub fn resetFrame(self: *Memory) void {
         _ = self.frame_arena.reset(.retain_capacity);
    }
};
