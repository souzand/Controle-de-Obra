-- Controle Innova Administrativo — Tipo de contato (2026-12-29)
-- Rode UMA vez no SQL Editor do Supabase do Controle Innova
-- Administrativo (conta souzand92@gmail.com). Pode rodar de novo.
-- Separa contatos em equipe / subcontratado / cliente / fornecedor.
-- NÃO apaga nem move registros: só cria a coluna e classifica quem
-- já existe pelo comportamento atual (quem aparecia na Semana =
-- equipe; quem era "só registro" = cliente até o Anderson ajustar
-- no card; subcontratado cadastrado = subcontratado).

begin;

alter table public.pessoas
  add column if not exists tipo_contato text;
alter table public.subcontratados
  add column if not exists tipo_contato text;

update public.pessoas
   set tipo_contato = case when aparece_semana is false
                           then 'cliente' else 'equipe' end
 where tipo_contato is null
    or tipo_contato not in ('equipe','subcontratado','cliente','fornecedor');

update public.subcontratados
   set tipo_contato = 'subcontratado'
 where tipo_contato is null
    or tipo_contato not in ('equipe','subcontratado','cliente','fornecedor');

-- aparece_semana continua sincronizado para compatibilidade:
-- só equipe aparece no quadro de pessoas da Semana.
update public.pessoas
   set aparece_semana = (tipo_contato = 'equipe')
 where aparece_semana is distinct from (tipo_contato = 'equipe');

do $$
begin
  if not exists (select 1 from pg_constraint
                  where conname = 'pessoas_tipo_contato_check') then
    alter table public.pessoas
      add constraint pessoas_tipo_contato_check
      check (tipo_contato in ('equipe','subcontratado','cliente','fornecedor'));
  end if;
  if not exists (select 1 from pg_constraint
                  where conname = 'subcontratados_tipo_contato_check') then
    alter table public.subcontratados
      add constraint subcontratados_tipo_contato_check
      check (tipo_contato in ('equipe','subcontratado','cliente','fornecedor'));
  end if;
end $$;

commit;

-- Conferência: quantos contatos de cada tipo (pessoas + subcontratados)
select tipo_contato, count(*) as contatos
  from (select tipo_contato from public.pessoas
        union all
        select tipo_contato from public.subcontratados) t
 group by tipo_contato
 order by tipo_contato;
