-- Tira o código da frente do nome do carro (002-Ford Transit 150 -> Ford Transit 150)
update public.lancamentos
set carro = trim(regexp_replace(carro, '^[0-9]+\s*-\s*', ''))
where carro ~ '^[0-9]+\s*-';
