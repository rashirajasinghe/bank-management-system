\connect bank_db bank_owner
create table if not exists _balance_guard(account_id bigint primary key, lock boolean default true);
create or replace function trg_txn_audit() returns trigger language plpgsql as $$
begin
  insert into bank.audit_log(actor, action, entity, entity_id, details)
  values (audit_actor(), 'insert', 'transaction_ledger', new.txn_id::text, jsonb_build_object('account_id', new.account_id, 'amount', new.amount, 'direction', new.direction));
  return new;
end $$;
drop trigger if exists trg_txn_audit on transaction_ledger;
create trigger trg_txn_audit after insert on transaction_ledger for each row execute function bank.trg_txn_audit();