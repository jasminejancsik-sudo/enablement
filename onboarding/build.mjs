// Usage: node build.mjs cohorts/2027-01.json
// Resolves curriculum.json against a cohort config and writes dist/<id>/:
//   schedule.json, hub.html, ics/<role>-<segment>.ics
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const cohortPath = process.argv[2] ?? 'cohorts/2027-01.json';
const cohort = JSON.parse(readFileSync(join(here, cohortPath), 'utf8'));
const cur = JSON.parse(readFileSync(join(here, 'curriculum.json'), 'utf8'));
const tz = cur.baseTimezone;

const pad = n => String(n).padStart(2, '0');
const ymd = d => `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}`;

// Working-day n (1-based) from startDate, skipping weekends and skipDates.
function workingDays(start, skip, count) {
  const out = [];
  const d = new Date(start + 'T00:00:00Z');
  while (out.length < count) {
    const dow = d.getUTCDay();
    if (dow !== 0 && dow !== 6 && !skip.includes(ymd(d))) out.push(ymd(d));
    d.setUTCDate(d.getUTCDate() + 1);
  }
  return out;
}

function tzOffset(ts, zone) {
  const p = Object.fromEntries(new Intl.DateTimeFormat('en-US', {
    timeZone: zone, hourCycle: 'h23', year: 'numeric', month: '2-digit', day: '2-digit',
    hour: '2-digit', minute: '2-digit', second: '2-digit'
  }).formatToParts(new Date(ts)).map(x => [x.type, x.value]));
  return Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute, p.second) - Math.floor(ts / 1000) * 1000;
}
function zonedToUtc(date, time, zone) {
  const [y, m, d] = date.split('-').map(Number);
  const [hh, mm] = time.split(':').map(Number);
  const guess = Date.UTC(y, m - 1, d, hh, mm);
  let utc = guess - tzOffset(guess, zone);
  utc = guess - tzOffset(utc, zone);
  return utc;
}

const maxDay = Math.max(...cur.sessions.map(s => s.day));
const days = workingDays(cohort.startDate, cohort.skipDates ?? [], maxDay);

const sessions = cur.sessions.map(s => {
  const date = days[s.day - 1];
  const start = zonedToUtc(date, s.time, tz);
  return { ...s, date, startUtc: new Date(start).toISOString(), endUtc: new Date(start + s.mins * 60000).toISOString() };
}).sort((a, b) => a.startUtc.localeCompare(b.startUtc));

const data = {
  cohort: { id: cohort.id, label: cohort.label, startDate: cohort.startDate, slackChannel: cohort.slackChannel, enablementContact: cohort.enablementContact, roles: cohort.roles, segments: cohort.segments },
  baseTimezone: tz, formats: cur.formats, days, sessions, milestones: cur.milestones, preStart: cur.preStart
};

const out = join(here, 'dist', cohort.id);
mkdirSync(join(out, 'ics'), { recursive: true });
writeFileSync(join(out, 'schedule.json'), JSON.stringify(data, null, 2));

// Hub: single HTML file with the schedule inlined.
const tpl = readFileSync(join(here, 'hub.template.html'), 'utf8');
writeFileSync(join(out, 'hub.html'), tpl.replace('/*__DATA__*/null', JSON.stringify(data).replace(/</g, '\\u003c')));

// ICS per role x segment.
const stamp = d => new Date(d).toISOString().replace(/[-:]/g, '').replace(/\.\d{3}/, '');
const esc = t => String(t).replace(/\\/g, '\\\\').replace(/;/g, '\\;').replace(/,/g, '\\,').replace(/\n/g, '\\n');
const visible = (s, role, seg) => (s.roles.includes('all') || s.roles.includes(role)) && (s.segments.includes('all') || s.segments.includes(seg));
let count = 0;
for (const role of cohort.roles) for (const seg of cohort.segments) {
  const lines = ['BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//NORAM Enablement//Onboarding//EN', `X-WR-CALNAME:${esc(`${cohort.label} (${role}, ${seg})`)}`];
  for (const s of sessions.filter(s => visible(s, role, seg))) {
    lines.push('BEGIN:VEVENT', `UID:${cohort.id}-${s.id}@noram-enablement`, `DTSTAMP:${stamp(s.startUtc)}`, `DTSTART:${stamp(s.startUtc)}`, `DTEND:${stamp(s.endUtc)}`,
      `SUMMARY:${esc(s.title)}`, `LOCATION:${esc(s.where)}`, `DESCRIPTION:${esc([s.summary, s.prep && `Prep: ${s.prep}`, `Run by: ${s.owner}`].filter(Boolean).join('\n'))}`, 'END:VEVENT');
  }
  lines.push('END:VCALENDAR');
  writeFileSync(join(out, 'ics', `${role}-${seg}.ics`), lines.join('\r\n') + '\r\n');
  count++;
}
console.log(`${cohort.label}: ${sessions.length} sessions over ${days.length} days (${days[0]} to ${days.at(-1)}), ${count} calendars -> ${out}`);
