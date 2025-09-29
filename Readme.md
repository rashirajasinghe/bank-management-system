# Bank Management System (PostgreSQL)

## Overview
A simple PostgreSQL bank management system with customers, accounts, transactions, roles, security, and daily transfer limits.

---

## Setup (psql)

1. Open SQL Shell and navigate to SQL folder:
```sql
\cd 'E:/My Projects/bank-management-system/sql'
```

2. Run files in order:
```sql
\i 'roles_and_database.sql'
\connect bank_db bank_owner
\i 'schema.sql'
\i 'tables.sql'
\i 'constraints_indexes.sql'
\i 'functions.sql'
\i 'triggers.sql'
\i 'views.sql'
\i 'seed.sql'
\i 'validation.sql'
\i 'security.sql'
\i 'mfa_and_limits.sql'
\i 'demo_limits_seed.sql'
```

> **Tip:** If roles or database don’t exist, create manually:
```sql
create role bank_owner login password 'change_me_owner';
create role bank_app login password 'change_me_app';
create role bank_read login password 'change_me_read';
create database bank_db owner bank_owner;
```

---

## Key Objects

- **Schema:** `bank`
- **Tables:** `customer`, `branch`, `account`, `user_login`, `transaction_ledger`, `transfer`, `audit_log`, `mfa_secret`, `daily_transfer_limit`, `daily_transfer_usage`
- **Views:** `v_account_balances`, `v_recent_transactions`
- **Functions:** `post_transaction`, `execute_transfer`, `audit_actor`, `current_customer_id`, `enforce_daily_limit`, `execute_transfer_with_limit`
- **Trigger:** `trg_txn_audit`

---

## Testing

```sql
select * from v_account_balances;
select execute_transfer(1,2,50.00,'USD','Test transfer');
select * from v_recent_transactions where account_id in (1,2);
```

---

## Roles & Security

- **Roles:** `bank_owner`, `bank_app`, `bank_read`
- **Row-Level Security (RLS)** on key tables
- Use `current_customer_id()` to map `current_user`

---

## Daily Transfer Limits

```sql
insert into daily_transfer_limit(account_id, limit_amount) values (1,200.00)
on conflict (account_id) do update set limit_amount = excluded.limit_amount;

select execute_transfer_with_limit(1,2,150.00,'USD','Within limit');
```

---

✅ **Ready to use**: connect as `bank_app` or `bank_read` and start testing.