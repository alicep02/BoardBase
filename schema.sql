-- BoardBase schema. Run this once on an empty database before the clean_*.py scripts.

create table associations (
    id                 uuid primary key default gen_random_uuid(),
    hoa_code           text not null unique,
    association_name   text not null,
    city               text,
    state              text check (char_length(state) = 2),
    unit_count         integer check (unit_count > 0),
    monthly_dues       numeric(10, 2) check (monthly_dues >= 0),
    fiscal_year_end    integer check (fiscal_year_end between 1 and 12),
    reserve_balance    numeric(12, 2) check (reserve_balance >= 0),
    last_reserve_study date,
    has_reserve_study  boolean not null default false,
    board_email        text
);

create table vendors (
    id           uuid primary key default gen_random_uuid(),
    vendor_name  text not null,
    trade        text,
    phone        text,
    email        text unique,
    coi_on_file  boolean not null default false,
    service_area text
);

create table board_members (
    id         uuid primary key default gen_random_uuid(),
    hoa_id     uuid not null references associations (id) on delete cascade,
    full_name  text not null,
    role       text,
    email      text,
    term_start date,
    term_end   date,
    check (term_end is null or term_end > term_start)
);

-- Which vendors serve which associations (many-to-many).
-- A vendor can't be deleted while it still serves an association.
create table association_vendors (
    association_id uuid not null references associations (id) on delete cascade,
    vendor_id      uuid not null references vendors (id) on delete restrict,
    primary key (association_id, vendor_id)
);

-- Block access through Supabase's public API. The scripts connect directly
-- as the table owner, so they still work.
alter table associations        enable row level security;
alter table vendors             enable row level security;
alter table board_members       enable row level security;
alter table association_vendors enable row level security;
