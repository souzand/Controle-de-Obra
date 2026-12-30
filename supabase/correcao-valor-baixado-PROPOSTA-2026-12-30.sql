-- ============================================================
-- PROPOSTA DE CORRECAO - NAO RODAR SEM APROVACAO DO ANDERSON
-- ============================================================
-- Causa do erro 76 Maverick (9.900, baixas 3.500+2.000, gravado
-- 7.500): a funcao registrar_baixa insere a baixa (o gatilho
-- baixas_acertar_valor ja acerta valor_baixado para a soma real)
-- e DEPOIS soma o valor de novo em valor_baixado. Toda baixa
-- feita pelo app depois do lote 1 (29/12/2026) contou o valor
-- da baixa duas vezes no campo valor_baixado. As baixas em si e
-- os saldos das contas estao certos; o campo gravado e que
-- inflou. O app ja foi corrigido para LER a soma real das
-- baixas; este SQL acerta o banco na raiz:
--   1) gatilho passa a gravar exatamente a soma das baixas;
--   2) registrar_baixa nao soma de novo;
--   3) valor_baixado de todos os lancamentos = soma das baixas.
-- Rodar uma vez, no Supabase do Controle Innova Administrativo
-- (souzand92), somente depois de Anderson aprovar e de conferir
-- o resultado do SQL de leitura da auditoria.

begin;

create or replace function public.acertar_valor_baixado()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ids uuid[] := array[coalesce(new.lancamento_id, old.lancamento_id)];
begin
  if tg_op = 'UPDATE' and new.lancamento_id <> old.lancamento_id then
    v_ids := v_ids || old.lancamento_id;
  end if;
  update public.lancamentos l
     set valor_baixado = least(l.valor, coalesce((
           select sum(b.valor) from public.baixas b
            where b.lancamento_id = l.id), 0))
   where l.id = any(v_ids);
  return coalesce(new, old);
end;
$$;

create or replace function public.registrar_baixa(
  p_id uuid, p_lancamento_id uuid, p_conta_id uuid,
  p_valor numeric, p_data_baixa date, p_email text)
returns jsonb
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_owner uuid;
  v_baixa public.baixas;
  v_lanc public.lancamentos;
begin
  select owner_id into v_owner from public.lancamentos
   where id = p_lancamento_id for update;
  if v_owner is null then raise exception 'Lançamento não encontrado.'; end if;
  if not public.pode_editar_dados(v_owner) then
    raise exception 'Seu acesso é somente leitura (leitor).';
  end if;
  select * into v_baixa from public.baixas where id = p_id;
  if v_baixa.id is null then
    -- O gatilho acerta valor_baixado pela soma real. Nao somar aqui.
    insert into public.baixas (id, owner_id, lancamento_id, conta_id, valor, data_baixa, criado_por_email)
    values (p_id, v_owner, p_lancamento_id, p_conta_id, p_valor,
            coalesce(p_data_baixa, current_date), p_email)
    returning * into v_baixa;
  end if;
  select * into v_lanc from public.lancamentos where id = p_lancamento_id;
  return jsonb_build_object('baixa', to_jsonb(v_baixa), 'lancamento', to_jsonb(v_lanc));
end;
$$;
grant execute on function public.registrar_baixa(uuid,uuid,uuid,numeric,date,text) to authenticated;

-- Acerta o campo gravado de todos os lancamentos divergentes.
update public.lancamentos l
   set valor_baixado = least(l.valor, coalesce((
         select sum(b.valor) from public.baixas b
          where b.lancamento_id = l.id), 0))
 where abs(l.valor_baixado - least(l.valor, coalesce((
         select sum(b.valor) from public.baixas b
          where b.lancamento_id = l.id), 0))) > 0.004;

commit;

-- Conferencia: deve voltar 0.
select count(*) as divergencias_restantes
from public.lancamentos l
where abs(l.valor_baixado - least(l.valor, coalesce((
        select sum(b.valor) from public.baixas b
         where b.lancamento_id = l.id), 0))) > 0.004;
