-- Controle de Obra — pacote Cash Flow, relatórios e ponto (2026-12-23)
-- Rode no SQL Editor do Supabase do CONTROLE DE OBRA (não no do ponto).
-- Pode rodar mais de uma vez.

-- 1) Pessoa: categoria, data de início, e-mail do ponto, precisa bater ponto
alter table public.pessoas add column if not exists categoria text;
alter table public.pessoas add column if not exists data_inicio date;
alter table public.pessoas add column if not exists email_ponto text;
alter table public.pessoas add column if not exists precisa_ponto boolean not null default false;

-- 2) Subcontratado: categoria e data de início
alter table public.subcontratados add column if not exists categoria text;
alter table public.subcontratados add column if not exists data_inicio date;

-- 3) Alocação: valor do dia (padrão 320 / Runner 250 / manual)
alter table public.alocacoes add column if not exists valor_dia numeric(12,2);

-- 4) Lançamento: vencimento, competência, pessoa, alocação de origem,
--    valor já baixado e grupo de recorrência
alter table public.lancamentos add column if not exists data_vencimento date;
alter table public.lancamentos add column if not exists competencia text;
alter table public.lancamentos add column if not exists pessoa_id uuid
  references public.pessoas(id) on delete set null;
alter table public.lancamentos add column if not exists alocacao_id uuid
  references public.alocacoes(id) on delete set null;
alter table public.lancamentos add column if not exists valor_baixado numeric(12,2) not null default 0;
alter table public.lancamentos add column if not exists recorrencia_id uuid;
update public.lancamentos set data_vencimento = data where data_vencimento is null;
update public.lancamentos set competencia = to_char(data,'YYYY-MM') where competencia is null;

-- 5) Contas bancárias (aba Conta Cash Flow)
create table if not exists public.contas_bancarias (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  nome text not null,
  banco text,
  saldo_inicial numeric(12,2) not null default 0,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.contas_bancarias enable row level security;
drop policy if exists "equipe ve contas" on public.contas_bancarias;
create policy "equipe ve contas" on public.contas_bancarias
  for select to authenticated using (public.pode_acessar_dados(owner_id));
drop policy if exists "equipe edita contas" on public.contas_bancarias;
create policy "equipe edita contas" on public.contas_bancarias
  for all to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));
grant select, insert, update, delete on public.contas_bancarias to authenticated;

-- 6) Baixas (total ou parcial) de lançamentos numa conta
create table if not exists public.baixas (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  lancamento_id uuid not null references public.lancamentos(id) on delete cascade,
  conta_id uuid not null references public.contas_bancarias(id) on delete restrict,
  valor numeric(12,2) not null check (valor > 0),
  data_baixa date not null default current_date,
  criado_por_email text,
  created_at timestamptz not null default now()
);
alter table public.baixas enable row level security;
drop policy if exists "equipe ve baixas" on public.baixas;
create policy "equipe ve baixas" on public.baixas
  for select to authenticated using (public.pode_acessar_dados(owner_id));
drop policy if exists "equipe edita baixas" on public.baixas;
create policy "equipe edita baixas" on public.baixas
  for all to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));
grant select, insert, update, delete on public.baixas to authenticated;

-- 7) Transferências entre contas (não impacta relatório)
create table if not exists public.transferencias_contas (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  conta_origem_id uuid not null references public.contas_bancarias(id) on delete restrict,
  conta_destino_id uuid not null references public.contas_bancarias(id) on delete restrict,
  valor numeric(12,2) not null check (valor > 0),
  data date not null default current_date,
  descricao text,
  criado_por_email text,
  created_at timestamptz not null default now(),
  check (conta_origem_id <> conta_destino_id)
);
alter table public.transferencias_contas enable row level security;
drop policy if exists "equipe ve transferencias" on public.transferencias_contas;
create policy "equipe ve transferencias" on public.transferencias_contas
  for select to authenticated using (public.pode_acessar_dados(owner_id));
drop policy if exists "equipe edita transferencias" on public.transferencias_contas;
create policy "equipe edita transferencias" on public.transferencias_contas
  for all to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));
grant select, insert, update, delete on public.transferencias_contas to authenticated;

-- 8) Lançamento automático editado na mão (ex.: hora extra somada no valor)
--    não é sobrescrito pela sincronização da alocação.
alter table public.lancamentos add column if not exists manual boolean not null default false;

-- 9) Overhead/Administrativo recebe encaixe de funcionário sem prazo:
--    estende o fim para não travar alocação futura.
update public.obras set data_fim = date '2099-12-31'
 where lower(trim(nome)) in ('overhead','overhead/administrativo');

-- 10) Quem fechou a obra (cadastro separado, só nomes).
create table if not exists public.fechadores (
  id uuid primary key,
  owner_id uuid not null,
  nome text not null,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.fechadores enable row level security;
drop policy if exists fechadores_select on public.fechadores;
create policy fechadores_select on public.fechadores
  for select to authenticated using (public.pode_acessar_dados(owner_id));
drop policy if exists fechadores_all on public.fechadores;
create policy fechadores_all on public.fechadores
  for all to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));
grant select, insert, update, delete on public.fechadores to authenticated;

alter table public.obras
  add column if not exists fechador_id uuid references public.fechadores(id) on delete set null;

-- 11) Função neste encaixe (categoria do lançamento automático).
alter table public.alocacoes add column if not exists categoria text;

-- 12) Carro no lançamento (gasto por carro) e status Cancelada.
alter table public.lancamentos add column if not exists carro text;
alter table public.obras drop constraint if exists obras_status_check;
alter table public.obras add constraint obras_status_check
  check (status in ('planejada','andamento','pausada','concluida','cancelada'));
