\connect bank_db bank_owner
select * from v_account_balances;
select execute_transfer(1,2,50.00,'USD','Test transfer');
select * from v_account_balances;
select * from v_recent_transactions where account_id in (1,2);
select * from transfer order by created_at desc limit 5;