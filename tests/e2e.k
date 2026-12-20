import std;
import format_ical from "..";

fn main() {
    var ev = format_ical::CalEvent { .. };
    let ics = "BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:e1\nDTSTART:20261220T090000Z\nDTEND:20261220T100000Z\nSUMMARY:Sync\nEND:VEVENT\nEND:VCALENDAR";
    assert(format_ical::read_calendar(ics, ev) == 0 && ev.valid && ev.uid[..] == "e1" && ev.summary[..] == "Sync");

    let inv = "BEGIN:VEVENT\nUID:e2\nDTSTART:20261220T120000Z\nDTEND:20261220T100000Z\nEND:VEVENT";
    let rc_i = format_ical::read_calendar(inv, ev);
    assert(rc_i == 3 && format_ical::ical_diagnostic(rc_i) == "inverted_time_range");

    // CRLF, non-colon line, unclosed VEVENT, missing fields, invalid timestamps
    assert(format_ical::read_calendar("BEGIN:VEVENT\r\nnocolon\r\nUID:e3\r\nDTSTART:20261220\r\nDTEND:20261221\r\nEND:VEVENT\r\n", ev) == 0);
    assert(format_ical::read_calendar("BEGIN:VEVENT\nUID:e4", ev) == 1);
    assert(format_ical::read_calendar("BEGIN:VEVENT\nEND:VEVENT", ev) == 2);
    assert(format_ical::read_calendar("BEGIN:VEVENT\nDTSTART:\nEND:VEVENT", ev) == 2);
    assert(format_ical::read_calendar("BEGIN:VEVENT\nDTSTART:2026ab01\nEND:VEVENT", ev) == 2);
    print("E2E OK");
}
