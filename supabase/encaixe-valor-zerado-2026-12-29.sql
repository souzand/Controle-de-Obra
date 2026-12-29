-- Controle Innova Administrativo — encaixe com valor zerado (2026-12-29)
-- Rode UMA vez no SQL Editor do Supabase do CONTROLE DE OBRA
-- (conta souzand92@gmail.com). Pode rodar de novo sem problema.
-- NAO apaga nem altera nenhum registro.
--
-- Por que: subcontratado encaixado com valor zerado (ex.: Gilsinho
-- GAS, 30/12/2026, 119 Mann Hill Rd) nao aparecia no relatorio
-- Por obra nem nos demais locais, porque nenhum lancamento nascia.
-- Agora o encaixe gera o lancamento automatico mesmo zerado, e
-- quando o valor for preenchido no encaixe o mesmo lancamento e
-- atualizado, sem duplicar.
--
-- Lancamento MANUAL continua exigindo valor maior que zero.
-- As unicas excecoes zeradas sao os automaticos: o do valor da
-- obra e o do encaixe (lancamento ligado a uma alocacao).

begin;

create or replace function public.validar_valor_lancamento()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if coalesce(NEW.valor, 0) <= 0
     and coalesce(NEW.descricao, '') <> 'Valor da obra (automático)'
     and NEW.alocacao_id is null then
    raise exception 'Lançamento precisa de valor maior que zero.';
  end if;
  return NEW;
end;
$$;

drop trigger if exists lancamentos_valor_positivo on public.lancamentos;
create trigger lancamentos_valor_positivo
  before insert on public.lancamentos
  for each row execute function public.validar_valor_lancamento();

commit;

-- Conferencia (so leitura): deve voltar 1.
select count(*) as trava_valor_com_excecao_encaixe
from pg_trigger
where tgname = 'lancamentos_valor_positivo'
  and not tgisinternal;
