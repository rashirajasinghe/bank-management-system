\connect bank_db bank_owner
create table mfa_secret (
  mfa_id bigserial primary key,
  user_id bigint not null references user_login(user_id),
  secret text not null,
  created_at timestamptz not null default now()
);
create table daily_transfer_limit (
  account_id bigint primary key references bank.account(account_id),
  limit_amount numeric(18,2) not null
);
create table daily_transfer_usage (
  account_id bigint not null,
  day date not null,
  used_amount numeric(18,2) not null default 0,
  primary key(account_id, day)
);
create or replace function enforce_daily_limit(p_account_id bigint, p_amount numeric) returns void language plpgsql as $$
declare v_day date := current_date;
declare v_limit numeric(18,2);
declare v_used numeric(18,2);
begin
  select limit_amount into v_limit from bank.daily_transfer_limit where account_id = p_account_id;
  if v_limit is null then
    return;
  end if;
  select used_amount into v_used from daily_transfer_usage where account_id = p_account_id and day = v_day;
  if v_used is null then
    v_used := 0;
  end if;
  if v_used + p_amount > v_limit then
    raise exception 'daily limit exceeded';
  end if;
  insert into daily_transfer_usage(account_id, day, used_amount)
  values (p_account_id, v_day, p_amount)
  on conflict (account_id, day) do update set used_amount = bank.daily_transfer_usage.used_amount + excluded.used_amount;
end $$;
create or replace function execute_transfer_with_limit(p_from bigint, p_to bigint, p_amount numeric, p_currency text, p_description text) returns bigint language plpgsql as $$
begin
  perform enforce_daily_limit(p_from, p_amount);
  return execute_transfer(p_from, p_to, p_amount, p_currency, p_description);
end $$;