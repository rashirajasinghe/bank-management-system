\connect bank_db bank_owner
create table customer (
  customer_id bigserial primary key,
  external_id text unique not null,
  full_name text not null,
  email text unique not null,
  phone text,
  status text not null default 'active',
  created_at timestamptz not null default now()
);
create table branch (
  branch_id bigserial primary key,
  code text unique not null,
  name text not null,
  address text,
  created_at timestamptz not null default now()
);
create table account (
  account_id bigserial primary key,
  customer_id bigint not null references customer(customer_id),
  branch_id bigint not null references branch(branch_id),
  account_number text unique not null,
  account_type text not null,
  currency text not null default 'USD',
  balance numeric(18,2) not null default 0,
  status text not null default 'open',
  opened_at timestamptz not null default now(),
  closed_at timestamptz
);
create table user_login (
  user_id bigserial primary key,
  username text unique not null,
  password_hash text not null,
  role_name text not null,
  customer_id bigint references customer(customer_id),
  created_at timestamptz not null default now()
);
create table transaction_ledger (
  txn_id bigserial primary key,
  account_id bigint not null references account(account_id),
  direction text not null,
  amount numeric(18,2) not null,
  currency text not null,
  description text,
  related_account_id bigint,
  created_at timestamptz not null default now()
);
create table transfer (
  transfer_id bigserial primary key,
  from_account_id bigint not null references account(account_id),
  to_account_id bigint not null references account(account_id),
  amount numeric(18,2) not null,
  currency text not null,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  executed_at timestamptz
);
create table audit_log (
  audit_id bigserial primary key,
  actor text not null,
  action text not null,
  entity text not null,
  entity_id text not null,
  details jsonb,
  created_at timestamptz not null default now()
);