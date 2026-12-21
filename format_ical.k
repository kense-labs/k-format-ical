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

inline fn read_calendar(src: const u8[:], out: CalEvent&) -> i64 {
    var in_ev = false;
    var closed = false;
    var uid_s: i64 = -1;
    var uid_e: i64 = -1;
    var sum_s: i64 = -1;
    var sum_e: i64 = -1;
    var dtstart: i64 = 0;
    var dtend: i64 = 0;

    let n = src.len;
    var pos: i64 = 0;
    while pos < n {
        var eol = format_ical_core::find_byte(src, pos, n, 10);
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if eol < 0 {
            eol = n;
        }
        if eol > pos && src[eol - 1] == 13 {
            eol -= 1;
        }
        let line_len = eol - pos;
        if line_len > 0 {
            let line = src[pos..eol];
            if line_len == 12 && line == "BEGIN:VEVENT" {
                in_ev = true;
            } else if line_len == 10 && line == "END:VEVENT" && in_ev {
                closed = true;
                break;
            } else if in_ev {
                let col = format_ical_core::find_byte(src, pos, eol, 58);
                if col > pos {
                    let k = src[pos..col];
                    let v = src[col + 1..eol];
                    if k == "UID" && v.len > 0 && v.len <= 47 {
                        uid_s = col + 1;
                        uid_e = eol;
                    } else if k == "SUMMARY" && v.len <= 63 {
                        sum_s = col + 1;
                        sum_e = eol;
                    } else if k == "DTSTART" {
                        let t, ok_t = format_ical_core::parse_ts(v);
                        if !ok_t { return 2; }
                        dtstart = t;
                    } else if k == "DTEND" {
                        let t, ok_t = format_ical_core::parse_ts(v);
                        if !ok_t { return 2; }
                        dtend = t;
                    }
                }
            }
        }
        pos = next_pos;
    }
    if !closed {
        return 1;
    }
    if uid_s < 0 || dtstart == 0 || dtend == 0 {
        return 2;
    }
    if dtend < dtstart {
        return 3;
    }
    out.uid = src[uid_s..uid_e];
    if sum_s >= 0 {
        out.summary = src[sum_s..sum_e];
    } else {
        out.summary = "";
    }
    out.dtstart = dtstart;
    out.dtend = dtend;
    out.valid = true;
    return 0;
}

inline fn write_event(ev: CalEvent, out: u8[..255]&) -> i64 {
    if ev.uid.len == 0 || ev.dtstart <= 0 || ev.dtend <= 0 {
        out = "";
        return 2;
    }
    if ev.dtend < ev.dtstart {
        out = "";
        return 3;
    }
    var s = str("BEGIN:VEVENT\r\nUID:");
    s.append(ev.uid[..]);
    s.append("\r\nDTSTART:");
    format_ical_core::append_i64(s, ev.dtstart);
    s.append("\r\nDTEND:");
    format_ical_core::append_i64(s, ev.dtend);
    s.append("\r\n");
    if ev.summary.len > 0 {
        s.append("SUMMARY:");
        s.append(ev.summary[..]);
        s.append("\r\n");
    }
    s.append("END:VEVENT\r\n");
    if s.len > 255 {
        out = "";
        return 2;
    }
    out = s[..];
    return 0;
}

inline fn count_events(src: const u8[:]) -> i64 {
    var count: i64 = 0;
    var in_ev = false;
    let n = src.len;
    var pos: i64 = 0;
    while pos < n {
        var eol = format_ical_core::find_byte(src, pos, n, 10);
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if eol < 0 {
            eol = n;
        }
        if eol > pos && src[eol - 1] == 13 {
            eol -= 1;
        }
        let line = src[pos..eol];
        if line == "BEGIN:VEVENT" {
            in_ev = true;
        } else if line == "END:VEVENT" && in_ev {
            count += 1;
            in_ev = false;
        }
        pos = next_pos;
    }
    return count;
}

inline fn events_overlap(a: CalEvent, b: CalEvent) -> bool {
    if !a.valid || !b.valid {
        return false;
    }
    return a.dtstart < b.dtend && b.dtstart < a.dtend;
}
