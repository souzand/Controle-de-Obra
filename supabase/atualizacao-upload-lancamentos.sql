-- Controle de Obra — comprovante (foto ou PDF) nos lançamentos de
-- entradas e saídas, válido para todas as obras e para o Overhead.
--
-- Rode este arquivo inteiro no SQL Editor do Supabase (Dashboard >
-- SQL Editor > New query > colar > Run). Pode rodar mais de uma vez.
--
-- Pré-requisitos: compartilhamento-e-historico.sql e
-- atualizacao-financeiro-e-hora-extra.sql já executados.
--
-- O que ele faz:
-- 1) Adiciona em lancamentos as colunas do arquivo (caminho, nome,
--    tipo e tamanho). O arquivo em si NÃO fica na tabela.
-- 2) Cria a pasta privada "lancamentos" no Supabase Storage
--    (1 GB grátis, separado dos 500 MB do banco), com limite de
--    5 MB por arquivo e só foto (JPEG/PNG/WebP) ou PDF.
--    O app reduz/comprime a foto antes de enviar.
-- 3) Permissões: só quem tem acesso à equipe vê e baixa os arquivos;
--    só dono/admin/editor envia ou apaga. Nada é público.
--    O caminho do arquivo começa com o id do dono dos dados:
--    <owner_id>/<obra_id>/<lancamento_id>.jpg
--
-- Ao excluir um lançamento, o app apaga o arquivo junto para liberar
-- espaço; quem criou e quem apagou continua no historico_alteracoes
-- (o log guarda o nome do arquivo, mas não o arquivo em si).

alter table public.lancamentos
  add column if not exists arquivo_path text,
  add column if not exists arquivo_nome text not null default '',
  add column if not exists arquivo_tipo text not null default '',
  add column if not exists arquivo_tamanho bigint not null default 0;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'lancamentos', 'lancamentos', false, 5242880,
  array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']
)
on conflict (id) do update
  set public = false,
      file_size_limit = 5242880,
      allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp', 'application/pdf'];

drop policy if exists "lancamentos arquivos: equipe ve e baixa" on storage.objects;
create policy "lancamentos arquivos: equipe ve e baixa"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'lancamentos'
    and public.pode_acessar_dados(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "lancamentos arquivos: equipe envia" on storage.objects;
create policy "lancamentos arquivos: equipe envia"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "lancamentos arquivos: equipe atualiza" on storage.objects;
create policy "lancamentos arquivos: equipe atualiza"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  )
  with check (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "lancamentos arquivos: equipe apaga" on storage.objects;
create policy "lancamentos arquivos: equipe apaga"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'lancamentos'
    and public.pode_editar_dados(((storage.foldername(name))[1])::uuid)
  );
