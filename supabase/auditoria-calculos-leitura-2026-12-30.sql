-- AUDITORIA DE CALCULOS 2026-12-30 - SOMENTE LEITURA
-- Rodar no SQL Editor do Supabase do Controle Innova Administrativo
-- (conta souzand92@gmail.com). Nao altera nada. Resultado unico:
-- cada linha e uma secao; "0" ou vazio = sem divergencia.
-- Caso que motivou: 76 Maverick St receita 9.900, baixas
-- 3.500 + 2.000, mas valor_baixado gravado 7.500.

with soma_baixas as (
  select lancamento_id, sum(valor) as soma, count(*) as qtd
  from public.baixas group by lancamento_id
),
divergentes as (
  select l.id, l.tipo, l.categoria, l.data, l.valor,
         l.valor_baixado as gravado,
         coalesce(s.soma,0) as soma_real,
         l.valor_baixado - coalesce(s.soma,0) as diferenca,
         o.nome as obra
  from public.lancamentos l
  left join soma_baixas s on s.lancamento_id = l.id
  left join public.obras o on o.id = l.obra_id
  where l.excluido_em is null
    and abs(l.valor_baixado - coalesce(s.soma,0)) > 0.004
)
select secao, detalhe from (
  select 1 as ord, '1_divergencia_valor_baixado_total' as secao,
         count(*)::text || ' lancamento(s) com valor_baixado diferente da soma das baixas; diferenca total '
         || coalesce(sum(diferenca),0)::text as detalhe
  from divergentes
  union all
  select 2, '2_divergente',
         coalesce(obra,'(sem obra)') || ' | ' || tipo || ' ' || categoria
         || ' | data ' || data::text || ' | valor ' || valor::text
         || ' | gravado ' || gravado::text || ' | soma baixas ' || soma_real::text
         || ' | diferenca ' || diferenca::text
  from divergentes
  union all
  select 3, '3_baixa_acima_do_valor',
         count(*)::text || ' lancamento(s) com soma de baixas acima do valor'
  from public.lancamentos l join soma_baixas s on s.lancamento_id=l.id
  where l.excluido_em is null and s.soma > l.valor + 0.004
  union all
  select 4, '4_baixa_orfa',
         count(*)::text || ' baixa(s) sem lancamento ou sem conta'
  from public.baixas b
  left join public.lancamentos l on l.id=b.lancamento_id
  left join public.contas_bancarias c on c.id=b.conta_id
  where l.id is null or c.id is null
  union all
  select 5, '5_baixa_duplicada_suspeita',
         count(*)::text || ' grupo(s) mesma conta/data/valor/lancamento repetidos'
  from (select 1 from public.baixas
        group by lancamento_id, conta_id, data_baixa, valor
        having count(*)>1) g
  union all
  select 6, '6_saldo_conta',
         c.nome || ' | saldo ' || (c.saldo_inicial
           + coalesce(sum(case when l.tipo='entrada' then b.valor else -b.valor end),0)
           + coalesce((select sum(valor) from public.transferencias_contas t where t.conta_destino_id=c.id),0)
           - coalesce((select sum(valor) from public.transferencias_contas t where t.conta_origem_id=c.id),0))::text
           || ' | ativa ' || (c.ativo is not false)::text
  from public.contas_bancarias c
  left join public.baixas b on b.conta_id=c.id
  left join public.lancamentos l on l.id=b.lancamento_id and l.excluido_em is null
  group by c.id, c.nome, c.saldo_inicial, c.ativo
  union all
  select 7, '7_receita_obra_acima_do_valor',
         count(*)::text || ' obra(s) com receita do trabalho lancada acima do valor da obra'
  from public.obras o
  where o.excluido_em is null and coalesce(o.eh_overhead,false)=false and o.valor>0
    and (select coalesce(sum(l.valor),0) from public.lancamentos l
         where l.obra_id=o.id and l.excluido_em is null and l.tipo='entrada'
           and lower(l.categoria)='receita do trabalho'
           and coalesce(l.valor_extra,false)=false) > o.valor + 0.004
  union all
  select 8, '8_encaixe_lancamento_duplicado',
         count(*)::text || ' grupo(s) mesmo encaixe+dia com mais de um lancamento automatico'
  from (select 1 from public.lancamentos
        where alocacao_id is not null and excluido_em is null
        group by alocacao_id, data having count(*)>1) g
  union all
  select 9, '9_categoria_duplicada_acento',
         count(*)::text || ' grupo(s) de categoria igual sem acento/caixa'
  from (select 1 from public.categorias_financeiras
        group by owner_id, lower(translate(nome,
          'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
          'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC'))
        having count(*)>1) g
  union all
  select 10, '10_lancamento_zerado_fora_dos_dois_casos',
         count(*)::text || ' lancamento(s) zerado(s) manual(is) ou sem ser receita automatica/encaixe'
  from public.lancamentos l
  where l.excluido_em is null and l.valor<=0.004
    and l.alocacao_id is null
    and coalesce(l.descricao,'') <> 'Valor da obra (automático)'
  union all
  select 11, '11_totais',
         'lancamentos ' || (select count(*) from public.lancamentos where excluido_em is null)::text
         || ' | baixas ' || (select count(*) from public.baixas)::text
         || ' | obras ' || (select count(*) from public.obras where excluido_em is null)::text
) r order by ord, detalhe;
