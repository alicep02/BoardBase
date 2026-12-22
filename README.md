# BoardBase

**One clean database for HOA records, plus AI-written one-page reports that point out what needs attention.**

HOA management data often sits in separate spreadsheets that don't agree with each other. BoardBase cleans three of them, loads them into one PostgreSQL database, and turns each association's records into a one-page report with a short AI summary of possible concerns.

> **All data in this repo is made up.** The three CSVs are fictional sample files provided by a company for this project. They don't describe real associations, people or vendors.

## What it does

1. **Cleans** three messy CSVs: associations, board members and vendors.
2. **Loads** them into PostgreSQL with links between associations, board members and vendors.
3. **Reports** on one association at a time: an HTML page with its finances, board, vendors and an AI summary.

The summary prompt asks Claude to look for missing or outdated reserve studies (over 3 years old), low reserves, missing board emails, missing vendors and missing financial data.

## Results on the sample data

| | |
| --- | --- |
| Rows in the CSVs | 79 (12 associations, 53 board members, 14 vendors) |
| Records after cleaning | 74 (12 associations, 52 board members, 10 vendors) |
| Duplicates merged | 5 |
| Inconsistent values fixed | 50+ (state names, currency, dates, phone numbers, yes/no fields) |
| Associations with a missing or outdated reserve study | 8 of 12, as of July 2026 |

## Design decisions

- **Unclear values are flagged, not guessed.** A reserve balance of "TBD" is stored as empty and printed as a flag, so it isn't mistaken for zero.
- **Vendors are matched by email.** The same company appears under slightly different names, such as "Reliable Electric" and "Reliable Electrical Services". Matching by email merges them, keeps every association they serve, and counts the COI as on file if either record has it.
- **Vendors and associations are many-to-many.** One vendor can serve several associations, so a join table links them.
- **The facts come from the database.** Tables in the report are filled by SQL. AI writes only the summary, which a person should check.

## Data model

```
associations ──< board_members
associations ──< association_vendors >── vendors
```

The full schema is in [schema.sql](schema.sql).

## Run it

You need Python 3, a PostgreSQL database (a free Supabase project works) and an Anthropic API key for the reports.

```bash
pip install -r requirements.txt
cp .env.example .env        # then fill in DATABASE_URL and ANTHROPIC_API_KEY
python test_connection.py
```

Create the tables by running `schema.sql` in the Supabase SQL Editor, or with `psql "<your connection string>" -f schema.sql`. Connect the scripts as the same role that created the tables (on Supabase, `postgres`): row-level security is on with no policies, so other roles can't read or write. Then load the data in this order:

```bash
python clean_hoas.py
python clean_board_members.py
python clean_vendors.py
```

Run each loading script once. Running one again adds duplicate rows or stops with an error.

To make a report, run this and enter a code such as `SR-01`:

```bash
python generate_onepager.py
```

It saves a file such as `SR-01_onepager.html` that you can open in a browser.

## Files

| File | Purpose |
| --- | --- |
| `hoas_export.csv`, `board_members.csv`, `vendors_intake.csv` | Sample source data |
| `clean_hoas.py`, `clean_board_members.py`, `clean_vendors.py` | Clean each CSV and load it |
| `generate_onepager.py` | Builds the HTML report and AI summary |
| `schema.sql` | Database tables |
| `test_connection.py` | Checks the database connection |

## Limitations

- The scripts insert rows but don't update existing ones.
- AI summaries can be wrong or miss a concern. They are a starting point for review, not a compliance check.

## Stack

Python, pandas, psycopg2, PostgreSQL (Supabase) and the Claude API.
