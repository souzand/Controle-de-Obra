-- Lançamento (entrada/saída) permitido em obra em qualquer situação.
-- A trava continua valendo só para encaixe de pessoas/subcontratados.
drop trigger if exists trg_validar_lancamento_na_obra on public.lancamentos;
drop trigger if exists validar_lancamento_na_obra on public.lancamentos;
do $$
declare t record;
begin
  for t in
    select tgname from pg_trigger
    where tgrelid='public.lancamentos'::regclass and not tgisinternal
      and pg_get_triggerdef(oid) ilike '%validar_lancamento_na_obra%'
  loop
    execute format('drop trigger %I on public.lancamentos', t.tgname);
  end loop;
end $$;
