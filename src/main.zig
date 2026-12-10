const std = @import("std");
const database = @embedFile("data/banks.json");

pub fn main() void {
    const allocator = std.heap.page_allocator;

    const parsed = std.json.parseFromSlice(
        std.json.Value,
        allocator,
        database,
        .{},
    ) catch {
        std.debug.print("ERROR: Invalid JSON\n", .{});
        return;
    };
    defer parsed.deinit();

    const root = parsed.value;
    if (root != .object) return;

    const banks = root.object.get("banks") orelse return;
    if (banks != .array) return;

    std.debug.print(
        "GLOBAL BANK APY DATABASE + USD RETURN\n=====================================\nBanks found: {d}\n",
        .{banks.array.items.len},
    );

    for (banks.array.items) |bank| {
        if (bank != .object) continue;

        const name = bank.object.get("bank_name") orelse continue;
        const country = bank.object.get("country") orelse continue;
        if (name != .string or country != .string) continue;

        std.debug.print("\nBANK: {s}\nCOUNTRY: {s}\n", .{
            name.string,
            country.string,
        });

        const products = bank.object.get("products") orelse continue;
        if (products != .array) continue;

        for (products.array.items) |product| {
            if (product != .object) continue;

            const product_name = product.object.get("product_name") orelse continue;
            if (product_name != .string) continue;

            std.debug.print("\nPRODUCT: {s}\n", .{product_name.string});

            const rate = product.object.get("effective_apy") orelse
                product.object.get("interest_rate") orelse
                .null;

            switch (rate) {
                .integer => |v| std.debug.print("APY: {d}%\n", .{v}),
                .float => |v| std.debug.print("APY: {d:.2}%\n", .{v}),
                else => std.debug.print("APY: UNKNOWN\nUSD return: NOT CALCULATED\n", .{}),
            }
        }
    }
}
