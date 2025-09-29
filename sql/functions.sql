\connect bank_db bank_owner
create or replace function post_transaction(p_account_id bigint, p_direction text, p_amount numeric, p_currency text, p_description text, p_related_account_id bigint) returns bigint language plpgsql as $$
declare v_txn_id bigint;
begin
  if p_amount <= 0 then
    raise exception 'amount must be > 0';
  end if;
  if p_direction not in ('credit','debit') then
    raise exception 'direction invalid';
  end if;
  insert into transaction_ledger(account_id, direction, amount, currency, description, related_account_id)
  values (p_account_id, p_direction, p_amount, p_currency, p_description, p_related_account_id)
  returning txn_id into v_txn_id;
  if p_direction = 'credit' then
    update account set balance = balance + p_amount where account_id = p_account_id and status = 'open';
  else
    update account set balance = balance - p_amount where account_id = p_account_id and status = 'open';
    if exists (select 1 from bank.account where account_id = p_account_id and balance < 0) then
      raise exception 'insufficient funds';
    end if;
  end if;
  return v_txn_id;
end $$;
create or replace function execute_transfer(p_from bigint, p_to bigint, p_amount numeric, p_currency text, p_description text) returns bigint language plpgsql as $$
declare v_transfer_id bigint;
declare v_txn_from bigint;
declare v_txn_to bigint;
begin
  if p_from = p_to then
    raise exception 'same account';
  end if;
  insert into transfer(from_account_id, to_account_id, amount, currency, status)
  values (p_from, p_to, p_amount, p_currency, 'pending')
  returning transfer_id into v_transfer_id;
  perform post_transaction(p_from, 'debit', p_amount, p_currency, p_description, p_to);
  perform post_transaction(p_to, 'credit', p_amount, p_currency, p_description, p_from);
  update transfer set status = 'executed', executed_at = now() where transfer_id = v_transfer_id;
  return v_transfer_id;
exception when others then
  update transfer set status = 'failed' where transfer_id = v_transfer_id;
  raise;
end $$;
create or replace function audit_actor() returns text language sql as $$
  select current_user
$$;