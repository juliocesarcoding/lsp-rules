# Projeto TMS

Integração em LSP entre o Senior ERP e o TMS Lincros para selecionar pedidos, criar pré-notas e simular frete. A tabela `USU_TTMSSIM` acompanha as etapas por empresa, filial e pedido.

## Log de alterações

A cada alteração no projeto, acrescente ao `CHANGELOG.md` uma entrada datada descrevendo o que foi feito e o objetivo da mudança.

## Alterações nas regras de negócio

Preserve as regras de negócio existentes. Altere uma regra somente quando o usuário solicitar expressamente aquela mudança. Se identificar a necessidade de outra alteração de negócio, explique o impacto e aguarde a autorização do usuário antes de implementá-la.

## Senior ERP — seleção de pedidos para simulação de frete

Regra LSP criada em 02/07/2026 por Julio Cesar para encaminhar pedidos ainda não fechados à tabela de simulação de fretes da integração TMS.

- A rotina percorre as empresas e filiais de `E070FIL` com `USU_SIMFRE = 'S'` e chama `Pesquisar()` para cada par `CODEMP` e `CODFIL`.
- `Pesquisar()` lê `E120PED` para a mesma empresa e filial, com `SITPED IN (9)`, `TNSPRO NOT IN ('90101')` e `DATEMI >= DatSis - 30`. O limite inferior inclui o dia de corte. Para cada `NUMPED`, chama `GravarSimulacaoFrete()`.
- `GravarSimulacaoFrete()` consulta `USU_TTMSSIM` por `USU_CODEMP`, `USU_CODFIL` e `USU_NUMPED`.
- Na inclusão, grava `USU_DATPRE` com a data do sistema formatada em `DD/MM/YYYY`, `USU_HORPRE` com `HorSis` e atribui `'NP'` a `USU_SITPRE`, `USU_SITPRT` e `USU_SITSIM`.
- Para um registro existente, o `UPDATE` atribui `'NP'` aos três status somente quando `USU_SITPRE IN ('NP','ER')`. Data e hora são gravadas apenas no `INSERT`.

## Criação da pré-nota e endereço de redespacho

A regra chama `/api/prenota/criarSync` quando `USU_SITPRE` e `USU_SITPRT` estão, cada um, em `NP` ou `ER`. O `CASE` do pedido usa `CODRED` quando positivo e, nos demais casos, usa `CODTRA`. Para identificar redespacho na montagem do JSON, consulte o próprio `E120PED.CODRED`. A transportadora principal também pode estar preenchida em pedidos sem redespacho.

| Origem de `EnderecoRetirada[0]` | CEP, logradouro, número, bairro, cidade e UF                                                                 |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| Com redespacho (`CODRED > 0`)   | `E073TRA` da transportadora indicada em `CODRED`: `CEPTRA`, `ENDTRA`, `NENTRA`, `BAITRA`, `CIDTRA`, `SIGUFS` |
| Sem redespacho                  | `E085CLI` do cliente: `CEPCLI`, `ENDCLI`, `NENCLI`, `BAICLI`, `CIDCLI`, `SIGUFS`                             |

A regra monta o bloco com `cepEntrega`, `logradouro`, `numero`, `bairro`, `cidade` e `uf` quando o CEP da origem selecionada é maior que zero. O bloco `destinatario` usa os dados do cliente. Se o redespacho estiver cadastrado sem CEP, a regra omite `EnderecoRetirada`.

A grafia `EnderecoRetirada[0].cepEntrega` foi confirmada por Julio. O exemplo do Swagger de `criarAsync` consultado no chat exibia `enderecoRetirada.cep` em um objeto. A aceitação do formato implementado por `criarSync` segue pendente de homologação.

## Simulação de frete

O cursor exige simultaneamente `USU_SITPRE = 'PR'`, `USU_SITPRT = 'PR'` e `USU_SITSIM = 'NP'`. Um registro em `USU_SITSIM = 'ER'` fica fora da próxima seleção dessa rotina. Se `USU_STAPRT` ainda não for `CONFIRMADO`, a regra consulta `/api/prenota/situacao/importacao`. Com o protocolo confirmado, `E120PED.SOMFRE` define a função executada.

| Condição       | Função                            | Endpoint                              |
| -------------- | --------------------------------- | ------------------------------------- |
| `SOMFRE = 'S'` | `SimularFreteComTransportadora()` | `/api/prenota/selecao/transportadora` |
| Demais valores | `SimularFrete()`                  | `/api/prenota/selecao/simulacao`      |

Após uma simulação bem-sucedida (`aSimulacaoOk = "S"`), a rotina chama `AlteraTransportadoraNoPedido()`.

# Documentação Lincros

https://integracao-api.lincros.com/swagger-tms/#/Pr%C3%A9-nota/post_v2_prenota_selecao_transportadora
