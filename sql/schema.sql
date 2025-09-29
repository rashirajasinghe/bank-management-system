\connect bank_db bank_owner
create schema bank authorization bank_owner;
grant usage on schema bank to bank_app, bank_read;
alter database bank_db set search_path=bank,public;