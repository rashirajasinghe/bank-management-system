\connect bank_db bank_owner
alter table account add constraint account_positive_balance check (balance >= 0);
alter table transaction_ledger add constraint txn_amount_positive check (amount > 0);
alter table transaction_ledger add constraint txn_direction_chk check (direction in ('credit','debit'));
alter table account add constraint account_type_chk check (account_type in ('checking','savings','loan'));
alter table account add constraint account_status_chk check (status in ('open','frozen','closed'));
alter table customer add constraint customer_status_chk check (status in ('active','blocked'));
alter table transfer add constraint transfer_status_chk check (status in ('pending','executed','failed'));
create index idx_account_customer on account(customer_id);
create index idx_account_branch on account(branch_id);
create index idx_txn_account_created on transaction_ledger(account_id, created_at desc);
create index idx_transfer_status_created on transfer(status, created_at desc);