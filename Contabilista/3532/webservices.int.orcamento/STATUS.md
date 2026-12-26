# GravarOrcamento

26/12/2026. oriInt por orçamento, com padrão INT e bloqueio de SGI e VENDA_RAPIDA. Consulta e índice por empresa, filial, origem e ID externo. testes.ps1 e testes-fila.ps1 passaram com IDs iguais em INT, MAGENTO e WEBCONTA. Pendentes cadastro de oriInt Alfa 20 na entrada, instalação do novo índice e homologação no Senior.

Unidade de venda. O INSERT de USU_T119OCI agora grava USU_UNIMED e USU_UNIVEN com a unidade de E075PRO validada por conferirPreco, como nas inclusões normal e rápida. Se o simulador não devolver uniVen, a porta conserva o valor enviado para a sequência. O XML não exige um campo novo. testes.ps1 e testes-fila.ps1 passaram, incluindo o INSERT com unidade CX em SQLite. Falta repetir no Senior com a entrada original.

Moeda de reajuste. A porta valida E006PAI.CODMOE antes da inclusão e omite índices e moedas opcionais vazios com suas respectivas cotações. Não exige parâmetro adicional do cliente. testes.ps1 e testes-fila.ps1 passaram. Confirmar no Senior a simulação sem CODMCP informado.

O editor apontou StringConst ao fim do UPDATE da antiga linha 2857. Substituídos os literais ANSI de data por dBaseSim, inicializada com MontaData. Conferidas as 26 referências e a equivalência dos comandos após normalizar as quebras de linha e a data. testes.ps1 e testes-fila.ps1 passaram. Recompilar a porta no Senior para confirmar o diagnóstico.

Revisão de cursores comuns em 23/12/2026. curAnterior e curEntrada usam relacionamentos no WHERE. curIte lê o desconto gravado e curCab usa a coluna da fila na subconsulta. Conferidas 14 consultas de cursores comuns e quatro consultas com JOIN em cursores dinâmicos configurados com SQL_UsarSQLSenior2 em 0. testes.ps1 e testes-fila.ps1 passaram. As duas consultas reescritas também foram executadas em SQLite em memória, com chaves repetidas entre empresas e filiais. Compilação Senior pendente.

Fonte entregue para compilação e homologação em ambiente de testes. Nenhuma chamada real efetuada, nenhum índice instalado e nenhum pedido criado. Consulte [o contrato e o exemplo](CONTRATO.md).

## Decisões

- [GravarOrcamento](webservices.int.orcamento.GravarOrcamento.lsp) aceita vários cabeçalhos e produtos aninhados. Chave externa obrigatória. Cada origem externa segue o caminho comercial padrão do consumidor v3. Não confirma automaticamente como venda rápida.
- A persistência do cabeçalho, produtos, retorno do SimularPedidos_2, parcelas automáticas, memória da margem, histórico e fila compartilha a transação de cada orçamento. A lógica da margem foi incorporada para ler os valores ainda não confirmados, sem depender de uma segunda conexão. Os erros tratados desfazem a linha inteira. A sequence pode avançar sem gerar registro.
- Valida preço por faixa e contrato, acúmulo de produtos, saldo, transação fiscal, pagamento, rota e critérios de liberação v3. O chamador informa o frete já negociado, a transportadora, o tipo de faturamento e eventual cliente de contrato. Não há fluxo de cotação externa, parcelas manuais, edição de pedido ou interface. A observação e os contatos obrigatórios apenas na tela não bloqueiam esta porta.
- Usado o mapa do projeto conferido contra sapiens.tbs. A estrutura das tabelas não garante a assinatura do simulador ou a compilação da porta.

## Testes locais em 23/12/2026

- testes.ps1 passou na verificação estática da ordem, transações, tratamento de falhas, campos opcionais e isolamento da SGI.
- testes-fila.ps1 passou no SQLite em memória. Extrai os quatro INSERTs do fonte, usa parâmetros fictícios e exercita cinco reversões, inclusão NP e rejeição de chave externa duplicada. Não executa a linguagem LSP nem reproduz o Oracle.

## Homologação pendente

1. Conferir o domínio de INT, cadastrar a porta e revisar o índice de idempotência com o DBA. Confirmar no editor os tipos, campos opcionais de SimularPedidos_2, a limpeza entre cabeçalhos, os saltos para EncerrarLinha, o contexto de empresa e a preservação da transação durante o serviço interno.
2. Testar dois cabeçalhos com produtos diferentes, um com codStr 060 e outro vazio. Conferir na segunda linha a ausência de qtdVen zero e resíduos da primeira, os cálculos, frete, descontos, parcelas, memória, itens em 4, cabeçalho 4/S, APV e fila NP com o mesmo número.
3. Provocar separadamente erro de estoque, recusa da simulação, erro de margem e ausência de rota. Esperar status 0 e mensagem da etapa, sem resíduos daquela linha e sem interferir na linha válida.
4. Repetir o idExterno após sucesso, ER e timeout. Esperar o mesmo número e nenhum segundo pedido. Na corrida simultânea o índice deve rejeitar o segundo INSERT. Conferir também o tempo de execução e o comportamento do ERP em interrupções não tratadas.
