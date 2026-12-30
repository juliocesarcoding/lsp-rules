# webservices.int.orcamento · GravarOrcamento

Cadastrar uma porta síncrona no editor Senior com o fonte webservices.int.orcamento.GravarOrcamento.lsp. Usar sessão autorizada para a empresa e filial do lote. Confirmar os tipos no editor e os tamanhos físicos no mapa do projeto. Cadastrar oriInt na entrada de cada orçamento e instalar o índice de unicidade em homologação antes de habilitar requisições concorrentes.

## Entrada

**orcamento** é uma lista com um ou mais cabeçalhos. Cada cabeçalho contém a própria lista **produto**. Usar inteiros para códigos numéricos, decimais para quantidades, percentuais e valores, e strings para os códigos alfanuméricos. Manter zeros à esquerda.

| Campo | Tipo | Regra |
|---|---|---|
| oriInt | Alfa 20 | Origem externa, por exemplo MAGENTO ou WEBCONTA. Em branco assume INT. SGI e VENDA_RAPIDA são reservadas. |
| idExterno | Alfa 20 | Obrigatório e imutável por empresa, filial e origem. MAGENTO exige apenas dígitos e valor de 1 a 9999999999 para USU_T119OCT.USU_IDMAGENTO. Nas demais origens, grava o texto em USU_T119OCT.USU_PEDINT. |
| codEmp, codFil, codCli, codRep, codTra | Inteiro | Positivos. Empresa e filial da sessão |
| seqEnt, cliCon | Inteiro | Opcionais, zero indica endereço padrão e ausência de contrato |
| tipFat | Alfa | Padrão N. Informar o tipo comercial da operação |
| codCpg, codFpg | Alfa, inteiro | Se ausentes, usar E085HCL |
| resEst, somFre | Alfa 1 | S ou N, padrão N |
| cifFob | Alfa 1 | Padrão da transportadora |
| vlrFrd | Decimal | Frete total já cotado. Cobrar somente quando somFre for S |
| pedCli, obsOrc | Alfa | Ordem de compra e observação opcionais |
| produto | Lista | 1 a 100 linhas. Ordem determina a sequência |

**produto** tem codPro (alfa obrigatório), codDer (alfa opcional), qtdPed (decimal positivo), codTpr (alfa opcional), preUni (decimal opcional), perDsc ou vlrDsc (decimais não negativos e mutuamente exclusivos), codStr (alfa 3 opcional) e seqPcl (alfa opcional). Sem preço ou com zero, calcular pela faixa acumulada do contrato ou da tabela padrão. Se informado, conferir preço e tabela. Repetições contam na faixa e no saldo.

## Saída

statusRetorno inteiro vale 1 se todas as linhas foram aceitas ou reconhecidas, 0 para lote vazio ou com falhas. mensagemRetorno é alfa. Lista retorno na ordem de entrada com idExterno, codEmp, codFil, numOrc (inteiro), vlrLiq (decimal), sitInt (alfa 2), status (inteiro) e mensagem (alfa longa).

- 1 indica orçamento confirmado em NP. A geração do pedido fica a cargo de gerarPedidosOrcamento3.
- 2 devolve a solicitação existente, inclusive se já estiver em PR ou ER. A primeira gravação prevalece. Conteúdo diferente com o mesmo cliente, origem e identificador não atualiza o orçamento.
- 0 indica rejeição da linha, numOrc zero e mensagem com a etapa. A sequência Oracle pode ter avançado. Uma disputa simultânea pelo mesmo ID pode causar falha de unicidade na segunda chamada. Consultar novamente com a mesma chave para obter o resultado confirmado. Não trocar a chave após timeout.

A porta converte oriInt para maiúsculas. Reenvie sempre a mesma origem e o mesmo idExterno, inclusive após timeout. Para solicitações antigas gravadas como INT, mantenha INT. Trocar a origem pode criar outro orçamento. O índice USU_119INT_ORI_ID_UK cobre também registros externos existentes com ID preenchido. Confira as duplicidades com indice-idempotencia.sql antes da publicação.

## Exemplo lógico

Os códigos são ilustrativos. A serialização é a do cliente gerado pelo Senior.

```json
{"orcamento":[{"oriInt":"MAGENTO","idExterno":"753","codEmp":1,"codFil":1,"codCli":100,"codRep":12,"codTra":1,"somFre":"S","vlrFrd":18.5,"produto":[{"codPro":"A","qtdPed":3,"codStr":"060"},{"codPro":"B","qtdPed":1,"perDsc":2}]}]}
```

A porta cria novos orçamentos com parcelas automáticas. Não recebe chaves internas, liberação manual, pedidos existentes, alterações, duplicações ou aprovações. Não solicita cotação a uma transportadora externa. O chamador informa o frete acordado. O fluxo usa o cálculo fiscal do ERP, o custo e a memória de margem locais. Não há tela, foco, pergunta ou comunicação com clientes.
