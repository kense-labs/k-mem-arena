namespace mem_arena;
import std;
struct Region { owner: i64 = 0, epoch: i64 = 0, slot: i64 = 0, offset: i64 = 0, size: i64 = 0 }
struct Arena {
    data:  u8[4096]   = [0; 4096], owner: i64 = 0, cap: i64 = 0, used: i64 = 0, peak: i64 = 0, epoch: i64 = 0, count: i64 = 0,
    stack: Region[64] = [Region { .. }; 64],
}
fn init(a: Arena&, capacity: i64, owner: i64) -> bool {
    if capacity < 1 || capacity > 4096 || owner <= 0 || a.owner != 0 { return false; }
    a = Arena { owner: owner, cap: capacity, .. }; return true;
}
fn arena_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid size or alignment"; } if rc == 2 { return "exhausted"; } return "invalid or non-top region";
}
fn alloc_region(a: Arena&, n: i64, align: i64, out: Region&) -> i64 {
    if n <= 0 || align < 1 || align > 4096 || (align & (align - 1)) != 0 { return 1; }
    if a.count >= 64 || a.epoch == 9223372036854775807 || a.cap > 4096 || a.used < 0 || a.used > a.cap { return 2; }
    let start = ((a.used + align - 1) / align) * align;
    if n > a.cap - start { return 2; }
    a.epoch += 1;
    out = Region { a.owner, a.epoch, a.count, start, n };
    a.stack[a.count] = out; a.count += 1; a.used = start + n; a.peak = max(a.peak, a.used); return 0;
}
fn valid(a: const Arena&, r: Region) -> bool {
    if r.owner != a.owner || r.slot < 0 || r.slot >= a.count || r.slot >= 64 { return false; }
    let active = a.stack[r.slot];
    return r.epoch == active.epoch && r.offset == active.offset && r.size == active.size;
}
fn write(a: Arena&, r: Region, bytes: const u8[:]) -> bool {
    if !valid(a, r) || bytes.len != r.size { return false; }
    for i in bytes.len { a.data[r.offset + i] = bytes[i]; } return true;
}
fn read(a: const Arena&, r: Region, out: u8[>..]&) -> bool {
    if !valid(a, r) { return false; } out.append(a.data[r.offset..r.offset + r.size]); return true;
}
fn release(a: Arena&, r: Region) -> i64 {
    if !valid(a, r) || r.slot != a.count - 1 { return 3; }
    for i in r.offset..a.used { a.data[i] = 0; }
    a.count -= 1; a.used = 0;
    if a.count > 0 { let prior = a.stack[a.count - 1]; a.used = prior.offset + prior.size; }
    return 0;
}
