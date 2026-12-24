-- Escolha de pagamento do subcontratado: 'parcial' (conforme recebimento) ou 'final'
alter table public.lancamentos add column if not exists pagar_sub_modo text;
