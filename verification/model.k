import std;
import mem_arena from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for prefix in 9 { for align in [0, 1, 2, 3, 4, 8] { for n in 10 {
        var a = mem_arena::Arena { .. }; assert(mem_arena::init(a, 8, 1)); var first = mem_arena::Region { .. };
        if prefix > 0 { assert(mem_arena::alloc_region(a, prefix, 1, first) == 0); }
        var next = mem_arena::Region { size: 99, .. };
        var start = prefix;
        if align > 0 { while start % align != 0 { start += 1; } }
        let want = n > 0 && align != 0 && align != 3 && start + n <= 8;
        let got = mem_arena::alloc_region(a, n, align, next) == 0;
        var post = next.size == 99 && a.used == prefix && a.peak == prefix;
        if got {
            post = next.offset == start && a.used == start + n && a.peak == a.used;
            let rc = mem_arena::release(a, next); let again = mem_arena::release(a, next);
            post = post && rc == 0 && again == 3 && a.used == prefix;
        }
        law(k, want, got, post); k += 1;
    } } }
}
