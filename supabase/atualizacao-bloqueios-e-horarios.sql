-- Controle de Obra — bloqueios de dia (holiday/folga) + horários na alocação
-- Como usar: no Supabase, abra "SQL Editor", cole este arquivo inteiro e
-- clique em "Run". Pode rodar mais de uma vez sem duplicar nada.
--
-- O que muda:
-- 1) Alocações ganham hora_inicio/hora_fim (opcionais). Assim a mesma
--    pessoa pode estar numa obra de manhã e em outra à tarde, sem
--    gerar conflito. Sem horário = dia todo.
-- 2) Tabela bloqueios: bloquear um dia (ou período) para todos
--    (pessoa_id nulo, ex.: holiday/feriado) ou para uma pessoa
--    específica (folga, falta, férias), com motivo/descrição e
--    registro de quem bloqueou. Bloqueios também entram no histórico.

-- 1) Horários na alocação
alter table public.alocacoes add column if not exists hora_inicio time;
alter table public.alocacoes add column if not exists hora_fim time;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'alocacoes_horario_valido'
  ) then
    alter table public.alocacoes
      add constraint alocacoes_horario_valido
      check (
        (hora_inicio is null and hora_fim is null)
        or (hora_inicio is not null and hora_fim is not null and hora_fim > hora_inicio)
      );
  end if;
end $$;

-- 2) Bloqueios de dia
create table if not exists public.bloqueios (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  pessoa_id uuid references public.pessoas (id) on delete cascade,
  data_inicio date not null,
  data_fim date not null,
  motivo text not null default '',
  criado_por_id uuid default auth.uid(),
  criado_por_email text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (data_fim >= data_inicio)
);

create index if not exists bloqueios_owner_datas_idx
  on public.bloqueios (owner_id, data_inicio, data_fim);
create index if not exists bloqueios_pessoa_idx
  on public.bloqueios (pessoa_id, data_inicio, data_fim);

grant select, insert, update, delete on public.bloqueios to authenticated;

alter table public.bloqueios enable row level security;

-- Mesma regra dos outros dados: equipe vê; dono/admin/editor altera
drop policy if exists "bloqueios: equipe ve" on public.bloqueios;
create policy "bloqueios: equipe ve" on public.bloqueios
  for select to authenticated
  using (public.pode_acessar_dados(owner_id));

drop policy if exists "bloqueios: equipe cria" on public.bloqueios;
create policy "bloqueios: equipe cria" on public.bloqueios
  for insert to authenticated
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "bloqueios: equipe edita" on public.bloqueios;
create policy "bloqueios: equipe edita" on public.bloqueios
  for update to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "bloqueios: equipe exclui" on public.bloqueios;
create policy "bloqueios: equipe exclui" on public.bloqueios
  for delete to authenticated
  using (public.pode_editar_dados(owner_id));

-- Quem bloqueou fica gravado pelo banco (não dá para forjar pelo app)
create or replace function public.preencher_criador_bloqueio()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if TG_OP = 'INSERT' then
    new.criado_por_id := auth.uid();
    new.criado_por_email := coalesce(auth.jwt() ->> 'email', '');
  end if;
  return new;
end;
$$;

drop trigger if exists bloqueios_criador on public.bloqueios;
create trigger bloqueios_criador
  before insert on public.bloqueios
  for each row execute function public.preencher_criador_bloqueio();

-- Bloqueios também entram no histórico de alterações
drop trigger if exists bloqueios_historico on public.bloqueios;
create trigger bloqueios_historico
  after insert or update or delete on public.bloqueios
  for each row execute function public.registrar_historico();

drop trigger if exists bloqueios_touch on public.bloqueios;
create trigger bloqueios_touch before update on public.bloqueios
  for each row execute function public.touch_updated_at();


-- 3) Trava: a mesma pessoa não pode ser alocada duas vezes no mesmo
-- horário — nem em outra obra, nem na mesma obra. Sem horário = dia todo.
create or replace function public.impedir_alocacao_duplicada()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  conflito record;
begin
  select a.*, o.nome as obra_nome
    into conflito
    from public.alocacoes a
    left join public.obras o on o.id = a.obra_id
   where a.id <> new.id
     and a.owner_id = new.owner_id
     and a.pessoa_id = new.pessoa_id
     and a.data_inicio <= new.data_fim
     and a.data_fim >= new.data_inicio
     and coalesce(a.hora_inicio, time '00:00') < coalesce(new.hora_fim, time '23:59:59')
     and coalesce(new.hora_inicio, time '00:00') < coalesce(a.hora_fim, time '23:59:59')
   limit 1;
  if found then
    raise exception 'Pessoa ja alocada nesse horario em % (% a %). Ajuste o dia/horario ou edite a alocacao existente.',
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
