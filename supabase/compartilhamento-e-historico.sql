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

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists equipe_touch on public.equipe_membros;
create trigger equipe_touch before update on public.equipe_membros
  for each row execute function public.touch_updated_at();
