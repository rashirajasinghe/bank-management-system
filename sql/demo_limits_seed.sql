\connect bank_db bank_owner
insert into daily_transfer_limit(account_id, limit_amount) values (1, 200.00) on conflict (account_id) do update set limit_amount = excluded.limit_amount;