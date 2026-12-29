-- Controle Innova Administrativo — Semana única (2026-12-29)
-- Rode UMA vez no SQL Editor do Supabase do Controle Innova
-- Administrativo (conta souzand92@gmail.com). Pode rodar de novo.
-- Cria a tabela de quem foi ADICIONADO manualmente em cada semana
-- (botão "+ Adicionar pessoa" / "⇄ Trocar" na Semana da equipe).
-- Quem tem encaixe ou bloqueio na semana aparece sozinho, sem
-- precisar desta tabela. NÃO apaga nem move nenhum registro.

begin;

create table if not exists public.semana_pessoas (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null,
  semana_inicio date not null,          -- segunda-feira da semana
  pessoa_id uuid references public.pessoas(id) on delete cascade,
  subcontratado_id uuid references public.subcontratados(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint semana_pessoas_um_contato_check
    check ((pessoa_id is null) <> (subcontratado_id is null))
);

-- A mesma pessoa não entra duas vezes na mesma semana.
create unique index if not exists semana_pessoas_pessoa_unica_idx
  on public.semana_pessoas (owner_id, semana_inicio, pessoa_id)
  where pessoa_id is not null;
create unique index if not exists semana_pessoas_sub_unico_idx
  on public.semana_pessoas (owner_id, semana_inicio, subcontratado_id)
  where subcontratado_id is not null;

-- Referência tem que ser do mesmo dono (regra do lote 1).
create or replace function public.validar_semana_pessoas_dono()
returns trigger
language plpgsql
as $$
begin
  if new.pessoa_id is not null and not exists (
       select 1 from public.pessoas p
        where p.id = new.pessoa_id and p.owner_id = new.owner_id) then
    raise exception 'Pessoa de outro dono nao pode entrar na semana.';
  end if;
  if new.subcontratado_id is not null and not exists (
       select 1 from public.subcontratados s
        where s.id = new.subcontratado_id and s.owner_id = new.owner_id) then
    raise exception 'Subcontratado de outro dono nao pode entrar na semana.';
  end if;
  return new;
end;
$$;

drop trigger if exists semana_pessoas_dono on public.semana_pessoas;
create trigger semana_pessoas_dono
  before insert or update on public.semana_pessoas
  for each row execute function public.validar_semana_pessoas_dono();

grant select, insert, update, delete on public.semana_pessoas to authenticated;
alter table public.semana_pessoas enable row level security;

drop policy if exists "semana_pessoas: equipe ve" on public.semana_pessoas;
create policy "semana_pessoas: equipe ve" on public.semana_pessoas
  for select to authenticated using (public.pode_acessar_dados(owner_id));
drop policy if exists "semana_pessoas: equipe cria" on public.semana_pessoas;
create policy "semana_pessoas: equipe cria" on public.semana_pessoas
  for insert to authenticated with check (public.pode_editar_dados(owner_id));
drop policy if exists "semana_pessoas: equipe edita" on public.semana_pessoas;
create policy "semana_pessoas: equipe edita" on public.semana_pessoas
  for update to authenticated
  using (public.pode_editar_dados(owner_id))
  with check (public.pode_editar_dados(owner_id));
drop policy if exists "semana_pessoas: equipe exclui" on public.semana_pessoas;
create policy "semana_pessoas: equipe exclui" on public.semana_pessoas
  for delete to authenticated using (public.pode_editar_dados(owner_id));

drop trigger if exists semana_pessoas_historico on public.semana_pessoas;
create trigger semana_pessoas_historico
  after insert or update or delete on public.semana_pessoas
  for each row execute function public.registrar_historico();

commit;

-- Conferência: tabela criada (1) e quantos adicionados já existem.
select
  (select count(*) from information_schema.tables
    where table_schema = 'public' and table_name = 'semana_pessoas')
    as tabela_semana_pessoas,
  (select count(*) from public.semana_pessoas) as adicionados_nas_semanas;
