-- Importação Relatorio Innova (planilha + baixas) — rode UMA vez
-- no Supabase do CONTROLE DE OBRA. Apaga lançamentos/baixas/contas atuais
-- e importa: obras, pessoas, categorias, contas, 399 lançamentos + 2
-- créditos "Erro-Verificar", e todas as baixas por conta.
begin;
-- Importação histórica: desliga a trava de obra em andamento durante a carga.
alter table public.lancamentos disable trigger user;
alter table public.lancamentos add column if not exists carro text;
alter table public.obras drop constraint if exists obras_status_check;
alter table public.obras add constraint obras_status_check
  check (status in ('planejada','andamento','pausada','concluida','cancelada'));
do $$
declare v_owner uuid;
begin
  select id into v_owner from auth.users where lower(email)='souzand92@gmail.com';
  if v_owner is null then raise exception 'Usuário souzand92 não encontrado'; end if;
  delete from public.baixas where owner_id=v_owner;
  delete from public.transferencias_contas where owner_id=v_owner;
  delete from public.lancamentos where owner_id=v_owner;
  delete from public.contas_bancarias where owner_id=v_owner;

  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica')) then
    update public.obras set status='concluida',data_inicio='2026-12-01',data_fim='2026-12-30',
      valor=5484.00,endereco=case when endereco='' then '02 Manning Road, Billerica' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'02 Manning Road, Billerica','02 Manning Road, Billerica','2026-12-01','2026-12-30','concluida',5484.00,'Concluido');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica')) then
    update public.obras set status='concluida',data_inicio='2026-12-01',data_fim='2026-12-30',
      valor=2100.00,endereco=case when endereco='' then '75 Marshall Road, Billerica' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'75 Marshall Road, Billerica','75 Marshall Road, Billerica','2026-12-01','2026-12-30','concluida',2100.00,'Concluido');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8A Louis Drive, Brookline, NH')) then
    update public.obras set status='concluida',data_inicio='2026-12-01',data_fim='2026-12-03',
      valor=1400.00,endereco=case when endereco='' then '8A Louis Drive, Brookline, NH' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('8A Louis Drive, Brookline, NH');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'8A Louis Drive, Brookline, NH','8A Louis Drive, Brookline, NH','2026-12-01','2026-12-03','concluida',1400.00,'Concluido');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH')) then
    update public.obras set status='concluida',data_inicio='2026-11-25',data_fim='2026-12-31',
      valor=20500.00,endereco=case when endereco='' then '81 Locust St, New Hampton NH' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'81 Locust St, New Hampton NH','81 Locust St, New Hampton NH','2026-11-25','2026-12-31','concluida',20500.00,'Concluido');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Needham')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=550.00,endereco=case when endereco='' then 'Needham' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Needham');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Needham','Needham','2026-11-01','2026-12-31','concluida',550.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Fillmore Dr Billerica')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=1900.00,endereco=case when endereco='' then 'Fillmore Dr Billerica' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Fillmore Dr Billerica');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Fillmore Dr Billerica','Fillmore Dr Billerica','2026-11-01','2026-12-31','concluida',1900.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Manning Rd Billerica')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=5484.00,endereco=case when endereco='' then 'Manning Rd Billerica' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Manning Rd Billerica');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Manning Rd Billerica','Manning Rd Billerica','2026-11-01','2026-12-31','concluida',5484.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Mechanic St Leominster')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=3000.00,endereco=case when endereco='' then 'Mechanic St Leominster' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Mechanic St Leominster');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Mechanic St Leominster','Mechanic St Leominster','2026-11-01','2026-12-31','concluida',3000.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Hudson')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=1600.00,endereco=case when endereco='' then 'Hudson' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Hudson');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Hudson','Hudson','2026-11-01','2026-12-31','concluida',1600.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Billerica (antiga)')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=3982.00,endereco=case when endereco='' then 'Billerica (antiga)' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Billerica (antiga)');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Billerica (antiga)','Billerica (antiga)','2026-11-01','2026-12-31','concluida',3982.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Art Lux')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=24054.69,endereco=case when endereco='' then 'Art Lux' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Art Lux');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Art Lux','Art Lux','2026-11-01','2026-12-31','concluida',24054.69,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Gary')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=6600.00,endereco=case when endereco='' then 'Gary' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Gary');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Gary','Gary','2026-11-01','2026-12-31','concluida',6600.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Ruby Builders Joe')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=6500.00,endereco=case when endereco='' then 'Ruby Builders Joe' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Ruby Builders Joe');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Ruby Builders Joe','Ruby Builders Joe','2026-11-01','2026-12-31','concluida',6500.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Nuhad')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=2000.00,endereco=case when endereco='' then 'Nuhad' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Nuhad');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Nuhad','Nuhad','2026-11-01','2026-12-31','concluida',2000.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Fragoso Construction')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=16000.00,endereco=case when endereco='' then 'Fragoso Construction' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Fragoso Construction');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Fragoso Construction','Fragoso Construction','2026-11-01','2026-12-31','concluida',16000.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('CDL Construction')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=4200.00,endereco=case when endereco='' then 'CDL Construction' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('CDL Construction');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'CDL Construction','CDL Construction','2026-11-01','2026-12-31','concluida',4200.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Adirson')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=700.00,endereco=case when endereco='' then 'Adirson' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Adirson');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Adirson','Adirson','2026-11-01','2026-12-31','concluida',700.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Kevin')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=700.00,endereco=case when endereco='' then 'Kevin' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Kevin');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Kevin','Kevin','2026-11-01','2026-12-31','concluida',700.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('SDB')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=11000.00,endereco=case when endereco='' then 'SDB' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('SDB');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'SDB','SDB','2026-11-01','2026-12-31','concluida',11000.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Adirson Fire Place')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=1500.00,endereco=case when endereco='' then 'Adirson Fire Place' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Adirson Fire Place');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Adirson Fire Place','Adirson Fire Place','2026-11-01','2026-12-31','concluida',1500.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('La Grassa Construction')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=6000.00,endereco=case when endereco='' then 'La Grassa Construction' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('La Grassa Construction');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'La Grassa Construction','La Grassa Construction','2026-11-01','2026-12-31','concluida',6000.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Renan')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=4000.00,endereco=case when endereco='' then 'Renan' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Renan');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Renan','Renan','2026-11-01','2026-12-31','concluida',4000.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Jose Nuno')) then
    update public.obras set status='concluida',data_inicio='2026-11-01',data_fim='2026-12-31',
      valor=3250.00,endereco=case when endereco='' then 'Jose Nuno' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('Jose Nuno');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'Jose Nuno','Jose Nuno','2026-11-01','2026-12-31','concluida',3250.00,'Contrato concluido veio da planilha anterior');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('23 Oxford st Newton')) then
    update public.obras set status='concluida',data_inicio='2026-12-04',data_fim='2026-12-04',
      valor=0.00,endereco=case when endereco='' then '23 Oxford st Newton' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('23 Oxford st Newton');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'23 Oxford st Newton','23 Oxford st Newton','2026-12-04','2026-12-04','concluida',0.00,'Reparos (Env Luiz data do lançamento');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('9 Oakwood Rd Auburndale, MA 02466 United States')) then
    update public.obras set status='concluida',data_inicio='2026-12-04',data_fim='2026-12-30',
      valor=3650.00,endereco=case when endereco='' then '9 Oakwood Rd Auburndale, MA 02466 United States' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('9 Oakwood Rd Auburndale, MA 02466 United States');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'9 Oakwood Rd Auburndale, MA 02466 United States','9 Oakwood Rd Auburndale, MA 02466 United States','2026-12-04','2026-12-30','concluida',3650.00,'Concluido');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield')) then
    update public.obras set status='concluida',data_inicio='2026-12-05',data_fim='2026-12-05',
      valor=5800.00,endereco=case when endereco='' then '22 blue heron way marshfield' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'22 blue heron way marshfield','22 blue heron way marshfield','2026-12-05','2026-12-05','concluida',5800.00,'Valor aumentara por causa do extra');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749')) then
    update public.obras set status='concluida',data_inicio='2026-12-07',data_fim='2026-12-30',
      valor=4800.00,endereco=case when endereco='' then '400 River rd Hudson ma 01749' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'400 River rd Hudson ma 01749','400 River rd Hudson ma 01749','2026-12-07','2026-12-30','concluida',4800.00,'Enviado Renan 07/12');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro')) then
    update public.obras set status='concluida',data_inicio='2026-12-07',data_fim='2026-12-30',
      valor=4750.00,endereco=case when endereco='' then '66 Preston Street Hillsboro' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'66 Preston Street Hillsboro','66 Preston Street Hillsboro','2026-12-07','2026-12-30','concluida',4750.00,'Enviado Renan 07/12 - Servico Extra valor $500');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac unit F')) then
    update public.obras set status='andamento',data_inicio='2026-12-08',data_fim='2026-12-30',
      valor=17566.00,endereco=case when endereco='' then '1 Liberty st Merrimac unit F' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac unit F');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'1 Liberty st Merrimac unit F','1 Liberty st Merrimac unit F','2026-12-08','2026-12-30','andamento',17566.00,'Valor total da Obra 218000');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton')) then
    update public.obras set status='concluida',data_inicio='2026-12-08',data_fim='2026-12-30',
      valor=23000.00,endereco=case when endereco='' then '57 Birchcroft Rd, Canton' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'57 Birchcroft Rd, Canton','57 Birchcroft Rd, Canton','2026-12-08','2026-12-30','concluida',23000.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford')) then
    update public.obras set status='concluida',data_inicio='2026-12-09',data_fim='2026-12-30',
      valor=3400.00,endereco=case when endereco='' then '40 fifth lane Chelmsford' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'40 fifth lane Chelmsford','40 fifth lane Chelmsford','2026-12-09','2026-12-30','concluida',3400.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH')) then
    update public.obras set status='concluida',data_inicio='2026-12-10',data_fim='2026-12-30',
      valor=2138.80,endereco=case when endereco='' then '12 woodvue road, Windham, NH' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'12 woodvue road, Windham, NH','12 woodvue road, Windham, NH','2026-12-10','2026-12-30','concluida',2138.80,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA')) then
    update public.obras set status='concluida',data_inicio='2026-12-10',data_fim='2026-12-30',
      valor=9900.00,endereco=case when endereco='' then '76 Maverick St Dedham, MA' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'76 Maverick St Dedham, MA','76 Maverick St Dedham, MA','2026-12-10','2026-12-30','concluida',9900.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro')) then
    update public.obras set status='concluida',data_inicio='2026-12-11',data_fim='2026-12-30',
      valor=2500.00,endereco=case when endereco='' then '322 Church St., Marlboro' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'322 Church St., Marlboro','322 Church St., Marlboro','2026-12-11','2026-12-30','concluida',2500.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 Broad st Hudson')) then
    update public.obras set status='concluida',data_inicio='2026-12-11',data_fim='2026-12-30',
      valor=1300.00,endereco=case when endereco='' then '40 Broad st Hudson' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('40 Broad st Hudson');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'40 Broad st Hudson','40 Broad st Hudson','2026-12-11','2026-12-30','concluida',1300.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('532 Union St Franklin')) then
    update public.obras set status='concluida',data_inicio='2026-12-12',data_fim='2026-12-30',
      valor=1800.00,endereco=case when endereco='' then '532 Union St Franklin' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('532 Union St Franklin');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'532 Union St Franklin','532 Union St Franklin','2026-12-12','2026-12-30','concluida',1800.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH')) then
    update public.obras set status='concluida',data_inicio='2026-12-12',data_fim='2026-12-30',
      valor=4200.00,endereco=case when endereco='' then '160 Town Farm Rd Chester, NH' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'160 Town Farm Rd Chester, NH','160 Town Farm Rd Chester, NH','2026-12-12','2026-12-30','concluida',4200.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA')) then
    update public.obras set status='concluida',data_inicio='2026-12-14',data_fim='2026-12-30',
      valor=2800.00,endereco=case when endereco='' then '101 Doane St Cohasset MA' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'101 Doane St Cohasset MA','101 Doane St Cohasset MA','2026-12-14','2026-12-30','concluida',2800.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont')) then
    update public.obras set status='andamento',data_inicio='2026-12-14',data_fim='2026-12-30',
      valor=18600.00,endereco=case when endereco='' then '1029 Frost Hill Road, Belmont, Vermont' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'1029 Frost Hill Road, Belmont, Vermont','1029 Frost Hill Road, Belmont, Vermont','2026-12-14','2026-12-30','andamento',18600.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('150 Fair Oaks Needham')) then
    update public.obras set status='concluida',data_inicio='2026-12-14',data_fim='2026-12-16',
      valor=550.00,endereco=case when endereco='' then '150 Fair Oaks Needham' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('150 Fair Oaks Needham');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'150 Fair Oaks Needham','150 Fair Oaks Needham','2026-12-14','2026-12-16','concluida',550.00,'Servico pequeno');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('70 Linden Road sSeekonk MA')) then
    update public.obras set status='concluida',data_inicio='2026-12-14',data_fim='2026-12-31',
      valor=4600.00,endereco=case when endereco='' then '70 Linden Road sSeekonk MA' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('70 Linden Road sSeekonk MA');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'70 Linden Road sSeekonk MA','70 Linden Road sSeekonk MA','2026-12-14','2026-12-31','concluida',4600.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States')) then
    update public.obras set status='andamento',data_inicio='2026-12-14',data_fim='2026-12-31',
      valor=550.00,endereco=case when endereco='' then '244 Austin St West Newton, MA 02465 United States' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'244 Austin St West Newton, MA 02465 United States','244 Austin St West Newton, MA 02465 United States','2026-12-14','2026-12-31','andamento',550.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('64-68 Kim terrace stoughton')) then
    update public.obras set status='andamento',data_inicio='2026-12-17',data_fim='2026-12-31',
      valor=5550.00,endereco=case when endereco='' then '64-68 Kim terrace stoughton' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('64-68 Kim terrace stoughton');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'64-68 Kim terrace stoughton','64-68 Kim terrace stoughton','2026-12-17','2026-12-31','andamento',5550.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8 Overfield Drive Medfield MA')) then
    update public.obras set status='concluida',data_inicio='2026-12-17',data_fim='2026-12-31',
      valor=1100.00,endereco=case when endereco='' then '8 Overfield Drive Medfield MA' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('8 Overfield Drive Medfield MA');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'8 Overfield Drive Medfield MA','8 Overfield Drive Medfield MA','2026-12-17','2026-12-31','concluida',1100.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('830 broadway haverhill')) then
    update public.obras set status='andamento',data_inicio='2026-12-21',data_fim='2026-12-22',
      valor=2600.00,endereco=case when endereco='' then '830 broadway haverhill' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('830 broadway haverhill');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'830 broadway haverhill','830 broadway haverhill','2026-12-21','2026-12-22','andamento',2600.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('201 Carter Street Tewksbury, MA 01876')) then
    update public.obras set status='andamento',data_inicio='2026-12-21',data_fim='2026-12-22',
      valor=2800.00,endereco=case when endereco='' then '201 Carter Street Tewksbury, MA 01876' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('201 Carter Street Tewksbury, MA 01876');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'201 Carter Street Tewksbury, MA 01876','201 Carter Street Tewksbury, MA 01876','2026-12-21','2026-12-22','andamento',2800.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('85 Emerson Rd Wellesley Hills, MA 02481 United States')) then
    update public.obras set status='andamento',data_inicio='2026-12-21',data_fim='2026-12-30',
      valor=9500.00,endereco=case when endereco='' then '85 Emerson Rd Wellesley Hills, MA 02481 United States' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('85 Emerson Rd Wellesley Hills, MA 02481 United States');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'85 Emerson Rd Wellesley Hills, MA 02481 United States','85 Emerson Rd Wellesley Hills, MA 02481 United States','2026-12-21','2026-12-30','andamento',9500.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac Comercial Unit')) then
    update public.obras set status='andamento',data_inicio='2026-12-08',data_fim='2026-12-30',
      valor=6630.00,endereco=case when endereco='' then '1 Liberty st Merrimac Comercial Unit' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac Comercial Unit');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'1 Liberty st Merrimac Comercial Unit','1 Liberty st Merrimac Comercial Unit','2026-12-08','2026-12-30','andamento',6630.00,'Unit Comercial');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA')) then
    update public.obras set status='andamento',data_inicio='2026-12-22',data_fim='2026-12-30',
      valor=0.00,endereco=case when endereco='' then '4 Senna Terrace, Billerica, MA 01821, USA' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'4 Senna Terrace, Billerica, MA 01821, USA','4 Senna Terrace, Billerica, MA 01821, USA','2026-12-22','2026-12-30','andamento',0.00,'');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('131 Edgerly School Rd, NH')) then
    update public.obras set status='andamento',data_inicio='2026-12-22',data_fim='2026-12-30',
      valor=41000.00,endereco=case when endereco='' then '131 Edgerly School Rd, NH' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('131 Edgerly School Rd, NH');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'131 Edgerly School Rd, NH','131 Edgerly School Rd, NH','2026-12-22','2026-12-30','andamento',41000.00,'30% entrada/ 40% inicio/ 30% finalizado');
  end if;
  if exists (select 1 from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('830 Broadway, Haverhill, MA 01832, EUA')) then
    update public.obras set status='andamento',data_inicio='2026-12-23',data_fim='2026-12-30',
      valor=0.00,endereco=case when endereco='' then '830 Broadway, Haverhill, MA 01832, EUA' else endereco end
      where owner_id=v_owner and lower(btrim(nome))=lower('830 Broadway, Haverhill, MA 01832, EUA');
  else
    insert into public.obras(id,owner_id,nome,endereco,data_inicio,data_fim,status,valor,observacoes)
    values(gen_random_uuid(),v_owner,'830 Broadway, Haverhill, MA 01832, EUA','830 Broadway, Haverhill, MA 01832, EUA','2026-12-23','2026-12-30','andamento',0.00,'');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Adalto Bora');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Anderson%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Anderson de Souza');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Carlos Santos');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Claudinei%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Claudinei');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Ederson');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Emerson');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Franscisco%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Franscisco Aguileira Bruni');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gabriel%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Gabriel');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Gilberto');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Igor%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Igor');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Janderson%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Janderson');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jeferson%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Jeferson');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Jose Marcos');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Julio%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Julio');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Kaynan');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Marcelo%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Marcelo ( Amigo janderson)');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Nandin%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Nandin Bora');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Neto');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Pablo%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Pablo Dias');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Thiago');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Tio%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Tio do Jeferson');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Wallace Teixeira');
  end if;
  if not exists (select 1 from public.pessoas where owner_id=v_owner and lower(nome) like lower('Willian%')) then
    insert into public.pessoas(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Willian');
  end if;
  if not exists (select 1 from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%') then
    insert into public.subcontratados(id,owner_id,nome) values(gen_random_uuid(),v_owner,'Gilsinho GAS');
  end if;
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Alimentação' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Alimentação'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Aluguel (warehouse)' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Aluguel (warehouse)'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Anteriores - Entrada/Despesa' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Anteriores - Entrada/Despesa'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Combustível' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Combustível'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Comissão' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Comissão'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Custos administrativos' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Custos administrativos'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Despesas gerais do negócio' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Despesas gerais do negócio'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Drywall' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Drywall'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Eventos Internos' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Eventos Internos'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Ferramentas' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Ferramentas'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','IA e Aplicativos' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('IA e Aplicativos'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Juros' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Juros'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Licenças e Taxas' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Licenças e Taxas'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Marketing' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Marketing'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Materiais' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Materiais'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Mão de Obra' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Mão de Obra'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Outros' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Outros'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Receita do Trabalho' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Receita do Trabalho'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Runner' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Runner'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Salário dono' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Salário dono'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Seguro - Exceto mão de obra' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Seguro - Exceto mão de obra'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','SubContratados' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('SubContratados'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Transferência' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Transferência'));
  insert into public.categorias_financeiras(id,owner_id,tipo,nome)
    select gen_random_uuid(),v_owner,'saida','Troca de Óleo' where not exists
    (select 1 from public.categorias_financeiras where owner_id=v_owner and lower(nome)=lower('Troca de Óleo'));
  insert into public.contas_bancarias(id,owner_id,nome,saldo_inicial) values(gen_random_uuid(),v_owner,'Cash',0);
  insert into public.contas_bancarias(id,owner_id,nome,saldo_inicial) values(gen_random_uuid(),v_owner,'Art Lux',61.57);
  insert into public.contas_bancarias(id,owner_id,nome,saldo_inicial) values(gen_random_uuid(),v_owner,'Apple Cash',0);
  insert into public.contas_bancarias(id,owner_id,nome,saldo_inicial,ativo) values(gen_random_uuid(),v_owner,'Pago-Anterior',9973,false);
  insert into public.contas_bancarias(id,owner_id,nome,saldo_inicial) values(gen_random_uuid(),v_owner,'BofA',0);
  insert into public.contas_bancarias(id,owner_id,nome,saldo_inicial) values(gen_random_uuid(),v_owner,'BofA - Sec',0);
  insert into public.contas_bancarias(id,owner_id,nome,saldo_inicial) values(gen_random_uuid(),v_owner,'Venmo',0);
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f334e9fe-f486-5aeb-a385-83cca4f4e711',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8A Louis Drive, Brookline, NH') limit 1),'entrada','Receita do Trabalho','2026-12-01',1400.00,'',
    '2026-12-01','2026-12',null,null,1400.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('704495ca-da51-5b11-8469-6198a94bd509',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8A Louis Drive, Brookline, NH') limit 1),'saida','Mão de Obra','2026-12-01',340.00,'Diaria Ederson 01/12',
    '2026-12-01','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f2d63836-c947-53f0-98bd-9614251441f3',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8A Louis Drive, Brookline, NH') limit 1),'saida','SubContratados','2026-12-01',350.00,'Gilsinho GAS',
    '2026-12-01','2026-12',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),94.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d46803b5-d8d8-56ff-aecc-0215fd84bc57',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8A Louis Drive, Brookline, NH') limit 1),'saida','Materiais','2026-12-01',250.00,'',
    '2026-12-01','2026-12',null,null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('dd30e0c7-9dce-54b0-ad18-d267a44304a1',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica') limit 1),'entrada','Receita do Trabalho','2026-12-02',2100.00,'',
    '2026-12-02','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('90e7f0a2-89f6-504a-b8df-a9caf081e539',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-02',340.00,'Diária Ederson - 02/12',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6f35fb0f-db6a-5337-8d0a-245b827fd2db',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-02',320.00,'Diária Kainan - 02/12',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('07fbeb3d-f87e-54bd-ae78-1818796c0101',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-02',320.00,'Diária Thiago - 02/13',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('75309b5e-b5d7-5ea0-87b3-9647dc8fdb8f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-03',340.00,'Diária Ederson - 03/12',
    '2026-12-03','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0536d31b-5f1e-5aa8-86f3-837d2cf9fdcc',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('75 Marshall Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-03',320.00,'Diária Thiago - 03/13',
    '2026-12-03','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2730ef5e-977a-5bf1-a169-656ecafa6ec8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'entrada','Receita do Trabalho','2026-12-02',5484.00,'',
    '2026-12-02','2026-12',null,null,5484.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7fd88107-f4ca-5c6e-9bb4-14a269f0443a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-02',340.00,'Diária Carlos - 02/12',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('360a1ef5-eb7a-5461-bb1a-799474e82fbd',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-02',320.00,'Diária Wallace - 02/12',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9bfd8f12-39e5-584d-a9ed-e8df09d2feca',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-02',300.00,'Diária Janderson - 02/12',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Janderson%') order by created_at limit 1),null,300.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('af7799b5-032a-5f8a-ac30-c9b9036c3fdb',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-02',300.00,'Diária Amigo Janderson - 02/12',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Marcelo%') order by created_at limit 1),null,300.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6f094c00-02cd-54b0-8378-090e42001377',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-03',340.00,'Diária Carlos - 03/12',
    '2026-12-03','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1daaa9a8-7d93-59d1-a89d-3281074fed5d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-03',320.00,'Diária Wallace - 03/12',
    '2026-12-03','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('afd523ae-8d96-59ca-b3bd-7a24c09a0993',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-03',320.00,'Diária Kainan - 03/12',
    '2026-12-03','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('73e98acb-8483-57f9-a80b-9ea35d84a05a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'entrada','Receita do Trabalho','2026-11-25',20500.00,'Valor da Obra',
    '2026-11-25','2026-11',null,null,17500.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a1d2a997-9642-57a4-94c1-17bdf73df532',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-25',170.00,'Meia diária Carlos - 25/11',
    '2026-11-25','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,170.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6f43443b-4452-5477-9e3d-30ea570f9786',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-25',160.00,'Meia diária Kainan - 25/11',
    '2026-11-25','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f0693f24-f48f-5858-a6c4-3cdcbf989615',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-25',160.00,'Meia diária Wallace - 25/11',
    '2026-11-25','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('11bdba6a-72ae-53bf-95aa-bae83dfd0900',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-27',340.00,'Diária Carlos - 27/11',
    '2026-11-27','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2350f371-38ff-5069-9826-d64a946ff79b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-27',320.00,'Diária Ederson - 27/11',
    '2026-11-27','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('77d4fc1c-e3c5-5746-8665-1b19b3043a9f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-27',320.00,'Diária Kainan - 27/11',
    '2026-11-27','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('22cfb552-7258-53bc-8b51-72aa4ada51ec',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-27',320.00,'Diária Wallace - 27/11',
    '2026-11-27','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2579fcd8-c97d-5439-aa2c-d48430751809',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-28',340.00,'Diária Carlos - 28/11 (sábado)',
    '2026-11-28','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3f1d3000-d179-521b-9cd4-ab96e1afb925',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-28',160.00,'Meia diária Ederson - 28/11 (sábado)',
    '2026-11-28','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('81ad2015-28be-5a0b-9c85-80c14ac4a027',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-28',320.00,'Diária Kainan - 28/11 (sábado)',
    '2026-11-28','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ccb934b8-1cff-5ef4-8586-242a31d561a2',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-28',320.00,'Diária Wallace - 28/11 (sábado)',
    '2026-11-28','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('64a373dd-022a-562a-b6bf-e7bf6f921e7c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-30',340.00,'Diária Carlos - 30/11',
    '2026-11-30','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('fba6c8ea-2b36-5b1b-827c-c112e96f26aa',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-30',320.00,'Diária Ederson - 30/11',
    '2026-11-30','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('49757441-3e15-5de2-b002-5f1d386e7dad',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-30',320.00,'Diária Kainan - 30/11',
    '2026-11-30','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9d0a53f0-f52e-5472-867d-6fe17f157e3a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-11-30',320.00,'Diária Wallace - 30/11',
    '2026-11-30','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d2ca1ba2-b0ae-5e44-83c7-5cd93a88d3dc',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Materiais','2026-11-30',5945.00,'290 folhas x US$ 20,50',
    '2026-11-30','2026-11',null,null,5945.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('11685f2d-9142-576e-9fe0-bc1b386fb20f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Materiais','2026-11-30',1728.00,'108 bags x US$ 16 (2,7 folhas por bag)',
    '2026-11-30','2026-11',null,null,1728.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('57c95008-0341-5622-bf42-d63ddf47c564',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Materiais','2026-11-30',120.00,'5 papel x US$ 24',
    '2026-11-30','2026-11',null,null,120.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d7805ce8-1a1f-5114-822a-00707795131d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Materiais','2026-11-30',200.00,'Outras coisas',
    '2026-11-30','2026-11',null,null,200.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d49eb8a4-15eb-5502-a86b-da52fbcb23e0',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Drywall','2026-11-30',3190.00,'Gilsinho - pendurar 290 folhas x US$ 11',
    '2026-11-30','2026-11',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),3190.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ad475d28-b340-5549-bdaf-51cd1ef7c148',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-04',340.00,'Diaria Carlos 04/12',
    '2026-12-04','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('de60d136-1817-5352-8f95-af179127c6f1',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-04',160.00,'Meia Diaria Ederson 04/12',
    '2026-12-04','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3863fba2-dd41-5698-aa27-5bc84ba92d71',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-04',320.00,'Diaria Wallace 04/12',
    '2026-12-04','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0a6757ac-b0f0-52a0-a410-a044c7983e73',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-04',320.00,'Diaria Kainan 04/12',
    '2026-12-04','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5cfdfcdd-33b6-5e65-a5fb-f0780fd69e2d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-04',320.00,'Diaria Thiago 04/12',
    '2026-12-04','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4494ef96-6d96-52df-a6c8-6d5eac203a2a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Needham') limit 1),'entrada','Receita do Trabalho','2026-11-01',550.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d3656331-626e-5629-82d9-25b4767d2bb2',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Fillmore Dr Billerica') limit 1),'entrada','Receita do Trabalho','2026-11-01',1900.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ea4a924f-8025-5219-b3e6-74daae7cc8e9',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Manning Rd Billerica') limit 1),'entrada','Receita do Trabalho','2026-11-01',5484.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,5484.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('28920656-db3a-5d97-8d5a-93ab193d2410',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Mechanic St Leominster') limit 1),'entrada','Receita do Trabalho','2026-11-01',3000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1ec9a815-38ec-5a5f-a934-e502f8640e83',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Hudson') limit 1),'entrada','Receita do Trabalho','2026-11-01',1600.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('535deb76-bd58-50e1-8139-82271000ab8e',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Billerica (antiga)') limit 1),'entrada','Receita do Trabalho','2026-11-01',3982.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,3982.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('743c8fb5-8b65-57fa-8074-c00cb39e5780',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Art Lux') limit 1),'entrada','Receita do Trabalho','2026-11-01',3840.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,3840.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('17c72526-cedf-50bd-9a83-e939fed29e0b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Gary') limit 1),'entrada','Receita do Trabalho','2026-11-01',6000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,6000.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2010b2ba-233e-5e51-8224-deb949673721',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('gary') limit 1),'entrada','Receita do Trabalho','2026-11-01',600.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,600.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('32b4c582-f19d-55f6-8895-f7b078226b45',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Ruby Builders Joe') limit 1),'entrada','Receita do Trabalho','2026-11-01',6500.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,2000.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1d026951-9583-5d58-bc88-1807c93c5ada',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Nuhad') limit 1),'entrada','Receita do Trabalho','2026-11-01',2000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,2000.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('31ae47d7-74f5-59a8-a2a0-5d390ebbf8df',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Fragoso Construction') limit 1),'entrada','Receita do Trabalho','2026-11-01',16000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,5000.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1ea319ee-8a8b-5c84-a113-9b0febf006a8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('CDL Construction') limit 1),'entrada','Receita do Trabalho','2026-11-01',4200.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,4200.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('563449c9-d89a-58a5-ba12-4c4a22c110f5',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Adirson') limit 1),'entrada','Receita do Trabalho','2026-11-01',700.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d791c317-519b-5713-84a0-2df09fadad25',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Kevin') limit 1),'entrada','Receita do Trabalho','2026-11-01',700.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d3efc916-8f4c-5000-aff9-fe9c889f0638',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('SDB') limit 1),'entrada','Receita do Trabalho','2026-11-01',9000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('209481a0-2bda-552c-acde-4b915114ca82',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Adirson Fire Place') limit 1),'entrada','Receita do Trabalho','2026-11-01',1500.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('cf1703d4-1479-5d1e-8b40-e9fa8925d72a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('SDB') limit 1),'entrada','Receita do Trabalho','2026-11-01',2000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('07736d03-f14f-5426-a6ac-0997c9a6c253',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Art Lux') limit 1),'entrada','Receita do Trabalho','2026-11-01',20214.69,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,17375.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('686e535e-2823-5ad8-aa99-45af7722d64a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('La Grassa Construction') limit 1),'entrada','Receita do Trabalho','2026-11-01',6000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d830a9f2-f2a1-58a6-a56f-20a78725e414',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Renan') limit 1),'entrada','Receita do Trabalho','2026-11-01',4000.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6e13b523-0d2d-553f-a874-4cb18f6b2aa4',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('Jose Nuno') limit 1),'entrada','Receita do Trabalho','2026-11-01',3250.00,'Contrato concluido veio da planilha anterior',
    '2026-11-01','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f32393c6-7cc3-5a63-9c90-bfd7c898bc39',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('23 Oxford st Newton') limit 1),'entrada','Receita do Trabalho','2026-12-04',0.00,'Reforma apareceu hoje',
    '2026-12-04','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0e0b8436-4574-5674-98f6-bb9e00a31fff',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('23 Oxford st Newton') limit 1),'saida','Mão de Obra','2026-12-04',160.00,'Meia Diaria 04/12',
    '2026-12-04','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c679f696-f0c9-5321-bd1f-df2d66cba890',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('23 Oxford st Newton') limit 1),'saida','Materiais','2026-12-04',19.81,'Ederson em Dinheiro',
    '2026-12-04','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,19.81,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('dec52fdf-4f58-570e-9036-cb7a19da9614',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-12-01',340.00,'Diaria carlos 01/12',
    '2026-12-01','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('bc95d611-d494-50e3-82e2-4bddd4afafed',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-12-01',320.00,'Diaria Kainan 01/13',
    '2026-12-01','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('66545667-ea8c-526b-b876-69ed1fa8ae27',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-12-01',320.00,'Diaria Wallace 01/14',
    '2026-12-01','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('967ee851-3d33-584c-adb7-3deb71a5744c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-12-01',300.00,'Diaria Janderson 01/15',
    '2026-12-01','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Janderson%') order by created_at limit 1),null,300.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0015f604-b158-5198-b32c-cf2a25849ae6',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('81 Locust St, New Hampton NH') limit 1),'saida','Mão de Obra','2026-12-01',300.00,'Diaria Amigo Janderson 01/16',
    '2026-12-01','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Marcelo%') order by created_at limit 1),null,300.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a8d4ca95-d531-5c5e-8115-05dc966443d2',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-05',340.00,'Diaria Carlos 05/12',
    '2026-12-05','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('57a7a16b-0896-54d0-839d-97af665257a0',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-05',320.00,'Diaria Wallace 05/12',
    '2026-12-05','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('525ca6b4-565f-59dc-8197-0bc46a5c17b8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('02 Manning Road, Billerica') limit 1),'saida','Mão de Obra','2026-12-05',320.00,'Diaria Kainan 05/12',
    '2026-12-05','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c5395428-1f4a-5d4e-a813-12aec48bc8b7',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('9 Oakwood Rd Auburndale, MA 02466 United States') limit 1),'saida','Mão de Obra','2026-12-05',340.00,'Diaria Ederson 05/12',
    '2026-12-05','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d2dd83af-c158-5e17-b30a-18c042cee3cd',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('9 Oakwood Rd Auburndale, MA 02466 United States') limit 1),'saida','Mão de Obra','2026-12-05',320.00,'Diaria Thiago 05/12',
    '2026-12-05','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3d8a77d1-c02a-5a33-b979-6091fdaa4f84',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'entrada','Receita do Trabalho','2026-12-05',5800.00,'Novo contrato / Falta Extra',
    '2026-12-05','2026-12',null,null,5800.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3e78e5db-8476-5b5e-a0cc-ab37df141e47',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('9 Oakwood Rd Auburndale, MA 02466 United States') limit 1),'saida','Mão de Obra','2026-12-07',340.00,'Diaria Ederson 07/12',
    '2026-12-07','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('21c1be27-982d-582f-af98-78ac8c85bbbd',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-07',340.00,'Diaria Carlos 07/12',
    '2026-12-07','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('fbe77b05-4a9e-55f4-bb8d-e89ae397ae3c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-07',320.00,'Diaria Wallace 07/12',
    '2026-12-07','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('30be0c96-ec33-5b6a-a729-cde4d58f9d75',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-07',320.00,'Diaria Kainan 07/12',
    '2026-12-07','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9d260d1f-ba93-594a-9b12-257739fde92c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'entrada','Receita do Trabalho','2026-12-07',4800.00,'Estimate 206',
    '2026-12-07','2026-12',null,null,4800.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4797d060-3f6d-5522-9e48-70fb387255d8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'entrada','Receita do Trabalho','2026-12-07',4750.00,'Estimate 210',
    '2026-12-07','2026-12',null,null,4750.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2d99ace3-09b8-535c-b68e-a0a536050d77',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-07',320.00,'Diaria Thiago 07/12',
    '2026-12-07','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ce0ded7d-4b30-5ba7-966e-7c9bf5849aec',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Mão de Obra','2026-12-08',320.00,'Diaria Ederson 08/12',
    '2026-12-08','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('80463a84-2979-578c-838d-9ad80667a5cb',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-08',340.00,'Diaria Carlos 08/12',
    '2026-12-08','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('503f6f80-ed72-5590-a01a-8ab24c50a53e',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-08',320.00,'Diaria Wallace 08/12',
    '2026-12-08','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8ba817dd-ba8c-5d84-b440-0a63a80ce735',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-08',320.00,'Diaria Kainan 08/12',
    '2026-12-08','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('98fef545-d4d0-5a13-8daa-288049e4fb42',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-08',320.00,'Diaria Thiago 08/12',
    '2026-12-08','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('caf96f67-3499-52f6-8c59-8ce54415c903',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Combustível','2026-12-07',50.00,'Luiz rec 07/12',
    '2026-12-07','2026-12',null,null,50.00,true,'004-Ford Transit 350','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('fd8fdb3d-436f-5d24-aa8f-cb263d89b5f8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Materiais','2026-12-05',433.64,'Material para obra',
    '2026-12-05','2026-12',null,null,433.64,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0cb676fb-9361-557e-a1be-0c8f6f9dbdb9',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Materiais','2026-12-08',91.54,'Material para obra',
    '2026-12-08','2026-12',null,null,91.54,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c15ec6aa-adf6-588a-8896-d7170c57d082',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Materiais','2026-12-08',53.49,'Material para obra',
    '2026-12-08','2026-12',null,null,53.49,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('45a929a9-334d-5b60-aa36-b7f062ca1a02',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('9 Oakwood Rd Auburndale, MA 02466 United States') limit 1),'saida','Drywall','2026-12-08',500.00,'Gilsinho',
    '2026-12-08','2026-12',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e695bd18-2259-5861-891c-9d8a7869b046',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac unit F') limit 1),'entrada','Receita do Trabalho','2026-12-08',17566.00,'valor considerando com base na conversa com luiz',
    '2026-12-08','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9866282c-e41e-581a-a911-e143ab1f0f37',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac unit F') limit 1),'saida','Materiais','2026-12-08',8778.33,'ABC Supply',
    '2026-12-08','2026-12',null,null,8778.33,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f52aa759-fed4-532e-b76a-2aa60eb16fd9',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'entrada','Receita do Trabalho','2026-12-08',23000.00,'',
    '2026-12-08','2026-12',null,null,11500.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1da88e45-6b53-5839-a996-194f8b3d948b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Materiais','2026-12-08',5514.38,'ABC Supply',
    '2026-12-08','2026-12',null,null,5514.38,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c2009501-48e3-59d7-9b6c-04187f86f4ef',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Mão de Obra','2026-12-09',320.00,'Diaria Ederson 09/12',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('32e9e3fe-7812-5e9d-8bee-815c40bde4f5',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Mão de Obra','2026-12-09',340.00,'Diaria Carlos 09/12',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0bcf311d-1fc3-530f-b3be-63b45882569d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Mão de Obra','2026-12-09',320.00,'Diaria Wallace 09/12',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c2956fd3-61d9-58f8-9828-1e631a7ca1dc',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Mão de Obra','2026-12-09',320.00,'Diaria Kainan 09/12',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7f564513-4376-5cf3-bf29-30a61a25aad7',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Mão de Obra','2026-12-09',320.00,'Diaria Thiago 09/12',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ae4e78f1-539e-522d-ac51-8200c5c75bd0',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Materiais','2026-12-09',2825.59,'',
    '2026-12-09','2026-12',null,null,2825.59,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b7a0a133-1b12-53c2-a243-eb944ea2ed4c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Materiais','2026-12-09',317.20,'',
    '2026-12-09','2026-12',null,null,317.20,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1be39be1-e83f-5224-8646-edbf17e6faee',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'entrada','Receita do Trabalho','2026-12-09',3400.00,'',
    '2026-12-09','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6b8b13f7-6178-5533-84d8-872d43d8dbc6',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-10',340.00,'Diaria Ederson 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c39da051-0906-567e-bdc8-d71452681b9d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-10',340.00,'Diaria Carlos 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5c7a8bca-a47f-5b65-b58d-0c0f20ca6922',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-10',320.00,'Diaria Wallace 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a090496e-7ffc-5289-b81b-b3f71569d94f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-10',320.00,'Diaria Kainan 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8c507730-b203-5fd2-a0fb-d8aa65bda779',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-10',320.00,'Diaria Thiago 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1ea720fd-9b48-52ef-9b97-db13fe92d494',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-10',320.00,'Diaria Julio 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Julio%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c7f86bd5-7401-526a-aaea-06f85ebca101',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-10',320.00,'Diaria Willian 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Willian%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7b6de96b-7999-5a76-8ebb-8ad71c910ccd',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Materiais','2026-12-10',124.27,'Renan Notinha hoje',
    '2026-12-10','2026-12',null,null,124.27,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8626b361-ba43-5f9f-b1ca-f711fce7965c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Runner','2026-12-07',250.00,'Gilberto 07/12',
    '2026-12-07','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('18f5bd0f-55fc-543f-a53b-3274d49e54fe',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Runner','2026-12-08',250.00,'Gilberto 08/12',
    '2026-12-08','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4f9300c0-b68a-529c-9f8f-9ea6bef04b6a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Runner','2026-12-09',250.00,'Gilberto 09/12',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9c1b1107-4b47-5d79-b062-b5733647a248',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Runner','2026-12-10',250.00,'Gilberto 10/12',
    '2026-12-10','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('eb5baebc-ad9b-53df-a79f-c6f3d4225404',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'entrada','Receita do Trabalho','2026-12-10',2138.80,'',
    '2026-12-10','2026-12',null,null,1900.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2e3a8d1e-a3f4-5c8b-aa9d-1ed7479301fb',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Materiais','2026-12-10',302.07,'entregue hoje',
    '2026-12-10','2026-12',null,null,302.07,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('729c1b8a-4249-5e31-84ad-f122f7b87ecc',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Materiais','2026-12-10',2933.67,'entregue hoje',
    '2026-12-10','2026-12',null,null,2933.67,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('218902b7-e0f4-5b73-90e2-a771454ab6f7',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Materiais','2026-12-10',238.80,'Favor que Luiz fez (contractor vai pagar junto com materias da obra)',
    '2026-12-10','2026-12',null,null,238.80,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('dbbbebf9-daa8-514c-be65-68c6dfff426d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-11',340.00,'Diaria Ederson 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5a274e0c-8956-5647-9479-9a0789250427',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-11',340.00,'Diaria Carlos 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('080d62a0-0e68-5c71-9a92-4aa39a7686e3',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-11',320.00,'Diaria Wallace 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('047ee1e5-a2b9-5c6a-a0d8-5964cb2a99c8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-11',320.00,'Diaria Kainan 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a0ddafb9-b942-5752-bbd3-a5430ca00172',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-11',320.00,'Diaria Thiago 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('797d9731-1e88-582d-9fff-f532b92fe5ea',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-11',320.00,'Diaria Jose 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('53bd05b0-3da7-5dd6-b6e1-633721170044',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-11',320.00,'Diaria Neto 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f328b9ef-705f-54da-92d9-96c24bd74e7a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('9 Oakwood Rd Auburndale, MA 02466 United States') limit 1),'entrada','Receita do Trabalho','2026-12-04',3650.00,'',
    '2026-12-04','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('dc1ab4bf-5a95-576e-991f-9575e351a962',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'entrada','Receita do Trabalho','2026-12-11',2500.00,'',
    '2026-12-11','2026-12',null,null,2500.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7d80c262-aa98-58be-a108-62a3fd72d6f9',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Materiais','2026-12-11',688.39,'Materias na obra',
    '2026-12-11','2026-12',null,null,688.39,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('34e193be-fc25-52e0-9a59-ea08c61ad151',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 Broad st Hudson') limit 1),'entrada','Receita do Trabalho','2026-12-11',1300.00,'',
    '2026-12-11','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('54cf5f92-b3dd-5edd-9d89-865edc326704',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 Broad st Hudson') limit 1),'saida','Mão de Obra','2026-12-12',340.00,'Diaria Ederson 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('99f42b28-c619-59e5-85d0-798a475e6640',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-12',170.00,'Meia Diaria Carlos 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,170.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d53999d6-0911-5caa-894f-be3269d03f1a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 Broad st Hudson') limit 1),'saida','Mão de Obra','2026-12-12',320.00,'Diaria Wallace 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e03a3616-a52d-5d47-bea0-ddcfe3d8cc54',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-12',160.00,'Meia Diaria Kainan 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('84f152b8-219b-5123-bb0d-3fc36cab4ed1',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 fifth lane Chelmsford') limit 1),'saida','Mão de Obra','2026-12-12',160.00,'Meia Diaria Thiago 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c78bf02e-ff19-5020-b23e-c2b3de9dbbd4',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Mão de Obra','2026-12-12',170.00,'Meia Diaria Carlos 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,170.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('fad20ff8-2fdd-513a-808d-66016b7ed113',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Mão de Obra','2026-12-12',160.00,'Meia Diaria Kainan 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e88273d8-4f21-51a2-a8ae-6bb1ea427a14',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Mão de Obra','2026-12-12',160.00,'Meia Diaria Thiago 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,160.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('cb181fd4-6b79-5d5c-a42e-70726c645d79',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Runner','2026-12-11',250.00,'Gilberto 11/12',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a11e21f8-80fe-513e-8f76-f4f0cc402153',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-13',340.00,'diaria Ederson 13/12',
    '2026-12-13','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,340.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('56a1357e-5a76-520d-951f-d5a428c80612',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-14',340.00,'Diaria Ederson 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,680.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('afcd0cbc-e44c-58e8-9557-1e8c320c07c5',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-14',320.00,'Diaria Jose 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6d01eb58-52c2-5a22-8fe3-9538c45a6a05',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-14',320.00,'Diaria Neto 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('aa3c404a-bc8c-5758-823c-35be08c75835',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-14',320.00,'Diaria Igor 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Igor%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e2272ab5-c739-55ea-937c-11146d21a2bf',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('532 Union St Franklin') limit 1),'entrada','Receita do Trabalho','2026-12-14',1800.00,'',
    '2026-12-14','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('61edb01c-ebb2-59d2-a2c6-d7a88fdd1efa',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('532 Union St Franklin') limit 1),'saida','Mão de Obra','2026-12-14',340.00,'Diaria Carlos 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f4042ec2-39ea-5ec8-adab-b13b6644f9e9',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('532 Union St Franklin') limit 1),'saida','Mão de Obra','2026-12-14',320.00,'Diaria Kainan 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a7c7b89a-8fe4-55b3-aec3-f1db27caeec4',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH') limit 1),'entrada','Receita do Trabalho','2026-12-12',4200.00,'',
    '2026-12-12','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('dfe11237-7732-55c2-926e-b495e9783164',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH') limit 1),'saida','Runner','2026-12-12',250.00,'Gilberto 12/12',
    '2026-12-12','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5942aee4-edf3-5480-bf24-ded8aab2fbf4',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Mão de Obra','2026-12-14',160.00,'Meia diaria Thiago 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d183a8ec-9d02-5300-8f8e-b039a1fd7d4e',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Mão de Obra','2026-12-14',170.00,'Meia Diaria Adalto 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('eaf7de78-feae-5fe3-af3b-4f4de39a398f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Mão de Obra','2026-12-14',160.00,'Meia diaria Thiago 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9f926980-0ad0-54e6-b2c6-cf3cb312bf75',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Mão de Obra','2026-12-14',170.00,'Meia Diaria Adalto 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('49c6cb9e-5c56-5539-8152-a204cf1be99c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA') limit 1),'entrada','Receita do Trabalho','2026-12-14',2800.00,'',
    '2026-12-14','2026-12',null,null,2800.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('393f15f6-940f-579b-bc15-558c31fa9a0b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH') limit 1),'saida','Materiais','2026-12-14',125.87,'Materiais',
    '2026-12-14','2026-12',null,null,125.87,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9803cf5d-8cb4-587f-a17e-3ac0cc09d0ef',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('40 Broad st Hudson') limit 1),'saida','Materiais','2026-12-14',207.12,'Materiais',
    '2026-12-14','2026-12',null,null,207.12,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('766f5856-a4fb-5058-9fac-a6e2c0aba479',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH') limit 1),'saida','Materiais','2026-12-14',211.98,'Materiais',
    '2026-12-14','2026-12',null,null,211.98,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('70e07b19-5ecf-5c0b-9679-28ded72699b2',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','Materiais','2026-12-14',79.22,'Emerson',
    '2026-12-14','2026-12',null,null,79.22,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('62bd167f-b247-5cbe-93ca-152d7fae084c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Materiais','2026-12-14',2131.80,'Materiais',
    '2026-12-14','2026-12',null,null,2131.80,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d9e53237-b22c-5b0a-b10e-998bfe8b26a2',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Materiais','2026-12-14',421.90,'Materiais',
    '2026-12-14','2026-12',null,null,421.90,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5a9a272e-7707-56ac-a61a-f73a8e376e26',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('150 Fair Oaks Needham') limit 1),'saida','Materiais','2026-12-14',28.47,'Materiais',
    '2026-12-14','2026-12',null,null,28.47,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f507293e-8b17-5702-bbab-f78585f4eae6',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('70 Linden Road sSeekonk MA') limit 1),'saida','Materiais','2026-12-14',761.76,'Materiais',
    '2026-12-14','2026-12',null,null,761.76,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('51b6ed1d-497e-53d0-9824-97ac042f5601',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Materiais','2026-12-14',438.79,'Materiais',
    '2026-12-14','2026-12',null,null,438.79,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('712077e2-9f35-586f-b9f3-42e3ca8892df',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Materiais','2026-12-14',206.01,'Materiais',
    '2026-12-14','2026-12',null,null,206.01,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('12607ec9-ae20-59a1-a0a0-5c094a73d15c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Materiais','2026-12-14',50.43,'Materiais',
    '2026-12-14','2026-12',null,null,50.43,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c403b2cf-88ab-58d5-8366-3e4660f82513',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Materiais','2026-12-14',663.96,'Materiais',
    '2026-12-14','2026-12',null,null,663.96,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f8ab49c2-2f25-5318-bc73-191468b8c354',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Materiais','2026-12-14',15.25,'Materiais',
    '2026-12-14','2026-12',null,null,15.25,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7a0dcca4-f344-5e68-83aa-8dcb72d7f686',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'entrada','Receita do Trabalho','2026-12-14',18600.00,'',
    '2026-12-14','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3f2fb2e7-f283-506a-9da0-8a63f5a9ca5a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH') limit 1),'saida','Runner','2026-12-14',250.00,'Gilberto 14/12',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4b892f4b-60f2-541a-8d03-914117e21f73',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Runner','2026-12-15',250.00,'Gilberto 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e3d0f8d3-645e-5963-94ae-e7a6662f8248',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('150 Fair Oaks Needham') limit 1),'entrada','Receita do Trabalho','2026-12-14',550.00,'servico pequeno',
    '2026-12-14','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('92a76731-331c-50e2-8b1a-10894e04c1d9',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA') limit 1),'saida','Materiais','2026-12-14',424.86,'',
    '2026-12-14','2026-12',null,null,424.86,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5109a898-f3b3-5b3f-8cec-bc8ba8d8e01d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('532 Union St Franklin') limit 1),'saida','Mão de Obra','2026-12-15',340.00,'Diaria Carlos 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ec3e6ddb-05c5-5120-85e8-250d961377ba',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA') limit 1),'saida','Mão de Obra','2026-12-15',320.00,'Diaria Kainan 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('807ef8a1-fff6-5ed2-a522-29dea0230c3b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA') limit 1),'saida','Mão de Obra','2026-12-15',320.00,'Diaria Wallace 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('444e496b-dfe8-5123-9a00-0ace1bface75',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-15',340.00,'Diaria Ederson 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,680.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3e615b4c-e89d-5b33-8ff3-4d6b3dedacdf',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-15',320.00,'Diaria Jose 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('29c615b4-07b7-5689-8e21-2ead99539568',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-15',320.00,'Diaria Neto 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c11a9c31-f6e2-5633-898e-4e7abfae034b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-15',320.00,'Diaria Igor 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Igor%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('535e567d-d051-553b-a8d1-64c3084a2aac',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States') limit 1),'saida','Mão de Obra','2026-12-15',160.00,'Meia Thiago 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a6a05e6e-1b5c-55af-92e3-d8932c975f7b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States') limit 1),'saida','Mão de Obra','2026-12-15',170.00,'Meia Adalto 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('77404d22-cb38-5199-b15d-cccb1d5ff5d8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-15',160.00,'Meia Thiago 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('21911ad4-336e-5edb-97f0-b4bcd1c5bb23',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-15',170.00,'Meia Adalto 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('913f60fe-cfb4-536a-99cf-508dbaf1c907',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Mão de Obra','2026-12-16',340.00,'Diaria Carlos 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('913aab74-eda4-5836-a2de-a1dcd138c9bb',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Mão de Obra','2026-12-16',320.00,'Diaria Kainan 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('eafd74bf-9fc9-5d7e-9d98-931b6d00a941',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Mão de Obra','2026-12-16',320.00,'Diaria Wallace 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('74f2e0f3-9c24-58d6-9648-2db402a0900a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-16',340.00,'Diaria Ederson 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,680.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('fe24611e-dd2c-5d8f-a4b9-620a6d89b73d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-16',320.00,'Diaria Jose 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('10595b92-c388-5696-8b13-40cdd6da073b',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-16',320.00,'Diaria Neto 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('debf1b8a-27f4-5d6c-a066-cb9fd3363a90',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-16',320.00,'Diaria Igor 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Igor%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('eaddca31-cc8e-50b7-8e09-9079a9b53f03',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States') limit 1),'saida','Mão de Obra','2026-12-16',160.00,'Meia Thiago 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d65d4750-211a-58f4-8278-24b0a7ba5159',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States') limit 1),'saida','Mão de Obra','2026-12-16',170.00,'Meia Adalto 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f29965d0-0948-5bdd-826a-9dca56d1f94f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-16',160.00,'Meia Thiago 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ad36428b-b051-56c3-9395-ff27f5ef4b93',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-16',170.00,'Meia Adalto 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2071d87c-3eb1-53c9-9cbf-9325ae1b54e2',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('532 Union St Franklin') limit 1),'saida','Mão de Obra','2026-12-14',320.00,'Diaria Wallace',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('42a76d14-677f-53d3-8d25-9edfb3f882dc',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('22 blue heron way marshfield') limit 1),'saida','Mão de Obra','2026-12-16',223.33,'Home Depot Carlos',
    '2026-12-16','2026-12',null,null,223.33,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5437ae55-4354-55ae-9150-7e8dbf6fa017',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States') limit 1),'saida','Mão de Obra','2026-12-15',108.96,'',
    '2026-12-15','2026-12',null,null,108.96,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('266064c6-758b-5cb7-91b1-a2a93e5ade72',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'entrada','Receita do Trabalho','2026-12-15',9900.00,'',
    '2026-12-15','2026-12',null,null,3500.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0a624042-6811-57c7-80e4-e9980249d33d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA') limit 1),'saida','Materiais','2026-12-15',117.19,'',
    '2026-12-15','2026-12',null,null,117.19,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('81fb0f1d-86a4-5a04-9a1d-d4b9adaf0647',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('64-68 Kim terrace stoughton') limit 1),'entrada','Receita do Trabalho','2026-12-17',5550.00,'',
    '2026-12-17','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1dabb5e0-4b47-5c4a-bc56-b2dd230c0e19',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8 Overfield Drive Medfield MA') limit 1),'entrada','Receita do Trabalho','2026-12-17',1100.00,'',
    '2026-12-17','2026-12',null,null,1100.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c96d53be-cadd-5d0e-81ad-e0a675f42cc8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('244 Austin St West Newton, MA 02465 United States') limit 1),'saida','Materiais','2026-12-17',90.88,'82,00 + 8,88 (boaf Sec)',
    '2026-12-17','2026-12',null,null,90.88,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('95293713-4760-51fd-99e1-adfa6a35742a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac Comercial Unit') limit 1),'saida','Materiais','2026-12-17',1663.88,'Unidade Comercial',
    '2026-12-17','2026-12',null,null,1663.88,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b3c63054-af59-56cf-8f51-eb36641c8295',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Mão de Obra','2026-12-17',340.00,'Diaria Ederson 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,680.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2a92e889-6cdf-527d-a953-49c86a67b031',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA') limit 1),'saida','Mão de Obra','2026-12-17',320.00,'Diaria Kaynan 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b751215b-f9ff-597a-b639-0b59da321d9c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Mão de Obra','2026-12-17',320.00,'Diaria Jose 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e1493523-9199-5448-9d35-75de59e3e526',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Mão de Obra','2026-12-17',320.00,'Diaria Neto 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('80ceca36-3ad3-5a95-ad7c-b397f73bb40a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('70 Linden Road sSeekonk MA') limit 1),'saida','Mão de Obra','2026-12-17',340.00,'Diaria Carlos 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9c99311b-1d4d-5c59-9614-b283167b1f44',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('101 Doane St Cohasset MA') limit 1),'saida','Mão de Obra','2026-12-17',320.00,'diaria Wallace 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,320.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('efe97c21-4329-58a1-b978-d2f86935a278',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('70 Linden Road sSeekonk MA') limit 1),'saida','Runner','2026-12-17',250.00,'Gilberto 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a2a3bed7-8462-514d-b07f-bb2006ff0e2e',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-17',340.00,'Diaria Adalto 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a7fd0d2b-ff68-5fa5-bb35-ceb922c8df81',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-17',320.00,'Diaria Thiago 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Thiago%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e7cc401b-6061-511c-b58c-f47688328f6d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('64-68 Kim terrace stoughton') limit 1),'saida','Mão de Obra','2026-12-18',340.00,'Diaria Carlos 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9a9bff40-59a0-5eec-a7e0-058202195f52',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('64-68 Kim terrace stoughton') limit 1),'saida','Mão de Obra','2026-12-18',320.00,'Diaria Jose 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c802cea0-497b-5d42-aee1-7c3d2d303079',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('70 Linden Road sSeekonk MA') limit 1),'saida','Mão de Obra','2026-12-18',340.00,'Diaria Ederson 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,670.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('85a1d6a8-6725-543d-a9ca-0e66d19f21fd',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('70 Linden Road sSeekonk MA') limit 1),'saida','Mão de Obra','2026-12-18',320.00,'diaria Wallace 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,310.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c406c27b-fbd3-5124-9fcb-0af302520b35',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-18',340.00,'Diaria Adalto 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Adalto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('518a08b8-31ce-5f3a-ac21-54b91a06e481',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-18',320.00,'Diaria Neto 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('cbdb7415-d40b-572c-a755-e66490d39684',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','Mão de Obra','2026-12-18',320.00,'Diaria Nandin 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Nandin%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c459cfb5-4579-59e6-8092-3a4dd625fb2a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8 Overfield Drive Medfield MA') limit 1),'saida','Mão de Obra','2026-12-18',340.00,'Diaria Kaynan 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('723df445-b2a3-594f-92c6-294ab796d67a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Materiais','2026-12-18',11.73,'Materias',
    '2026-12-18','2026-12',null,null,11.73,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('95e22cfa-f6ff-5f1c-a4e2-47bee8ee41f8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('64-68 Kim terrace stoughton') limit 1),'saida','Mão de Obra','2026-12-21',320.00,'Diaria Kaynan 21/12',
    '2026-12-21','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7811a4da-96a7-56fe-b8ce-05ad068f96c5',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('64-68 Kim terrace stoughton') limit 1),'saida','Mão de Obra','2026-12-21',320.00,'Diaria Wallace 21/12',
    '2026-12-21','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('72dece0c-f2dc-5ecb-9eb4-0868b3cb6577',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Mão de Obra','2026-12-21',340.00,'Diaria Carlos 21/12',
    '2026-12-21','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8c7c3ee7-db2e-5485-8782-bcbc8c2f935f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Materiais','2026-12-21',108.90,'Carlos comprou',
    '2026-12-21','2026-12',null,null,108.90,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b5d948ae-5469-50ef-b369-8c437907010a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac Comercial Unit') limit 1),'saida','Materiais','2026-12-21',864.79,'Para o unit comercial',
    '2026-12-21','2026-12',null,null,864.79,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c65390d4-7a01-5ce1-8482-44047a47f4a3',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('830 broadway haverhill') limit 1),'entrada','Receita do Trabalho','2026-12-21',2600.00,'',
    '2026-12-21','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7e354a90-82a7-50cf-b09a-f42f54b8626d',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('201 Carter Street Tewksbury, MA 01876') limit 1),'entrada','Receita do Trabalho','2026-12-21',2800.00,'',
    '2026-12-21','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('726f0f27-0004-5540-b339-64aef3d640ec',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('830 broadway haverhill') limit 1),'saida','Materiais','2026-12-21',534.04,'Materiais',
    '2026-12-21','2026-12',null,null,534.04,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c0270150-fd3d-59f5-9fae-b826da2cfa5a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('201 Carter Street Tewksbury, MA 01876') limit 1),'saida','Materiais','2026-12-21',534.04,'Materiais',
    '2026-12-21','2026-12',null,null,534.04,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e9e4eb18-0f20-5fc5-8438-977b511aa7ea',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac unit F') limit 1),'saida','SubContratados','2026-12-11',3420.00,'Gilsinho Gas',
    '2026-12-11','2026-12',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9af9d92a-776e-52ce-8047-829e78534138',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','SubContratados','2026-12-09',1848.00,'Gilsinho Gas',
    '2026-12-09','2026-12',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ebf9cd6e-0596-573a-b790-e498ad8419d4',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac unit F') limit 1),'saida','SubContratados','2026-12-11',150.00,'Gilsinho Gas',
    '2026-12-11','2026-12',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a6ad36bf-cc24-5e5a-9967-ecdfefc36d43',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('12 woodvue road, Windham, NH') limit 1),'saida','Drywall','2026-12-11',450.00,'Gabriel',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gabriel%') order by created_at limit 1),null,450.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('be98e9a0-12fe-5658-93a3-4706c048308c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('322 Church St., Marlboro') limit 1),'saida','Drywall','2026-12-11',350.00,'Gabriel',
    '2026-12-11','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gabriel%') order by created_at limit 1),null,350.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('42ecc16e-0955-51ae-90a3-948364290802',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Drywall','2026-12-16',700.00,'Gabriel',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gabriel%') order by created_at limit 1),null,700.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0911e291-57b9-5c8a-9248-c9572209547f',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('57 Birchcroft Rd, Canton') limit 1),'saida','Drywall','2026-12-15',2079.00,'Gabriel',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gabriel%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('34606bea-c55b-5141-a556-8d1b8d612ecb',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Drywall','2026-12-16',559.00,'Gabriel',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gabriel%') order by created_at limit 1),null,559.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ae6d6f34-718e-5cfa-9150-cf7b8cde5d5e',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8 Overfield Drive Medfield MA') limit 1),'saida','Materiais','2026-12-18',35.66,'',
    '2026-12-18','2026-12',null,null,35.66,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2cb2c7ed-edfa-5171-8d57-01ab0d9788fd',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('85 Emerson Rd Wellesley Hills, MA 02481 United States') limit 1),'saida','Materiais','2026-12-18',1054.74,'',
    '2026-12-18','2026-12',null,null,1054.74,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('de9cc2ba-bacf-5f23-b690-d8070c11a605',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-22',340.00,'Diaria Carlos 22/12',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b3650952-769b-5cf5-9032-175d9cc217b7',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-22',320.00,'Diaria Wallace 22/12',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('226137af-152e-586c-9355-38940737353a',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-22',320.00,'Diaria Ederson 22/12',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('19f7ec9e-505c-5929-960a-7ba943dec9ea',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-22',320.00,'Diaria Kayana 22/12',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a3d12ffc-435f-568a-b7b5-2db888debec7',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('201 Carter Street Tewksbury, MA 01876') limit 1),'saida','Mão de Obra','2026-12-22',320.00,'Diaria Jose 22/12',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6fc7f688-088e-5096-adf6-bd2c313fd498',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('201 Carter Street Tewksbury, MA 01876') limit 1),'saida','Mão de Obra','2026-12-22',320.00,'Diaria Neto 22/12',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('685e4c41-86c4-55ff-8981-bc7e21b28f56',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('85 Emerson Rd Wellesley Hills, MA 02481 United States') limit 1),'saida','Runner','2026-12-21',250.00,'Diaria Gilberto 21/12',
    '2026-12-21','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4be93d3b-2cdb-5a5c-9acd-8c23080b2eaf',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('85 Emerson Rd Wellesley Hills, MA 02481 United States') limit 1),'saida','Runner','2026-12-22',250.00,'Diaria Gilberto 22/12',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('99057db3-45c1-5f1f-8d54-4e9d38bd95ed',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('160 Town Farm Rd Chester, NH') limit 1),'saida','Materiais','2026-12-15',458.84,'',
    '2026-12-15','2026-12',null,null,458.84,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6e2ecb9d-4721-5e05-9d64-4888e6ddea4e',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Materiais','2026-12-15',523.92,'',
    '2026-12-15','2026-12',null,null,523.92,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f63f0e36-7068-528b-b056-cbbf553de710',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('400 River rd Hudson ma 01749') limit 1),'saida','Materiais','2026-12-15',238.31,'',
    '2026-12-15','2026-12',null,null,238.31,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('43721891-5969-59b2-be0a-d8e333455504',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('8 Overfield Drive Medfield MA') limit 1),'saida','Materiais','2026-12-15',21.96,'',
    '2026-12-15','2026-12',null,null,21.96,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b91ba7a1-3e10-555e-b3a7-32d387a7f081',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('85 Emerson Rd Wellesley Hills, MA 02481 United States') limit 1),'entrada','Receita do Trabalho','2026-12-21',9500.00,'',
    '2026-12-21','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8ad39072-67a0-5e0c-bb1a-ee4886a2b9eb',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac Comercial Unit') limit 1),'entrada','Receita do Trabalho','2026-12-08',6630.00,'',
    '2026-12-08','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d3613528-5c4b-50ff-b560-ec5443abb73c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA') limit 1),'saida','Mão de Obra','2026-12-23',340.00,'Diaria Carlos 23/12',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ae4fa9e4-e4e9-56af-90fe-d98cf9e777c8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA') limit 1),'saida','Mão de Obra','2026-12-23',320.00,'Diaria Jose 23/12',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c48fef39-1142-5ad8-ab8f-adba8030ada8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA') limit 1),'saida','Mão de Obra','2026-12-23',320.00,'Diaria Neto 23/12',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0975c065-dbd4-567b-9492-02b896888175',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-23',320.00,'Diaria Wallace 23/12',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c9e61a76-ed7f-56d3-a9b6-d867f49f81fe',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-23',320.00,'Diaria Kaynan 23/12',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2cc8d3dc-8e44-5346-a942-d03428ceb707',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-23',340.00,'Diaria Ederson 23/12',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9ab9401b-51dd-59d2-b7bc-43e4c9084bb7',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('131 Edgerly School Rd, NH') limit 1),'entrada','Receita do Trabalho','2026-12-23',41000.00,'30% entrada/ 40% inicio/ 30% finalizado',
    '2026-12-23','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8b29f3fd-9f42-5aab-8b6b-52b81d33d4f9',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac unit F') limit 1),'saida','SubContratados','2026-12-23',5280.00,'',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Claudinei%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8aad89b2-3f26-5034-b5d5-652334a195f6',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('76 Maverick St Dedham, MA') limit 1),'saida','SubContratados','2026-12-23',1265.00,'Gilsinho Gas',
    '2026-12-23','2026-12',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('deb96995-3f0a-5390-a67b-4fb2cdc1349c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('66 Preston Street Hillsboro') limit 1),'saida','SubContratados','2026-12-23',350.00,'pintura do teto - Valmison',
    '2026-12-23','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4481bb26-328c-5055-86d4-887ca6926825',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1 Liberty st Merrimac Comercial Unit') limit 1),'saida','SubContratados','2026-12-24',3000.00,'Luiz preciasr confirmar exato',
    '2026-12-24','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f19983f6-9d3f-54c0-9ade-4b6af8be0400',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA') limit 1),'saida','Mão de Obra','2026-12-24',340.00,'Diaria Carlos 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4771a240-00e8-5259-b66b-c5924f17fca3',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA') limit 1),'saida','Mão de Obra','2026-12-24',230.00,'Diaria Jose 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jose%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('baf129aa-71ee-5d1e-b922-d570ae3dcbe8',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('4 Senna Terrace, Billerica, MA 01821, USA') limit 1),'saida','Mão de Obra','2026-12-24',320.00,'Diaria Neto 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Neto%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7d8bf678-24a2-52be-9706-7b2a99dc89a4',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-24',320.00,'Diaria Wallace 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Wallace%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8e565194-14b0-53cc-9949-a76e55f79093',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-24',320.00,'Diaria Kaynan 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Kaynan%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('23e2f30c-2a93-5cf9-8f18-6e9a54214101',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('1029 Frost Hill Road, Belmont, Vermont') limit 1),'saida','Mão de Obra','2026-12-24',340.00,'Diaria Ederson 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Ederson%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('dcc98739-0603-56fd-9423-dd7344e232a1',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('830 Broadway, Haverhill, MA 01832, EUA') limit 1),'saida','Mão de Obra','2026-12-24',320.00,'Diaria Jeferson 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Jeferson%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('859c3d76-1655-5c29-8dd4-a1526c47947c',v_owner,(select id from public.obras where owner_id=v_owner and lower(btrim(nome))=lower('830 Broadway, Haverhill, MA 01832, EUA') limit 1),'saida','Mão de Obra','2026-12-24',320.00,'Diaria Tio Jeferson 24/12',
    '2026-12-24','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Tio%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('faacaa6c-4405-5401-8d11-fc090b536353',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-11-30',250.00,'Gilberto',
    '2026-11-30','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('00519b99-12c3-58cf-8a7e-1769416cb9e2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-01',250.00,'Gilberto',
    '2026-12-01','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f322d7d1-5cd1-59e1-bf9b-da809ed32b85',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-02',250.00,'Gilberto',
    '2026-12-02','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('bae597bf-1058-5767-bd31-795345bc2d25',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Anteriores - Entrada/Despesa','2026-11-05',16000.00,'Art Lux - {14/12 conta de 4150 (3666 foi desconta) + 4000} reduzidos doque deve',
    '2026-11-05','2026-11',null,null,13656.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7305166c-f843-51a6-b7df-3c37dd1e30d5',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Mão de Obra','2026-11-12',2000.00,'Carlos - Antigos 2.000',
    '2026-11-12','2026-11',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4df955fb-cc92-5406-b323-5341d47d42e0',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-11-12',6000.00,'Luiz (eu) - pessoal - 17/12 + 200',
    '2026-11-12','2026-11',null,null,3992.64,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a777adf3-ef24-5bdd-a614-ecd86a7926d0',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Anteriores - Entrada/Despesa','2026-11-05',7080.00,'Oliver - Material a pagar',
    '2026-11-05','2026-11',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d40a3f82-636c-583f-9170-4a24b0e75514',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Drywall','2026-11-20',2000.00,'Gilsinho - Laconia - drywall (não pago)',
    '2026-11-20','2026-11',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),2000.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d40a477c-271f-52bb-a29e-c31728abb723',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Drywall','2026-11-20',400.00,'Gilsinho - Mechanic St Leominster - drywall (600 – pagou 200)',
    '2026-11-20','2026-11',null,(select id from public.subcontratados where owner_id=v_owner and lower(nome) like 'gilsinho%' limit 1),400.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c52b6441-9ebc-55ef-ad2c-77237d1df5e2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'entrada','Transferência','2026-11-29',67.47,'dinheiro em conta',
    '2026-11-29','2026-11',null,null,67.47,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('975ce154-8e93-5563-9a12-85312cd96745',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','IA e Aplicativos','2026-12-04',314.28,'Apple bill',
    '2026-12-04','2026-12',null,null,314.28,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7c9eef4a-a61a-5e38-bba2-3858c5126ab4',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-05',50.00,'Abastecimento 05/12',
    '2026-12-05','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,50.00,true,'004-Ford Transit 350','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('de7be605-1faf-54d9-8b4c-c7e858eca3c5',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-05',1200.00,'Renan Retira Salario 30 a 6',
    '2026-12-05','2026-12',null,null,1200.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0d5e97f4-e514-56c7-90cf-8499112e8e06',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-07',73.61,'Renan Combustivel',
    '2026-12-07','2026-12',null,null,73.61,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('583cca1f-0453-553c-aabb-e0c5ceae4f98',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-08',50.00,'Luiz Combustivel',
    '2026-12-08','2026-12',null,null,50.00,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('572477f1-516e-5d05-8bf1-9b2a466648b4',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Troca de Óleo','2026-12-08',163.26,'Troca de oleo data de hoje',
    '2026-12-08','2026-12',null,null,163.26,true,'004-Ford Transit 350','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('ab3f1ffd-f709-591d-8464-2d3ddf23f6e9',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-08',1200.00,'Salario Luiz Retirada 30 a 6',
    '2026-12-08','2026-12',null,null,1200.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d5532c3b-350a-5c2c-8ed6-853c50127f42',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-08',82.63,'Luiz Combustivel',
    '2026-12-08','2026-12',null,null,82.63,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('87c4f159-f9d5-5a80-88dd-1bed6c49b1d7',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-07',86.07,'Renan combustivel',
    '2026-12-07','2026-12',null,null,86.07,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('24cbc572-67a1-5747-8f76-9e371c574dda',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-07',5.03,'Renan combustivel',
    '2026-12-07','2026-12',null,null,5.03,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('96d00dae-d163-5900-9a2f-8580b50a355f',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Ferramentas','2026-12-09',104.75,'Bon tool Martar Board Stand high DBL chain 54”',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,104.75,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('814b816c-d82c-540d-b9de-477862fdd3e3',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-09',74.98,'Carlos abasteceu',
    '2026-12-09','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,74.98,true,'003-Ford Transit 250','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('fd2b1e69-62f6-57aa-82f2-31d048aa3042',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-05',250.00,'Gilberto',
    '2026-12-05','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('23d87b0f-e77f-5b27-93a3-93120474c163',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-10',80.00,'Emerson Abastecimento',
    '2026-12-10','2026-12',null,null,80.00,true,'004-Ford Transit 350','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('50d227b3-1d0f-50b3-8cd1-260afad198cc',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-10',212.05,'Renan pessoal retornara valor a conta da empresa',
    '2026-12-10','2026-12',null,null,212.05,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9118ac00-3f61-513d-a457-367668930358',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Materiais','2026-12-11',1568.46,'Home Depot (Estoque la)',
    '2026-12-11','2026-12',null,null,1568.46,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('16aca03a-faec-57d3-a20a-ec0290a65da8',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-07',89.51,'Gasolina',
    '2026-12-07','2026-12',null,null,89.51,true,'003-Ford Transit 250','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('29716289-5a3f-59d5-ac2e-9644db11c3db',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Alimentação','2026-12-07',55.00,'Almoço',
    '2026-12-07','2026-12',null,null,55.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d9403fd4-776f-5562-ad81-ac11f0f25a06',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Alimentação','2026-12-07',84.31,'Alimentação (Mao de obra)',
    '2026-12-07','2026-12',null,null,84.31,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('014c8810-7784-531c-9162-4d417573a0ac',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Juros','2026-12-07',20.00,'juros conta negativa',
    '2026-12-07','2026-12',null,null,20.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('bc07f245-e639-52ad-b5c8-67b734e6ae91',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Outros','2026-12-10',15.94,'Seguro carro',
    '2026-12-10','2026-12',null,null,15.94,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c05a02d9-5bbe-57a7-a856-315767d802df',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Outros','2026-12-10',35.00,'Pick of Aumentar credito',
    '2026-12-10','2026-12',null,null,35.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('58a144f9-6743-565f-98bb-f742d5aa3fcb',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-11',778.50,'Churrasqueiro',
    '2026-12-11','2026-12',null,null,778.50,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('983148da-d8fc-5c36-9d2f-a7aca444022d',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Licenças e Taxas','2026-12-11',59.49,'Joist Assinatura',
    '2026-12-11','2026-12',null,null,59.49,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('61f2e72d-6163-57c9-85cd-c63561899fe2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Alimentação','2026-12-11',28.52,'Almoço',
    '2026-12-11','2026-12',null,null,28.52,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1d045b5a-0930-56a3-874d-0a87f1c18450',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Materiais','2026-12-11',600.00,'Rolos de papeis',
    '2026-12-11','2026-12',null,null,600.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6bb8553a-c47d-500c-a856-cd20bd36efe4',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-11',210.00,'Bartender',
    '2026-12-11','2026-12',null,null,210.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('25d8dbc7-2efe-5d10-9735-d0b3b11bb5e5',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Materiais','2026-12-11',324.54,'Material China (teste)',
    '2026-12-11','2026-12',null,null,324.54,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9573155b-0013-5a29-88f9-3fc8b88b591f',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-11',80.00,'Emerson Abastecimento',
    '2026-12-11','2026-12',null,null,80.00,true,'004-Ford Transit 350','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('598d56e1-47ed-5b0e-8eac-47970e28fc9b',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-11',42.55,'Emerson Abastecimento',
    '2026-12-11','2026-12',null,null,42.55,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('37ba51ad-95fd-5772-aa22-ff5fc30a4824',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-14',68.80,'combustivel',
    '2026-12-14','2026-12',null,null,68.80,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('09576d28-dd42-5891-8981-e5d7cd103566',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Custos administrativos','2026-12-14',19.99,'interno gastos',
    '2026-12-14','2026-12',null,null,19.99,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a28a8685-25c6-5079-9399-46e874876b2f',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','IA e Aplicativos','2026-12-14',188.03,'Apple Bill Debit Card- Contas pagas',
    '2026-12-14','2026-12',null,null,188.03,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('567f022a-876d-5b7f-8b74-a1a746fd8ebe',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-14',50.00,'combustivel',
    '2026-12-14','2026-12',null,null,50.00,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('53f20de3-2fe4-57cd-8228-c25297e2f828',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-14',980.00,'Emerson',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%') order by created_at limit 1),null,980.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('cf876800-639b-5652-bfb4-4c229bf76e8f',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-14',48.50,'combustivel',
    '2026-12-14','2026-12',null,null,48.50,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('2c63bcde-87f5-5d11-a6dd-d3a6626867ee',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Custos administrativos','2026-12-14',1.99,'interno gastos',
    '2026-12-14','2026-12',null,null,1.99,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c334aac3-980d-53e1-a2c2-252ea624c179',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Seguro - Exceto mão de obra','2026-12-14',122.60,'Seguro da Companhia',
    '2026-12-14','2026-12',null,null,122.60,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('fe0d7546-9316-5603-b99b-162573a9bd20',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-12',300.00,'Reserva Confra',
    '2026-12-12','2026-12',null,null,300.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('a138e25c-3882-5d32-bbde-e9f111806def',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Marketing','2026-12-14',152.72,'Marketing Facebook',
    '2026-12-14','2026-12',null,null,152.72,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('81982a5c-7a53-5ddc-a39e-91ef42e33012',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Custos administrativos','2026-12-14',31.91,'interno gastos',
    '2026-12-14','2026-12',null,null,31.91,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6fe77078-949e-57d5-a7e8-f39cb7ef2f05',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Comissão','2026-12-14',362.50,'School St, Laconia NH',
    '2026-12-14','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Franscisco%') order by created_at limit 1),null,362.50,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b1e2ccc7-3fca-551b-84ff-c1962533d014',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-14',304.83,'(Virou Salario Dono) Gastos jantar Luiz / Abatido no salario da semana 14 a 20 de dezembro',
    '2026-12-14','2026-12',null,null,304.83,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('61da705b-b06c-5f24-a05f-72eb79081347',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-14',50.00,'Combustivel',
    '2026-12-14','2026-12',null,null,50.00,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('11fc42b0-9af0-54a0-8e88-9b747d5fec4c',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-14',83.56,'Combustivel',
    '2026-12-14','2026-12',null,null,83.56,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('74baf5b5-ea90-58b0-8979-ae8c0e68045d',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Materiais','2026-12-14',39.28,'Supllies',
    '2026-12-14','2026-12',null,null,39.28,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('244546a6-fc32-53ee-81ac-baafc302827b',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-14',765.00,'Company Party',
    '2026-12-14','2026-12',null,null,765.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('76e1f83b-7c15-5c69-a6fc-b066e1240522',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Marketing','2026-12-14',515.66,'Plotagem',
    '2026-12-14','2026-12',null,null,515.66,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('890c61ba-589a-5516-a8cf-3e303aa6818a',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Alimentação','2026-12-14',29.49,'Luiz almoco',
    '2026-12-14','2026-12',null,null,29.49,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d674d5d9-63a4-5f22-982b-63baf5fb4d0a',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-15',77.29,'Combustivel',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,77.29,true,'003-Ford Transit 250','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8fb2e130-5a5c-5b58-82a8-df8538be6fe6',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Transferência','2026-12-14',438.79,'Venmo para BofA',
    '2026-12-14','2026-12',null,null,438.79,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('68accb1e-cc33-5abe-bb33-30dd6fa4afd2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Aluguel (warehouse)','2026-12-15',2616.64,'Aluguel Deposito',
    '2026-12-15','2026-12',null,null,2616.64,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('804ab8ef-e504-507b-8c30-66d9cf814ea3',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-15',80.00,'Emerson Combustivel',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%') order by created_at limit 1),null,80.00,true,'004-Ford Transit 350','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('45956209-404a-53f6-be44-ddb04d0c5518',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-15',18.04,'Gasolina para Gerador',
    '2026-12-15','2026-12',null,null,18.04,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d918ccba-71ba-51c7-9068-26467c9c2b8a',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Transferência','2026-12-15',500.00,'Venmo para Emerson',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%') order by created_at limit 1),null,500.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('213ff078-8877-51dd-8739-e7458b53ea40',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Comissão','2026-12-15',362.50,'Laconia',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Pablo%') order by created_at limit 1),null,362.50,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('757347bb-27f4-5bd9-8d81-5607095caf0f',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-15',210.00,'Confra pago a JULIABA BUFFET',
    '2026-12-15','2026-12',null,null,210.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b526ebb1-4c20-5d8c-ae23-26ca2b1d4350',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-15',25.00,'Combustivel Van 150',
    '2026-12-15','2026-12',null,null,25.00,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8c4201cb-2f0c-5dac-ac76-827f66853a36',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Licenças e Taxas','2026-12-15',40.00,'Taxas do banco dia 15 e 16',
    '2026-12-15','2026-12',null,null,40.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b9fab3ee-c389-5391-b63d-151b7d62fcb2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-15',53.58,'',
    '2026-12-15','2026-12',null,null,53.58,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('dee6ba9c-baab-5461-889e-23f3ab4ce11d',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','IA e Aplicativos','2026-12-15',15.93,'Xbox',
    '2026-12-15','2026-12',null,null,15.93,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e8ab9c62-ac09-5118-b163-625f2c64cedc',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-16',880.00,'Luiz 07 a 13 menos ( DesIn-00072 e DesIn-00053)',
    '2026-12-16','2026-12',null,null,880.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('0239022a-db09-5f2f-9b3a-76fd5803e0de',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-15',150.00,'',
    '2026-12-15','2026-12',null,null,150.00,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f7d16d49-2edf-5ea7-a3c0-3be29ec92025',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-17',68.69,'Carlos - Retornar',
    '2026-12-17','2026-12',null,null,0.00,true,'003-Ford Transit 250','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('39ec1a42-a7ba-5094-a1cf-a4f76c5f5720',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','IA e Aplicativos','2026-12-16',42.49,'Apple Bill',
    '2026-12-16','2026-12',null,null,42.49,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('4c1daa23-d1a0-54cb-ab24-87b9d20728cd',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-16',50.00,'',
    '2026-12-16','2026-12',null,null,50.00,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3d2fff08-745c-5a29-83fc-6527b6db68f4',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Transferência','2026-12-17',2450.00,'Venmo + caixa para Boaf Sec',
    '2026-12-17','2026-12',null,null,2450.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('f12f2923-cc13-5321-bf71-3b555aa3ffe1',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'entrada','Transferência','2026-12-17',2450.00,'Boaf recebeu Venmo + caixa',
    '2026-12-17','2026-12',null,null,2450.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b91d4a97-72b3-53cc-ab5d-e74b80c6660c',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Transferência','2026-12-17',2620.00,'caixa para Boaf Sec',
    '2026-12-17','2026-12',null,null,2620.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5cfee76f-e3c4-503b-9a83-8989e06d640c',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'entrada','Transferência','2026-12-17',2820.00,'Boaf recebeu caixa',
    '2026-12-17','2026-12',null,null,2820.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6bd6e5da-e743-562d-9a9b-fec9180ef86b',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'entrada','Transferência','2026-12-17',52.46,'Venmo  para Boaf Sec',
    '2026-12-17','2026-12',null,null,52.46,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('41f81681-3f82-5013-89d0-652062d48f53',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-17',122.12,'Confra',
    '2026-12-17','2026-12',null,null,122.12,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('8e52b1e3-fbcc-56b8-8716-95857ec8331c',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-17',50.00,'Combustivel',
    '2026-12-17','2026-12',null,null,50.00,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e6a975cb-b796-5974-ab25-70fd71a08a2b',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-17',690.00,'confra',
    '2026-12-17','2026-12',null,null,690.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('039f2827-c0a7-543e-aebe-2fcb75045574',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-17',250.00,'Gilberto varios locais 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c25741ec-ef4c-58f8-bc37-2cfabbebc1f2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','IA e Aplicativos','2026-12-18',74.38,'Quickbooks',
    '2026-12-18','2026-12',null,null,74.38,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1dba45e0-4572-53ed-bba2-66131e0d66e0',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-18',250.00,'Gilberto Diaria 18/12',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Gilberto%') order by created_at limit 1),null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e37273f9-3c9c-5ecc-ad1d-9432a632ff4f',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Alimentação','2026-12-18',10.37,'Alimentaçao',
    '2026-12-18','2026-12',null,null,10.37,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('6cc772e5-80c4-5fce-9ae5-82958b62ed80',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Eventos Internos','2026-12-18',390.87,'Bebidas',
    '2026-12-18','2026-12',null,null,390.87,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('9044351e-6251-5faa-83d8-73724c0f58fd',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Mão de Obra','2026-12-18',778.50,'Anilton Muniz',
    '2026-12-18','2026-12',null,null,778.50,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('716bbbbd-76fc-525c-b908-4e76b9e60ee1',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-18',77.11,'',
    '2026-12-18','2026-12',null,null,77.11,true,'003-Ford Transit 250','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7ce95317-5dfe-5166-a810-b4bd24902b5d',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Alimentação','2026-12-18',91.41,'Alimentaçao',
    '2026-12-18','2026-12',null,null,91.41,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5a759458-1b59-5899-96ae-d7ba609960a7',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','IA e Aplicativos','2026-12-21',142.39,'aplicativos 108,35 + 18,05 + 15,99',
    '2026-12-21','2026-12',null,null,142.39,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('53bd515f-b9d7-572d-9f86-529c0e623b1a',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-21',52.69,'',
    '2026-12-21','2026-12',null,null,52.69,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('b3b51c35-aaee-5123-b308-e8e57eb52d72',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-21',900.00,'Renan salario 07 a 13 de dezembro',
    '2026-12-21','2026-12',null,null,900.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('03575a35-f39b-5c59-bd8f-2e6bcfee31a1',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Transferência','2026-12-21',3000.00,'Boaf sec recebeu de Venmo',
    '2026-12-21','2026-12',null,null,3000.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('7cd41c2e-eeec-56da-ba20-a590849ed0cb',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'entrada','Transferência','2026-12-21',3000.00,'Venmo para Boaf Sec',
    '2026-12-21','2026-12',null,null,3000.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('d9a33c69-f6a4-5a47-8b8d-7ce9d08762c9',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Licenças e Taxas','2026-12-21',50.00,'Taxa do banco',
    '2026-12-21','2026-12',null,null,50.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c430a5e9-bffd-56c2-9fe6-09493ce8e589',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-15',220.00,'Emerson 15/12',
    '2026-12-15','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%') order by created_at limit 1),null,220.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e76c1a1f-d838-5cf5-830b-57b60d9bbce4',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-16',220.00,'Emerson 16/12',
    '2026-12-16','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%') order by created_at limit 1),null,220.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5c8104ee-9f4b-5256-8666-f4be7f905a2a',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-17',220.00,'Emerson 17/12',
    '2026-12-17','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%') order by created_at limit 1),null,220.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('70c54057-13a8-5158-bf87-d9dff4360f2c',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Runner','2026-12-18',240.00,'Emerson 18/12 (Tip de 20,00) Autorizado pelo Luiz',
    '2026-12-18','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Emerson%') order by created_at limit 1),null,240.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('850888a4-ca82-59eb-bdff-e6d41af2883a',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-21',1200.00,'salario Luiz Semana 14 a 20',
    '2026-12-21','2026-12',null,null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('e6f3dcca-caac-5226-98ae-f1badd3d7bd2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-21',1200.00,'salario Luiz Semana 21 a 27',
    '2026-12-21','2026-12',null,null,250.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('eeaf7a08-5588-584e-92c4-cf5e3263f4a3',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Custos administrativos','2026-12-21',1831.00,'Mentoria',
    '2026-12-21','2026-12',null,null,1831.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('031001a4-9e5a-5d7e-9f1c-d990e656d8db',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-21',50.00,'',
    '2026-12-21','2026-12',null,null,50.00,true,'004-Ford Transit 350','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('231a95fc-1472-59bb-a025-a0090f5f5b6e',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-21',23.37,'',
    '2026-12-21','2026-12',null,null,23.37,true,'005-Chevrolet Silverado','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('eb51161a-4472-5dc0-b505-fda8af104f64',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Despesas gerais do negócio','2026-12-21',8.00,'Ajude luiz pagou ao rapaz',
    '2026-12-21','2026-12',null,null,8.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('43f7a2b9-fd06-5c04-9c28-bd7fbc149979',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-22',1200.00,'Salario Renan 14 a 20 de dezembro',
    '2026-12-22','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('380e6558-9245-526e-9499-440a22c899a2',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-22',1200.00,'Salario Renan 21 a 27 de dezembro',
    '2026-12-22','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5339ad32-a896-52bf-b6d2-402bde62e520',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-22',1200.00,'Salario Renan 28 a 03 de janeiro',
    '2026-12-22','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('3780a45e-eb05-5117-945c-10a500f87fea',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Salário dono','2026-12-22',1200.00,'Salario Luiz  28 a 03 de Janeiro',
    '2026-12-22','2026-12',null,null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('35a1468c-0dbc-594e-9094-f987b08af5df',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-22',141.28,'Gasolina',
    '2026-12-22','2026-12',null,null,141.28,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('78301c20-503c-5126-97dc-1e4e4119091d',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Troca de Óleo','2026-12-22',75.54,'Troca de Oleo e Filtro',
    '2026-12-22','2026-12',null,null,75.54,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('c15c580d-1747-5124-8859-6cb5f463a284',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Combustível','2026-12-22',50.19,'Gasolina',
    '2026-12-22','2026-12',null,null,50.19,true,'002-Ford Transit 150','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('220a59da-4a7a-5967-b91f-d8883c2c0289',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Transferência','2026-12-22',50.04,'BofA Sec recebeu da Art Lux',
    '2026-12-22','2026-12',null,null,50.04,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1498d8d4-681e-5239-b2e2-bca1924bf6c1',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'entrada','Transferência','2026-12-22',50.04,'Valor foi para a conta do Renan, para acertar valores',
    '2026-12-22','2026-12',null,null,50.04,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('1350cedc-a554-5ab6-b6f0-e1be8677d2f6',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Custos administrativos','2026-12-22',707.78,'Anderson Ref Dezembro Pag Janeiro',
    '2026-12-22','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Anderson%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('01ba19b1-3608-52dd-99ac-3e49a73564d6',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Ferramentas','2026-12-23',13.79,'Carlos retornar',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,pessoa_id,subcontratado_id,valor_baixado,manual,carro,criado_por_email)
    values('5f22f550-8066-5c51-b287-0da5027f4e95',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),'saida','Ferramentas','2026-12-23',18.39,'Carlos retornar',
    '2026-12-23','2026-12',(select id from public.pessoas where owner_id=v_owner and lower(nome) like lower('Carlos%') order by created_at limit 1),null,0.00,true,'','importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,valor_baixado,manual,criado_por_email)
    values('8c837fea-acca-575b-81ff-4fde7448dc96',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),
    'entrada','Erro/Correção','2026-12-21',5427.29,'Erro-Verificar (crédito na conta Art Lux)',
    '2026-12-21','2026-12',5427.29,true,'importacao-planilha');
  insert into public.lancamentos(id,owner_id,obra_id,tipo,categoria,data,valor,descricao,
    data_vencimento,competencia,valor_baixado,manual,criado_por_email)
    values('ec0da05c-71c1-597c-9f1d-f9dcde218059',v_owner,(select id from public.obras where owner_id=v_owner and lower(nome) like 'overhead%' order by created_at limit 1),
    'entrada','Erro/Correção','2026-12-21',3000.00,'Erro-Verificar (crédito na conta Art Lux)',
    '2026-12-21','2026-12',3000.00,true,'importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f334e9fe-f486-5aeb-a385-83cca4f4e711',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    1400.00,'2026-12-03','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'73e98acb-8483-57f9-a80b-9ea35d84a05a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    17500.00,'2026-12-01','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'07736d03-f14f-5426-a6ac-0997c9a6c253',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    2400.00,'2026-12-03','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a1d2a997-9642-57a4-94c1-17bdf73df532',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    170.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d46803b5-d8d8-56ff-aecc-0215fd84bc57',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6f43443b-4452-5477-9e3d-30ea570f9786',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    160.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f0693f24-f48f-5858-a6c4-3cdcbf989615',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    160.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'11bdba6a-72ae-53bf-95aa-bae83dfd0900',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    340.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2350f371-38ff-5069-9826-d64a946ff79b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'77d4fc1c-e3c5-5746-8665-1b19b3043a9f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    320.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'22cfb552-7258-53bc-8b51-72aa4ada51ec',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    320.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2579fcd8-c97d-5439-aa2c-d48430751809',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    340.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3f1d3000-d179-521b-9cd4-ab96e1afb925',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    160.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'81ad2015-28be-5a0b-9c85-80c14ac4a027',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    320.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ccb934b8-1cff-5ef4-8586-242a31d561a2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    320.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'11685f2d-9142-576e-9fe0-bc1b386fb20f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    1728.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'57c95008-0341-5622-bf42-d63ddf47c564',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    120.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d7805ce8-1a1f-5114-822a-00707795131d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    200.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d49eb8a4-15eb-5502-a86b-da52fbcb23e0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    200.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d2ca1ba2-b0ae-5e44-83c7-5cd93a88d3dc',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Pago-Anterior'),
    5945.00,'2026-11-29','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c52b6441-9ebc-55ef-ad2c-77237d1df5e2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    67.47,'2026-12-04','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'975ce154-8e93-5563-9a12-85312cd96745',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    314.28,'2026-12-04','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d49eb8a4-15eb-5502-a86b-da52fbcb23e0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    2990.00,'2026-12-04','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d40a3f82-636c-583f-9170-4a24b0e75514',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    2000.00,'2026-12-04','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d40a477c-271f-52bb-a29e-c31728abb723',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    10.00,'2026-12-04','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'7c9eef4a-a61a-5e38-bba2-3858c5126ab4',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    50.00,'2026-12-05','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'fba6c8ea-2b36-5b1b-827c-c112e96f26aa',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-05','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'de7be605-1faf-54d9-8b4c-c7e858eca3c5',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    1200.00,'2026-12-05','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'caf96f67-3499-52f6-8c59-8ce54415c903',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    50.00,'2026-12-07','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0d5e97f4-e514-56c7-90cf-8499112e8e06',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    73.61,'2026-12-07','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'fd8fdb3d-436f-5d24-aa8f-cb263d89b5f8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    433.64,'2026-12-05','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0cb676fb-9361-557e-a1be-0c8f6f9dbdb9',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    91.54,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'583cca1f-0453-553c-aabb-e0c5ceae4f98',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    50.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3d8a77d1-c02a-5a33-b979-6091fdaa4f84',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    2500.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c15ec6aa-adf6-588a-8896-d7170c57d082',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    53.49,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'572477f1-516e-5d05-8bf1-9b2a466648b4',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    163.26,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'07736d03-f14f-5426-a6ac-0997c9a6c253',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    8500.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9866282c-e41e-581a-a911-e143ab1f0f37',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    8778.33,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1da88e45-6b53-5839-a996-194f8b3d948b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    5514.38,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ab3f1ffd-f709-591d-8464-2d3ddf23f6e9',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    1200.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ea4a924f-8025-5219-b3e6-74daae7cc8e9',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    5484.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'535deb76-bd58-50e1-8139-82271000ab8e',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    3982.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'17c72526-cedf-50bd-9a83-e939fed29e0b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    6000.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2010b2ba-233e-5e51-8224-deb949673721',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    600.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'360a1ef5-eb7a-5461-bb1a-799474e82fbd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1daaa9a8-7d93-59d1-a89d-3281074fed5d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9d0a53f0-f52e-5472-867d-6fe17f157e3a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3863fba2-dd41-5698-aa27-5bc84ba92d71',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'66545667-ea8c-526b-b876-69ed1fa8ae27',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'57a7a16b-0896-54d0-839d-97af665257a0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'7fd88107-f4ca-5c6e-9bb4-14a269f0443a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6f094c00-02cd-54b0-8378-090e42001377',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'64a373dd-022a-562a-b6bf-e7bf6f921e7c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ad475d28-b340-5549-bdaf-51cd1ef7c148',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'dec52fdf-4f58-570e-9036-cb7a19da9614',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a8d4ca95-d531-5c5e-8115-05dc966443d2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'704495ca-da51-5b11-8469-6198a94bd509',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'90e7f0a2-89f6-504a-b8df-a9caf081e539',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'75309b5e-b5d7-5ea0-87b3-9647dc8fdb8f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'de60d136-1817-5352-8f95-af179127c6f1',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    160.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0e0b8436-4574-5674-98f6-bb9e00a31fff',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    160.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c5395428-1f4a-5d4e-a813-12aec48bc8b7',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6f35fb0f-db6a-5337-8d0a-245b827fd2db',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'afd523ae-8d96-59ca-b3bd-7a24c09a0993',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'49757441-3e15-5de2-b002-5f1d386e7dad',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0a6757ac-b0f0-52a0-a410-a044c7983e73',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'bc95d611-d494-50e3-82e2-4bddd4afafed',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'525ca6b4-565f-59dc-8197-0bc46a5c17b8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9bfd8f12-39e5-584d-a9ed-e8df09d2feca',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    300.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'967ee851-3d33-584c-adb7-3deb71a5744c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    300.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'af7799b5-032a-5f8a-ac30-c9b9036c3fdb',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    300.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0015f604-b158-5198-b32c-cf2a25849ae6',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    300.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'07fbeb3d-f87e-54bd-ae78-1818796c0101',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0536d31b-5f1e-5aa8-86f3-837d2cf9fdcc',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5cfdfcdd-33b6-5e65-a5fb-f0780fd69e2d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d2dd83af-c158-5e17-b30a-18c042cee3cd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d5532c3b-350a-5c2c-8ed6-853c50127f42',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    82.63,'2026-12-09','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ae4e78f1-539e-522d-ac51-8200c5c75bd0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    2825.59,'2026-12-09','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b7a0a133-1b12-53c2-a243-eb944ea2ed4c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    317.20,'2026-12-09','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'96d00dae-d163-5900-9a2f-8580b50a355f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    104.75,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'814b816c-d82c-540d-b9de-477862fdd3e3',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    74.98,'2026-12-08','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'87c4f159-f9d5-5a80-88dd-1bed6c49b1d7',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    86.07,'2026-12-07','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'24cbc572-67a1-5747-8f76-9e371c574dda',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    5.03,'2026-12-07','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'7b6de96b-7999-5a76-8ebb-8ad71c910ccd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    124.27,'2026-12-10','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'faacaa6c-4405-5401-8d11-fc090b536353',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    250.00,'2026-12-09','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'00519b99-12c3-58cf-8a7e-1769416cb9e2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    250.00,'2026-12-09','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f322d7d1-5cd1-59e1-bf9b-da809ed32b85',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    250.00,'2026-12-09','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'fd2b1e69-62f6-57aa-82f2-31d048aa3042',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    250.00,'2026-12-09','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'729c1b8a-4249-5e31-84ad-f122f7b87ecc',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    2933.67,'2026-12-10','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'23d87b0f-e77f-5b27-93a3-93120474c163',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    80.00,'2026-12-10','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f52aa759-fed4-532e-b76a-2aa60eb16fd9',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    11500.00,'2026-12-10','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2e3a8d1e-a3f4-5c8b-aa9d-1ed7479301fb',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    302.07,'2026-12-10','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'218902b7-e0f4-5b73-90e2-a771454ab6f7',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    238.80,'2026-12-10','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'50d227b3-1d0f-50b3-8cd1-260afad198cc',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    212.05,'2026-12-10','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'bae597bf-1058-5767-bd31-795345bc2d25',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    5990.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'32b4c582-f19d-55f6-8895-f7b078226b45',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    2000.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'743c8fb5-8b65-57fa-8074-c00cb39e5780',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    3840.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'07736d03-f14f-5426-a6ac-0997c9a6c253',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    6475.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'31ae47d7-74f5-59a8-a2a0-5d390ebbf8df',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    5000.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'dc1ab4bf-5a95-576e-991f-9575e351a962',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    1250.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'7d80c262-aa98-58be-a108-62a3fd72d6f9',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    688.39,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'16aca03a-faec-57d3-a20a-ec0290a65da8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    89.51,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'29716289-5a3f-59d5-ac2e-9644db11c3db',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    55.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d9403fd4-776f-5562-ad81-ac11f0f25a06',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    84.31,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'014c8810-7784-531c-9162-4d417573a0ac',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    20.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'bc07f245-e639-52ad-b5c8-67b734e6ae91',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    15.94,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c05a02d9-5bbe-57a7-a856-315767d802df',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    35.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'58a144f9-6743-565f-98bb-f742d5aa3fcb',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    778.50,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'983148da-d8fc-5c36-9d2f-a7aca444022d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    59.49,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9118ac00-3f61-513d-a457-367668930358',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    1568.46,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'598d56e1-47ed-5b0e-8eac-47970e28fc9b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    42.55,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9573155b-0013-5a29-88f9-3fc8b88b591f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    80.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4df955fb-cc92-5406-b323-5341d47d42e0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    700.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'61f2e72d-6163-57c9-85cd-c63561899fe2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    28.52,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1d045b5a-0930-56a3-874d-0a87f1c18450',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    600.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6bb8553a-c47d-500c-a856-cd20bd36efe4',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    210.00,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'25d8dbc7-2efe-5d10-9735-d0b3b11bb5e5',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    324.54,'2026-12-11','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'393f15f6-940f-579b-bc15-558c31fa9a0b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    125.87,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9803cf5d-8cb4-587f-a17e-3ac0cc09d0ef',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    207.12,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'766f5856-a4fb-5058-9fac-a6e2c0aba479',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    211.98,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'70e07b19-5ecf-5c0b-9679-28ded72699b2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    79.22,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'37ba51ad-95fd-5772-aa22-ff5fc30a4824',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    68.80,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'09576d28-dd42-5891-8981-e5d7cd103566',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    19.99,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a28a8685-25c6-5079-9399-46e874876b2f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    188.03,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'567f022a-876d-5b7f-8b74-a1a746fd8ebe',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    50.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'53f20de3-2fe4-57cd-8228-c25297e2f828',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    980.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'cf876800-639b-5652-bfb4-4c229bf76e8f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    48.50,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2c63bcde-87f5-5d11-a6dd-d3a6626867ee',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    1.99,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c334aac3-980d-53e1-a2c2-252ea624c179',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    122.60,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'62bd167f-b247-5cbe-93ca-152d7fae084c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    2131.80,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'bae597bf-1058-5767-bd31-795345bc2d25',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    3666.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'bae597bf-1058-5767-bd31-795345bc2d25',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    4000.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d9e53237-b22c-5b0a-b10e-998bfe8b26a2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    421.90,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2730ef5e-977a-5bf1-a169-656ecafa6ec8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    5484.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'fe0d7546-9316-5603-b99b-162573a9bd20',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    300.00,'2026-12-12','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f507293e-8b17-5702-bbab-f78585f4eae6',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    761.76,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'61da705b-b06c-5f24-a05f-72eb79081347',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    50.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'51b6ed1d-497e-53d0-9824-97ac042f5601',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    438.79,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d918ccba-71ba-51c7-9068-26467c9c2b8a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    500.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8fb2e130-5a5c-5b58-82a8-df8538be6fe6',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    438.79,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'11fc42b0-9af0-54a0-8e88-9b747d5fec4c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    83.56,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a138e25c-3882-5d32-bbde-e9f111806def',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    152.72,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'81982a5c-7a53-5ddc-a39e-91ef42e33012',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    31.91,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6fe77078-949e-57d5-a7e8-f39cb7ef2f05',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    362.50,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5a9a272e-7707-56ac-a61a-f73a8e376e26',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    28.47,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b1e2ccc7-3fca-551b-84ff-c1962533d014',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    304.83,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'712077e2-9f35-586f-b9f3-42e3ca8892df',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    206.01,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'74baf5b5-ea90-58b0-8979-ae8c0e68045d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    39.28,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'12607ec9-ae20-59a1-a0a0-5c094a73d15c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    50.43,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c403b2cf-88ab-58d5-8366-3e4660f82513',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    663.96,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'244546a6-fc32-53ee-81ac-baafc302827b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    765.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'76e1f83b-7c15-5c69-a6fc-b066e1240522',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    515.66,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f8ab49c2-2f25-5318-bc73-191468b8c354',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    15.25,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'890c61ba-589a-5516-a8cf-3e303aa6818a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    29.49,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'92a76731-331c-50e2-8b1a-10894e04c1d9',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    424.86,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'68accb1e-cc33-5abe-bb33-30dd6fa4afd2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    2616.64,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'804ab8ef-e504-507b-8c30-66d9cf814ea3',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    80.00,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'45956209-404a-53f6-be44-ddb04d0c5518',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    18.04,'2026-12-14','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d40a477c-271f-52bb-a29e-c31728abb723',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    390.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'797d9731-1e88-582d-9fff-f532b92fe5ea',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'53bd05b0-3da7-5dd6-b6e1-633721170044',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1ea720fd-9b48-52ef-9b97-db13fe92d494',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c7f86bd5-7401-526a-aaea-06f85ebca101',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'757347bb-27f4-5bd9-8d81-5607095caf0f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    210.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3e78e5db-8476-5b5e-a0cc-ab37df141e47',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ce0ded7d-4b30-5ba7-966e-7c9bf5849aec',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c2009501-48e3-59d7-9b6c-04187f86f4ef',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6b8b13f7-6178-5533-84d8-872d43d8dbc6',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'dbbbebf9-daa8-514c-be65-68c6dfff426d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'54cf5f92-b3dd-5edd-9d89-865edc326704',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a11e21f8-80fe-513e-8f76-f4f0cc402153',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b526ebb1-4c20-5d8c-ae23-26ca2b1d4350',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    25.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f2d63836-c947-53f0-98bd-9614251441f3',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    94.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c679f696-f0c9-5321-bd1f-df2d66cba890',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    19.81,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d674d5d9-63a4-5f22-982b-63baf5fb4d0a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    77.29,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8c4201cb-2f0c-5dac-ac76-827f66853a36',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    40.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b9fab3ee-c389-5391-b63d-151b7d62fcb2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    53.58,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5437ae55-4354-55ae-9150-7e8dbf6fa017',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    108.96,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'dee6ba9c-baab-5461-889e-23f3ab4ce11d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    15.93,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1d026951-9583-5d58-bc88-1807c93c5ada',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    2000.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4797d060-3f6d-5522-9e48-70fb387255d8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    2100.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'266064c6-758b-5cb7-91b1-a2a93e5ade72',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    3500.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0a624042-6811-57c7-80e4-e9980249d33d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    117.19,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'21c1be27-982d-582f-af98-78ac8c85bbbd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'80463a84-2979-578c-838d-9ad80667a5cb',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'32e9e3fe-7812-5e9d-8bee-815c40bde4f5',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c39da051-0906-567e-bdc8-d71452681b9d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5a274e0c-8956-5647-9479-9a0789250427',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    340.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'99f42b28-c619-59e5-85d0-798a475e6640',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    170.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c78bf02e-ff19-5020-b23e-c2b3de9dbbd4',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    170.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'fbe77b05-4a9e-55f4-bb8d-e89ae397ae3c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'503f6f80-ed72-5590-a01a-8ab24c50a53e',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0bcf311d-1fc3-530f-b3be-63b45882569d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5c7a8bca-a47f-5b65-b58d-0c0f20ca6922',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'080d62a0-0e68-5c71-9a92-4aa39a7686e3',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d53999d6-0911-5caa-894f-be3269d03f1a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'30be0c96-ec33-5b6a-a729-cde4d58f9d75',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8ba817dd-ba8c-5d84-b440-0a63a80ce735',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c2956fd3-61d9-58f8-9828-1e631a7ca1dc',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a090496e-7ffc-5289-b81b-b3f71569d94f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'047ee1e5-a2b9-5c6a-a0d8-5964cb2a99c8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'e03a3616-a52d-5d47-bea0-ddcfe3d8cc54',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    160.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'fad20ff8-2fdd-513a-808d-66016b7ed113',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    160.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2d99ace3-09b8-535c-b68e-a0a536050d77',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'98fef545-d4d0-5a13-8daa-288049e4fb42',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'7f564513-4376-5cf3-bf29-30a61a25aad7',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8c507730-b203-5fd2-a0fb-d8aa65bda779',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a0ddafb9-b942-5752-bbd3-a5430ca00172',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    320.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'84f152b8-219b-5123-bb0d-3fc36cab4ed1',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    160.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'e88273d8-4f21-51a2-a8ae-6bb1ea427a14',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    160.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'18f5bd0f-55fc-543f-a53b-3274d49e54fe',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4f9300c0-b68a-529c-9f8f-9ea6bef04b6a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9c1b1107-4b47-5d79-b062-b5733647a248',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'cb181fd4-6b79-5d5c-a42e-70726c645d79',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'dfe11237-7732-55c2-926e-b495e9783164',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8626b361-ba43-5f9f-b1ca-f711fce7965c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'0239022a-db09-5f2f-9b3a-76fd5803e0de',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    150.00,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'42a76d14-677f-53d3-8d25-9edfb3f882dc',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    223.33,'2026-12-15','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'39ec1a42-a7ba-5094-a1cf-a4f76c5f5720',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    42.49,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4c1daa23-d1a0-54cb-ab24-87b9d20728cd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    50.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9d260d1f-ba93-594a-9b12-257739fde92c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    4800.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'dc1ab4bf-5a95-576e-991f-9575e351a962',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    1250.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1ea319ee-8a8b-5c84-a113-9b0febf006a8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    4200.00,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4797d060-3f6d-5522-9e48-70fb387255d8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    2650.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3d8a77d1-c02a-5a33-b979-6091fdaa4f84',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    2400.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3d2fff08-745c-5a29-83fc-6527b6db68f4',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    2450.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f12f2923-cc13-5321-bf71-3b555aa3ffe1',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    2450.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b91d4a97-72b3-53cc-ab5d-e74b80c6660c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    2620.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5cfee76f-e3c4-503b-9a83-8989e06d640c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    2820.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6bd6e5da-e743-562d-9a9b-fec9180ef86b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    52.46,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'213ff078-8877-51dd-8739-e7458b53ea40',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    362.50,'2026-12-16','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c96d53be-cadd-5d0e-81ad-e0a675f42cc8',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    90.88,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'95293713-4760-51fd-99e1-adfa6a35742a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    1663.88,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'41f81681-3f82-5013-89d0-652062d48f53',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    122.12,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8e52b1e3-fbcc-56b8-8716-95857ec8331c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    50.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'e6a975cb-b796-5974-ab25-70fd71a08a2b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    690.00,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4df955fb-cc92-5406-b323-5341d47d42e0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    271.64,'2026-12-17','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c25741ec-ef4c-58f8-bc37-2cfabbebc1f2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    74.38,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'723df445-b2a3-594f-92c6-294ab796d67a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    11.73,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'e37273f9-3c9c-5ecc-ad1d-9432a632ff4f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    10.37,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6cc772e5-80c4-5fce-9ae5-82958b62ed80',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    390.87,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9044351e-6251-5faa-83d8-73724c0f58fd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    778.50,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'716bbbbd-76fc-525c-b908-4e76b9e60ee1',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    77.11,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'7ce95317-5dfe-5166-a810-b4bd24902b5d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    91.41,'2026-12-18','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8c7c3ee7-db2e-5485-8782-bcbc8c2f935f',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    108.90,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'eb5baebc-ad9b-53df-a79f-c6f3d4225404',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    1900.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b5d948ae-5469-50ef-b369-8c437907010a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    864.79,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'726f0f27-0004-5540-b339-64aef3d640ec',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    534.04,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c0270150-fd3d-59f5-9fae-b826da2cfa5a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    534.04,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5a759458-1b59-5899-96ae-d7ba609960a7',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    142.39,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'53bd515f-b9d7-572d-9f86-529c0e623b1a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    52.69,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'e8ab9c62-ac09-5118-b163-625f2c64cedc',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    880.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4df955fb-cc92-5406-b323-5341d47d42e0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    21.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b3b51c35-aaee-5123-b308-e8e57eb52d72',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA'),
    900.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3d8a77d1-c02a-5a33-b979-6091fdaa4f84',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    900.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'49c6cb9e-5c56-5539-8152-a204cf1be99c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    2800.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1dabb5e0-4b47-5c4a-bc56-b2dd230c0e19',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    1100.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4df955fb-cc92-5406-b323-5341d47d42e0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    3000.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'03575a35-f39b-5c59-bd8f-2e6bcfee31a1',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    3000.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'7cd41c2e-eeec-56da-ba20-a590849ed0cb',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    3000.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'d9a33c69-f6a4-5a47-8b8d-7ce9d08762c9',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Venmo'),
    50.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ae6d6f34-718e-5cfa-9150-cf7b8cde5d5e',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    35.66,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'850888a4-ca82-59eb-bdff-e6d41af2883a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    250.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'eb51161a-4472-5dc0-b505-fda8af104f64',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    8.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2cb2c7ed-edfa-5171-8d57-01ab0d9788fd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    1054.74,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'eeaf7a08-5588-584e-92c4-cf5e3263f4a3',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    1831.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'031001a4-9e5a-5d7e-9f1c-d990e656d8db',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    50.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'231a95fc-1472-59bb-a025-a0090f5f5b6e',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    23.37,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'a6ad36bf-cc24-5e5a-9967-ecdfefc36d43',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    450.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'be98e9a0-12fe-5658-93a3-4706c048308c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    350.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'42ecc16e-0955-51ae-90a3-948364290802',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    700.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'34606bea-c55b-5141-a556-8d1b8d612ecb',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    559.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c430a5e9-bffd-56c2-9fe6-09493ce8e589',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    220.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'e76c1a1f-d838-5cf5-830b-57b60d9bbce4',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    220.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'5c8104ee-9f4b-5256-8666-f4be7f905a2a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    220.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'70c54057-13a8-5158-bf87-d9dff4360f2c',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    240.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'e6f3dcca-caac-5226-98ae-f1badd3d7bd2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    250.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'8c837fea-acca-575b-81ff-4fde7448dc96',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    5427.29,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'ec0da05c-71c1-597c-9f1d-f9dcde218059',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    3000.00,'2026-12-21','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'56a1357e-5a76-520d-951f-d5a428c80612',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'444e496b-dfe8-5123-9a00-0ace1bface75',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'74f2e0f3-9c24-58d6-9648-2db402a0900a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b3c63054-af59-56cf-8f51-eb36641c8295',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c802cea0-497b-5d42-aee1-7c3d2d303079',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'99057db3-45c1-5f1f-8d54-4e9d38bd95ed',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    458.84,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'6e2ecb9d-4721-5e05-9d64-4888e6ddea4e',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    523.92,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'f63f0e36-7068-528b-b056-cbbf553de710',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    238.31,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'43721891-5969-59b2-be0a-d8e333455504',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    21.96,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'35a1468c-0dbc-594e-9094-f987b08af5df',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    141.28,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'78301c20-503c-5126-97dc-1e4e4119091d',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    75.54,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c15c580d-1747-5124-8859-6cb5f463a284',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    50.19,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'220a59da-4a7a-5967-b91f-d8883c2c0289',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    50.04,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1498d8d4-681e-5239-b2e2-bca1924bf6c1',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='BofA - Sec'),
    50.04,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'807ef8a1-fff6-5ed2-a522-29dea0230c3b',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'eafd74bf-9fc9-5d7e-9d98-931b6d00a941',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'2071d87c-3eb1-53c9-9cbf-9325ae1b54e2',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'9c99311b-1d4d-5c59-9614-b283167b1f44',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    320.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'85a1d6a8-6725-543d-a9ca-0e66d19f21fd',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    310.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'56a1357e-5a76-520d-951f-d5a428c80612',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'444e496b-dfe8-5123-9a00-0ace1bface75',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'74f2e0f3-9c24-58d6-9648-2db402a0900a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'b3c63054-af59-56cf-8f51-eb36641c8295',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    340.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'c802cea0-497b-5d42-aee1-7c3d2d303079',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Art Lux'),
    330.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'039f2827-c0a7-543e-aebe-2fcb75045574',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'1dba45e0-4572-53ed-bba2-66131e0d66e0',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'3f2fb2e7-f283-506a-9da0-8a63f5a9ca5a',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'4b892f4b-60f2-541a-8d03-914117e21f73',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-22','importacao-planilha');
  insert into public.baixas(id,owner_id,lancamento_id,conta_id,valor,data_baixa,criado_por_email)
    values(gen_random_uuid(),v_owner,'efe97c21-4329-58a1-b978-d2f86935a278',
    (select id from public.contas_bancarias where owner_id=v_owner and nome='Cash'),
    250.00,'2026-12-22','importacao-planilha');
end $$;
alter table public.lancamentos enable trigger user;
commit;