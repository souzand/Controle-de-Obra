-- Controle de Obra — LOTE 1: segurança e dinheiro (2026-12-29)
-- Rode UMA vez no SQL Editor do Supabase do CONTROLE DE OBRA
-- (conta souzand92@gmail.com). Pode rodar de novo sem problema.
-- Não apaga nem altera registros existentes: só cria travas e funções.
-- Itens da auditoria: 44, 45, 28, 29, 19 (18/23/24 são no app).

-- ============================================================
-- 44) Convidado como leitor NÃO vira admin aceitando o convite.
-- A policy de aceite permitia mudar qualquer coluna (inclusive
-- o papel) ao ligar o member_user_id. Este gatilho só deixa o
-- convidado ligar o próprio usuário; papel/e-mail/dono ficam
-- como o dono convidou. Dono/admin continuam gerenciando tudo.
-- ============================================================
create or replace function public.proteger_aceite_convite()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- SQL Editor / service role (sem usuário logado): não trava.
  if auth.uid() is null then return new; end if;
  -- Dono ou admin da equipe: pode gerenciar normalmente.
  if public.eh_admin_da_equipe(old.owner_id) then return new; end if;
  -- Convidado aceitando: só member_user_id pode mudar, de vazio
  -- para o próprio usuário, e o e-mail tem que ser o dele.
  if old.member_user_id is null
     and new.member_user_id = auth.uid()
     and lower(old.member_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
     and new.id = old.id
     and new.owner_id = old.owner_id
     and new.member_email = old.member_email
     and new.papel = old.papel
     and new.created_at = old.created_at then
    return new;
  end if;
  raise exception 'Convite: só é permitido aceitar o convite como ele foi feito (o papel quem define é o dono).';
end;
$$;
drop trigger if exists equipe_proteger_aceite on public.equipe_membros;
create trigger equipe_proteger_aceite
  before update on public.equipe_membros
  for each row execute function public.proteger_aceite_convite();

-- ============================================================
-- 45) Registro de uma empresa não aponta para obra/pessoa/
-- conta de outra: toda referência tem que ser do mesmo dono.
-- ============================================================
create or replace function public.mesmo_dono(p_tabela text, p_id uuid, p_owner uuid)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
declare ok boolean;
begin
  if p_id is null then return true; end if;
  execute format('select exists(select 1 from public.%I where id = $1 and owner_id = $2)', p_tabela)
    into ok using p_id, p_owner;
  return coalesce(ok, false);
end;
$$;

create or replace function public.validar_mesmo_dono()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  ref record;
  refs jsonb := '[]'::jsonb;
begin
  -- Mapa de referências por tabela: coluna -> tabela apontada.
  if tg_table_name = 'lancamentos' then
    refs := jsonb_build_array(
      jsonb_build_object('col','obra_id','tab','obras'),
      jsonb_build_object('col','pessoa_id','tab','pessoas'),
      jsonb_build_object('col','subcontratado_id','tab','subcontratados'),
      jsonb_build_object('col','alocacao_id','tab','alocacoes'));
  elsif tg_table_name = 'alocacoes' then
    refs := jsonb_build_array(
      jsonb_build_object('col','obra_id','tab','obras'),
      jsonb_build_object('col','pessoa_id','tab','pessoas'),
      jsonb_build_object('col','subcontratado_id','tab','subcontratados'));
  elsif tg_table_name = 'baixas' then
    refs := jsonb_build_array(
      jsonb_build_object('col','lancamento_id','tab','lancamentos'),
      jsonb_build_object('col','conta_id','tab','contas_bancarias'));
  elsif tg_table_name = 'transferencias_contas' then
    refs := jsonb_build_array(
      jsonb_build_object('col','conta_origem_id','tab','contas_bancarias'),
      jsonb_build_object('col','conta_destino_id','tab','contas_bancarias'));
  elsif tg_table_name = 'obras' then
    refs := jsonb_build_array(
      jsonb_build_object('col','subcontratado_id','tab','subcontratados'),
      jsonb_build_object('col','fechador_id','tab','fechadores'));
  elsif tg_table_name = 'bloqueios' then
    refs := jsonb_build_array(
      jsonb_build_object('col','pessoa_id','tab','pessoas'),
      jsonb_build_object('col','subcontratado_id','tab','subcontratados'));
  elsif tg_table_name = 'lembretes' then
    refs := jsonb_build_array(
      jsonb_build_object('col','obra_id','tab','obras'),
      jsonb_build_object('col','pessoa_id','tab','pessoas'),
      jsonb_build_object('col','subcontratado_id','tab','subcontratados'));
  end if;
  for ref in select * from jsonb_to_recordset(refs) as x(col text, tab text) loop
    -- Coluna pode não existir em banco antigo: ignora nesse caso.
    if exists (select 1 from information_schema.columns
               where table_schema='public' and table_name=tg_table_name
                 and column_name=ref.col)
       and exists (select 1 from information_schema.tables
                   where table_schema='public' and table_name=ref.tab) then
      if not public.mesmo_dono(ref.tab,
             nullif(to_jsonb(new) ->> ref.col, '')::uuid, new.owner_id) then
        raise exception 'Referência inválida: % aponta para registro de outro dono (%).', ref.col, tg_table_name;
      end if;
    end if;
  end loop;
  return new;
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['lancamentos','alocacoes','baixas',
      'transferencias_contas','obras','bloqueios','lembretes'] loop
    if exists (select 1 from information_schema.tables
               where table_schema='public' and table_name=t) then
      execute format('drop trigger if exists %I on public.%I', t||'_mesmo_dono', t);
      execute format(
        'create trigger %I before insert or update on public.%I
         for each row execute function public.validar_mesmo_dono()',
        t||'_mesmo_dono', t);
    end if;
  end loop;
end $$;

-- ============================================================
-- 28 + 29) Baixa atômica e nunca acima do valor do lançamento.
-- - Antes de gravar a baixa: trava a linha do lançamento (duas
--   abas esperam uma pela outra) e confere soma das baixas +
--   esta <= valor. Acima do valor, o banco recusa.
-- - Na mesma transação, valor_baixado do lançamento é acertado
--   a partir das baixas: saldo da conta e valor em aberto nunca
--   ficam um certo e o outro errado.
-- ============================================================
create or replace function public.validar_baixa()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_valor numeric;
  v_soma numeric;
begin
  select valor into v_valor from public.lancamentos
   where id = new.lancamento_id for update;
  if v_valor is null then
    raise exception 'Baixa sem lançamento válido.';
  end if;
  select coalesce(sum(valor),0) into v_soma from public.baixas
   where lancamento_id = new.lancamento_id
     and (tg_op = 'INSERT' or id <> new.id);
  if v_soma + new.valor > v_valor + 0.004 then
    raise exception 'Baixa recusada: já baixado % + esta baixa % passa do valor do lançamento %.',
      v_soma, new.valor, v_valor;
  end if;
  return new;
end;
$$;
drop trigger if exists baixas_validar on public.baixas;
create trigger baixas_validar
  before insert or update on public.baixas
  for each row execute function public.validar_baixa();

create or replace function public.acertar_valor_baixado()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_lanc uuid := coalesce(new.lancamento_id, old.lancamento_id);
  v_soma numeric;
begin
  select coalesce(sum(valor),0) into v_soma from public.baixas
   where lancamento_id = v_lanc;
  if tg_op = 'INSERT' then
    -- Nunca abaixo da soma real das baixas; preserva valor maior
    -- já registrado (receita automática da obra representa
    -- recebimentos lançados em outras entradas).
    update public.lancamentos
       set valor_baixado = least(valor, greatest(valor_baixado, v_soma))
     where id = v_lanc;
  elsif tg_op = 'DELETE' then
    update public.lancamentos
       set valor_baixado = least(valor, greatest(v_soma, valor_baixado - old.valor))
     where id = v_lanc;
  else -- UPDATE
    if new.lancamento_id <> old.lancamento_id then
      update public.lancamentos
         set valor_baixado = least(valor, greatest(
               (select coalesce(sum(valor),0) from public.baixas where lancamento_id = old.lancamento_id),
               valor_baixado - old.valor))
       where id = old.lancamento_id;
    end if;
    update public.lancamentos
       set valor_baixado = least(valor, greatest(v_soma,
             valor_baixado + (new.valor - case when new.lancamento_id = old.lancamento_id
                                              then old.valor else 0 end)))
     where id = v_lanc;
  end if;
  return coalesce(new, old);
end;
$$;
drop trigger if exists baixas_acertar_valor on public.baixas;
create trigger baixas_acertar_valor
  after insert or update or delete on public.baixas
  for each row execute function public.acertar_valor_baixado();

-- Funções que o app chama: baixa e estorno numa transação só.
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
  v_valor numeric;
  v_baixa public.baixas;
  v_lanc public.lancamentos;
begin
  select owner_id, valor into v_owner, v_valor from public.lancamentos
   where id = p_lancamento_id for update;
  if v_owner is null then raise exception 'Lançamento não encontrado.'; end if;
  if not public.pode_editar_dados(v_owner) then
    raise exception 'Seu acesso é somente leitura (leitor).';
  end if;
  -- Repetir a mesma baixa (mesmo id) não duplica.
  select * into v_baixa from public.baixas where id = p_id;
  if v_baixa.id is null then
    insert into public.baixas (id, owner_id, lancamento_id, conta_id, valor, data_baixa, criado_por_email)
    values (p_id, v_owner, p_lancamento_id, p_conta_id, p_valor,
            coalesce(p_data_baixa, current_date), p_email)
    returning * into v_baixa;
    -- valor_baixado sobe junto, na mesma transação (o gatilho
    -- acima já garantiu o piso pela soma real das baixas).
    update public.lancamentos
       set valor_baixado = least(valor, valor_baixado + p_valor)
     where id = p_lancamento_id;
  end if;
  select * into v_lanc from public.lancamentos where id = p_lancamento_id;
  return jsonb_build_object('baixa', to_jsonb(v_baixa), 'lancamento', to_jsonb(v_lanc));
end;
$$;
grant execute on function public.registrar_baixa(uuid,uuid,uuid,numeric,date,text) to authenticated;

create or replace function public.estornar_baixa(p_id uuid)
returns jsonb
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_baixa public.baixas;
  v_lanc public.lancamentos;
begin
  select * into v_baixa from public.baixas where id = p_id for update;
  if v_baixa.id is null then
    return jsonb_build_object('baixa', null, 'lancamento', null);
  end if;
  if not public.pode_editar_dados(v_baixa.owner_id) then
    raise exception 'Seu acesso é somente leitura (leitor).';
  end if;
  -- Apagar a baixa acerta o valor_baixado pelo gatilho, junto.
  delete from public.baixas where id = p_id;
  select * into v_lanc from public.lancamentos where id = v_baixa.lancamento_id;
  return jsonb_build_object('baixa', to_jsonb(v_baixa), 'lancamento', to_jsonb(v_lanc));
end;
$$;
grant execute on function public.estornar_baixa(uuid) to authenticated;

-- ============================================================
-- 19) Encaixe em duas abas não gera pagamento dobrado: um só
-- lançamento automático por encaixe + dia. Se já houver
-- duplicado antigo, o índice não é criado (nada é apagado) e
-- o app segue protegido pelo ID determinístico.
-- ============================================================
do $$
begin
  begin
    create unique index if not exists lancamentos_auto_unico_idx
      on public.lancamentos (alocacao_id, data)
      where alocacao_id is not null and manual = false;
  exception when unique_violation then
    raise notice 'Há lançamento automático duplicado antigo (encaixe+dia); índice único não criado, nenhum registro apagado.';
  end;
end $$;

-- Conferência rápida (só leitura): deve voltar 0 divergências.
select count(*) as baixas_acima_do_valor
from (
  select l.id from public.lancamentos l
  join public.baixas b on b.lancamento_id = l.id
  group by l.id, l.valor
  having sum(b.valor) > l.valor + 0.004
) x;
