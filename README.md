# Controle de Obra

Aplicativo web para gerenciar obras e a semana da equipe:

- **Obras**: nome, cliente, endereço, cidade, data de início, data de término, status, cor na agenda,
  **valor da obra** e **subcontratado** (sim/não, um por obra, com o valor a
  pagar a ele). Busca e filtro por situação, com contadores. **Em andamento
  sempre primeiro** e concluídas por último; dentro de cada situação dá para
  ordenar por data de cadastramento (mais antiga/recente), nome ou valor.
  Cada cartão mostra o relatório: total a receber, entradas, falta receber,
  saídas, repasse/pago/restante do subcontratado, fim do serviço dele (fim da
  obra) e quanto fica para a empresa.
- **Pessoas**: nome, função, telefone/WhatsApp, observações e ativo/inativo.
- **Subcontratados**: empresas/pessoas contratadas (nome, telefone, documento,
  descrição), com valor total, pago e restante somados automaticamente das
  obras e das saídas ligadas a eles na Movimentação.
- **Prazos**: quando cada obra termina, quantos dias faltam, o subcontratado
  como subcategoria (nome e telefone) e botão para confirmar a conclusão.
- **Semana da equipe**: quadro com cada pessoa × cada dia (segunda a sábado, segunda a sexta ou semana inteira).
  - Dia **livre** aparece em verde — clique nele para encaixar a pessoa em uma obra/projeto novo.
  - Se a pessoa ficar em duas obras no mesmo dia, o app marca o **conflito** em vermelho.
  - Contadores no topo: obras da semana, pessoas alocadas, dias livres e conflitos.
  - Botão de imprimir a agenda da semana.
- **Acesso da equipe**: o dono convida outros e-mails (admin, editor ou leitor);
  cada pessoa entra com o próprio login e vê/edita os mesmos dados. Se a pessoa
  tiver dificuldade de se cadastrar, o dono/admin usa **+ Cadastrar pessoa**:
  cria a conta com o e-mail que ela forneceu e uma **senha temporária**
  (gerada pelo app), já com o acesso liberado, e recebe uma mensagem pronta
  para enviar a ela. Depois de entrar, a pessoa troca a senha em
  **Acesso da equipe → Alterar minha senha**. Sem confirmação de e-mail:
  no painel do Supabase, em **Authentication → Providers → Email**, a opção
  **Confirm email** fica desligada, e a pessoa entra direto com a senha
  temporária.
- **Histórico de alterações**: toda criação, edição e exclusão fica registrada
  no banco com quem fez e quando — e não pode ser apagada pelo app.

**Código-fonte no GitHub. Banco de dados no Supabase.** Sem Supabase conectado, o app roda em modo local (dados só neste navegador) para testar.

## Estrutura

```text
controle-de-obra/
├── index.html          # o aplicativo inteiro (HTML + CSS + JavaScript)
├── supabase/
│   ├── schema.sql      # banco completo (tabelas, RLS, equipe e histórico)
│   ├── compartilhamento-e-historico.sql  # atualização p/ bancos já criados
│   ├── atualizacao-bloqueios-e-horarios.sql
│   └── atualizacao-financeiro-e-hora-extra.sql
└── README.md
```

Não há etapa de build: é um site estático, fácil de publicar no GitHub Pages, Netlify ou Vercel.

## 1. Criar o banco no Supabase

1. Crie um projeto gratuito em [supabase.com](https://supabase.com).
2. Abra **SQL Editor**, cole o conteúdo de `supabase/schema.sql` e clique em **Run**.
   Isso cria as tabelas `pessoas`, `obras` e `alocacoes`, com regras de segurança (RLS):
   cada usuário só acessa os próprios dados.
3. Em **Authentication → Providers**, deixe o login por **Email** ativado.
4. Em **Project Settings → API**, copie:
   - **Project URL** (ex.: `https://seu-projeto.supabase.co`)
   - a chave pública **anon / publishable**

> Nunca coloque a chave `service_role` no aplicativo nem no GitHub. Ela ignora a segurança.
> A chave anon/publishable é pública por design e fica protegida pelo login + RLS.

## 2. Conectar o app ao Supabase

O app já vem configurado para o projeto Supabase do Anderson
(`https://qedvpccibhslbqpthyra.supabase.co`, chave publishable pública).
É só abrir o app, clicar em **Entrar → Criar conta**, criar seu usuário e entrar.
Pessoas, obras e alocações passam a ser salvas no Supabase e aparecem em
qualquer aparelho onde você fizer login.

A conexão com o banco é fixa no código (sem botão de configuração no app),
para ninguém desconectar ou trocar de banco por descuido. Para usar outro
projeto Supabase, altere `DEFAULT_SUPABASE_CONFIG` no `index.html`.

## 3. Salvar o código no GitHub

Crie um repositório chamado `controle-de-obra` no seu GitHub e envie esta pasta:

```bash
cd controle-de-obra
git init
git add .
git commit -m "Controle de obra: obras, pessoas e agenda semanal"
git branch -M main
git remote add origin https://github.com/SEU-USUARIO/controle-de-obra.git
git push -u origin main
```

## 4. Publicar (opcional, grátis)

- **GitHub Pages**: no repositório, **Settings → Pages → Deploy from a branch → main / (root)**.
  O app abre em `https://SEU-USUARIO.github.io/controle-de-obra/`.
- Ou arraste a pasta para o Netlify/Vercel.

Depois de publicar, abra o endereço, conecte o Supabase (passo 2) e faça login.

## Modelo de dados

| Tabela | Campos principais |
| --- | --- |
| `pessoas` | nome, funcao, telefone, observacoes, ativo |
| `obras` | nome, cliente, endereco, cidade, data_inicio, data_fim, status, cor, observacoes |
| `alocacoes` | pessoa_id, obra_id, data_inicio, data_fim, observacoes |
| `equipe_membros` | owner_id, member_email, member_user_id, papel (admin/editor/leitor) |
| `historico_alteracoes` | tabela, registro_id, acao, usuario_id, usuario_email, dados antes/depois, created_at |

A agenda da semana é montada a partir de `alocacoes`: para cada pessoa e cada dia,
se não houver alocação cobrindo aquele dia, o dia está **livre** para um novo projeto.
Uma alocação pode ser mais curta que a obra (ex.: a pessoa só vai de quarta a sexta).

## Ideias para evoluir depois

- Custos e pagamentos por obra/pessoa (diárias).
- Fotos e documentos da obra (Supabase Storage).
- Avisos de obra terminando e de dias livres na próxima semana.

## Bloqueio de dia, períodos e Excel

- **🚫 Bloquear dia**: bloqueia um dia/período para todos (holiday/feriado)
  ou para uma pessoa (folga, falta, férias), com motivo/descrição. Na
  agenda aparece quem bloqueou; bloqueios entram no Histórico.
- **Períodos na alocação** (sem horários): **Manhã**, **Tarde** ou
  **Dia todo**. Manhã numa obra e tarde noutra não gera conflito; o mesmo
  período duas vezes **não salva** — nem em outra obra, nem na mesma (trava
  no app e no banco). Manhã + tarde na **mesma** obra junta num registro só
  de dia todo. Se só tiver manhã (ou só tarde), a célula do dia mostra o
  botão **+ Tarde** / **+ Manhã** para adicionar a outra parte.
- **Ordem da semana**: setas ↑ ↓ ao lado do nome ordenam pessoas e
  subcontratados do seu jeito (ordem salva). No cabeçalho de cada dia,
  **Ordenar por obra** agrupa as linhas pela obra daquele dia (livres por
  último); **Ordenar por pessoa** volta à ordem manual. A semana tem
  visualização separada de **Pessoas** e de **Subcontratados**.
- **⏱️ Hora extra**: botão ao lado de "Salvar alocação" na janela de
  editar a alocação. Clica, escolhe na lista (30min, 1h, 1h30…) e
  salva — vale **só para o dia que foi aberto**, mesmo em alocação de
  vários dias (os demais não mudam). Aparece na agenda e na coluna
  "Horas extras" do Excel.
- **+ Nova obra na alocação**: dentro da janela de alocar/editar (e na
  exceção de um dia) dá para criar a obra na hora; ao salvar, volta
  para a alocação com a obra nova já selecionada, sem perder o que já
  estava preenchido.
- **✂️ Alterar só um dia**: clicando numa alocação longa (ex.: dia 11 ao
  20) e em "Alterar só um dia", dá para dividir um único dia (ex.: dia
  15 de manhã na obra atual e à tarde em outra) sem mexer nos demais
  dias — a alocação é dividida em antes (11–14), o dia da exceção (15)
  e depois (16–20), mantendo obra e período originais nos outros dias.
- **📊 Exportar Excel**: baixa a planilha da semana visível (.xlsx) com
  Data, Obra, Pessoas na obra, Início da obra, Fim da obra e Período,
  incluindo os dias bloqueados.

Para ativar bloqueio/períodos num banco já existente, rode
`supabase/atualizacao-bloqueios-e-horarios.sql` e depois
`supabase/atualizacao-periodos-e-subcontratados.sql` no SQL Editor do Supabase.

## Movimentação (entradas e saídas)

- **💰 Aba Movimentação** na tela principal: lista de todos os
  registros (Overhead + todas as obras), do mais recente para o mais
  antigo, com filtro por obra/Overhead, filtro por entrada/saída,
  busca e contadores de entradas, saídas e registros. Mostra 100
  registros por vez ("Mostrar mais") para a tela não pesar. A aba
  **Obras não tem mais entrada/saída** nem o cartão do Overhead.
- **+ Novo lançamento** abre a janela com: botões **Entrada** e
  **Saída**; menu suspenso **Overhead ou obra** (toda obra nova
  aparece lá; o Overhead é criado sozinho se ainda não existir);
  menu suspenso de **categoria** com botão extra
  **+ Nova categoria**; **valor**; **subcontratado** opcional (numa saída,
  baixa do que falta pagar a ele naquela obra); **upload de foto ou PDF**;
  **descrição**; e botão **Salvar**. Sem campo de data — a data é a do dia
  do lançamento. Entrada numa obra que já tem valor pergunta se é **valor
  extra**; confirmando, o total a receber da obra aumenta. Se o valor da
  obra estiver vazio, as entradas contam como o total a receber.
- **Categorias** (lista única para entrada e saída, grafia
  corrigida): Receita do Trabalho, Materiais, Mão de Obra,
  Dumpster / Descarte, Aluguel de Equipamento, Combustível,
  Transporte, Ferramentas, Licenças e Taxas, SubContratados,
  Seguro - Mão de obra, Alimentação, Outros, Pedágio / EZPass,
  Salário dono, Troca de Óleo, Manutenção, Hospedagem, Impostos,
  Aluguel (warehouse), Drywall, Terceirização, Runner, Juros,
  Custos administrativos, Erro/Correção,
  Anteriores - Entrada/Despesa. Categoria nova cadastrada pelo
  botão extra fica salva e aparece no menu.
- **Comprovante**: a foto é reduzida/comprimida no próprio aparelho
  antes de enviar (JPEG até 1600px, ~400 KB); o PDF é recompactado
  quando dá e aceito até 5 MB. Na lista, **📎 Ver** abre o arquivo e
  **⬇️ Baixar** faz o download. Os arquivos ficam numa pasta privada
  do Supabase Storage: só quem tem acesso à equipe vê e baixa; só
  dono/admin/editor envia ou apaga.
- **Editar** em cada registro abre a mesma janela preenchida (dá
  para trocar ou remover o arquivo; o antigo é apagado do banco).
- **Excluir** em cada registro: apaga o registro **e o arquivo
  junto** para liberar espaço — sobra só o texto no **Histórico**,
  com quem salvou, modificou e excluiu. Excluir uma obra também
  apaga os arquivos dos lançamentos dela.

Para ativar a Movimentação/hora extra num banco já existente, rode
`supabase/atualizacao-financeiro-e-hora-extra.sql` no SQL Editor do
Supabase. Para o upload de foto/PDF, rode também
`supabase/atualizacao-upload-lancamentos.sql`. Para períodos,
subcontratados e valores, rode
`supabase/atualizacao-periodos-e-subcontratados.sql`.
