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
