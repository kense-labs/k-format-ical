namespace format_ical;

import std;
import .internal.format_ical_core;

struct CalEvent {
    uid:     u8[..47] = "",
    summary: u8[..63] = "",
    dtstart: i64      = 0,
    dtend:   i64      = 0,
    valid:   bool     = false,
}

inline fn ical_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unclosed_vevent"; }
    if rc == 2 { return "missing_uid_or_dates"; }
    return "inverted_time_range";
}

fn read_calendar(src: const u8[:], out: CalEvent&) -> i64 {
    var next = CalEvent { .. };
    var in_ev = false;
    var closed = false;
    for raw in split(src, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = line[..line.len - 1];
        }
        if line == "BEGIN:VEVENT" {
            in_ev = true;
            continue;
        }
        if line == "END:VEVENT" && in_ev {
            closed = true;
            break;
        }
        if !in_ev {
            continue;
        }
        let k, v, ok = split_once(line, ':');
        if !ok {
            continue;
        }
        if k == "UID" && v.len > 0 && v.len <= 47 {
            next.uid = v;
        } else if k == "SUMMARY" && v.len <= 63 {
            next.summary = v;
        } else if k == "DTSTART" {
            let t, ok_t = format_ical_core::parse_ts(v);
            if !ok_t { return 2; }
            next.dtstart = t;
        } else if k == "DTEND" {
            let t, ok_t = format_ical_core::parse_ts(v);
            if !ok_t { return 2; }
            next.dtend = t;
        }
    }
    if !closed {
        return 1;
    }
    if next.uid.len == 0 || next.dtstart == 0 || next.dtend == 0 {
        return 2;
    }
    if next.dtend < next.dtstart {
        return 3;
    }
    next.valid = true;
    out = next;
    return 0;
}
