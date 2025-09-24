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

        std.debug.print("{} {} {s}\n", .{self.matches[0].rm_so, self.matches[0].rm_eo, str[@intCast(self.matches[0].rm_so)..@intCast(self.matches[0].rm_eo)]});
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

// pub const RegexMatch = struct {
//     str: []const u8,
//     match: *const c.regmatch_t,
//
//     fn init(str: []const u8, match: *const c.regmatch_t) {
//     }
//
//     pub fn 
// }
//
// pub const RegexMatchIterator = struct {
//     const Self = @This();
//
//     regex: *const c.regex_t,
//     search_pos: usize,
//     str: [*c]const u8,
//
//     pub fn init(regex: *const c.regex_t
//
//     pub fn next(self: *Self) ?[]const u8 {
//         var pmatch: [2]c.regmatch_t = undefined;
//         if (c.regexec(self.regex, self.str[self.search_pos..], 2, &pmatch, 0) != 0) {
//             return null;
//         }
//         const start_offset: usize = @intCast(pmatch[1].rm_so);
//         const end_offset: usize = @intCast(pmatch[1].rm_eo);
//
//         const range = self.str[start_offset+self.search_pos..end_offset+self.search_pos];
//         self.search_pos += end_offset - start_offset;
//         return range;
//     }
// };
