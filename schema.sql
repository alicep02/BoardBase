-- BoardBase schema. Run this once on an empty database before the clean_*.py scripts.

create table associations (
    id                 serial primary key,
    hoa_code           text not null unique,
    association_name   text not null,
    city               text,
    state              text,
    unit_count         integer,
    monthly_dues       numeric(10, 2),
    fiscal_year_end    integer check (fiscal_year_end between 1 and 12),
    reserve_balance    numeric(12, 2),
    last_reserve_study date,
    has_reserve_study  boolean,
    board_email        text
);

create table board_members (
    id         serial primary key,
    hoa_id     integer not null references associations (id) on delete cascade,
    full_name  text not null,
    role       text,
    email      text,
    term_start date,
    term_end   date
);

create table vendors (
    id           serial primary key,
    vendor_name  text not null,
    trade        text,
    phone        text,
    email        text,
    coi_on_file  boolean not null default false,
    service_area text
);

-- Which vendors serve which associations (many-to-many).
create table association_vendors (
    association_id integer not null references associations (id) on delete cascade,
    vendor_id      integer not null references vendors (id) on delete cascade,
    primary key (association_id, vendor_id)
);
