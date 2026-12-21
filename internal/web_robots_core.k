namespace web_robots_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn starts_with(s: const u8[:], p: const u8[:]) -> bool {
    if p.len > s.len { return false; }
    for i in p.len { if s[i] != p[i] { return false; } }
    return true;
}

inline fn lower_eq(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for i in a.len {
        var x = a[i]; var y = b[i];
        if x >= 65 && x <= 90 { x += 32; }
        if y >= 65 && y <= 90 { y += 32; }
        if x != y { return false; }
    }
    return true;
}

inline fn trim(s: const u8[:]) -> const u8[:] {
    var l: i64 = 0; var r = s.len;
    while l < r && (s[l] == 32 || s[l] == 9 || s[l] == 13) { l += 1; }
    while r > l && r > 0 && r <= s.len && (s[r - 1] == 32 || s[r - 1] == 9 || s[r - 1] == 13) { r -= 1; }
    return _k_sub(s[..], l, r);
}
