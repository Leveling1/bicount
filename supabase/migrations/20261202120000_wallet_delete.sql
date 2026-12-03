-- Deleting a wallet removes the operations the caller created on it.
-- Additive: this migration creates one function and alters no existing row.
--
-- * Operations created by another account that sit in this wallet are not the
--   caller's to delete. The foreign keys below clear their pointer instead, so
--   they fall back to that participant's Principal wallet.
-- * Debts whose principal operation sits in the wallet are removed with every
--   repayment the caller recorded for them. The debts foreign key cascades from
--   the principal operation.
-- * The call is idempotent: an unknown wallet is a no-op, so a retried offline
--   operation is harmless.
begin;

create function public.delete_wallet(p_wallet_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  actor uuid := auth.uid();
  target public.wallets%rowtype;
begin
  if actor is null or p_wallet_id is null then
    raise exception 'An authenticated owner is required' using errcode = '42501';
  end if;
  select * into target from public.wallets where wallet_id = p_wallet_id for update;
  if not found then
    return;
  end if;
  if target.owner_uid <> actor or target.is_default then
    raise exception 'Wallet is unavailable' using errcode = '42501';
  end if;

  delete from public.transactions r
  where r.uid = actor
    and r.origin_id in (
      select d.debt_id from public.debts d
      join public.transactions p on p.tid = d.principal_transaction_id
      where p.uid = actor
        and (p.sender_wallet_id = p_wallet_id or p.beneficiary_wallet_id = p_wallet_id)
    );

  delete from public.transactions t
  where t.uid = actor
    and (t.sender_wallet_id = p_wallet_id or t.beneficiary_wallet_id = p_wallet_id);

  delete from public.wallets where wallet_id = p_wallet_id;
end;
$$;
revoke all on function public.delete_wallet(uuid) from public, anon;
grant execute on function public.delete_wallet(uuid) to authenticated;

commit;
