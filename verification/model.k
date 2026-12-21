import std;
import format_ical from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for closed in 2 {
        for has_uid in 2 {
            for t_start in 2 {
                for t_end in 3 {
                    var s = str("BEGIN:VEVENT\n");
                    if has_uid == 1 { s.append("UID:u1\n"); }
                    s.append(if t_start == 0 { "DTSTART:20260101T100000Z\n" } else { "DTSTART:20260101T120000Z\n" });
                    s.append(if t_end == 0 { "DTEND:20260101T090000Z\n" } else if t_end == 1 { "DTEND:20260101T120000Z\n" } else { "DTEND:20260101T150000Z\n" });
                    if closed == 1 { s.append("END:VEVENT"); }
                    let expected = closed == 1 && has_uid == 1 && t_end >= 1;
                    var ev = format_ical::CalEvent { .. };
                    let rc = format_ical::read_calendar(s[..], ev);
                    let actual = rc == 0;
                    let post = if expected { ev.valid && ev.dtend >= ev.dtstart } else { !ev.valid && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }

    let e1 = format_ical::CalEvent { uid: "e1", summary: "Meet", dtstart: 20260101100000, dtend: 20260101110000, valid: true };
    let e2 = format_ical::CalEvent { uid: "e2", summary: "", dtstart: 20260101103000, dtend: 20260101120000, valid: true };
    var buf: u8[..255] = "";
    let rcw = format_ical::write_event(e1, buf);
    var rt = format_ical::CalEvent { .. };
    let rcr = format_ical::read_calendar(buf[..], rt);
    law(idx, true, rcw == 0 && rcr == 0, rt.uid[..] == "e1" && rt.summary[..] == "Meet");
    idx += 1;

    let cnt = format_ical::count_events("BEGIN:VEVENT\nEND:VEVENT\nBEGIN:VEVENT\nEND:VEVENT");
    law(idx, true, format_ical::events_overlap(e1, e2), cnt == 2);
}
