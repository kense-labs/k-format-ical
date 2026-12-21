namespace format_ical_core;

import std;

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
