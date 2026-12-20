import std;
import format_ical from "..";

fn main() {
    var ev = format_ical::CalEvent { .. };
    let ics = "BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:e1\nDTSTART:20261220T090000Z\nDTEND:20261220T100000Z\nSUMMARY:Sync\nEND:VEVENT\nEND:VCALENDAR";
    assert(format_ical::read_calendar(ics, ev) == 0 && ev.valid && ev.uid[..] == "e1" && ev.summary[..] == "Sync");

    let inv = "BEGIN:VEVENT\nUID:e2\nDTSTART:20261220T120000Z\nDTEND:20261220T100000Z\nEND:VEVENT";
    let rc_i = format_ical::read_calendar(inv, ev);
    assert(rc_i == 3 && format_ical::ical_diagnostic(rc_i) == "inverted_time_range");
    print("E2E OK");
}
