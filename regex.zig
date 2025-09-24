const std = @import("std");
const c = @cImport({
    @cInclude("regex.h");
});

pub const Regex = struct {
    const Self = @This();

    allocator: std.mem.Allocator,
    matches: []c.regmatch_t,
    regex: c.regex_t,

    pub fn init(allocator: std.mem.Allocator, regex_str: [*c]const u8) !Self {
        var self = Self{
            .allocator = allocator,
            .matches = undefined,
            .regex = undefined,
        };
        if (c.regcomp(&self.regex, regex_str, c.REG_EXTENDED) != 0) {
            return error.FailedRegexCompilation;
        }
        self.matches = try allocator.alloc(c.regmatch_t, self.regex.re_nsub + 1);
        return self;
    }

    pub fn deinit(self: *Self) void {
        self.allocator.free(self.matches);
        c.regfree(&self.regex);
    }

    pub fn match(self: *Self, str: []const u8) ![]const c.regmatch_t {
        self.matches[0] = .{.rm_so = 0, .rm_eo = @intCast(str.len)};

        const num_exprs = self.regex.re_nsub + 1;
        if (
            c.regexec(
                &self.regex,
                @ptrCast(str),
                num_exprs,
                @ptrCast(self.matches),
                c.REG_STARTEND,
            ) != 0
        ) {
            return error.RegexNoMatch;
        }
        return self.matches;
    }
};

pub fn str_slice(str: []const u8, match: c.regmatch_t) []const u8 {
    const start: usize = @intCast(match.rm_so);
    const end: usize = @intCast(match.rm_eo);
    return str[start..end];
}
