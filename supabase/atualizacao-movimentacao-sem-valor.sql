-- Controle de Obra — aba Movimentação sem campo de valor.
--
-- Rode este arquivo inteiro no SQL Editor do Supabase (Dashboard >
-- SQL Editor > New query > colar > Run). Pode rodar mais de uma vez.
--
-- A movimentação (entrada/saída) não tem mais campo de valor: a data
-- é a do dia do lançamento e o registro guarda tipo, obra/Overhead,
-- categoria, descrição e o comprovante (foto/PDF). Por isso a coluna
-- valor passa a aceitar 0. Registros antigos com valor continuam
-- como estão.

alter table public.lancamentos
  drop constraint if exists lancamentos_valor_check;

alter table public.lancamentos
  alter column valor set default 0;

alter table public.lancamentos
  add constraint lancamentos_valor_check check (valor >= 0);
