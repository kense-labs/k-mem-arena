namespace mem_arena;
import std;
struct Region { owner: i64 = 0, epoch: i64 = 0, slot: i64 = 0, offset: i64 = 0, size: i64 = 0 }
struct Arena {
    data:  u8[4096]   = [0; 4096], owner: i64 = 0, cap: i64 = 0, used: i64 = 0, peak: i64 = 0, epoch: i64 = 0, count: i64 = 0,
    stack: Region[64] = [Region { .. }; 64],
}
inline fn init(a: Arena&, capacity: i64, owner: i64) -> bool {
    if capacity < 1 || capacity > 4096 || owner <= 0 || a.owner != 0 { return false; }
    a = Arena { owner: owner, cap: capacity, .. }; return true;
}
inline fn arena_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid size or alignment"; } if rc == 2 { return "exhausted"; } return "invalid or non-top region";
}
inline fn alloc_region(a: Arena&, n: i64, align: i64, out: Region&) -> i64 {
    if n <= 0 || align < 1 || align > 4096 || (align & (align - 1)) != 0 { return 1; }
    if a.count < 0 || a.count >= 64 || a.epoch == 9223372036854775807 || a.cap > 4096 || a.used < 0 || a.used > a.cap { return 2; }
    let start = (a.used + align - 1) & ~(align - 1);
    if n > a.cap - start { return 2; }
    a.epoch += 1;
    let cnt = a.count;
    out = Region { a.owner, a.epoch, cnt, start, n };
    a.stack[cnt] = out; a.count = cnt + 1; a.used = start + n; a.peak = max(a.peak, a.used); return 0;
}
inline fn valid(a: const Arena&, r: Region) -> bool {
    if r.owner != a.owner || r.slot < 0 || r.slot >= a.count || r.slot >= 64 { return false; }
    let active = a.stack[r.slot];
    return r.epoch == active.epoch && r.offset == active.offset && r.size == active.size;
}
inline fn write(a: Arena&, r: Region, bytes: const u8[:]) -> bool {
    if !valid(a, r) || bytes.len != r.size || r.offset < 0 || r.offset + bytes.len > 4096 { return false; }
    let dst = a.data[r.offset..r.offset + bytes.len];
    for i in bytes.len { dst[i] = bytes[i]; } return true;
}
inline fn read(a: const Arena&, r: Region, out: u8[>..]&) -> bool {
    if !valid(a, r) || r.offset < 0 || r.size < 0 || r.offset + r.size > 4096 { return false; }
    out.append(a.data[r.offset..r.offset + r.size]); return true;
}
inline fn release(a: Arena&, r: Region) -> i64 {
    if !valid(a, r) || r.slot != a.count - 1 || r.offset < 0 || a.used < r.offset || a.used > 4096 { return 3; }
    let clr = a.data[r.offset..a.used];
    for i in clr.len { clr[i] = 0; }
    let nc = a.count - 1; a.count = nc; a.used = 0;
    if nc > 0 && nc <= 64 { let prior = a.stack[nc - 1]; a.used = prior.offset + prior.size; }
    return 0;
}
