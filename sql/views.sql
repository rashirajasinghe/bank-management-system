\connect bank_db bank_owner
create or replace view v_account_balances as
select a.account_id, a.account_number, c.full_name as customer_name, a.currency, a.balance, a.status, a.opened_at
from account a join customer c on c.customer_id = a.customer_id;
create or replace view v_recent_transactions as
select t.txn_id, t.account_id, t.direction, t.amount, t.currency, t.description, t.created_at
from transaction_ledger t
order by t.created_at desc
limit 1000;