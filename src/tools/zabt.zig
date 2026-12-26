//! zabt — WebAssembly tools in a single binary (CLI entry point).
//!
//! Commands are organized under conceptual-subject roots:
//!
//!   zabt text <verb>        Text format (.wat) work
//!   zabt module <verb>      Core wasm (.wasm) work
//!   zabt component <verb>   Component-model (.wasm) work
//!   zabt interface <verb>   WIT IDL (.wit) work
//!   zabt compose <verb>     WAC composition (.wac) work
//!   zabt spec <verb>        Spec testing (.wast) work
//!   zabt oci <verb>         OCI WebAssembly artifact operations
//!   zabt version            Print version
//!   zabt help [topic]       Print help
//!
//! There is exactly one canonical spelling per command. Subject roots
//! are not aliased (`c`, `wit`, `wat`, `wasm`, `wast`, `wac` are all
//! rejected). See #137 for the reorganization rationale.

const std = @import("std");
const zabt = @import("zabt");

const text_cmd = @import("text.zig");
const module_cmd = @import("module.zig");
const component_cmd = @import("component.zig");
const interface_cmd = @import("interface.zig");
const compose_cmd = @import("compose.zig");
const spec_cmd = @import("spec.zig");
const oci_cmd = @import("oci.zig");

pub const Subcommand = enum {
    text,
    module,
    component,
    interface,
    compose,
    spec,
    oci,
    version,
    help,
};

pub fn parseSubcommand(s: []const u8) ?Subcommand {
    if (std.mem.eql(u8, s, "text")) return .text;
    if (std.mem.eql(u8, s, "module")) return .module;
    if (std.mem.eql(u8, s, "component")) return .component;
    if (std.mem.eql(u8, s, "interface")) return .interface;
    if (std.mem.eql(u8, s, "compose")) return .compose;
    if (std.mem.eql(u8, s, "spec")) return .spec;
    if (std.mem.eql(u8, s, "oci")) return .oci;
    if (std.mem.eql(u8, s, "version")) return .version;
    if (std.mem.eql(u8, s, "help")) return .help;
    return null;
}

pub fn writeStdout(io: std.Io, text: []const u8) !void {
    var stdout_file = std.Io.File.stdout();
    try stdout_file.writeStreamingAll(io, text);
}

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());

    if (args.len < 2) {
        std.debug.print("error: missing subcommand — try `zabt help`\n", .{});
        std.process.exit(1);
    }

    const subcmd = parseSubcommand(args[1]) orelse {
        std.debug.print("error: unknown subcommand '{s}' — try `zabt help`\n", .{args[1]});
        std.process.exit(1);
    };

    const sub_args = args[2..];

    switch (subcmd) {
        .version => {
            try writeStdout(init.io, "zabt " ++ zabt.version ++ "\n");
            return;
        },
        .help => try runHelp(init, sub_args),
        .text => try text_cmd.run(init, sub_args),
        .module => try module_cmd.run(init, sub_args),
        .component => try component_cmd.run(init, sub_args),
        .interface => try interface_cmd.run(init, sub_args),
        .compose => try compose_cmd.run(init, sub_args),
        .spec => try spec_cmd.run(init, sub_args),
        .oci => try oci_cmd.run(init, sub_args),
    }
}

const top_usage =
    \\zabt - WebAssembly tools in a single binary
    \\
    \\Usage: zabt <subject> <verb> [args...]
    \\
    \\Subjects:
    \\  text       Text format (.wat) work — parse, print, desugar
    \\  module     Core wasm (.wasm) work — validate, objdump, strip, stats, decompile, shrink, optimize
    \\  component  Component-model work — new, embed, compose
    \\  spec       Spec testing (.wast) work — run, to-json
    \\  oci        OCI WebAssembly artifacts — push, pull, copy, inspect, resolve, list-tags
    \\
    \\Global:
    \\  version    Print the zabt version and exit
    \\  help       Print this help; `zabt help <subject>` for details
    \\
    \\Run `zabt help <subject>` for the verbs in that subject.
    \\
;

const version_usage =
    \\Usage: zabt version
    \\
    \\Print the zabt version and exit.
    \\
;

const help_usage =
    \\Usage: zabt help [topic]
    \\
    \\Print top-level help, or help for a specific subject.
    \\Examples:
    \\  zabt help              top-level overview
    \\  zabt help text         verbs in the `text` subject
    \\  zabt text help parse   help for `zabt text parse`
    \\
;

fn runHelp(init: std.process.Init, args: []const []const u8) !void {
    if (args.len == 0) {
        try writeStdout(init.io, top_usage);
        return;
    }
    const sub = parseSubcommand(args[0]) orelse {
        std.debug.print("error: unknown topic '{s}' — try `zabt help`\n", .{args[0]});
        std.process.exit(1);
    };

    if (args.len > 1) {
        const forwarded_args = try init.arena.allocator().alloc([]const u8, args.len);
        forwarded_args[0] = "help";
        @memcpy(forwarded_args[1..], args[1..]);
        switch (sub) {
            .text => return text_cmd.run(init, forwarded_args),
            .module => return module_cmd.run(init, forwarded_args),
            .component => return component_cmd.run(init, forwarded_args),
            .interface => return interface_cmd.run(init, forwarded_args),
            .compose => return compose_cmd.run(init, forwarded_args),
            .spec => return spec_cmd.run(init, forwarded_args),
            .oci => return oci_cmd.run(init, forwarded_args),
            .version, .help => {},
        }
    }

    switch (sub) {
        .text => try writeStdout(init.io, text_cmd.usage),
        .module => try writeStdout(init.io, module_cmd.usage),
        .component => try writeStdout(init.io, component_cmd.usage),
        .interface => try writeStdout(init.io, interface_cmd.usage),
        .compose => try writeStdout(init.io, compose_cmd.usage),
        .spec => try writeStdout(init.io, spec_cmd.usage),
        .oci => try writeStdout(init.io, oci_cmd.usage),
        .version => try writeStdout(init.io, version_usage),
        .help => try writeStdout(init.io, help_usage),
    }
}

test "parseSubcommand recognizes subject roots" {
    try std.testing.expectEqual(@as(?Subcommand, .text), parseSubcommand("text"));
    try std.testing.expectEqual(@as(?Subcommand, .module), parseSubcommand("module"));
    try std.testing.expectEqual(@as(?Subcommand, .component), parseSubcommand("component"));
    try std.testing.expectEqual(@as(?Subcommand, .interface), parseSubcommand("interface"));
    try std.testing.expectEqual(@as(?Subcommand, .compose), parseSubcommand("compose"));
    try std.testing.expectEqual(@as(?Subcommand, .spec), parseSubcommand("spec"));
    try std.testing.expectEqual(@as(?Subcommand, .oci), parseSubcommand("oci"));
    try std.testing.expectEqual(@as(?Subcommand, .version), parseSubcommand("version"));
    try std.testing.expectEqual(@as(?Subcommand, .help), parseSubcommand("help"));
}

test "top-level help has the stable OCI subject spelling" {
    const expected =
        \\zabt - WebAssembly tools in a single binary
        \\
        \\Usage: zabt <subject> <verb> [args...]
        \\
        \\Subjects:
        \\  text       Text format (.wat) work — parse, print, desugar
        \\  module     Core wasm (.wasm) work — validate, objdump, strip, stats, decompile, shrink, optimize
        \\  component  Component-model work — new, embed, compose
        \\  spec       Spec testing (.wast) work — run, to-json
        \\  oci        OCI WebAssembly artifacts — push, pull, copy, inspect, resolve, list-tags
        \\
        \\Global:
        \\  version    Print the zabt version and exit
        \\  help       Print this help; `zabt help <subject>` for details
        \\
        \\Run `zabt help <subject>` for the verbs in that subject.
        \\
    ;
    try std.testing.expectEqualStrings(expected, top_usage);
}

test "parseSubcommand rejects flat verbs (no longer top-level)" {
    // The old flat verbs are now reachable only via their subject.
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("parse"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("print"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("validate"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("objdump"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("strip"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("json-from-wast"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("decompile"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("stats"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("desugar"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("spectest"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("shrink"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("optimize"));
}

test "parseSubcommand rejects unknown and old names" {
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand(""));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("--help"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("-h"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("--version"));
    // Old C++-era binary names are not aliased.
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wat2wasm"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wasm2wat"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wast2json"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("spectest-interp"));
    // No aliases: `c` is not `component`, `wit` is not `interface`.
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("c"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wit"));
    // No top-level `wat` / `wasm` / `wast` / `wac` either — those are
    // file extensions, not subjects (per #137 naming conventions).
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wat"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wasm"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wast"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("wac"));
    // OCI has one canonical subject spelling and no transport/artifact aliases.
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("registry"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("artifact"));
    try std.testing.expectEqual(@as(?Subcommand, null), parseSubcommand("pin"));
}
