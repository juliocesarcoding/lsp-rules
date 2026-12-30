# GravarOrcamento em homologação

Use o serviço com a correção da etapa Margem instalada. As entradas seguem TESTE-ORCAMENTO_2.xml, com empresa 1, filial 1, cliente 365579, transportadora 143 e produto 84. Os atributos user e password estão vazios. Use a autenticação do ambiente de homologação no cliente Senior. Não envie para produção. As entradas aceitas geram registros na fila e o consumidor pode gerar pedidos.

1. Comece pelo 01. Confira status, mensagem, numOrc, sitInt e vlrLiq em retorno.line. Se a etapa Margem ainda indicar ausência de itens, confira a versão instalada. Se falhar em Produtos, confira preço, estoque e tabela GPR. O 04 exercita o preço automático.
2. Execute 02 e 03 e use conferir.sql para verificar as sequências e a margem de cada item. O teste usa o mesmo produto em duas linhas porque o piloto contém apenas um código de produto confirmado.
3. Execute 11 e 12 somente depois de o 01 ter sucesso. O ID original 1 foi substituído por IDs com prefixo R3532-261229-. Só troque o prefixo para uma rodada nova, em todos os arquivos juntos. Após timeout, mantenha a chave original.
4. Em cada falha de linha, espere numOrc zero e nenhuma nova gravação para essa chave. Nos testes 18 e 22, o cliente pode rejeitar uma lista vazia antes de chamar a regra.

Os resultados abaixo são expectativas para a primeira execução, condicionadas aos cadastros, saldo, preço, regras fiscais e permissões. O status por linha vale 1 para nova inclusão, 2 para solicitação existente e 0 para rejeição. O statusRetorno geral vale 1 se todas as linhas foram aceitas ou reconhecidas. Lote vazio ou qualquer rejeição retorna 0. A fila começa em NP e pode avançar antes da consulta.

| XML | Variação | Resultado esperado |
|---|---|---|
| [01-um-item.xml](01-um-item.xml) | Mesmo conteúdo do piloto, com novo ID. | 1. Conferir margem do item 1 e fila NP. |
| [02-dois-itens.xml](02-dois-itens.xml) | Produto 84 em duas linhas de uma unidade. | 1. Conferir duas sequências e margem de ambas. A faixa considera a soma. |
| [03-lote-dois-e-um.xml](03-lote-dois-e-um.xml) | Dois orçamentos, primeiro com duas linhas e segundo com uma. | 1 e 1. Conferir margem desde a sequência 1 nos dois orçamentos. |
| [04-preco-automatico.xml](04-preco-automatico.xml) | Preço zero e tabela nula. | 1 se houver preço padrão. Conferir tabela e preço calculados. |
| [05-pagamento-padrao.xml](05-pagamento-padrao.xml) | Condição e forma de pagamento nulas. | 1 se o cliente tiver padrões válidos em E085HCL. |
| [06-frete-cobrado.xml](06-frete-cobrado.xml) | Frete de 10 somado à venda. | 1. Conferir VLRFRD e VLRFRE iguais a 10. |
| [07-frete-absorvido.xml](07-frete-absorvido.xml) | Frete de 10 sem cobrança ao cliente. | 1. Conferir VLRFRD 10 e VLRFRE zero. |
| [08-desconto-percentual.xml](08-desconto-percentual.xml) | Desconto de 5%. | 1. Conferir desconto percentual e margem. |
| [09-desconto-valor.xml](09-desconto-valor.xml) | Desconto de 1 em valor. | 1 se o desconto for aceito. Conferir valor líquido. |
| [10-ordem-compra.xml](10-ordem-compra.xml) | Ordem de compra com sequência automática. | 1. Conferir PEDCLI e SEQPCL 1. |
| [11-reenvio.xml](11-reenvio.xml) | Reenvio do 01 com origem em maiúsculas. | 2. Mesmo numOrc do 01, sem nova fila. |
| [12-reenvio-alterado.xml](12-reenvio-alterado.xml) | Mesmo ID do 01, agora com três unidades. | 2. Manter quantidade original e numOrc do 01. |
| [13-outra-origem.xml](13-outra-origem.xml) | Mesmo ID do 01 na origem WEBCONTA. | 1. Novo numOrc independente do 01. |
| [14-lote-misto.xml](14-lote-misto.xml) | Primeiro orçamento com quantidade zero, segundo válido. | 0 e 1. statusRetorno geral 0. Só o segundo deve entrar na fila. |
| [15-segundo-item-invalido.xml](15-segundo-item-invalido.xml) | Primeiro item válido e segundo com quantidade zero. | 0 em Produtos. Desfazer inclusive o primeiro item. |
| [16-quantidade-zero.xml](16-quantidade-zero.xml) | Único item com quantidade zero. | 0 em Produtos. |
| [17-descontos-simultaneos.xml](17-descontos-simultaneos.xml) | Percentual e valor informados juntos. | 0 em Produtos. |
| [18-sem-itens.xml](18-sem-itens.xml) | Lista produto sem linhas. | 0 em Entrada. Comparar com o caso 01. |
| [19-origem-reservada.xml](19-origem-reservada.xml) | Origem SGI. | 0 em Entrada. |
| [20-sem-identificador.xml](20-sem-identificador.xml) | ID externo nulo. | 0 em Entrada. |
| [21-mais-de-100.xml](21-mais-de-100.xml) | 101 linhas de produto. | 0 em Entrada pelo limite de 100. |
| [22-lote-vazio.xml](22-lote-vazio.xml) | Nenhuma linha de orçamento. | statusRetorno 0 sem linhas de retorno. |
| [23-repeticao-no-lote.xml](23-repeticao-no-lote.xml) | Dois orçamentos com a mesma chave no mesmo lote. | 1 e 2. Mesmo numOrc e uma única solicitação. |
| [24-origem-padrao.xml](24-origem-padrao.xml) | Origem nula. | 1. Verificar origem INT. |
