namespace net_mdns_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn has_suffix(s: const u8[:], suf: const u8[:]) -> bool {
    if s.len < suf.len { return false; }
    let off = s.len - suf.len;
    for i in suf.len {
        var a = _k_at(s[..], off + i);
        var b = suf[i];
        if a >= 65 && a <= 90 { a += 32; }
        if b >= 65 && b <= 90 { b += 32; }
        if a != b { return false; }
    }
    return true;
}

inline fn valid_service_type(svc: const u8[:]) -> bool {
    if svc.len < 13 { return false; }
    if svc[0] != 95 { return false; } // '_'
    if !has_suffix(svc, "._tcp.local") && !has_suffix(svc, "._udp.local") {
        return false;
    }
    return true;
}

inline fn parse_i64(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 100000000 { return -1; }
    }
    return v;
}

inline fn find_char(s: const u8[:], ch: u8, from: i64) -> i64 {
    for i in from..s.len {
        if _k_at(s[..], i) == ch { return i; }
    }
    return -1;
}
