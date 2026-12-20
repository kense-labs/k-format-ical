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
}
