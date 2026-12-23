#!/usr/bin/env bash
# Creates ./noram-passport with the January 2027 schedule, a roster importer and the Checkout.com-branded passport page.
# Usage:  bash passport-scaffold.sh [target-dir]      Needs Node 18+ to run the project (not to create it).
set -euo pipefail
target="${1:-noram-passport}"
if [ -e "$target" ]; then echo "Refusing to overwrite existing '$target'. Pass another directory name." >&2; exit 1; fi
mkdir -p "$target"; cd "$target"
write() { mkdir -p "$(dirname "$1")"; cat > "$1"; }
write '.gitignore' <<'EOF_PASSPORT_1'
node_modules/
dist/
# Real roster data is personal data. Never commit it.
data/cohorts/*/roster.json
data/cohorts/*/needs-decision.json
*.real.csv
EOF_PASSPORT_1
write 'README.md' <<'EOF_PASSPORT_2'
# NORAM onboarding passport (shell)

A starting point for the new-hire passport: the real January 2027 schedule, a roster importer, and a passport page with Learner, Manager and Enablement views.

## Run it
    npm run demo          # imports the made-up sample roster and builds the page
    npm run serve         # preview at http://127.0.0.1:8080 (local only)

Node 18 or newer. No dependencies.

## Load a roster
    npm run import -- path/to/roster.csv --cohort 2027-01
Columns (header names are case-insensitive): first name, last name, work email, job title, department, area, start date, country, location, manager.
- Matches on work email: new rows are added, changed rows are updated in place.
- Role comes from `data/role-map.json`, segment from the area column, coast from the state or province in `location` ("City, ST") via `data/coast-map.json`.
- Anything it cannot work out is listed in `data/cohorts/<id>/needs-decision.json` and printed. Nothing is guessed.
- It never sends email and never touches calendars.

## Before real hires go in
- Real rosters are personal data. They are gitignored, and the build only embeds a roster when the cohort file says `"dummy": true`.
- The view switch in the page is a layout preview, not a login. Host it behind company sign-in before using real data.
- Branding: colours, fonts, shapes, status words and the logo follow the Checkout master-brand design system and its accessibility rules. The full guidelines are on brand.checkout.com (sign-in needed). Check `web/hub.template.html` against them before a wider launch.

## Where things come from
- `data/schedule.json`: January 2027 sheet plus the East Coast E-Learnings, West Coast E-Learnings and NORAM Enablement calendars. West e-learning runs the afternoon before East on purpose, so West hires finish it before the live session.
- Course links are not stored. Add them when you are ready.
- Open issues are listed in the schedule file (MLK Day, missing Meet links, UK/EEA fraud course).
EOF_PASSPORT_2
write 'data/coast-map.json' <<'EOF_PASSPORT_3'
{
  "_note": "Coast comes from the state or province in the hire's location ('City, ST'). Central and Mountain are NOT decided: they go to needs-decision.json until you say which coast they follow. Move a code into 'east' or 'west' to settle it.",
  "east": ["ME","NH","VT","MA","RI","CT","NY","NJ","PA","DE","MD","DC","VA","WV","NC","SC","GA","FL","OH","MI","IN","KY","ON","QC","NS","NB","NL","PE"],
  "west": ["WA","OR","CA","NV","BC"],
  "undecided": ["AL","AR","AZ","CO","IA","ID","IL","KS","LA","MN","MO","MS","MT","ND","NE","NM","OK","SD","TN","TX","UT","WI","WY","AB","SK","MB"]
}
EOF_PASSPORT_3
write 'data/cohorts/2027-01.json' <<'EOF_PASSPORT_4'
{
  "id": "2027-01",
  "label": "January 2027 cohort",
  "startDate": "2027-01-06",
  "dummy": true,
  "_note": "dummy: true means the build may embed the roster in the page. Set it to false for real hires. Real rosters need a hosted, signed-in page, not an embedded one.",
  "holidays": { "US": ["2027-01-18"], "CA": [] },
  "contact": "Enablement lead, by Slack DM"
}
EOF_PASSPORT_4
write 'data/role-map.json' <<'EOF_PASSPORT_5'
{
  "_note": "First match wins. Patterns are case-insensitive regular expressions tested against the job title. Anything unmatched goes to needs-decision.json.",
  "rules": [
    { "pattern": "technical account manager|\\bTAM\\b", "role": "TAM" },
    { "pattern": "solutions? engineer|implementation engineer|\\bSE\\b|\\bIE\\b", "role": "SE" },
    { "pattern": "account manager|\\bAM\\b", "role": "AM" },
    { "pattern": "account executive|\\bAE\\b", "role": "AE" },
    { "pattern": "business development|\\bBDR\\b|\\bSDR\\b", "role": "BDR" }
  ]
}
EOF_PASSPORT_5
write 'data/sample/roster.sample.csv' <<'EOF_PASSPORT_6'
first name,last name,work email,job title,department,area,start date,country,location,manager
Avery,Test,avery.test@example.com,Business Development Representative,Commercial,Mid-Market,2027-01-06,US,"Austin, TX",Morgan Sample
Blake,Test,blake.test@example.com,Account Executive,Commercial,Enterprise,2027-01-06,US,"New York, NY",Morgan Sample
Casey,Test,casey.test@example.com,Account Manager,Commercial,Enterprise,2027-01-06,US,"San Francisco, CA",Riley Sample
Drew,Test,drew.test@example.com,Technical Account Manager,Commercial,Mid-Market,2027-01-06,CA,"Toronto, ON",Riley Sample
Emery,Test,emery.test@example.com,Solutions Engineer,Commercial,Enterprise,2027-01-06,US,"Seattle, WA",Riley Sample
Finley,Test,finley.test@example.com,Revenue Operations Analyst,Commercial,Enterprise,2027-01-06,US,"Boston, MA",Morgan Sample
Gray,Test,not-an-email,Account Executive,Commercial,Mid-Market,2027-01-06,US,"Chicago, IL",Morgan Sample
EOF_PASSPORT_6
write 'data/schedule.json' <<'EOF_PASSPORT_7'
{
  "_note": "Derived from the January 2027 onboarding sheet and the East Coast E-Learnings, West Coast E-Learnings and NORAM Enablement calendars. Course links are intentionally not stored here: add them per course in links.json.",
  "baseTimezone": "America/New_York",
  "cohortStart": "2027-01-06",
  "elearning": [
    {
      "id": "w1d1",
      "week": 1,
      "title": "Ways of Working and tool access",
      "courses": [
        {
          "title": "Ways of Working (mandatory training)",
          "roles": [
            "all"
          ]
        }
      ],
      "east": {
        "date": "2027-01-06",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-05",
        "start": "17:00",
        "mins": 180
      }
    },
    {
      "id": "w1d2",
      "week": 1,
      "title": "Ways of Working and Top of Funnel Outreach",
      "courses": [
        {
          "title": "Ways of Working (mandatory training)",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Top of Funnel Outreach and Tools",
          "roles": [
            "BDR",
            "AE"
          ]
        }
      ],
      "east": {
        "date": "2027-01-07",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-06",
        "start": "17:00",
        "mins": 180
      }
    },
    {
      "id": "w1d3",
      "week": 1,
      "title": "Ways of Working, glossary and Top of Funnel Outreach",
      "courses": [
        {
          "title": "Ways of Working (mandatory training)",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Checkout Glossary",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Top of Funnel Outreach and Tools",
          "roles": [
            "BDR",
            "AE"
          ]
        }
      ],
      "east": {
        "date": "2027-01-08",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-07",
        "start": "17:00",
        "mins": 180
      }
    },
    {
      "id": "w2d1",
      "week": 2,
      "title": "Product pre-work: Connect",
      "courses": [
        {
          "title": "Payments Academy Module One – Basic Payment Concepts",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Payments Academy Module Two – Deep Dive on Payment Methods",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Product Foundation Course One – Checkout.com overview",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Product Foundation Course Two – Checkout.com’s product strategy and marketecture",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Product Foundation Course Three – Intro to Connect",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Flow – Remember Me Overview",
          "roles": [
            "all"
          ]
        },
        {
          "title": "First Propose Deck",
          "roles": [
            "all"
          ]
        }
      ],
      "east": {
        "date": "2027-01-11",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-08",
        "start": "17:00",
        "mins": 180
      }
    },
    {
      "id": "w2d2",
      "week": 2,
      "title": "Product pre-work: Move",
      "courses": [
        {
          "title": "Payments Academy Module Three – Merchant Value Proposition",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Payments Academy Module Four – Payments Industry Segments",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Global APM",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Product Foundation Course Four – Intro to Move",
          "roles": [
            "all"
          ]
        },
        {
          "title": "APIs for AM",
          "roles": [
            "AM"
          ]
        }
      ],
      "east": {
        "date": "2027-01-12",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-11",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w2d3",
      "week": 2,
      "title": "Product pre-work: Protect",
      "courses": [
        {
          "title": "Payments Academy Module Five – Key Players in the Payments Flow",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Payments Academy Module Six – Payment Transaction Lifecycle",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Product Foundation Course Five – Intro to Protect",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Fraud Detection Pro",
          "roles": [
            "all"
          ]
        }
      ],
      "east": {
        "date": "2027-01-13",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-12",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w2d4",
      "week": 2,
      "title": "Product pre-work: Boost",
      "courses": [
        {
          "title": "Product Foundation Course Six – Intro to Boost",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Payments Academy Module Seven – Payment Economics",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Payments Academy Module Eight – Competitive Landscape of Payments",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Network Tokens & Real Time Account Updater",
          "roles": [
            "all"
          ]
        }
      ],
      "east": {
        "date": "2027-01-14",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-13",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w2d5",
      "week": 2,
      "title": "Product pre-work: Manage",
      "courses": [
        {
          "title": "Product Foundation Course Seven – Intro to Manage",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Payments Academy Module Nine – Regulations and Compliance in Payments",
          "roles": [
            "all"
          ]
        },
        {
          "title": "Payments Academy Module Ten – Risk in Payments",
          "roles": [
            "all"
          ]
        },
        {
          "title": "IA – Intelligent Acceptance",
          "roles": [
            "all"
          ]
        }
      ],
      "east": {
        "date": "2027-01-15",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-14",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w3d1",
      "week": 3,
      "title": "CKO Revenue Way: role-based learning",
      "courses": [
        {
          "title": "CKO Revenue Way for BDRs and Sales (IC)",
          "roles": [
            "BDR",
            "AE"
          ]
        },
        {
          "title": "CKO Revenue Way for AMs (ICs)",
          "roles": [
            "AM"
          ]
        },
        {
          "title": "CKO Revenue Way for TAMs (ICs)",
          "roles": [
            "TAM"
          ]
        },
        {
          "title": "CKO Revenue Way for SE/IE (ICs)",
          "roles": [
            "SE"
          ]
        },
        {
          "title": "Objection Handling – Course 10 deck",
          "roles": [
            "all"
          ]
        }
      ],
      "east": {
        "date": "2027-01-18",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-15",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w3d2",
      "week": 3,
      "title": "CKO Revenue Way: role-based learning",
      "courses": [
        {
          "title": "CKO Revenue Way for BDRs and Sales (IC)",
          "roles": [
            "BDR",
            "AE"
          ]
        },
        {
          "title": "CKO Revenue Way for AMs (ICs)",
          "roles": [
            "AM"
          ]
        },
        {
          "title": "CKO Revenue Way for TAMs (ICs)",
          "roles": [
            "TAM"
          ]
        },
        {
          "title": "CKO Revenue Way for SE/IE (ICs)",
          "roles": [
            "SE"
          ]
        }
      ],
      "east": {
        "date": "2027-01-19",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-18",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w3d3",
      "week": 3,
      "title": "CKO Revenue Way: role-based learning and Checkout Pricing",
      "courses": [
        {
          "title": "Checkout Pricing",
          "roles": [
            "all"
          ]
        },
        {
          "title": "CKO Revenue Way for BDRs and Sales (IC)",
          "roles": [
            "BDR",
            "AE"
          ]
        },
        {
          "title": "CKO Revenue Way for AMs (ICs)",
          "roles": [
            "AM"
          ]
        },
        {
          "title": "CKO Revenue Way for TAMs (ICs)",
          "roles": [
            "TAM"
          ]
        },
        {
          "title": "CKO Revenue Way for SE/IE (ICs)",
          "roles": [
            "SE"
          ]
        }
      ],
      "east": {
        "date": "2027-01-20",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-19",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w3d4",
      "week": 3,
      "title": "CKO Revenue Way: role-based learning",
      "courses": [
        {
          "title": "CKO Revenue Way for BDRs and Sales (IC)",
          "roles": [
            "BDR",
            "AE"
          ]
        },
        {
          "title": "CKO Revenue Way for AMs (ICs)",
          "roles": [
            "AM"
          ]
        },
        {
          "title": "CKO Revenue Way for TAMs (ICs)",
          "roles": [
            "TAM"
          ]
        },
        {
          "title": "CKO Revenue Way for SE/IE (ICs)",
          "roles": [
            "SE"
          ]
        }
      ],
      "east": {
        "date": "2027-01-21",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-20",
        "start": "16:00",
        "mins": 180
      }
    },
    {
      "id": "w3d5",
      "week": 3,
      "title": "CKO Revenue Way: role-based learning",
      "courses": [
        {
          "title": "CKO Revenue Way for BDRs and Sales (IC)",
          "roles": [
            "BDR",
            "AE"
          ]
        },
        {
          "title": "CKO Revenue Way for AMs (ICs)",
          "roles": [
            "AM"
          ]
        },
        {
          "title": "CKO Revenue Way for TAMs (ICs)",
          "roles": [
            "TAM"
          ]
        },
        {
          "title": "CKO Revenue Way for SE/IE (ICs)",
          "roles": [
            "SE"
          ]
        }
      ],
      "east": {
        "date": "2027-01-22",
        "start": "09:00",
        "mins": 180
      },
      "west": {
        "date": "2027-01-21",
        "start": "16:00",
        "mins": 180
      }
    }
  ],
  "live": [
    {
      "id": "w1d1",
      "week": 1,
      "date": "2027-01-06",
      "start": "13:00",
      "mins": 180,
      "title": "Your Enablement Plan and Passport; Intro to Checkout’s Revenue Organization",
      "join": "meet"
    },
    {
      "id": "w1d2",
      "week": 1,
      "date": "2027-01-07",
      "start": "13:00",
      "mins": 180,
      "title": "Social Branding; Customer and Market; 2027 Strategy and Vision",
      "join": "invite"
    },
    {
      "id": "w1d3",
      "week": 1,
      "date": "2027-01-08",
      "start": "13:00",
      "mins": 180,
      "title": "International Outlook and Acquiring Models; MALPB Charter",
      "join": "meet"
    },
    {
      "id": "w2d1",
      "week": 2,
      "date": "2027-01-11",
      "start": "13:00",
      "mins": 120,
      "title": "Intro to Connect",
      "join": "invite"
    },
    {
      "id": "w2d2",
      "week": 2,
      "date": "2027-01-12",
      "start": "13:00",
      "mins": 120,
      "title": "Intro to Move",
      "join": "invite"
    },
    {
      "id": "w2d3",
      "week": 2,
      "date": "2027-01-13",
      "start": "13:00",
      "mins": 120,
      "title": "Intro to Protect",
      "join": "invite"
    },
    {
      "id": "w2d4",
      "week": 2,
      "date": "2027-01-14",
      "start": "13:00",
      "mins": 120,
      "title": "Intro to Boost",
      "join": "invite"
    },
    {
      "id": "w2d5",
      "week": 2,
      "date": "2027-01-15",
      "start": "13:00",
      "mins": 120,
      "title": "Intro to Manage",
      "join": "invite"
    },
    {
      "id": "w3d1",
      "week": 3,
      "date": "2027-01-18",
      "start": "13:00",
      "mins": 120,
      "title": "Ideal customer profile, verticals and merchant wins",
      "join": "invite"
    },
    {
      "id": "w3d2",
      "week": 3,
      "date": "2027-01-19",
      "start": "13:00",
      "mins": 120,
      "title": "Forecasting and pipeline hygiene",
      "join": "invite"
    },
    {
      "id": "w3d3",
      "week": 3,
      "date": "2027-01-20",
      "start": "13:00",
      "mins": 120,
      "title": "Objection handling, pricing and the Partner team",
      "join": "invite"
    },
    {
      "id": "w3d4",
      "week": 3,
      "date": "2027-01-21",
      "start": "13:00",
      "mins": 120,
      "title": "Merchant qualification, underwriting and compliance",
      "join": "invite"
    },
    {
      "id": "w3d5",
      "week": 3,
      "date": "2027-01-22",
      "start": "13:00",
      "mins": 120,
      "title": "Introduction to certification and RAC plans",
      "join": "invite"
    }
  ],
  "certification": {
    "week": 4,
    "dates": [
      "2027-01-25",
      "2027-01-29"
    ],
    "selfScheduled": true,
    "signOff": [
      "enablement",
      "manager"
    ]
  },
  "roleNotes": {
    "BDR": "Request Salesforce, Apollo and Lusha through the service desk.",
    "AE": "Request Salesforce and Apollo through the service desk.",
    "AM": "Request Salesforce and Looker through the service desk.",
    "TAM": "TODO: tool requests for TAMs are not in the source invites.",
    "SE": "TODO: tool requests for SEs are not in the source invites."
  },
  "openIssues": [
    "Jan 18 is MLK Day (US). Week 3 starts that day. Owner has said it will be moved.",
    "Weeks 2 and 3 live sessions have no Meet link in the source calendar yet.",
    "Fraud Detection Pro is UK/EEA content. Confirm the NORAM version."
  ]
}
EOF_PASSPORT_7
write 'package.json' <<'EOF_PASSPORT_8'
{
  "name": "noram-passport",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "engines": { "node": ">=18" },
  "scripts": {
    "import": "node src/import.mjs",
    "build": "node src/build.mjs",
    "demo": "node src/import.mjs data/sample/roster.sample.csv --cohort 2027-01 && node src/build.mjs 2027-01",
    "serve": "node src/serve.mjs"
  }
}
EOF_PASSPORT_8
write 'src/build.mjs' <<'EOF_PASSPORT_9'
// Usage: node src/build.mjs <cohort-id>
// Resolves data/schedule.json against the cohort and writes dist/<id>/hub.html and schedule.resolved.json.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const id = process.argv[2];
if (!id) { console.error('Usage: node src/build.mjs <cohort-id>'); process.exit(1); }
const read = p => JSON.parse(readFileSync(join(root, p), 'utf8'));
const cohort = read(`data/cohorts/${id}.json`);
const sched = read('data/schedule.json');
const TZ = sched.baseTimezone;

function tzOffset(ts, zone) {
  const p = Object.fromEntries(new Intl.DateTimeFormat('en-US', { timeZone: zone, hourCycle: 'h23', year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', second: '2-digit' }).formatToParts(new Date(ts)).map(x => [x.type, x.value]));
  return Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute, p.second) - Math.floor(ts / 1000) * 1000;
}
function utc(date, time, zone = TZ) {
  const [y, m, d] = date.split('-').map(Number), [h, mi] = time.split(':').map(Number);
  const g = Date.UTC(y, m - 1, d, h, mi); let u = g - tzOffset(g, zone); u = g - tzOffset(u, zone); return u;
}
const span = (date, start, mins) => { const s = utc(date, start); return { date, start: new Date(s).toISOString(), end: new Date(s + mins * 60000).toISOString() }; };

const elearning = sched.elearning.map(e => ({ ...e, east: span(e.east.date, e.east.start, e.east.mins), west: span(e.west.date, e.west.start, e.west.mins) }));
const live = sched.live.map(l => ({ ...l, ...span(l.date, l.start, l.mins) }));

// One stamp per e-learning block and per live session, plus certification and the 30-day plan. Edit freely.
const stamps = [
  ...elearning.map(e => ({ id: `el-${e.id}`, week: e.week, kind: 'e-learning', label: e.title, required: true, source: 'Spark report (weekly)' })),
  ...live.map(l => ({ id: `live-${l.id}`, week: l.week, kind: 'live', label: l.title, required: true, source: 'Meet attendance' })),
  { id: 'cert', week: 4, kind: 'milestone', label: 'Role certification', required: true, source: 'Sign-off by enablement and manager' },
  { id: 'plan', week: 4, kind: 'milestone', label: '30-day plan agreed', required: true, source: 'Sign-off by enablement and manager' },
  { id: 'x-shadow', week: 4, kind: 'extra', label: 'Shadowed a live merchant call', required: false, source: 'Enablement' },
  { id: 'x-buddy', week: 4, kind: 'extra', label: 'Buddy check-in', required: false, source: 'Enablement' }
];

let people = [], progress = {}, decisions = null;
const rp = join(root, 'data/cohorts', id, 'roster.json');
if (existsSync(rp)) {
  if (cohort.dummy) {
    people = JSON.parse(readFileSync(rp, 'utf8'));
    const order = stamps.filter(s => s.required).map(s => s.id);
    people.forEach(p => { const k = [...p.email].reduce((a, c) => a + c.charCodeAt(0), 0) % (order.length - 4) + 3; progress[p.email] = order.slice(0, k); });
    const dp = join(root, 'data/cohorts', id, 'needs-decision.json');
    if (existsSync(dp)) decisions = JSON.parse(readFileSync(dp, 'utf8'));
  } else console.warn('Roster not embedded: cohort is not marked dummy. A real roster needs a signed-in host.');
}

const data = { cohort: { id, label: cohort.label, startDate: cohort.startDate, holidays: cohort.holidays, contact: cohort.contact, dummy: !!cohort.dummy }, schedule: { elearning, live, certification: sched.certification, roleNotes: sched.roleNotes, openIssues: sched.openIssues }, stamps, people, progress, decisions };
const out = join(root, 'dist', id);
mkdirSync(out, { recursive: true });
writeFileSync(join(out, 'schedule.resolved.json'), JSON.stringify(data.schedule, null, 2));
const tpl = readFileSync(join(root, 'web/hub.template.html'), 'utf8');
writeFileSync(join(out, 'hub.html'), tpl.replace('/*__DATA__*/null', JSON.stringify(data).replace(/</g, '\\u003c')));
console.log(`Built ${join(out, 'hub.html')}: ${elearning.length} e-learning blocks, ${live.length} live sessions, ${stamps.length} stamps, ${people.length} people embedded.`);
EOF_PASSPORT_9
write 'src/csv.mjs' <<'EOF_PASSPORT_10'
// Minimal CSV parser: quoted fields, escaped quotes, CRLF. No dependencies.
export function parseCsv(text) {
  const rows = []; let row = [], cur = '', q = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (q) { if (c === '"') { if (text[i + 1] === '"') { cur += '"'; i++; } else q = false; } else cur += c; }
    else if (c === '"') q = true;
    else if (c === ',') { row.push(cur); cur = ''; }
    else if (c === '\n' || c === '\r') { if (c === '\r' && text[i + 1] === '\n') i++; row.push(cur); cur = ''; if (row.some(v => v.trim() !== '')) rows.push(row); row = []; }
    else cur += c;
  }
  if (cur !== '' || row.length) { row.push(cur); if (row.some(v => v.trim() !== '')) rows.push(row); }
  const [head, ...body] = rows;
  const keys = head.map(h => h.trim().toLowerCase().replace(/\s+/g, ' '));
  return body.map(r => Object.fromEntries(keys.map((k, i) => [k, (r[i] ?? '').trim()])));
}
EOF_PASSPORT_10
write 'src/import.mjs' <<'EOF_PASSPORT_11'
// Usage: node src/import.mjs <roster.csv> --cohort 2027-01
// Validates a roster CSV and merges it into data/cohorts/<id>/roster.json, matching on work email.
// It never sends email, never touches calendars, and never changes anything outside data/cohorts/<id>/.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseCsv } from './csv.mjs';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const file = args.find(a => !a.startsWith('--') && a !== args[args.indexOf('--cohort') + 1]);
const cohortId = args[args.indexOf('--cohort') + 1];
if (!file || !cohortId) { console.error('Usage: node src/import.mjs <roster.csv> --cohort <id>'); process.exit(1); }

const cohort = JSON.parse(readFileSync(join(root, 'data/cohorts', `${cohortId}.json`), 'utf8'));
const roleMap = JSON.parse(readFileSync(join(root, 'data/role-map.json'), 'utf8')).rules.map(r => ({ re: new RegExp(r.pattern, 'i'), role: r.role }));
const coastMap = JSON.parse(readFileSync(join(root, 'data/coast-map.json'), 'utf8'));
const SEGMENTS = { enterprise: 'Enterprise', 'mid-market': 'Mid-Market', 'mid market': 'Mid-Market', midmarket: 'Mid-Market' };

const rows = parseCsv(readFileSync(file, 'utf8'));
const dir = join(root, 'data/cohorts', cohortId);
mkdirSync(dir, { recursive: true });
const rosterPath = join(dir, 'roster.json');
const existing = existsSync(rosterPath) ? JSON.parse(readFileSync(rosterPath, 'utf8')) : [];
const byEmail = new Map(existing.map(p => [p.email, p]));

const added = [], updated = [], unchanged = [], errors = [], decisions = [];
const seen = new Set();

rows.forEach((r, i) => {
  const line = i + 2;
  const email = (r['work email'] || r['email'] || '').toLowerCase();
  const name = `${r['first name']} ${r['last name']}`.trim();
  const problems = [];
  for (const f of ['first name', 'last name', 'job title', 'start date', 'location', 'manager']) if (!r[f]) problems.push(`missing ${f}`);
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) problems.push('work email is missing or not an email');
  if (email && seen.has(email)) problems.push('duplicate work email in this file');
  if (r['start date'] && r['start date'] !== cohort.startDate) problems.push(`start date ${r['start date']} is not the cohort start ${cohort.startDate}`);
  if (problems.length) { errors.push({ line, name, problems }); return; }
  seen.add(email);

  const need = [];
  const role = roleMap.find(m => m.re.test(r['job title']))?.role ?? null;
  if (!role) need.push({ field: 'role', why: `no role rule matches job title "${r['job title']}"`, fix: 'add a rule to data/role-map.json' });
  const segment = SEGMENTS[(r['area'] || '').toLowerCase()] ?? null;
  if (!segment) need.push({ field: 'segment', why: `area "${r['area']}" is not Enterprise or Mid-Market`, fix: 'set the area in the CSV' });
  const st = (r['location'].split(',').pop() || '').trim().toUpperCase();
  const coast = coastMap.east.includes(st) ? 'east' : coastMap.west.includes(st) ? 'west' : null;
  if (!coast) need.push({ field: 'coast', why: `location "${r['location']}" (${st || 'no state'}) is not mapped to East or West`, fix: 'move the state in data/coast-map.json' });

  const person = { email, firstName: r['first name'], lastName: r['last name'], jobTitle: r['job title'], department: r['department'], area: r['area'], country: r['country'], location: r['location'], manager: r['manager'], startDate: r['start date'], role, segment, coast, cohort: cohortId };
  if (need.length) decisions.push({ line, name, email, needs: need });
  const prev = byEmail.get(email);
  if (!prev) added.push(person);
  else if (JSON.stringify(prev) !== JSON.stringify(person)) updated.push({ from: prev, to: person });
  else unchanged.push(person);
  byEmail.set(email, person);
});

writeFileSync(rosterPath, JSON.stringify([...byEmail.values()], null, 2) + '\n');
writeFileSync(join(dir, 'needs-decision.json'), JSON.stringify({ errors, decisions }, null, 2) + '\n');

console.log(`\nCohort ${cohort.label} (${cohortId})`);
console.log(`  added ${added.length}, updated ${updated.length}, unchanged ${unchanged.length}`);
console.log(`  rejected rows: ${errors.length}`);
errors.forEach(e => console.log(`    line ${e.line} ${e.name}: ${e.problems.join('; ')}`));
console.log(`  imported but needs a decision: ${decisions.length}`);
decisions.forEach(d => d.needs.forEach(n => console.log(`    line ${d.line} ${d.name}: ${n.why}`)));
console.log(`\nNothing was sent and no calendars were changed. Details: ${join(dir, 'needs-decision.json')}\n`);
EOF_PASSPORT_11
write 'src/serve.mjs' <<'EOF_PASSPORT_12'
// Usage: node src/serve.mjs <cohort-id> [port]   Serves dist/<id>/ on localhost for local preview only.
import { createServer } from 'node:http';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const id = process.argv[2] ?? '2027-01', port = Number(process.argv[3] ?? 8080);
createServer((_, res) => { res.setHeader('content-type', 'text/html; charset=utf-8'); res.end(readFileSync(join(root, 'dist', id, 'hub.html'))); })
  .listen(port, '127.0.0.1', () => console.log(`Preview: http://127.0.0.1:${port}`));
EOF_PASSPORT_12
write 'web/hub.template.html' <<'EOF_PASSPORT_13'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>NORAM onboarding passport</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Roboto+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
/* Checkout.com master brand: values from the Checkout master-brand design system (brand.css) and the Brand and accessibility page.
   Full guidelines live on brand.checkout.com (Frontify, SSO). Check this file against them before a wider launch.
   Layout: single 840px column, off-white page, white 12px cards, mono uppercase headings (written in sentence case, capitalised by CSS). */
:root {
  --bg: #F4F2F2; --surface: #FFFFFF; --ink: #272932; --muted: #5C5B61; --line: #E8E6E6; --line-strong: #D7D3D3;
  --blue: #186AFF;        /* Blue 1: fills, white text on it is 4.6:1 */
  --blue-ink: #0F44A3;    /* deeper blue for blue TEXT on light, where Blue 1 fails AA (brand rule: change only the failing colour) */
  --blue-soft: #CFE5FF;   /* Blue 5 */
  --on-blue: #FFFFFF;
  --ok-bg: #EEFFCC; --ok-text: #224D00; --pending-bg: #FFC8B2; --pending-text: #661D00;
  --mono: 'Roboto Mono', 'SFMono-Regular', Consolas, 'Courier New', monospace;
  --sans: Inter, -apple-system, 'Segoe UI', Helvetica, Arial, sans-serif;
  --cko-module: #186AFF; --cko-symbol: #FFFFFF; --cko-word: #272932;
  color-scheme: light;
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --bg: #181818; --surface: #22242A; --ink: #FFFFFF; --muted: #9CA3AF; --line: #2E3036; --line-strong: #3C3F47;
    --blue-ink: #70B2FF; --blue-soft: #1B2A4A; --ok-bg: #1F2E0A; --ok-text: #D4FF80; --cko-word: #FFFFFF; color-scheme: dark;
  }
}
:root[data-theme="dark"] {
  --bg: #181818; --surface: #22242A; --ink: #FFFFFF; --muted: #9CA3AF; --line: #2E3036; --line-strong: #3C3F47;
  --blue-ink: #70B2FF; --blue-soft: #1B2A4A; --ok-bg: #1F2E0A; --ok-text: #D4FF80; --cko-word: #FFFFFF; color-scheme: dark;
}
* { box-sizing: border-box; }
body { margin: 0; background: var(--bg); color: var(--ink); font: 14px/1.55 var(--sans); }
h1, h2, h3, p { margin: 0; }
h1 { font: 700 21.9px/1.1 var(--mono); letter-spacing: .02em; text-transform: uppercase; }
h2 { font: 700 16px var(--mono); letter-spacing: .02em; text-transform: uppercase; }
a { color: var(--blue-ink); font-weight: 700; text-decoration: none; }
a:hover, a:focus-visible { text-decoration: underline; }
.wrap { max-width: 840px; margin: 0 auto; padding: 20px 16px 64px; display: grid; gap: 16px; }
.top { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; justify-content: space-between; }
.logo svg { height: 28px; width: auto; display: block; }
.title p { color: var(--muted); margin-top: 4px; }
.seg { display: inline-flex; border: 1px solid var(--line-strong); border-radius: 999px; overflow: hidden; background: var(--surface); }
.seg button { font: 700 11px var(--mono); letter-spacing: .08em; text-transform: uppercase; border: 0; background: none; padding: 8px 14px; cursor: pointer; color: var(--muted); }
.seg button[aria-pressed="true"] { background: var(--blue); color: var(--on-blue); }
.banner { background: var(--pending-bg); color: var(--pending-text); border-radius: 8px; padding: 10px 14px; font-size: 13px; }
:root[data-theme="dark"] .banner { background: #3A1F14; color: #FFC8B2; }
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) .banner { background: #3A1F14; color: #FFC8B2; } }
.bar { display: flex; flex-wrap: wrap; gap: 12px; align-items: end; }
.bar label { display: grid; gap: 4px; font: 700 10px var(--mono); letter-spacing: .08em; text-transform: uppercase; color: var(--muted); }
select, input[type="date"] { font: 14px var(--sans); padding: 8px 10px; border: 1px solid var(--line-strong); border-radius: 8px; background: var(--surface); color: var(--ink); min-width: 0; }
button:focus-visible, select:focus-visible, input:focus-visible { outline: 2px solid var(--blue-ink); outline-offset: 2px; }
.pass { background: var(--blue); color: var(--on-blue); border-radius: 12px; padding: 18px 22px; display: grid; gap: 4px; }
.pass .k { font: 700 10px var(--mono); letter-spacing: .08em; text-transform: uppercase; }
.pass .t { font: 700 18px/1.2 var(--mono); letter-spacing: .02em; text-transform: uppercase; }
.tabs { display: flex; gap: 4px; border-bottom: 1px solid var(--line-strong); overflow-x: auto; }
.tabs button { font: 700 11px var(--mono); letter-spacing: .08em; text-transform: uppercase; border: 0; border-bottom: 2px solid transparent; background: none; padding: 10px 14px; color: var(--muted); cursor: pointer; white-space: nowrap; }
.tabs button[aria-selected="true"] { color: var(--ink); border-bottom-color: var(--blue); }
.page { background: var(--surface); border-radius: 12px; padding: 20px 22px; display: grid; gap: 14px; }
.id { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 14px 24px; }
.id div span { display: block; font: 700 10px var(--mono); letter-spacing: .08em; text-transform: uppercase; color: var(--muted); margin-bottom: 2px; }
.day { border: 1px solid var(--line); border-radius: 12px; padding: 14px 16px; display: grid; gap: 10px; }
.day h3 { font: 500 14.5px var(--sans); }
.block { display: grid; grid-template-columns: 1fr auto; gap: 12px; align-items: start; }
.block small { color: var(--muted); display: block; font-size: 12px; }
.mono { font: 700 11px var(--mono); letter-spacing: .05em; }
ul.courses { margin: 4px 0 0; padding-left: 18px; color: var(--muted); font-size: 13px; }
.stamp { width: 56px; height: 56px; border-radius: 50%; border: 2px dashed var(--line-strong); display: grid; place-items: center; font: 700 10px var(--mono); letter-spacing: .05em; color: var(--muted); text-align: center; }
.stamp.earned { border: 3px double var(--ok-text); background: var(--ok-bg); color: var(--ok-text); transform: rotate(-8deg); }
table { width: 100%; border-collapse: collapse; font-size: 13px; }
th { text-align: left; font-weight: 700; padding: 8px 10px 8px 0; border-bottom: 1.5px solid var(--ink); }
td { text-align: left; padding: 9px 10px 9px 0; border-bottom: .5px solid var(--line-strong); vertical-align: top; }
.meter { height: 8px; background: var(--line); border-radius: 99px; overflow: hidden; min-width: 80px; margin-top: 4px; }
.meter i { display: block; height: 100%; background: var(--blue); }
.tbl { overflow-x: auto; }
.muted { color: var(--muted); }
@media (max-width: 560px) { .block { grid-template-columns: 1fr; } }
</style>

</head>
<body>
<div class="wrap">
  <div class="top">
    <div class="logo"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 143 24" fill="none" role="img" aria-label="Checkout.com">
<path class="cko-module" d="M21.0909 0H2.90909C1.30909 0 0 1.30909 0 2.90909V21.0909C0 22.6909 1.30909 24 2.90909 24H21.0909C22.6909 24 24 22.6909 24 21.0909V2.90909C24 1.30909 22.6909 0 21.0909 0Z" fill="var(--cko-module, #186AFF)"/>
<path class="cko-symbol" d="M14.2547 12.1819C14.1678 12.0077 14.1629 11.8941 14.2547 11.7092L17.8911 5.49098C18.0729 5.16371 17.8547 4.69098 17.4183 4.69098H9.34561C9.16379 4.69098 9.00954 4.78016 8.90925 4.94552L4.83652 11.6728C4.73933 11.8392 4.74288 12.0523 4.83652 12.2182L8.90925 18.9455C8.99888 19.1113 9.14809 19.2001 9.34561 19.2001H17.4183C17.8183 19.2001 18.0729 18.7637 17.8911 18.4001L14.2547 12.1819ZM16.0365 6.0728L13.382 10.6183L10.7274 6.0728H16.0365ZM6.29107 12.0001L9.41834 6.76371L12.4729 12.0001L9.41834 17.2364L6.29107 12.0001ZM10.7638 17.9273L13.4183 13.3819L16.0729 17.9273H10.7638Z" fill="var(--cko-symbol, #FFFFFF)"/>
<g class="cko-word" fill="var(--cko-word, #272932)">
<path d="M36.1708 7.35574C37.7858 7.35574 38.8309 8.11853 39.3659 9.68778L39.4071 9.80851L41.5151 9.24495L41.4822 9.11462C40.8544 6.62172 38.9187 5.19168 36.1717 5.19133C34.5559 5.16966 33.0437 5.77584 31.9316 6.88984C30.696 8.12705 30.057 9.86107 30.0838 11.9008C30.057 13.9442 30.696 15.6785 31.9316 16.9158C33.0271 18.0131 34.5044 18.6146 36.0973 18.6146C36.1218 18.6146 36.1463 18.6146 36.1708 18.6143C38.9183 18.6143 40.8542 17.1842 41.4822 14.691L41.5151 14.5606L39.4071 13.9971L39.3659 14.1178C38.8309 15.6871 37.7858 16.4498 36.1708 16.4498C33.8645 16.4498 32.4318 14.7073 32.4318 11.9026C32.4318 9.09793 33.8645 7.35574 36.1708 7.35574Z"/>
<path d="M47.7285 8.79119C46.5433 8.79119 45.4858 9.33026 44.8162 10.2546V5.19141H42.5968V18.4673H44.8162V14.4006C44.8162 11.8949 46.0117 10.7536 47.1225 10.7536C48.082 10.7536 48.5289 11.2763 48.5289 12.3988V18.4673H50.7484V11.7926C50.7484 9.8853 49.6477 8.79119 47.7285 8.79119Z"/>
<path d="M56.2255 8.79117C53.1537 8.79117 51.7546 11.3373 51.7546 13.7027C51.7546 16.0682 53.1537 18.6143 56.2255 18.6143C58.2677 18.6143 59.6145 17.7429 60.4636 15.8714L60.523 15.7404L58.6796 15.0199L58.6219 15.1246C58.0254 16.2095 57.3576 16.652 56.3173 16.652C55.0529 16.652 54.2247 15.8167 54.028 14.3533H60.6044V13.4087C60.6044 11.114 59.1003 8.79117 56.2255 8.79117ZM56.2255 10.7535C57.3176 10.7535 58.055 11.3725 58.3167 12.501H54.1411C54.4451 11.403 55.2143 10.7535 56.2255 10.7535Z"/>
<path d="M68.4997 15.0951C67.9888 16.1718 67.3074 16.652 66.2905 16.652C64.8923 16.652 64.0576 15.5493 64.0576 13.7027C64.0576 11.8562 64.8923 10.7535 66.2905 10.7535C67.3118 10.7535 68.0135 11.2475 68.499 12.3086L68.5537 12.4282L70.5258 11.6101L70.4762 11.4851C69.7749 9.72263 68.3274 8.79117 66.2905 8.79117C63.5835 8.79117 61.7646 10.7649 61.7646 13.7027C61.7646 16.6406 63.5835 18.6143 66.2905 18.6143C68.3226 18.6143 69.7701 17.6765 70.4762 15.902L70.5263 15.7759L68.5549 14.979L68.4997 15.0951Z"/>
<path d="M79.4196 8.93821H76.6661L73.5954 12.4744V5.19141H71.3758V18.4673H73.5954V14.2077L76.9374 18.4673H79.6782L75.5116 13.3391L79.4196 8.93821Z"/>
<path d="M84.0542 8.79117C81.2708 8.79117 79.3266 10.8111 79.3266 13.7027C79.3266 16.5944 81.2708 18.6143 84.0542 18.6143C86.838 18.6143 88.7822 16.5944 88.7822 13.7027C88.7822 10.8111 86.838 8.79117 84.0542 8.79117ZM85.8191 15.8057C85.3877 16.3753 84.8106 16.652 84.0542 16.652C83.2964 16.652 82.6966 16.3672 82.2712 15.8057C81.8326 15.2272 81.6196 14.5394 81.6196 13.7027C81.6196 12.8665 81.8326 12.1782 82.2712 11.5994C82.6966 11.038 83.2964 10.7535 84.0542 10.7535C84.8103 10.7535 85.3877 11.0302 85.8191 11.5994C86.2577 12.1782 86.4708 12.8665 86.4708 13.7027C86.4708 14.5394 86.2577 15.2272 85.8191 15.8057Z"/>
<path d="M95.7377 12.8764C95.7377 15.0994 94.8119 16.652 93.4863 16.652C92.5772 16.652 92.135 16.1378 92.135 15.0802V8.9382H89.9156V15.6129C89.9156 17.4641 91.0587 18.6143 92.8985 18.6143C93.971 18.6143 94.9866 18.0802 95.7377 17.1349V18.4673H97.9387V8.9382H95.7377V12.8764Z"/>
<path d="M104.506 16.4325C104.264 16.5781 103.96 16.652 103.603 16.652C102.836 16.652 102.509 16.2425 102.509 15.2823V10.9006H104.97V8.93822H102.509V5.08026L100.289 6.48296V8.93822H98.8017V10.9006H100.289V15.2454C100.289 17.418 101.433 18.6144 103.511 18.6144C104.105 18.6144 104.638 18.4982 105.097 18.2695L105.198 18.2188L104.659 16.3409L104.506 16.4325Z"/>
<path d="M107.362 15.5682C106.506 15.5682 105.885 16.1971 105.885 17.0636C105.885 17.9162 106.52 18.5593 107.362 18.5593C108.239 18.5593 108.876 17.9304 108.876 17.0636C108.876 16.1971 108.239 15.5682 107.362 15.5682Z"/>
<path d="M116.262 15.0951C115.751 16.1718 115.07 16.652 114.052 16.652C112.654 16.652 111.82 15.5493 111.82 13.7027C111.82 11.8562 112.654 10.7535 114.052 10.7535C115.074 10.7535 115.775 11.2475 116.261 12.3086L116.316 12.4282L118.288 11.6101L118.238 11.4851C117.537 9.72263 116.09 8.79117 114.052 8.79117C111.345 8.79117 109.527 10.7649 109.527 13.7027C109.527 16.6406 111.345 18.6143 114.052 18.6143C116.085 18.6143 117.532 17.6765 118.238 15.902L118.288 15.7759L116.317 14.979L116.262 15.0951Z"/>
<path d="M123.672 8.79117C120.888 8.79117 118.944 10.8111 118.944 13.7027C118.944 16.5944 120.888 18.6143 123.672 18.6143C126.455 18.6143 128.4 16.5944 128.4 13.7027C128.4 10.8111 126.455 8.79117 123.672 8.79117ZM125.437 15.8057C125.005 16.3753 124.428 16.652 123.672 16.652C122.914 16.652 122.314 16.3672 121.889 15.8057C121.45 15.2272 121.237 14.5394 121.237 13.7027C121.237 12.8665 121.45 12.1782 121.889 11.5994C122.314 11.038 122.914 10.7535 123.672 10.7535C124.428 10.7535 125.005 11.0302 125.437 11.5994C125.875 12.1782 126.088 12.8665 126.088 13.7027C126.088 14.5394 125.875 15.2272 125.437 15.8057Z"/>
<path d="M139.855 8.79117C138.759 8.79117 137.712 9.44174 137.008 10.5465C136.583 9.41155 135.667 8.79117 134.401 8.79117C133.36 8.79117 132.488 9.27554 131.8 10.2322V8.93819H129.581V18.4673H131.8V14.7312C131.8 12.315 132.619 10.7535 133.886 10.7535C134.694 10.7535 135.054 11.1818 135.054 12.1417V18.4673H137.255V14.5841C137.255 12.2929 138.093 10.7535 139.341 10.7535C140.148 10.7535 140.509 11.1818 140.509 12.1417V18.4673H142.71V11.8295C142.71 9.89877 141.669 8.79117 139.855 8.79117Z"/>
</g>
</svg></div>
    <div class="seg" role="group" aria-label="View">
      <button data-view="learner">Learner</button><button data-view="manager">Manager</button><button data-view="enablement">Enablement</button>
    </div>
  </div>
  <div class="title"><h1>Your onboarding passport</h1><p>NORAM commercial onboarding. Your schedule, stamps and next steps.</p></div>
  <div class="banner" id="banner"></div>
  <div class="bar" id="bar"></div>
  <main id="main"></main>
</div>

<script>
const D = /*__DATA__*/null;
const $ = id => document.getElementById(id);
const S = { view: 'learner', who: D.people[0]?.email ?? '', mgr: '', tab: 'id', date: '' };
const ZONE = { east: 'America/New_York', west: 'America/Los_Angeles' };
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const fmt = (iso, tz, o) => new Intl.DateTimeFormat('en-US', { timeZone: tz, ...o }).format(new Date(iso));
const t = (iso, tz) => `${fmt(iso, tz, { hour: 'numeric', minute: '2-digit' })} ${fmt(iso, tz, { timeZoneName: 'short' }).split(' ').pop()}`;
const dlabel = (date) => fmt(date + 'T12:00:00Z', 'UTC', { weekday: 'short', month: 'short', day: 'numeric' });
const person = () => D.people.find(p => p.email === S.who);
const earned = p => new Set(D.progress[p?.email] ?? []);
const required = D.stamps.filter(s => s.required);
const forRole = (c, role) => c.roles.includes('all') || c.roles.includes(role);

function save() { try { window.claude?.hot?.snapshot?.(() => S); } catch {} }

function banner() {
  $('banner').textContent = D.cohort.dummy
    ? 'Preview with made-up hires. The Learner / Manager / Enablement switch is a layout preview, not a login: anyone can press it. Do not load real hires until this is hosted behind company sign-in.'
    : 'Real roster not embedded. Host behind company sign-in to show per-person data.';
}

function bar() {
  const opts = (arr, v, f) => arr.map(x => `<option value="${esc(f(x)[0])}"${f(x)[0] === v ? ' selected' : ''}>${esc(f(x)[1])}</option>`).join('');
  let h = '';
  if (S.view === 'learner') h += `<label>Hire<select id="who">${opts(D.people, S.who, p => [p.email, `${p.firstName} ${p.lastName} (${p.role ?? '?'})`])}</select></label>`;
  if (S.view === 'manager') { const m = [...new Set(D.people.map(p => p.manager))]; if (!S.mgr) S.mgr = m[0] ?? ''; h += `<label>Manager<select id="mgr">${opts(m, S.mgr, x => [x, x])}</select></label>`; }
  h += `<label>Preview as date<input type="date" id="date" value="${S.date}"></label>`;
  $('bar').innerHTML = h;
  $('who')?.addEventListener('change', e => { S.who = e.target.value; save(); render(); });
  $('mgr')?.addEventListener('change', e => { S.mgr = e.target.value; save(); render(); });
  $('date').addEventListener('change', e => { S.date = e.target.value; save(); render(); });
}

function boardingPass(p) {
  const tz = ZONE[p.coast] ?? ZONE.east, now = S.date ? new Date(S.date + 'T00:00:00-05:00').getTime() : Date.now();
  const items = [];
  D.schedule.elearning.forEach(e => { const w = e[p.coast] ?? e.east; items.push({ k: 'E-learning', title: e.title, s: w.start, e: w.end }); });
  D.schedule.live.forEach(l => items.push({ k: 'Live', title: l.title, s: l.start, e: l.end, join: l.join }));
  items.sort((a, b) => a.s.localeCompare(b.s));
  const next = items.find(i => new Date(i.e).getTime() > now);
  if (!next) return `<div class="pass"><div class="k">Programme</div><div class="t">All scheduled sessions are done</div><div>Week 4 certification is booked with your enablement lead and manager.</div></div>`;
  const where = next.k === 'Live' ? (next.join === 'meet' ? 'Join on Google Meet from the invite' : 'Join link is in the calendar invite') : 'Self-directed in Spark';
  return `<div class="pass"><div class="k">Next up · ${next.k}</div><div class="t">${esc(next.title)}</div><div>${fmt(next.s, tz, { weekday: 'long', month: 'short', day: 'numeric' })} · ${t(next.s, tz)} · ${where}</div></div>`;
}

function stampDot(id, label, set) { const on = set.has(id); return `<div class="stamp ${on ? 'earned' : ''}" title="${esc(label)}">${on ? 'DONE' : '–'}</div>`; }

function weekPage(p, wk) {
  const set = earned(p), tz = ZONE[p.coast] ?? ZONE.east;
  if (wk === 4) {
    const c = D.schedule.certification;
    return `<p>Certification is role-specific and self-scheduled. Book time with your enablement lead and manager between ${dlabel(c.dates[0])} and ${dlabel(c.dates[1])}.</p>
      <div class="block"><div><strong>Role certification</strong><small>Signed off by enablement and your manager</small></div>${stampDot('cert', 'Role certification', set)}</div>
      <div class="block"><div><strong>30-day plan agreed</strong><small>Signed off by enablement and your manager</small></div>${stampDot('plan', '30-day plan', set)}</div>
      <div class="block"><div><strong>Optional: shadow a live merchant call</strong></div>${stampDot('x-shadow', 'Shadow', set)}</div>
      <div class="block"><div><strong>Optional: buddy check-in</strong></div>${stampDot('x-buddy', 'Buddy', set)}</div>`;
  }
  const els = D.schedule.elearning.filter(e => e.week === wk);
  return els.map(e => {
    const w = e[p.coast] ?? e.east, l = D.schedule.live.find(x => x.id === e.id);
    const cs = e.courses.filter(c => forRole(c, p.role));
    return `<div class="day"><h3><span>${dlabel(l.date)} · ${esc(l.title)}</span></h3>
      <div class="block"><div><strong>E-learning: ${esc(e.title)}</strong><small>${dlabel(w.date)}, ${t(w.start, tz)} to ${t(w.end, tz)} (self-directed)</small><ul class="courses">${cs.map(c => `<li>${esc(c.title)}</li>`).join('')}</ul></div>${stampDot('el-' + e.id, e.title, set)}</div>
      <div class="block"><div><strong>Live session</strong><small>${t(l.start, tz)} to ${t(l.end, tz)} · ${l.join === 'meet' ? 'Google Meet' : 'join link in your calendar invite'}</small></div>${stampDot('live-' + l.id, l.title, set)}</div></div>`;
  }).join('') + (wk === 1 && D.schedule.roleNotes[p.role] ? `<p class="muted">Tools for ${p.role}: ${esc(D.schedule.roleNotes[p.role])}</p>` : '');
}

function learner() {
  const p = person(); if (!p) return '<p>No hires loaded.</p>';
  const set = earned(p), n = required.filter(s => set.has(s.id)).length;
  const tabs = [['id', 'ID page'], ['1', 'Week 1'], ['2', 'Week 2'], ['3', 'Week 3'], ['4', 'Week 4'], ['visa', 'Visa']];
  const body = S.tab === 'id'
    ? `<div class="id"><div><span>Name</span>${esc(p.firstName)} ${esc(p.lastName)}</div><div><span>Role</span>${esc(p.role ?? 'To be decided')}</div><div><span>Coast</span>${esc(p.coast ?? 'To be decided')}</div><div><span>Cohort</span>${esc(D.cohort.label)}</div><div><span>Starts</span>${dlabel(D.cohort.startDate)}</div><div><span>Manager</span>${esc(p.manager)}</div><div><span>Buddy</span>To be assigned</div></div>
       <div><div class="mono">${n} of ${required.length} required stamps</div><div class="meter"><i style="width:${Math.round(100 * n / required.length)}%"></i></div></div>
       <p class="muted">Questions about the schedule: ${esc(D.cohort.contact)}.</p>`
    : S.tab === 'visa'
      ? `<h2>Visa</h2><p class="muted">Ongoing learning after day 30. Placeholder: connect the NORAM Enablement Everboarding calendar and the quarterly product refresher list.</p><div class="block"><div><strong>Everboarding sessions</strong><small>From the Everboarding calendar</small></div><div class="stamp">VISA</div></div><div class="block"><div><strong>Quarterly product refreshers</strong></div><div class="stamp">VISA</div></div>`
      : weekPage(p, Number(S.tab));
  return boardingPass(p) + `<div class="tabs" role="tablist">${tabs.map(([k, l]) => `<button role="tab" data-tab="${k}" aria-selected="${S.tab === k}">${l}</button>`).join('')}</div><div class="page">${body}</div>`;
}

function manager() {
  const rs = D.people.filter(p => p.manager === S.mgr);
  return `<div class="page"><h2>${esc(S.mgr)}'s team</h2><div class="tbl"><table><thead><tr><th>Name</th><th>Role</th><th>Coast</th><th>Stamps</th></tr></thead><tbody>${rs.map(p => { const n = required.filter(s => earned(p).has(s.id)).length; return `<tr><td>${esc(p.firstName)} ${esc(p.lastName)}</td><td>${esc(p.role ?? '?')}</td><td>${esc(p.coast ?? '?')}</td><td><div class="mono">${n} / ${required.length}</div><div class="meter"><i style="width:${Math.round(100 * n / required.length)}%"></i></div></td></tr>`; }).join('')}</tbody></table></div></div>`;
}

function enablement() {
  const dec = D.decisions;
  return `<div class="page"><h2>Cohort roster</h2><div class="tbl"><table><thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Segment</th><th>Coast</th><th>Manager</th></tr></thead><tbody>${D.people.map(p => `<tr><td>${esc(p.firstName)} ${esc(p.lastName)}</td><td>${esc(p.email)}</td><td>${esc(p.role ?? '–')}</td><td>${esc(p.segment ?? '–')}</td><td>${esc(p.coast ?? '–')}</td><td>${esc(p.manager)}</td></tr>`).join('')}</tbody></table></div></div>
  <div class="page"><h2>Needs a decision</h2>${dec && (dec.errors.length || dec.decisions.length) ? `<ul>${dec.errors.map(e => `<li><strong>Rejected</strong> line ${e.line} ${esc(e.name)}: ${esc(e.problems.join('; '))}</li>`).join('')}${dec.decisions.map(d => d.needs.map(n => `<li>${esc(d.name)}: ${esc(n.why)}</li>`).join('')).join('')}</ul>` : '<p class="muted">Nothing waiting.</p>'}</div>
  <div class="page"><h2>Stamp queue</h2><p class="muted">Placeholder. Weekly Spark report, Meet attendance and manager sign-offs will propose stamps here for your approval. Nothing is awarded automatically.</p></div>
  <div class="page"><h2>Open schedule issues</h2><ul>${D.schedule.openIssues.map(i => `<li>${esc(i)}</li>`).join('')}</ul></div>`;
}

function render() {
  banner(); bar();
  $('main').innerHTML = S.view === 'learner' ? learner() : S.view === 'manager' ? manager() : enablement();
  document.querySelectorAll('[data-view]').forEach(b => b.setAttribute('aria-pressed', String(b.dataset.view === S.view)));
  document.querySelectorAll('[data-tab]').forEach(b => b.addEventListener('click', () => { S.tab = b.dataset.tab; save(); render(); }));
}
document.querySelectorAll('[data-view]').forEach(b => b.addEventListener('click', () => { S.view = b.dataset.view; save(); render(); }));
function start(seed) { if (seed && typeof seed === 'object') Object.assign(S, seed); render(); }
window.claude?.hot?.ready ? window.claude.hot.ready(start) : start(window.claude?.hot?.data);
</script>
</body>
</html>
EOF_PASSPORT_13
echo
echo "Created $(pwd)"
echo "Next:"
echo "  cd $target"
echo "  npm run demo     # import the made-up sample roster and build the page"
echo "  npm run serve    # preview at http://127.0.0.1:8080"
