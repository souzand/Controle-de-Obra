-- Controle Innova Administrativo — lancamento zerado, dois casos
-- (2026-12-29, arquivo atualizado: e ESTE o unico SQL a rodar;
-- substitui a versao anterior deste mesmo arquivo).
-- Rode UMA vez no SQL Editor do Supabase do CONTROLE DE OBRA
-- (conta souzand92@gmail.com). Pode rodar de novo sem problema.
-- NAO apaga nem altera nenhum registro.
--
-- Regra do Anderson: lancamento zerado so em dois casos automaticos:
-- (1) valor da obra ainda nao inserido (entrada "Valor da obra
--     (automatico)" zerada, visivel ate inserir o valor na aba
--     Obras ou no proprio lancamento);
-- (2) encaixe ainda sem valor (a pagar pessoa/subcontratado zerado,
--     visivel na obra e no Por obra ate lancar o valor no encaixe
--     ou no lancamento).
-- Lancamento MANUAL zerado continua proibido, na criacao e na edicao.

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
    raise exception 'Lançamento precisa de valor maior que zero. Zerado só nos dois casos automáticos: valor da obra e encaixe sem valor.';
  end if;
  return NEW;
end;
$$;

drop trigger if exists lancamentos_valor_positivo on public.lancamentos;
create trigger lancamentos_valor_positivo
  before insert or update on public.lancamentos
  for each row execute function public.validar_valor_lancamento();

commit;

-- Conferencia (so leitura): deve voltar 1.
select count(*) as trava_valor_zerado_dois_casos
from pg_trigger
where tgname = 'lancamentos_valor_positivo'
  and not tgisinternal;
