-- Controle de Obra — Contatos (só registro) + Lembretes (2026-12-26)
-- Rode no SQL Editor do Supabase do CONTROLE DE OBRA (não no do ponto).
-- Pode rodar mais de uma vez.

-- 1) Pessoa pode ser só registro: não aparece na Semana da equipe,
--    fica com nome/telefone para os lembretes. Quem já existe continua aparecendo.
alter table public.pessoas
  add column if not exists aparece_semana boolean not null default true;

-- 2) Lembretes: o que fazer, dia de lembrar, obra, pessoa/subcontratado, observações
create table if not exists public.lembretes (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  texto text not null,
  data_lembrar date not null,
  obra_id uuid references public.obras(id) on delete set null,
  pessoa_id uuid references public.pessoas(id) on delete set null,
  subcontratado_id uuid references public.subcontratados(id) on delete set null,
  observacoes text not null default '',
  feito boolean not null default false,
  criado_por_id uuid,
  criado_por_email text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.lembretes enable row level security;
drop policy if exists "lembretes: equipe ve" on public.lembretes;
create policy "lembretes: equipe ve" on public.lembretes
  for select to authenticated using (public.pode_acessar_dados(owner_id));
drop policy if exists "lembretes: equipe cria" on public.lembretes;
create policy "lembretes: equipe cria" on public.lembretes
  for insert to authenticated with check (public.pode_editar_dados(owner_id));
drop policy if exists "lembretes: equipe edita" on public.lembretes;
create policy "lembretes: equipe edita" on public.lembretes
  for update to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));
drop policy if exists "lembretes: equipe exclui" on public.lembretes;
create policy "lembretes: equipe exclui" on public.lembretes
  for delete to authenticated using (public.pode_editar_dados(owner_id));
grant select, insert, update, delete on public.lembretes to authenticated;

-- Quem criou + histórico de alterações + updated_at, como nas outras tabelas
drop trigger if exists lembretes_criador on public.lembretes;
create trigger lembretes_criador
  before insert on public.lembretes
  for each row execute function public.preencher_criador_bloqueio();
drop trigger if exists lembretes_historico on public.lembretes;
create trigger lembretes_historico
  after insert or update or delete on public.lembretes
  for each row execute function public.registrar_historico();
drop trigger if exists lembretes_touch on public.lembretes;
create trigger lembretes_touch before update on public.lembretes
  for each row execute function public.touch_updated_at();
