# Decisoes Tecnicas

## 2026-06-29 - Simplificar o bootstrap Rails para uma API sem banco

### Contexto

O repo vinha do gerador padrao do Rails 8 e carregava dependencias e scripts
que pressupunham banco, fila, cache e deploy mais maduros do que o projeto de
fato possui hoje.

### Opcoes consideradas

1. Manter o bootstrap gerado e aceitar CI quebrando sem Postgres.
2. Adicionar banco local so para fazer o gerador parecer pronto.
3. Simplificar o app para o menor boundary HTTP que ele consegue provar hoje.

### Escolha

Opcao 3.

### Pros

- Torna o repo operavel localmente e em CI sem infraestrutura extra.
- Evita sobreengenharia cedo demais.
- Deixa a comparacao com Go e Ruby mais limpa.

### Cons

- Remove parte do tooling default que talvez volte no futuro.
- Adia deliberadamente decisoes de dados e background work.

### Consequencias

- O bootstrap fica pequeno, testavel e honesto.
- O futuro desenho de persistencia tera de ser reintroduzido com evidencia.
- `POST /fraud-score` ficava explicitamente nao implementado ate o proximo loop.

### Evidencia de verificacao

- `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails test`
- `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/ci`

## 2026-06-29 - Implementar o contrato oficial com KNN exato e dataset pequeno por default

### Contexto

O enunciado oficial da Rinha 2026 define claramente o contrato de
`POST /fraud-score`: 14 dimensoes, `k=5`, threshold `0.6` e arquivos oficiais
de referencia. O repo precisava deixar de ser placeholder, mas sem vender uma
submissao pronta nem introduzir banco vetorial ou infraestrutura especulativa.

### Opcoes consideradas

1. Manter o `501` ate existir uma estrategia competitiva completa.
2. Pular direto para ANN, cache e ingestao do dataset de 3 milhoes de vetores.
3. Implementar o contrato oficial exato com KNN brute force e usar
   `example-references.json` como baseline local, deixando o dataset completo
   como estudo opcional.

### Escolha

Opcao 3.

### Pros

- Troca placeholder por comportamento executavel e auditavel.
- Mantem boundaries explicitos entre payload, vetorizacao e score.
- Continua sem banco, cache ou jobs inventados.
- Permite estudar o enunciado oficial inteiro em um repo pequeno.

### Cons

- Nao atende o budget oficial com o dataset completo.
- Nao produz score competitivo nem benchmark serio.
- Continua faltando uma estrategia defensavel de indexacao vetorial.

### Consequencias

- O repo agora responde `POST /fraud-score` com o contrato oficial.
- O dataset default vira pequeno e honesto, nao competitivo.
- A branch `submission` continua deliberadamente ausente.
- O proximo loop precisa focar em performance real ou manter o repo como study
  asset, sem fingir competicao.

### Evidencia de verificacao

- `PATH=/Users/allanflavio/.asdf/shims:/opt/homebrew/bin:$PATH bin/rails test`
- `PATH=/Users/allanflavio/.asdf/shims:/opt/homebrew/bin:$PATH bin/rails zeitwerk:check`
- `PATH=/Users/allanflavio/.asdf/shims:/opt/homebrew/bin:$PATH bin/ci`
