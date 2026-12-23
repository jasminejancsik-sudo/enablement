#!/usr/bin/env bash
# Creates ./noram-passport with the January 2027 schedule, a roster importer and the passport page.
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
- Branding tokens in `web/hub.template.html` are placeholders until the Checkout.com guidelines are applied.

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
<style>
/* BRAND PLACEHOLDERS: replace these tokens, the font stack and the logo slot with the Checkout.com brand guidelines. */
:root {
  --bg: #f4f5f7; --surface: #ffffff; --ink: #0e1726; --muted: #5b6676; --line: #dde1e8;
  --brand: #1a3cff; --brand-ink: #ffffff; --brand-soft: #e8ecff; --stamp: #0b7a5b; --warn: #a15c07;
  --font: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; --mono: ui-monospace, "SF Mono", Menlo, monospace;
  color-scheme: light;
}
* { box-sizing: border-box; }
body { margin: 0; background: var(--bg); color: var(--ink); font: 15px/1.5 var(--font); }
h1, h2, h3, p { margin: 0; }
.wrap { max-width: 920px; margin: 0 auto; padding: 20px 16px 64px; display: grid; gap: 16px; }
.top { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; justify-content: space-between; }
.logo { font: 600 13px var(--mono); letter-spacing: .08em; text-transform: uppercase; color: var(--muted); } /* logo slot */
.seg { display: inline-flex; border: 1px solid var(--line); border-radius: 8px; overflow: hidden; background: var(--surface); }
.seg button { font: inherit; border: 0; background: none; padding: 7px 14px; cursor: pointer; color: var(--muted); }
.seg button[aria-pressed="true"] { background: var(--brand); color: var(--brand-ink); }
.banner { background: #fff7e6; border: 1px solid #f0d9a8; color: var(--warn); border-radius: 8px; padding: 8px 12px; font-size: 13px; }
.bar { display: flex; flex-wrap: wrap; gap: 12px; align-items: end; }
.bar label { display: grid; gap: 4px; font-size: 12px; color: var(--muted); }
select, input[type="date"] { font: inherit; padding: 7px 10px; border: 1px solid var(--line); border-radius: 6px; background: var(--surface); color: var(--ink); min-width: 0; }
button:focus-visible, select:focus-visible, input:focus-visible { outline: 2px solid var(--brand); outline-offset: 2px; }
.pass { background: var(--brand); color: var(--brand-ink); border-radius: 12px; padding: 16px 20px; display: grid; gap: 4px; }
.pass .k { font: 500 12px var(--mono); letter-spacing: .06em; text-transform: uppercase; opacity: .85; }
.pass .t { font-size: 20px; font-weight: 600; }
.tabs { display: flex; gap: 4px; border-bottom: 1px solid var(--line); overflow-x: auto; }
.tabs button { font: 500 14px var(--font); border: 0; border-bottom: 2px solid transparent; background: none; padding: 9px 14px; color: var(--muted); cursor: pointer; white-space: nowrap; }
.tabs button[aria-selected="true"] { color: var(--ink); border-bottom-color: var(--brand); }
.page { background: var(--surface); border: 1px solid var(--line); border-radius: 12px; padding: 18px; display: grid; gap: 14px; }
.id { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 12px 24px; }
.id div span { display: block; font-size: 12px; color: var(--muted); }
.day { border: 1px dashed var(--line); border-radius: 10px; padding: 12px 14px; display: grid; gap: 8px; }
.day h3 { font-size: 14px; display: flex; justify-content: space-between; gap: 8px; flex-wrap: wrap; }
.block { display: grid; grid-template-columns: 1fr auto; gap: 8px; align-items: start; }
.block small { color: var(--muted); display: block; }
.mono { font-family: var(--mono); font-size: 12px; }
ul.courses { margin: 4px 0 0; padding-left: 18px; color: var(--muted); font-size: 13px; }
.stamp { width: 54px; height: 54px; border-radius: 50%; border: 2px dashed var(--line); display: grid; place-items: center; font: 600 10px var(--mono); color: var(--line); text-align: center; line-height: 1.1; }
.stamp.earned { border: 3px double var(--stamp); color: var(--stamp); transform: rotate(-8deg); }
table { width: 100%; border-collapse: collapse; font-size: 14px; }
th, td { text-align: left; padding: 8px 10px; border-bottom: 1px solid var(--line); }
th { font-size: 12px; color: var(--muted); font-weight: 500; }
.meter { height: 8px; background: var(--line); border-radius: 99px; overflow: hidden; min-width: 80px; }
.meter i { display: block; height: 100%; background: var(--stamp); }
.tbl { overflow-x: auto; }
.pill { font: 500 11px var(--mono); padding: 2px 8px; border-radius: 99px; background: var(--brand-soft); color: var(--brand); }
.muted { color: var(--muted); }
@media (max-width: 560px) { .block { grid-template-columns: 1fr; } }
</style>
</head>
<body>
<div class="wrap">
  <div class="top">
    <div class="logo">Checkout.com · NORAM Enablement</div>
    <div class="seg" role="group" aria-label="View">
      <button data-view="learner">Learner</button><button data-view="manager">Manager</button><button data-view="enablement">Enablement</button>
    </div>
  </div>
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

function stampDot(id, label, set) { const on = set.has(id); return `<div class="stamp ${on ? 'earned' : ''}" title="${esc(label)}">${on ? 'DONE' : '—'}</div>`; }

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
  return `<div class="page"><h2>Cohort roster</h2><div class="tbl"><table><thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Segment</th><th>Coast</th><th>Manager</th></tr></thead><tbody>${D.people.map(p => `<tr><td>${esc(p.firstName)} ${esc(p.lastName)}</td><td>${esc(p.email)}</td><td>${esc(p.role ?? '—')}</td><td>${esc(p.segment ?? '—')}</td><td>${esc(p.coast ?? '—')}</td><td>${esc(p.manager)}</td></tr>`).join('')}</tbody></table></div></div>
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
