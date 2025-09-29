\connect bank_db bank_owner
revoke all on schema bank from public;
grant usage on schema bank to bank_app, bank_read;
grant select, insert, update on all tables in schema bank to bank_app;
grant select on all tables in schema bank to bank_read;
alter default privileges in schema bank grant select, insert, update on tables to bank_app;
alter default privileges in schema bank grant select on tables to bank_read;
grant usage, select on all sequences in schema bank to bank_app, bank_read;
alter default privileges in schema bank grant usage, select on sequences to bank_app, bank_read;
create or replace function current_customer_id() returns bigint language sql security definer set search_path=bank,public as $$
  select c.customer_id from user_login u join customer c on c.customer_id = u.customer_id where u.username = current_user
$$;
alter function current_customer_id() owner to bank_owner;
alter table customer enable row level security;
alter table account enable row level security;
alter table transaction_ledger enable row level security;
alter table transfer enable row level security;
create policy customer_self on customer for select using (customer_id = current_customer_id());
create policy account_by_customer on account for select using (customer_id = current_customer_id());
create policy txn_by_customer on transaction_ledger for select using (account_id in (select account_id from account where customer_id = current_customer_id()));
create policy transfer_by_customer on transfer for select using (from_account_id in (select account_id from account where customer_id = current_customer_id()) or to_account_id in (select account_id from account where customer_id = current_customer_id()));