# Extrator Bancário de PDF para Excel

Planilha que lê o **extrato bancário em PDF** e o transforma em uma tabela do Excel com data, lançamento, débito, crédito e valor. São **25 modelos de extrato** de 11 instituições, tudo feito com **Power Query (linguagem M)** e um botão em VBA.

![Tela principal](imagens/tela-principal.png)

> Todos os dados deste repositório são fictícios. Os prints dos modelos foram tarjados.

## Por que existe

Muitos clientes de escritórios de contabilidade não enviam o extrato em OFX, que o sistema contábil importa direto, e sim em PDF. Cada lançamento acabava digitado à mão, com risco de erro e retrabalho. Conversores on-line exigiriam enviar dados financeiros de clientes a terceiros.

A planilha resolve isso dentro do próprio Excel, com processamento local. Nasceu como projeto de extensão do curso de Engenharia de Software, feito com a equipe de um escritório de contabilidade.

**Resultado no estudo de caso:** um extrato real de 61 lançamentos foi extraído por completo, com diferença de R$ 0,00 na conferência de saldo. O tempo estimado caiu de cerca de 30 minutos de digitação para cerca de 1 minuto.

## Como usar

1. Baixe o [`extrator-bancario.xlsm`](extrator-bancario.xlsm) e abra no Excel para Windows.
2. Habilite a edição e as macros.
3. Na aba **Base de dados**, preencha:
   - **Caminho do arquivo**: a pasta do PDF, sem barra no final (ex.: `C:\Extratos\Sicredi`)
   - **Nome do arquivo**: sem o `.pdf` (ex.: `extrato_exemplo`)
   - **Banco**: escolha o modelo na lista. A imagem abaixo do campo mostra como é aquele extrato, para você comparar com o seu.
   - **Saldo Inicial**: o saldo anterior que aparece no extrato
4. Clique em **Atualizar**.
5. Compare o **Saldo Final** calculado com o do PDF. Se não bater, confira se o modelo escolhido é o certo.

**Requisitos:** Excel para Windows com o conector de PDF do Power Query (Microsoft 365 ou versão recente). O PDF precisa ter texto selecionável; extrato escaneado não funciona.

## Modelos suportados

| Instituição | Opção na lista | Consulta |
|---|---|---|
| Banco do Brasil | Banco do Brasil | [`fnBancodobrasil`](powerquery/fnBancodobrasil.pq) |
| | Banco do Brasil (tipo 2) | [`fnBancodobrasiltp2`](powerquery/fnBancodobrasiltp2.pq) |
| | Banco do Brasil simples | [`fnBancodobrasilsimples`](powerquery/fnBancodobrasilsimples.pq) |
| | Banco do Brasil aplicação | [`fnBancodobrasilaplicacao`](powerquery/fnBancodobrasilaplicacao.pq) |
| Bradesco | Bradesco | [`fnBradesco`](powerquery/fnBradesco.pq) |
| | Bradesco Simplificado | [`fnBradescosimplificado`](powerquery/fnBradescosimplificado.pq) |
| Caixa | Caixa | [`fnCaixa`](powerquery/fnCaixa.pq) |
| | Caixa (tipo 2 extrato) | [`fnCaixatp2`](powerquery/fnCaixatp2.pq) |
| | Caixa Gerenciador | [`fnCaixagerenciador`](powerquery/fnCaixagerenciador.pq) |
| | Caixa Histórico | [`fnCaixaHistórico`](powerquery/fnCaixaHistórico.pq) |
| Cresol | Cresol | [`fnCresol`](powerquery/fnCresol.pq) |
| | Cresol Consolidado | [`fnCresolconsolidado`](powerquery/fnCresolconsolidado.pq) |
| Itaú | Itaú um mês | [`fnItau`](powerquery/fnItau.pq) |
| | Itaú mais de um mês | [`fnItaumaisdeummes`](powerquery/fnItaumaisdeummes.pq) |
| | Itaú consolidado | [`fnItauconsolidado`](powerquery/fnItauconsolidado.pq) |
| | Itaú Empresas | [`fnItauempresas`](powerquery/fnItauempresas.pq) |
| Nubank | Nubank (em teste) | [`fnNubank`](powerquery/fnNubank.pq) |
| PagSeguro | PagSeguro | [`fnPagseguro`](powerquery/fnPagseguro.pq) |
| Santander | Santander | [`fnSantander`](powerquery/fnSantander.pq) |
| | Santander (tipo 2) | [`fnSantandertp2`](powerquery/fnSantandertp2.pq) |
| Sicoob | Sicoob | [`fnSicoob`](powerquery/fnSicoob.pq) |
| | Sicoob (tipo 2) | [`fnSicootp2`](powerquery/fnSicootp2.pq) |
| Sicredi | Sicredi | [`fnSicredi`](powerquery/fnSicredi.pq) |
| | Sicredi Gerente | [`fnGerente`](powerquery/fnGerente.pq) |
| Stone | Stone | [`fnStone`](powerquery/fnStone.pq) |

Os prints de referência estão em [`imagens/modelos`](imagens/modelos).

## Como funciona

![Fluxo de funcionamento](imagens/fluxo.png)

- **`Caminho`** e **`Banco`** leem o que foi digitado na planilha.
- **`Tudo`** escolhe a função do banco, chama com o caminho do PDF e descarta linhas com erro ou sem data.
- **Cada `fn...`** trata um layout: lê o PDF com `Pdf.Tables`, acha as colunas de descrição e valor, junta descrições quebradas em várias linhas, remove as linhas de saldo e separa débito de crédito.
- **`ImagemDinamica`** é um nome definido com `ÍNDICE` + `CORRESP` que troca o print conforme o banco.
- O botão **Atualizar** executa `ActiveWorkbook.RefreshAll`.

### Técnicas usadas no código M

- **Localização dinâmica de colunas:** quando o histórico ou o valor muda de coluna entre páginas, a função varre os campos da linha com `Record.FieldNames` e `List.Select` até achar o certo.
- **Tipagem como filtro:** cabeçalhos e rodapés não viram data, geram erro e saem com `Table.RemoveRowsWithErrors`.
- **Históricos quebrados:** no Banco do Brasil, a tabela é mesclada com ela mesma deslocada em uma linha; na Stone, os fragmentos são agrupados com `Table.Group` e `Text.Combine`.
- **Versão fixa do leitor de PDF:** `Implementation="1.3"` evita que uma atualização do Excel mude o resultado.

### Conferência de saldo

`Saldo Final = Saldo Inicial + soma da coluna Valor`. Se bater ao centavo com o PDF, é um forte sinal de que nenhum lançamento foi perdido, duplicado ou lido com sinal trocado. Compare também a quantidade de lançamentos, porque dois erros opostos de mesmo valor se anulam.

### Adicionar um banco

1. Crie uma função `fnNovoBanco = (CaminhoArquivo as text) => ...` que devolva `Data`, `Lançamentos`, `Débito`, `Crédito` e `Valor`.
2. Inclua um `if Banco = "Novo Banco" then fnNovoBanco(Caminho) else` em `Tudo`.
3. Acrescente o nome na aba **Consulta** e o print na aba **Fotos**.

## Estrutura

```
├── extrator-bancario.xlsm   planilha pronta, com dados fictícios
├── powerquery/              código M, um arquivo por consulta
├── vba/                     macros
└── imagens/                 tela principal e modelos de extrato
```

Os arquivos em `powerquery/` e `vba/` são cópias para leitura. O código que roda é o de dentro da planilha.

## Limitações conhecidas

- **Débito e crédito não seguem a mesma convenção em todos os modelos.** Em *Sicredi*, *Itaú um mês* e *Itaú mais de um mês*, a entrada de dinheiro vai para **Débito** (ótica contábil da conta Banco da empresa). Nos demais, vai para **Crédito** (visão do extrato). A coluna **Valor** é sempre positiva para entrada e negativa para saída, então o saldo final não é afetado.
- Em alguns modelos a coluna Débito vem com sinal negativo; em outros, positivo.
- Se o banco mudar o layout do PDF, a função correspondente precisa ser ajustada.
- *Banco do Brasil aplicação* ainda não tem print de referência.
- O modelo do Nubank ainda está em validação.
- A macro `Gerar` (exporta para `extratos.txt`) não está ligada a nenhum botão e espera um layout de planilha diferente do atual.

## Próximos passos

- Identificar o banco automaticamente pelo conteúdo do PDF
- Processar todos os extratos de uma pasta de uma vez
- Gerar o arquivo de importação do sistema contábil

## Privacidade

O PDF é processado no seu computador. Extratos têm dados pessoais e bancários: não envie PDFs nem planilhas preenchidas em issues ou commits. O `.gitignore` já bloqueia esses arquivos.
