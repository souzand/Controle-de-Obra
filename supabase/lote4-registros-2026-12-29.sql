-- Controle de Obra — LOTE 4: nenhum registro suma (2026-12-29)
-- Rode UMA vez no SQL Editor do Supabase do CONTROLE DE OBRA
-- (conta souzand92@gmail.com). Pode rodar de novo sem problema.
-- Item 32 da auditoria: baixas, contas e transferências passam a
-- deixar histórico de quem criou/editou/excluiu (quem baixou e quem
-- estornou), igual a lançamentos e encaixes.
-- NÃO apaga nem altera nenhum registro: só cria os gatilhos de
-- histórico que faltavam.

begin;

-- A função registrar_historico() já existe (compartilhamento-e-historico.sql).
-- Se por algum motivo não existir, recria igual.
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

-- Baixas: quem baixou (insert), trocou de conta (update) e
-- estornou (delete) fica no Histórico e nas Ocorrências do dia.
drop trigger if exists baixas_historico on public.baixas;
create trigger baixas_historico
  after insert or update or delete on public.baixas
  for each row execute function public.registrar_historico();

-- Contas bancárias: criar, editar (saldo inicial, ativar/desativar)
-- e excluir fica registrado.
drop trigger if exists contas_bancarias_historico on public.contas_bancarias;
create trigger contas_bancarias_historico
  after insert or update or delete on public.contas_bancarias
  for each row execute function public.registrar_historico();

-- Transferências entre contas: criar, editar e excluir registrado.
drop trigger if exists transferencias_contas_historico on public.transferencias_contas;
create trigger transferencias_contas_historico
  after insert or update or delete on public.transferencias_contas
  for each row execute function public.registrar_historico();

commit;

-- Conferência: deve voltar 3 gatilhos de histórico do Lote 4.
select count(*) as gatilhos_historico_lote4
from pg_trigger
where tgname in ('baixas_historico','contas_bancarias_historico',
                 'transferencias_contas_historico')
  and not tgisinternal;
