-- Controle de Obra — entradas/saídas por obra + categorias + hora extra
-- Como usar: no Supabase, abra "SQL Editor", cole este arquivo inteiro e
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
  valor numeric(12,2) not null check (valor > 0),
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
