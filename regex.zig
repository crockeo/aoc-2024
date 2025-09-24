const std = @import("std");
const c = @cImport({
    @cInclude("regex.h");
});

pub const Regex = struct {
    const Self = @This();

    allocator: std.mem.Allocator,
    pmatches: []c.regmatch_t,
    ranges: [][]const u8,
    regex: c.regex_t,

    pub fn init(allocator: std.mem.Allocator, regex_str: [*c]const u8) !Self {
        var self = Self{
            .allocator = allocator,
            .pmatches = undefined,
            .ranges = undefined,
            .regex = undefined,
        };
        if (c.regcomp(&self.regex, regex_str, c.REG_EXTENDED) != 0) {
            return error.FailedRegexCompilation;
        }
        self.pmatches = try allocator.alloc(c.regmatch_t, self.regex.re_nsub + 1);
        self.ranges = try allocator.alloc([]const u8, self.regex.re_nsub + 1);
        return self;
    }

    pub fn deinit(self: *Self) void {
        self.allocator.free(self.pmatches);
        c.regfree(&self.regex);
    }

    pub fn match(self: *Self, str: []const u8) ![]const []const u8 {
        self.pmatches[0] = .{.rm_so = 0, .rm_eo = @intCast(str.len)};

        const num_exprs = self.regex.re_nsub + 1;
        if (
            c.regexec(
                &self.regex,
                @ptrCast(str),
                num_exprs,
                @ptrCast(self.pmatches),
                c.REG_STARTEND,
            ) != 0
        ) {
            return error.RegexNoMatch;
        }

        for (0.., self.pmatches) |i, pmatch| {
            self.ranges[i] = str[@intCast(pmatch.rm_so)..@intCast(pmatch.rm_eo)];
        }
        return self.ranges;
    }
};

pub fn str_slice(str: []const u8, match: c.regmatch_t) []const u8 {
    const start: usize = @intCast(match.rm_so);
    const end: usize = @intCast(match.rm_eo);
    return str[start..end];
}
