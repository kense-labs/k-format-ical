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

    // Write event round-trip
    assert(format_ical::read_calendar(ics, ev) == 0);
    var buf: u8[..255] = "";
    assert(format_ical::write_event(ev, buf) == 0);
    var rt = format_ical::CalEvent { .. };
    assert(format_ical::read_calendar(buf[..], rt) == 0 && rt.uid[..] == "e1" && rt.summary[..] == "Sync");

    // Count events & overlap
    let multi = "BEGIN:VEVENT\nUID:a\nEND:VEVENT\nBEGIN:VEVENT\nUID:b\nEND:VEVENT";
    assert(format_ical::count_events(multi) == 2);
    let ev_b = format_ical::CalEvent { uid: "b", summary: "", dtstart: 20261220093000, dtend: 20261220110000, valid: true };
    let ev_c = format_ical::CalEvent { uid: "c", summary: "", dtstart: 20261220110000, dtend: 20261220120000, valid: true };
    assert(format_ical::events_overlap(ev, ev_b));
    assert(!format_ical::events_overlap(ev, ev_c));

    print("E2E OK");
}
