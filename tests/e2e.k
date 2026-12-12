import std;
import mem_arena from "..";
fn main() {
    var arena = mem_arena::Arena { .. }; assert(mem_arena::init(arena, 16, 1));
    var first = mem_arena::Region { .. }; var second = mem_arena::Region { .. };
    assert(mem_arena::alloc_region(arena, 0, 1, first) == 1);
    assert(mem_arena::alloc_region(arena, 3, 1, first) == 0 && mem_arena::write(arena, first, "abc"));
    assert(mem_arena::alloc_region(arena, 8, 8, second) == 0 && second.offset == 8 && arena.peak == 16);
    assert(mem_arena::write(arena, second, "abcdefgh"));
    assert(mem_arena::alloc_region(arena, 1, 1, first) == 2 && first.size == 3);
    assert(mem_arena::release(arena, first) == 3);
    assert(mem_arena::release(arena, second) == 0 && arena.used == 3);
    assert(mem_arena::arena_diagnostic(mem_arena::release(arena, second)) == "invalid or non-top region");
    var bytes = str(""); assert(mem_arena::read(arena, first, bytes) && bytes[..] == "abc");
    var other = mem_arena::Arena { .. }; assert(mem_arena::init(other, 16, 2));
    var live = mem_arena::Region { .. }; assert(mem_arena::alloc_region(other, 3, 1, live) == 0);
    assert(!mem_arena::write(other, first, "bad"));
    assert(mem_arena::release(arena, first) == 0 && arena.used == 0 && arena.peak == 16);
    assert(mem_arena::alloc_region(arena, 3, 1, live) == 0 && !mem_arena::write(arena, first, "bad"));
    bytes.clear(); assert(mem_arena::read(arena, live, bytes) && bytes[..] == "\0\0\0");
    assert(mem_arena::release(arena, live) == 0);
    print("E2E OK");
}
