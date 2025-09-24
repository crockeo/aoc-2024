const std = @import("std");

const regex = @import("./regex.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    const input_file = try std.fs.cwd().openFile("input3.txt", .{});
    defer input_file.close();

    const input = try input_file.readToEndAlloc(allocator, std.math.maxInt(usize));

    var cmd_re = try regex.Regex.init(allocator, "(do\\(\\)|don't\\(\\)|mul\\([0-9]+,[0-9]+\\))");
    defer cmd_re.deinit();

    var mul_re = try regex.Regex.init(allocator, "mul\\(([0-9]+),([0-9]+)\\)");
    defer mul_re.deinit();

    var start: usize = 0;
    var maybe_end: ?usize = null;
    var enabled = true;

    var part1_total: u32 = 0;
    var part2_total: u32 = 0;
    while (true) {
        maybe_end = std.mem.indexOf(u8, input[start..], ")");
        const end = (maybe_end orelse break) + start + 1;

        const matches = cmd_re.match(input[start..end]) catch |err| {
            if (err == error.RegexNoMatch) {
                start = end;
                continue;
            }
            return err;
        };
        const segment = regex.str_slice(input[start..end], matches[1]);
        std.debug.print("{s}\n", .{segment});

        if (segment[0] == 'm') {
            const value = try mul_value(&mul_re, segment);
            part1_total += value;
            if (enabled) {
                part2_total += value;
            }
        }
        if (std.mem.eql(u8, segment, "do()")) {
            enabled = true;
        }
        if (std.mem.eql(u8, segment, "don't()")) {
            enabled = false;
        }
        start = end;
    }
    std.debug.print("Part 1: {}\n", .{part1_total});
    std.debug.print("Part 2: {}\n", .{part2_total});
}

fn mul_value(mul_re: *regex.Regex, segment: []const u8) !u32 {
    const matches = try mul_re.match(segment);
    const num1 = try std.fmt.parseInt(u32, regex.str_slice(segment, matches[1]), 10);
    const num2 = try std.fmt.parseInt(u32, regex.str_slice(segment, matches[2]), 10);
    return num1 * num2;
}
