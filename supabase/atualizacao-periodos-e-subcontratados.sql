-- Controle de Obra — períodos (manhã/tarde/dia todo), subcontratados,
-- valores nas obras e na Movimentação, ordenação manual e prazos.
--
-- Rode este arquivo inteiro no SQL Editor do Supabase (Dashboard >
-- SQL Editor > New query > colar > Run). Pode rodar mais de uma vez.
--
-- O que muda:
-- 1) Alocações passam a usar período: 'manha', 'tarde' ou 'dia_todo'
--    (sem horários). Manhã numa obra + tarde noutra não é conflito;
--    a trava do banco passa a comparar períodos. Alocações de
--    subcontratados entram na mesma tabela (pessoa_id OU
--    subcontratado_id).
-- 2) Nova tabela subcontratados (nome, telefone, documento, descrição).
-- 3) Obras ganham valor, subcontratado (um por obra), valor do
--    subcontratado e valor extra acumulado.
-- 4) Lançamentos ganham subcontratado opcional e marca de valor extra;
--    o valor volta a ser usado nas contas.
-- 5) Pessoas e subcontratados ganham ordem manual (ordem).

create extension if not exists pgcrypto;

-- 1) Subcontratados
create table if not exists public.subcontratados (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nome text not null,
  telefone text not null default '',
  documento text not null default '',
  descricao text not null default '',
  ordem integer,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists subcontratados_owner_idx
  on public.subcontratados (owner_id);

grant select, insert, update, delete on public.subcontratados to authenticated;
alter table public.subcontratados enable row level security;

drop policy if exists "subcontratados: equipe ve" on public.subcontratados;
create policy "subcontratados: equipe ve" on public.subcontratados
  for select to authenticated
  using (public.pode_acessar_dados(owner_id));

drop policy if exists "subcontratados: equipe cria" on public.subcontratados;
create policy "subcontratados: equipe cria" on public.subcontratados
  for insert to authenticated
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "subcontratados: equipe edita" on public.subcontratados;
create policy "subcontratados: equipe edita" on public.subcontratados
  for update to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "subcontratados: equipe exclui" on public.subcontratados;
create policy "subcontratados: equipe exclui" on public.subcontratados
  for delete to authenticated
  using (public.pode_editar_dados(owner_id));

drop trigger if exists subcontratados_historico on public.subcontratados;
create trigger subcontratados_historico
  after insert or update or delete on public.subcontratados
  for each row execute function public.registrar_historico();

drop trigger if exists subcontratados_touch on public.subcontratados;
create trigger subcontratados_touch before update on public.subcontratados
  for each row execute function public.touch_updated_at();

-- 2) Ordem manual das pessoas
alter table public.pessoas add column if not exists ordem integer;

-- 3) Valores e subcontratado na obra
alter table public.obras
  add column if not exists valor numeric(12,2) not null default 0,
  add column if not exists valor_extra numeric(12,2) not null default 0,
  add column if not exists subcontratado_id uuid
    references public.subcontratados (id) on delete set null,
  add column if not exists valor_subcontratado numeric(12,2) not null default 0;

-- 4) Lançamentos: subcontratado opcional + valor extra
alter table public.lancamentos
  add column if not exists subcontratado_id uuid
    references public.subcontratados (id) on delete set null,
  add column if not exists valor_extra boolean not null default false;

-- Garante que lançamento sem valor (valor = 0) continua aceito
alter table public.lancamentos drop constraint if exists lancamentos_valor_check;
do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'lancamentos_valor_nao_negativo'
  ) then
    alter table public.lancamentos
      add constraint lancamentos_valor_nao_negativo check (valor >= 0);
  end if;
end $$;

-- 5) Alocações: período + subcontratado
alter table public.alocacoes
  add column if not exists periodo text,
  add column if not exists subcontratado_id uuid
    references public.subcontratados (id) on delete cascade;

alter table public.alocacoes alter column pessoa_id drop not null;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'alocacoes_periodo_valido'
  ) then
    alter table public.alocacoes
      add constraint alocacoes_periodo_valido
      check (periodo is null or periodo in ('manha', 'tarde', 'dia_todo'));
  end if;
  if not exists (
    select 1 from pg_constraint where conname = 'alocacoes_pessoa_ou_subcontratado'
  ) then
    alter table public.alocacoes
      add constraint alocacoes_pessoa_ou_subcontratado
      check ((pessoa_id is null) <> (subcontratado_id is null));
  end if;
end $$;

-- Preenche o período das alocações antigas a partir dos horários:
-- sem horário = dia todo; começa antes das 11:00 = manhã; senão tarde.
update public.alocacoes
   set periodo = case
     when hora_inicio is null then 'dia_todo'
     when hora_inicio < time '11:00' then 'manha'
     else 'tarde'
   end
 where periodo is null;

create index if not exists alocacoes_subcontratado_idx
  on public.alocacoes (subcontratado_id, data_inicio, data_fim);

-- 6) Trava nova: mesmo período duas vezes não salva (manhã+tarde pode).
-- Vale para pessoa e para subcontratado, em qualquer obra ou na mesma.
create or replace function public.impedir_alocacao_duplicada()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  conflito record;
  novo_periodo text := coalesce(new.periodo,
    case when new.hora_inicio is null then 'dia_todo'
         when new.hora_inicio < time '11:00' then 'manha' else 'tarde' end);
begin
  select a.*, o.nome as obra_nome
    into conflito
    from public.alocacoes a
    left join public.obras o on o.id = a.obra_id
   where a.id <> new.id
     and a.owner_id = new.owner_id
     and ((new.pessoa_id is not null and a.pessoa_id = new.pessoa_id)
       or (new.subcontratado_id is not null and a.subcontratado_id = new.subcontratado_id))
     and a.data_inicio <= new.data_fim
     and a.data_fim >= new.data_inicio
     and (coalesce(a.periodo,
            case when a.hora_inicio is null then 'dia_todo'
                 when a.hora_inicio < time '11:00' then 'manha' else 'tarde' end) = 'dia_todo'
          or novo_periodo = 'dia_todo'
          or coalesce(a.periodo,
               case when a.hora_inicio is null then 'dia_todo'
                    when a.hora_inicio < time '11:00' then 'manha' else 'tarde' end) = novo_periodo)
   limit 1;
  if found then
    raise exception 'Ja alocado nesse periodo em % (% a %). Manha numa obra e tarde noutra pode; o mesmo periodo duas vezes nao.',
      coalesce(conflito.obra_nome, 'outra obra'),
      to_char(conflito.data_inicio, 'DD/MM/YYYY'),
      to_char(conflito.data_fim, 'DD/MM/YYYY');
  end if;
  return new;
end;
$$;

drop trigger if exists alocacoes_sem_duplicidade on public.alocacoes;
create trigger alocacoes_sem_duplicidade
  before insert or update on public.alocacoes
  for each row execute function public.impedir_alocacao_duplicada();

-- 7) Trava: só obra em andamento recebe alocação nova (planejada,
-- pausada e concluída não) e ninguém é
-- alocado fora das datas da obra (antes do início ou depois do fim).
-- Divisões internas de uma alocação que já existe na obra (ex.: hora
-- extra de um dia) continuam permitidas.
create or replace function public.validar_alocacao_na_obra()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  ob record;
begin
  select * into ob from public.obras where id = new.obra_id;
  if not found then
    return new;
  end if;
  if new.data_inicio < ob.data_inicio or new.data_fim > ob.data_fim then
    raise exception 'Fora do prazo da obra % (% a %). Nao da para alocar antes do inicio nem depois do fim.',
      ob.nome, to_char(ob.data_inicio,'DD/MM/YYYY'), to_char(ob.data_fim,'DD/MM/YYYY');
  end if;
  if ob.status <> 'andamento'
     and (TG_OP = 'INSERT' or new.obra_id is distinct from old.obra_id)
     and not exists (
       select 1 from public.alocacoes a
        where a.id <> new.id and a.obra_id = new.obra_id
          and ((new.pessoa_id is not null and a.pessoa_id = new.pessoa_id)
            or (new.subcontratado_id is not null and a.subcontratado_id = new.subcontratado_id))
     ) then
    raise exception 'A obra % nao esta em andamento (status %) e nao recebe alocacao. Altere o registro da obra para Em andamento primeiro.', ob.nome, ob.status;
  end if;
  return new;
end;
$$;

drop trigger if exists alocacoes_validar_obra on public.alocacoes;
create trigger alocacoes_validar_obra
  before insert or update on public.alocacoes
  for each row execute function public.validar_alocacao_na_obra();

-- 8) Trava: entrada/saída só em obra em andamento (Overhead pode).
-- Editar um lançamento antigo sem trocar de obra continua permitido.
create or replace function public.validar_lancamento_na_obra()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  ob record;
begin
  select * into ob from public.obras where id = new.obra_id;
  if not found then
    return new;
  end if;
  if lower(trim(ob.nome)) <> 'overhead' and ob.status <> 'andamento'
     and (TG_OP = 'INSERT' or new.obra_id is distinct from old.obra_id) then
    raise exception 'A obra % nao esta em andamento (status %). Entrada e saida so em obra em andamento ou Overhead.',
      ob.nome, ob.status;
  end if;
  return new;
end;
$$;

drop trigger if exists lancamentos_validar_obra on public.lancamentos;
create trigger lancamentos_validar_obra
  before insert or update on public.lancamentos
  for each row execute function public.validar_lancamento_na_obra();

-- 9) Subcontratado ativo/desativado (desativado sai da Semana).
alter table public.subcontratados
  add column if not exists ativo boolean not null default true;

-- 10) Registro de envios de WhatsApp (agenda do dia seguinte).
-- Guarda quem já foi avisado de cada dia, para perguntar se quer enviar
-- a alteração quando o local muda depois do aviso.
create table if not exists public.envios_whatsapp (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  pessoa_id uuid references public.pessoas(id) on delete cascade,
  subcontratado_id uuid references public.subcontratados(id) on delete cascade,
  data_alvo date not null,
  resumo text not null,
  enviado_por_email text,
  created_at timestamptz not null default now(),
  check ((pessoa_id is null) <> (subcontratado_id is null))
);
alter table public.envios_whatsapp enable row level security;
drop policy if exists "equipe ve envios whatsapp" on public.envios_whatsapp;
create policy "equipe ve envios whatsapp" on public.envios_whatsapp
  for select to authenticated using (public.pode_acessar_dados(owner_id));
drop policy if exists "equipe registra envios whatsapp" on public.envios_whatsapp;
create policy "equipe registra envios whatsapp" on public.envios_whatsapp
  for insert to authenticated with check (public.pode_editar_dados(owner_id));
grant select, insert on public.envios_whatsapp to authenticated;

-- 11) Participante do grupo do WhatsApp (escala no grupo).
alter table public.pessoas
  add column if not exists no_grupo_whatsapp boolean not null default false;

-- 12) Bloqueio de dia também para subcontratado.
alter table public.bloqueios
  add column if not exists subcontratado_id uuid
  references public.subcontratados(id) on delete cascade;
