-- Controle de Obra — LOTE 2: duplicidades (2026-12-29)
-- Rode UMA vez no SQL Editor do Supabase do CONTROLE DE OBRA
-- (conta souzand92@gmail.com). Pode rodar de novo sem problema.
-- Itens da auditoria: 1 a 7 (categorias), 8 a 11 (pessoas),
-- 16 (Overhead por marca interna), 41 (agrupar por ID, no app),
-- carros sem código e documento/e-mail no card.
-- NÃO apaga lançamentos, encaixes nem pessoas: só normaliza grafias
-- (Combustivel -> Combustível, 002-Ford Transit 150 -> Ford Transit 150),
-- remove cadastro de categoria duplicado/órfão e cria as travas.

begin;

-- ============================================================
-- 0) Colunas novas: documento da pessoa, e-mail do subcontratado
--    e a marca interna do Overhead.
-- ============================================================
alter table public.pessoas
  add column if not exists documento text not null default '';
alter table public.subcontratados
  add column if not exists email text not null default '';
alter table public.obras
  add column if not exists eh_overhead boolean not null default false;

-- Chave canônica: ignora acento, caixa e espaços (inclusive ao
-- redor de "/" e "-"). É a mesma regra do app.
create or replace function public.chave_canonica(t text)
returns text
language sql
immutable
as $$
  select regexp_replace(
           regexp_replace(
             regexp_replace(
               translate(lower(btrim(coalesce(t,''))),
                 'áàâãäéèêëíìîïóòôõöúùûüçñ',
                 'aaaaaeeeeiiiiooooouuuucn'),
               '\s+', ' ', 'g'),
             '\s*/\s*', '/', 'g'),
           '\s*-\s*', '-', 'g')
$$;

-- ============================================================
-- 1) Categorias: grafia certa em lançamentos, encaixes e
--    subcontratados. Combustivel (40 lançamentos) vira
--    Combustível; idem as outras grafias das importações.
--    Categoria NÃO fica presa a tipo: vale entrada e saída.
-- ============================================================
with mapa(chave, canonica) as (values
  ('combustivel','Combustível'),
  ('troca de oleo','Troca de Óleo'),
  ('materias','Materiais'),
  ('materiais','Materiais'),
  ('mao de obra','Mão de Obra'),
  ('salario dono','Salário dono'),
  ('alimentacao','Alimentação'),
  ('licencas e taxas','Licenças e Taxas'),
  ('pedagio/ezpass','Pedágio / EZPass'),
  ('terceirizacao','Terceirização'),
  ('manutencao','Manutenção'),
  ('comissao','Comissão'),
  ('aquisicoes','Aquisições'),
  ('transferencia','Transferência'),
  ('anteriores-entrada/despesa','Anteriores - Entrada/Despesa'),
  ('despesas gerais negocio','Despesas gerais do negócio'),
  ('despesas gerais do negocio','Despesas gerais do negócio'),
  ('seguro-mao de obra','Seguro - Mão de obra'),
  ('seguro-exceto mao de obra','Seguro - Exceto mão de obra'),
  ('conta telefonica-internet','Conta telefônica - Internet'),
  ('credito para empresa','Crédito para empresa'),
  ('receita do trabalho','Receita do Trabalho'),
  ('subcontratados','SubContratados'),
  ('custos administrativos','Custos administrativos'),
  ('dumpster/descarte','Dumpster / Descarte'),
  ('aluguel de equipamento','Aluguel de Equipamento'),
  ('aluguel (warehouse)','Aluguel (warehouse)'),
  ('erro/correcao','Erro/Correção')
)
update public.lancamentos l
   set categoria = m.canonica
  from mapa m
 where public.chave_canonica(l.categoria) = m.chave
   and l.categoria is distinct from m.canonica;

with mapa(chave, canonica) as (values
  ('combustivel','Combustível'),('troca de oleo','Troca de Óleo'),
  ('materias','Materiais'),('materiais','Materiais'),
  ('mao de obra','Mão de Obra'),('salario dono','Salário dono'),
  ('alimentacao','Alimentação'),('licencas e taxas','Licenças e Taxas'),
  ('pedagio/ezpass','Pedágio / EZPass'),('terceirizacao','Terceirização'),
  ('manutencao','Manutenção'),('comissao','Comissão'),
  ('aquisicoes','Aquisições'),('transferencia','Transferência'),
  ('anteriores-entrada/despesa','Anteriores - Entrada/Despesa'),
  ('despesas gerais negocio','Despesas gerais do negócio'),
  ('despesas gerais do negocio','Despesas gerais do negócio'),
  ('seguro-mao de obra','Seguro - Mão de obra'),
  ('seguro-exceto mao de obra','Seguro - Exceto mão de obra'),
  ('conta telefonica-internet','Conta telefônica - Internet'),
  ('credito para empresa','Crédito para empresa'),
  ('receita do trabalho','Receita do Trabalho'),
  ('subcontratados','SubContratados'),
  ('custos administrativos','Custos administrativos'),
  ('dumpster/descarte','Dumpster / Descarte'),
  ('aluguel de equipamento','Aluguel de Equipamento'),
  ('aluguel (warehouse)','Aluguel (warehouse)'),
  ('erro/correcao','Erro/Correção')
)
update public.alocacoes a
   set categoria = m.canonica
  from mapa m
 where a.categoria is not null
   and public.chave_canonica(a.categoria) = m.chave
   and a.categoria is distinct from m.canonica;

with mapa(chave, canonica) as (values
  ('combustivel','Combustível'),('troca de oleo','Troca de Óleo'),
  ('materias','Materiais'),('materiais','Materiais'),
  ('mao de obra','Mão de Obra'),('salario dono','Salário dono'),
  ('alimentacao','Alimentação'),('licencas e taxas','Licenças e Taxas'),
  ('pedagio/ezpass','Pedágio / EZPass'),('terceirizacao','Terceirização'),
  ('manutencao','Manutenção'),('comissao','Comissão'),
  ('aquisicoes','Aquisições'),('transferencia','Transferência'),
  ('anteriores-entrada/despesa','Anteriores - Entrada/Despesa'),
  ('despesas gerais negocio','Despesas gerais do negócio'),
  ('despesas gerais do negocio','Despesas gerais do negócio'),
  ('seguro-mao de obra','Seguro - Mão de obra'),
  ('seguro-exceto mao de obra','Seguro - Exceto mão de obra'),
  ('conta telefonica-internet','Conta telefônica - Internet'),
  ('credito para empresa','Crédito para empresa'),
  ('receita do trabalho','Receita do Trabalho'),
  ('subcontratados','SubContratados'),
  ('custos administrativos','Custos administrativos'),
  ('dumpster/descarte','Dumpster / Descarte'),
  ('aluguel de equipamento','Aluguel de Equipamento'),
  ('aluguel (warehouse)','Aluguel (warehouse)'),
  ('erro/correcao','Erro/Correção')
)
update public.subcontratados x
   set categoria = m.canonica
  from mapa m
 where x.categoria is not null
   and public.chave_canonica(x.categoria) = m.chave
   and x.categoria is distinct from m.canonica;

-- Cadastro de categorias: um só por chave canônica (sem duplicar
-- entrada × saída). Normaliza o nome e apaga os repetidos.
with mapa(chave, canonica) as (values
  ('combustivel','Combustível'),('troca de oleo','Troca de Óleo'),
  ('materias','Materiais'),('materiais','Materiais'),
  ('mao de obra','Mão de Obra'),('salario dono','Salário dono'),
  ('alimentacao','Alimentação'),('licencas e taxas','Licenças e Taxas'),
  ('pedagio/ezpass','Pedágio / EZPass'),('terceirizacao','Terceirização'),
  ('manutencao','Manutenção'),('comissao','Comissão'),
  ('aquisicoes','Aquisições'),('transferencia','Transferência'),
  ('anteriores-entrada/despesa','Anteriores - Entrada/Despesa'),
  ('despesas gerais negocio','Despesas gerais do negócio'),
  ('despesas gerais do negocio','Despesas gerais do negócio'),
  ('seguro-mao de obra','Seguro - Mão de obra'),
  ('seguro-exceto mao de obra','Seguro - Exceto mão de obra'),
  ('conta telefonica-internet','Conta telefônica - Internet'),
  ('credito para empresa','Crédito para empresa'),
  ('receita do trabalho','Receita do Trabalho'),
  ('subcontratados','SubContratados'),
  ('custos administrativos','Custos administrativos'),
  ('dumpster/descarte','Dumpster / Descarte'),
  ('aluguel de equipamento','Aluguel de Equipamento'),
  ('aluguel (warehouse)','Aluguel (warehouse)'),
  ('erro/correcao','Erro/Correção')
)
update public.categorias_financeiras c
   set nome = m.canonica
  from mapa m
 where public.chave_canonica(c.nome) = m.chave
   and c.nome is distinct from m.canonica;

delete from public.categorias_financeiras c
 where exists (
   select 1 from public.categorias_financeiras o
    where o.owner_id = c.owner_id
      and public.chave_canonica(o.nome) = public.chave_canonica(c.nome)
      and (o.created_at, o.id) < (c.created_at, c.id)
 );

-- Órfãs sem lançamento que já estão na lista fixa do app somem do
-- cadastro (o menu continua mostrando pela lista fixa, uma vez só).
delete from public.categorias_financeiras c
 where public.chave_canonica(c.nome) in (
         'anteriores-entrada/despesa','combustivel','troca de oleo',
         'materiais','mao de obra','receita do trabalho','transferencia')
   and not exists (
     select 1 from public.lancamentos l
      where l.owner_id = c.owner_id
        and public.chave_canonica(l.categoria) = public.chave_canonica(c.nome));

-- Trava: nunca mais duas categorias com a mesma chave (com/sem
-- acento, entrada ou saída) para o mesmo dono.
drop index if exists public.categorias_financeiras_unica_idx;
create unique index if not exists categorias_financeiras_chave_idx
  on public.categorias_financeiras (owner_id, public.chave_canonica(nome));

-- ============================================================
-- 2) Carros: salvar só o nome, sem código (002-Ford Transit 150
--    vira Ford Transit 150) nos lançamentos existentes.
-- ============================================================
update public.lancamentos
   set carro = btrim(regexp_replace(carro, '^\d+\s*-\s*', ''))
 where carro is not null
   and carro ~ '^\d+\s*-\s*';

-- ============================================================
-- 3) Overhead por marca interna: marca a obra Overhead atual de
--    cada dono (a primeira pelo nome) e trava para ser uma só.
--    Renomear depois não quebra; outra obra com "overhead" no
--    nome não vira administrativo.
-- ============================================================
update public.obras o
   set eh_overhead = true
 where o.id in (
   select distinct on (owner_id) id
     from public.obras
    where lower(btrim(nome)) in ('overhead','overhead/administrativo')
    order by owner_id, created_at, id
 );
create unique index if not exists obras_um_overhead_idx
  on public.obras (owner_id) where eh_overhead;

-- ============================================================
-- 4) E-mail do ponto único (o ponto usa o e-mail para saber
--    quem é quem). Só cria a trava se não houver duplicado.
-- ============================================================
do $$
begin
  if not exists (
    select 1 from public.pessoas
     where coalesce(btrim(email_ponto),'') <> ''
     group by owner_id, lower(btrim(email_ponto))
    having count(*) > 1
  ) then
    create unique index if not exists pessoas_email_ponto_unico_idx
      on public.pessoas (owner_id, lower(btrim(email_ponto)))
      where coalesce(btrim(email_ponto),'') <> '';
  end if;
end $$;

commit;

-- ============================================================
-- Conferência (deve voltar: duplicadas 0, com código 0)
-- ============================================================
select
  (select count(*) from (
     select 1 from public.categorias_financeiras
      group by owner_id, public.chave_canonica(nome)
     having count(*) > 1) d) as categorias_duplicadas,
  (select count(*) from public.lancamentos
    where public.chave_canonica(categoria) = 'combustivel'
      and categoria <> 'Combustível') as combustivel_sem_acento,
  (select count(*) from public.lancamentos
    where carro ~ '^\d+\s*-\s*') as carros_com_codigo,
  (select count(*) from public.obras where eh_overhead) as obras_overhead_marcadas;
