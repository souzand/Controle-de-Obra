-- Controle de Obra — banco de dados no Supabase
-- Como usar: no painel do Supabase, abra "SQL Editor", cole este arquivo
-- inteiro e clique em "Run". Depois ative o login por e-mail em
-- Authentication > Providers > Email.

create extension if not exists pgcrypto;

-- Pessoas que trabalham nas obras
create table if not exists public.pessoas (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nome text not null,
  funcao text not null default '',
  telefone text not null default '',
  observacoes text not null default '',
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Obras: onde é, cliente, início e término
create table if not exists public.obras (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nome text not null,
  cliente text not null default '',
  endereco text not null default '',
  cidade text not null default '',
  data_inicio date not null,
  data_fim date not null,
  status text not null default 'planejada'
    check (status in ('planejada', 'andamento', 'pausada', 'concluida')),
  cor text not null default '#b45309',
  observacoes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (data_fim >= data_inicio)
);

-- Alocações: qual pessoa está em qual obra, de que dia a que dia.
-- É esta tabela que monta a agenda da semana e mostra os dias livres.
create table if not exists public.alocacoes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  pessoa_id uuid not null references public.pessoas (id) on delete cascade,
  obra_id uuid not null references public.obras (id) on delete cascade,
  data_inicio date not null,
  data_fim date not null,
  observacoes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (data_fim >= data_inicio)
);

create index if not exists pessoas_owner_idx on public.pessoas (owner_id);
create index if not exists obras_owner_datas_idx on public.obras (owner_id, data_inicio, data_fim);
create index if not exists alocacoes_owner_datas_idx on public.alocacoes (owner_id, data_inicio, data_fim);
create index if not exists alocacoes_pessoa_idx on public.alocacoes (pessoa_id, data_inicio, data_fim);
create index if not exists alocacoes_obra_idx on public.alocacoes (obra_id);

-- Permissões da API: só usuários logados (authenticated) acessam as tabelas.
-- Sem estes GRANTs o PostgREST devolve "permission denied", mesmo com RLS.
-- Nada é liberado para anon (visitante sem login).
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.pessoas to authenticated;
grant select, insert, update, delete on public.obras to authenticated;
grant select, insert, update, delete on public.alocacoes to authenticated;

-- Segurança (RLS): cada usuário só enxerga e altera os próprios dados.
-- É isso que permite usar a chave pública anon/publishable no app.
alter table public.pessoas enable row level security;
alter table public.obras enable row level security;
alter table public.alocacoes enable row level security;

drop policy if exists "pessoas: dono faz tudo" on public.pessoas;
create policy "pessoas: dono faz tudo" on public.pessoas
  for all to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

drop policy if exists "obras: dono faz tudo" on public.obras;
create policy "obras: dono faz tudo" on public.obras
  for all to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

drop policy if exists "alocacoes: dono faz tudo" on public.alocacoes;
create policy "alocacoes: dono faz tudo" on public.alocacoes
  for all to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- Mantém updated_at atualizado
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists pessoas_touch on public.pessoas;
create trigger pessoas_touch before update on public.pessoas
  for each row execute function public.touch_updated_at();

drop trigger if exists obras_touch on public.obras;
create trigger obras_touch before update on public.obras
  for each row execute function public.touch_updated_at();

drop trigger if exists alocacoes_touch on public.alocacoes;
create trigger alocacoes_touch before update on public.alocacoes
  for each row execute function public.touch_updated_at();
-- Controle de Obra — acesso compartilhado por e-mail + histórico de alterações
-- Como usar: no Supabase, abra "SQL Editor", cole este arquivo inteiro e
-- clique em "Run". Pode rodar mais de uma vez sem duplicar nada.
--
-- O que muda:
-- 1) Tabela equipe_membros: o dono convida outros e-mails (ex.: o Luziz).
--    Quem for convidado entra com o próprio login e vê/edita os MESMOS
--    dados (pessoas, obras e alocações) do dono, conforme o papel:
--    admin (gerencia acessos e edita), editor (edita) ou leitor (só vê).
-- 2) Tabela historico_alteracoes: toda criação, edição e exclusão em
--    pessoas, obras, alocacoes e equipe_membros fica registrada com
--    quem fez (id + e-mail), quando, e os dados antes/depois.
--    O registro é feito por gatilho no banco: não dá para apagar nem
--    alterar o histórico pelo aplicativo.

create extension if not exists pgcrypto;

-- Quem tem acesso aos dados de quem
create table if not exists public.equipe_membros (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  member_email text not null,
  member_user_id uuid references auth.users (id) on delete set null,
  papel text not null default 'editor'
    check (papel in ('admin', 'editor', 'leitor')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists equipe_owner_email_uidx
  on public.equipe_membros (owner_id, lower(member_email));
create index if not exists equipe_member_user_idx
  on public.equipe_membros (member_user_id);

-- Histórico (log) de alterações
create table if not exists public.historico_alteracoes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null,
  tabela text not null,
  registro_id uuid,
  acao text not null check (acao in ('insert', 'update', 'delete')),
  usuario_id uuid,
  usuario_email text not null default '',
  dados_anteriores jsonb,
  dados_novos jsonb,
  created_at timestamptz not null default now()
);

create index if not exists historico_owner_data_idx
  on public.historico_alteracoes (owner_id, created_at desc);

-- Funções de apoio (security definer para não entrar em recursão de RLS)
create or replace function public.pode_acessar_dados(p_owner uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select auth.uid() = p_owner
      or exists (
        select 1 from public.equipe_membros m
        where m.owner_id = p_owner and m.member_user_id = auth.uid()
      );
$$;

create or replace function public.pode_editar_dados(p_owner uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select auth.uid() = p_owner
      or exists (
        select 1 from public.equipe_membros m
        where m.owner_id = p_owner
          and m.member_user_id = auth.uid()
          and m.papel in ('admin', 'editor')
      );
$$;

create or replace function public.eh_admin_da_equipe(p_owner uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select auth.uid() = p_owner
      or exists (
        select 1 from public.equipe_membros m
        where m.owner_id = p_owner
          and m.member_user_id = auth.uid()
          and m.papel = 'admin'
      );
$$;

-- Permissões da API (RLS abaixo decide linha a linha)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.pessoas to authenticated;
grant select, insert, update, delete on public.obras to authenticated;
grant select, insert, update, delete on public.alocacoes to authenticated;
grant select, insert, update, delete on public.equipe_membros to authenticated;
grant select on public.historico_alteracoes to authenticated;

alter table public.equipe_membros enable row level security;
alter table public.historico_alteracoes enable row level security;

-- Dados compartilhados: dono + membros veem; dono/admin/editor alteram
do $$
declare t text;
begin
  foreach t in array array['pessoas', 'obras', 'alocacoes'] loop
    execute format('drop policy if exists "%s: dono faz tudo" on public.%I', t, t);
    execute format('drop policy if exists "%s: equipe ve" on public.%I', t, t);
    execute format('drop policy if exists "%s: equipe cria" on public.%I', t, t);
    execute format('drop policy if exists "%s: equipe edita" on public.%I', t, t);
    execute format('drop policy if exists "%s: equipe exclui" on public.%I', t, t);
    execute format(
      'create policy "%s: equipe ve" on public.%I for select to authenticated using (public.pode_acessar_dados(owner_id))', t, t);
    execute format(
      'create policy "%s: equipe cria" on public.%I for insert to authenticated with check (public.pode_editar_dados(owner_id))', t, t);
    execute format(
      'create policy "%s: equipe edita" on public.%I for update to authenticated using (public.pode_editar_dados(owner_id)) with check (public.pode_editar_dados(owner_id))', t, t);
    execute format(
      'create policy "%s: equipe exclui" on public.%I for delete to authenticated using (public.pode_editar_dados(owner_id))', t, t);
  end loop;
end $$;

-- Membros: dono/admin gerencia; convidado enxerga o convite e o aceita
-- ao entrar (o app liga o member_user_id ao e-mail convidado).
drop policy if exists "equipe: ve" on public.equipe_membros;
create policy "equipe: ve" on public.equipe_membros
  for select to authenticated
  using (
    owner_id = auth.uid()
    or member_user_id = auth.uid()
    or lower(member_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

drop policy if exists "equipe: convida" on public.equipe_membros;
create policy "equipe: convida" on public.equipe_membros
  for insert to authenticated
  with check (public.eh_admin_da_equipe(owner_id));

drop policy if exists "equipe: gerencia" on public.equipe_membros;
create policy "equipe: gerencia" on public.equipe_membros
  for update to authenticated
  using (public.eh_admin_da_equipe(owner_id))
  with check (public.eh_admin_da_equipe(owner_id));

drop policy if exists "equipe: aceita convite" on public.equipe_membros;
create policy "equipe: aceita convite" on public.equipe_membros
  for update to authenticated
  using (
    member_user_id is null
    and lower(member_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  )
  with check (member_user_id = auth.uid());

drop policy if exists "equipe: remove" on public.equipe_membros;
create policy "equipe: remove" on public.equipe_membros
  for delete to authenticated
  using (public.eh_admin_da_equipe(owner_id));

-- Histórico: equipe lê; ninguém escreve/apaga pelo app (só o gatilho)
drop policy if exists "historico: equipe ve" on public.historico_alteracoes;
create policy "historico: equipe ve" on public.historico_alteracoes
  for select to authenticated
  using (public.pode_acessar_dados(owner_id));

-- Gatilho que grava quem fez cada alteração
create or replace function public.registrar_historico()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_owner uuid;
  v_id uuid;
begin
  if TG_OP = 'DELETE' then
    v_owner := OLD.owner_id;
    v_id := OLD.id;
  else
    v_owner := NEW.owner_id;
    v_id := NEW.id;
  end if;

  insert into public.historico_alteracoes (
    owner_id, tabela, registro_id, acao,
    usuario_id, usuario_email, dados_anteriores, dados_novos
  ) values (
    v_owner,
    TG_TABLE_NAME,
    v_id,
    lower(TG_OP),
    auth.uid(),
    coalesce(auth.jwt() ->> 'email', ''),
    case when TG_OP in ('UPDATE', 'DELETE') then to_jsonb(OLD) end,
    case when TG_OP in ('INSERT', 'UPDATE') then to_jsonb(NEW) end
  );

  if TG_OP = 'DELETE' then
    return OLD;
  end if;
  return NEW;
end;
$$;

drop trigger if exists pessoas_historico on public.pessoas;
create trigger pessoas_historico
  after insert or update or delete on public.pessoas
  for each row execute function public.registrar_historico();

drop trigger if exists obras_historico on public.obras;
create trigger obras_historico
  after insert or update or delete on public.obras
  for each row execute function public.registrar_historico();

drop trigger if exists alocacoes_historico on public.alocacoes;
create trigger alocacoes_historico
  after insert or update or delete on public.alocacoes
  for each row execute function public.registrar_historico();

drop trigger if exists equipe_historico on public.equipe_membros;
create trigger equipe_historico
  after insert or update or delete on public.equipe_membros
  for each row execute function public.registrar_historico();

drop trigger if exists equipe_touch on public.equipe_membros;
create trigger equipe_touch before update on public.equipe_membros
  for each row execute function public.touch_updated_at();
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


-- ============================================================
-- Financeiro por obra + hora extra (mesmo conteúdo de
-- supabase/atualizacao-financeiro-e-hora-extra.sql)
-- ============================================================
-- clique em "Run". Pode rodar mais de uma vez sem duplicar nada.
--
-- O que muda:
-- 1) Tabela lancamentos: entradas e saídas dentro de cada obra
--    (inclusive no projeto Overhead, para custos diretos da empresa),
--    com tipo, categoria, data, valor em US$ e descrição.
-- 2) Tabela categorias_financeiras: categorias novas cadastradas pelo
--    usuário, além das padrão do app.
-- 3) Alocações ganham hora_extra (ex.: 1 ou 1.5), escolhida em lista
--    suspensa no app.
-- Excluir um lançamento apaga o dado, mas o histórico guarda quem
-- criou e quem apagou (triggers de historico_alteracoes).

-- 1) Hora extra na alocação
alter table public.alocacoes
  add column if not exists hora_extra numeric(5,2) not null default 0;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'alocacoes_hora_extra_valida'
  ) then
    alter table public.alocacoes
      add constraint alocacoes_hora_extra_valida
      check (hora_extra >= 0 and hora_extra <= 24);
  end if;
end $$;

-- 2) Categorias financeiras cadastradas pelo usuário
create table if not exists public.categorias_financeiras (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  tipo text not null check (tipo in ('entrada','saida')),
  nome text not null,
  criado_por_id uuid default auth.uid(),
  criado_por_email text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists categorias_financeiras_unica_idx
  on public.categorias_financeiras (owner_id, tipo, lower(nome));

-- 3) Lançamentos (entradas e saídas) por obra
create table if not exists public.lancamentos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  obra_id uuid not null references public.obras (id) on delete cascade,
  tipo text not null check (tipo in ('entrada','saida')),
  categoria text not null,
  data date not null,
  valor numeric(12,2) not null default 0 check (valor >= 0),
  descricao text not null default '',
  criado_por_id uuid default auth.uid(),
  criado_por_email text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists lancamentos_owner_obra_data_idx
  on public.lancamentos (owner_id, obra_id, data);

grant select, insert, update, delete on public.categorias_financeiras to authenticated;
grant select, insert, update, delete on public.lancamentos to authenticated;

alter table public.categorias_financeiras enable row level security;
alter table public.lancamentos enable row level security;

-- Mesma regra dos outros dados: equipe vê; dono/admin/editor altera
drop policy if exists "categorias: equipe ve" on public.categorias_financeiras;
create policy "categorias: equipe ve" on public.categorias_financeiras
  for select to authenticated
  using (public.pode_acessar_dados(owner_id));

drop policy if exists "categorias: equipe cria" on public.categorias_financeiras;
create policy "categorias: equipe cria" on public.categorias_financeiras
  for insert to authenticated
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "categorias: equipe edita" on public.categorias_financeiras;
create policy "categorias: equipe edita" on public.categorias_financeiras
  for update to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "categorias: equipe exclui" on public.categorias_financeiras;
create policy "categorias: equipe exclui" on public.categorias_financeiras
  for delete to authenticated
  using (public.pode_editar_dados(owner_id));

drop policy if exists "lancamentos: equipe ve" on public.lancamentos;
create policy "lancamentos: equipe ve" on public.lancamentos
  for select to authenticated
  using (public.pode_acessar_dados(owner_id));

drop policy if exists "lancamentos: equipe cria" on public.lancamentos;
create policy "lancamentos: equipe cria" on public.lancamentos
  for insert to authenticated
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "lancamentos: equipe edita" on public.lancamentos;
create policy "lancamentos: equipe edita" on public.lancamentos
  for update to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));

drop policy if exists "lancamentos: equipe exclui" on public.lancamentos;
create policy "lancamentos: equipe exclui" on public.lancamentos
  for delete to authenticated
  using (public.pode_editar_dados(owner_id));

-- Quem criou fica gravado pelo banco (não dá para forjar pelo app)
create or replace function public.preencher_criador_registro()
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

drop trigger if exists categorias_criador on public.categorias_financeiras;
create trigger categorias_criador
  before insert on public.categorias_financeiras
  for each row execute function public.preencher_criador_registro();

drop trigger if exists lancamentos_criador on public.lancamentos;
create trigger lancamentos_criador
  before insert on public.lancamentos
  for each row execute function public.preencher_criador_registro();

-- Histórico: quem criou, editou e apagou fica registrado
drop trigger if exists categorias_historico on public.categorias_financeiras;
create trigger categorias_historico
  after insert or update or delete on public.categorias_financeiras
  for each row execute function public.registrar_historico();

drop trigger if exists lancamentos_historico on public.lancamentos;
create trigger lancamentos_historico
  after insert or update or delete on public.lancamentos
  for each row execute function public.registrar_historico();

drop trigger if exists categorias_touch on public.categorias_financeiras;
create trigger categorias_touch before update on public.categorias_financeiras
  for each row execute function public.touch_updated_at();

drop trigger if exists lancamentos_touch on public.lancamentos;
create trigger lancamentos_touch before update on public.lancamentos
  for each row execute function public.touch_updated_at();

-- ============================================================
-- Comprovante (foto/PDF) nos lançamentos — mesmo conteúdo de
-- supabase/atualizacao-upload-lancamentos.sql
-- ============================================================
-- Controle de Obra — comprovante (foto ou PDF) nos lançamentos de
-- entradas e saídas, válido para todas as obras e para o Overhead.
--
-- Rode este arquivo inteiro no SQL Editor do Supabase (Dashboard >
-- SQL Editor > New query > colar > Run). Pode rodar mais de uma vez.
--
-- Pré-requisitos: compartilhamento-e-historico.sql e
-- atualizacao-financeiro-e-hora-extra.sql já executados.
--
-- O que ele faz:
-- 1) Adiciona em lancamentos as colunas do arquivo (caminho, nome,
--    tipo e tamanho). O arquivo em si NÃO fica na tabela.
-- 2) Cria a pasta privada "lancamentos" no Supabase Storage
--    (1 GB grátis, separado dos 500 MB do banco), com limite de
--    5 MB por arquivo e só foto (JPEG/PNG/WebP) ou PDF.
--    O app reduz/comprime a foto antes de enviar.
-- 3) Permissões: só quem tem acesso à equipe vê e baixa os arquivos;
--    só dono/admin/editor envia ou apaga. Nada é público.
--    O caminho do arquivo começa com o id do dono dos dados:
--    <owner_id>/<obra_id>/<lancamento_id>.jpg
--
-- Ao excluir um lançamento, o app apaga o arquivo junto para liberar
-- espaço; quem criou e quem apagou continua no historico_alteracoes
-- (o log guarda o nome do arquivo, mas não o arquivo em si).

alter table public.lancamentos
  add column if not exists arquivo_path text,
  add column if not exists arquivo_nome text not null default '',
  add column if not exists arquivo_tipo text not null default '',
  add column if not exists arquivo_tamanho bigint not null default 0;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'lancamentos', 'lancamentos', false, 5242880,
  array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']
)
on conflict (id) do update
  set public = false,
      file_size_limit = 5242880,
      allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp', 'application/pdf'];

drop policy if exists "lancamentos arquivos: equipe ve e baixa" on storage.objects;
create policy "lancamentos arquivos: equipe ve e baixa"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'lancamentos'
    and public.pode_acessar_dados(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "lancamentos arquivos: equipe envia" on storage.objects;
create policy "lancamentos arquivos: equipe envia"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "lancamentos arquivos: equipe atualiza" on storage.objects;
create policy "lancamentos arquivos: equipe atualiza"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  )
  with check (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "lancamentos arquivos: equipe apaga" on storage.objects;
create policy "lancamentos arquivos: equipe apaga"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  );

-- ============================================================
-- Movimentação sem campo de valor — mesmo conteúdo de
-- supabase/atualizacao-movimentacao-sem-valor.sql
-- ============================================================
-- Controle de Obra — aba Movimentação sem campo de valor.
--
-- Rode este arquivo inteiro no SQL Editor do Supabase (Dashboard >
-- SQL Editor > New query > colar > Run). Pode rodar mais de uma vez.
--
-- A movimentação (entrada/saída) não tem mais campo de valor: a data
-- é a do dia do lançamento e o registro guarda tipo, obra/Overhead,
-- categoria, descrição e o comprovante (foto/PDF). Por isso a coluna
-- valor passa a aceitar 0. Registros antigos com valor continuam
-- como estão.

alter table public.lancamentos
  drop constraint if exists lancamentos_valor_check;

alter table public.lancamentos
  alter column valor set default 0;

alter table public.lancamentos
  add constraint lancamentos_valor_check check (valor >= 0);

-- ============================================================
-- Períodos, subcontratados e valores (mesmo conteúdo de
-- supabase/atualizacao-periodos-e-subcontratados.sql)
-- ============================================================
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
