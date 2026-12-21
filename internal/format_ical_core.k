namespace format_ical_core;

import std;

inline fn find_byte(s: const u8[:], start: i64, end: i64, target: u8) -> i64 {
    var i = start;
    while i < end {
        if s[i] == target {
            return i;
        }
        i += 1;
    }
    return -1;
}

inline fn append_i64(s: str&, v: i64) {
    if v == 0 {
        s.append("0");
        return;
    }
    var buf: u8[24] = [0; 24];
    var n: i64 = 0;
    var x = v;
    if x < 0 {
        s.append("-");
        x = -x;
    }
    while x > 0 {
        buf[n] = (48 + (x % 10)) as u8;
        x = x / 10;
        n += 1;
    }
    var i = n - 1;
    while i >= 0 {
        s.push(buf[i]);
        i -= 1;
    }
}

inline fn parse_ts(s: const u8[:]) -> i64, bool {
    if s.len == 0 || s.len > 16 {
        return 0, false;
    }
    var acc:    i64 = 0;
    var digits: i64 = 0;
    for i in s.len {
        let b = s[i];
        if b == 84 || b == 90 {
            continue; // skip 'T' and 'Z'
        }
        if b < 48 || b > 57 {
            return 0, false;
        }
        acc = acc * 10 + (b as i64 - 48);
        digits += 1;
    }
    return acc, digits >= 8;
}
