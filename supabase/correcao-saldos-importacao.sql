-- Correção dos saldos após a importação (rode uma vez no Supabase do Controle de Obra)
-- Três transferências estavam com entrada/saída invertidas na planilha
-- em relação ao dinheiro que entrou/saiu da conta. Ajusta só o tipo.
update public.lancamentos set tipo='entrada' where id='8fb2e130-5a5c-5b58-82a8-df8538be6fe6';
update public.lancamentos set tipo='entrada' where id='03575a35-f39b-5c59-bd8f-2e6bcfee31a1';
update public.lancamentos set tipo='saida'   where id='7cd41c2e-eeec-56da-ba20-a590849ed0cb';
