# Repository Guidelines

## Project Structure & Module Organization

This directory (`Contabilista/3532` within the parent Git repository) contains Senior LSP business rules for quotation workflows. Source files live directly in this directory:

- `iniciaOrcamento.LSP`: initializes quotation headers, defaults, and customer address information.
- `AdicionarItemAoOrcamento.LSP`: validates products, prices, and stock; selects transactions and warehouses; inserts quotation items.
- `SimularPedido.LSP`: calls `SimularPedidos_2` and persists returned item, header, and installment values.

The rules depend on Senior runtime variables, SGI components, internal services, and database tables such as `USU_T119OCT`, `USU_T119OCI`, and `USU_T119PAR`. No separate tests, assets, or build configuration are present here.

## Build, Test, and Development Commands

Run these review commands from this directory:

- `git status --short -- .`: inspect local changes, including untracked rules.
- `git diff -- .`: review tracked source edits.
- `git diff --check -- .`: detect whitespace errors in tracked changes.

There is no standalone build or test command. Validate changed rules in the target Senior rule editor and execute their associated screen actions in a nonproduction environment with the required schema and services.

## Coding Style & Naming Conventions

Use two spaces for new indentation and follow the surrounding brace layout. Preserve Portuguese identifiers and messages, `.LSP` filenames, semicolon terminators, and existing file encoding. Avoid unrelated reformatting.

Declare types according to the LSP standards below. Use short names, uppercase cursor handles, and preserve service-field mappings. Use SQL bind parameters (`:nCodEmp`), retain multiline continuation backslashes, close opened cursors, and destroy dynamically created SQL handles.

## Padrões LSP definidos pelo usuário (09/12/2026)

- Identificar no cabeçalho o chamado, a data de alteração e o contexto: webservice, regra ou função de tela. Neste diretório, chamado 3532. Não depender de componentes de tela em webservices.
- Usar nomes curtos e claros. Cursores em MAIÚSCULAS. Sempre configurar SQL_UsarAbrangencia(CURSOR, 0) e SQL_UsarSQLSenior2(CURSOR, 0), conforme a orientação mais recente do usuário. Comandos, tabelas e colunas SQL em maiúsculas.
- Alias retornado, nome passado a SQL_Retornar e variável devem coincidir: CODTRA AS nCodTra e SQL_RetornarInteiro(CTRA, "nCodTra", nCodTra). Preservar a grafia da variável nos aliases.
- Parâmetros SQL coincidem nas três posições: :nCodEmp, "nCodEmp" e nCodEmp. Preservar os nomes públicos das portas independentemente dos nomes locais.
- Numéricas dispensam declaração quando a regra não contém ExecSQL/ExecSQLEx; com essas instruções, declarar as numéricas. Alfa e demais tipos continuam declarados.
- Não inicializar numerais com zero ou alfas com vazio apenas por padrão. Reinicializar quando houver reutilização entre iterações, consultas ou substituição de valores recebidos.
- Preferir consultas simples e funções locais sem parâmetros. Evitar variáveis auxiliares e listas desnecessárias. Na cotação, manter as listas existentes somente para interpretar os arrays JSON de transportadoras e movimentos; não copiar itens para listas.
- Usar dois espaços por nível de indentação, chaves alinhadas e blocos com chaves em Se/Senao/Enquanto. Separar consulta, cálculo, montagem, envio e persistência em funções quando melhorar a leitura.
- Quebrar instruções SQL que ultrapassem a coluna 81, colocando a barra de continuação `\` ao final de cada linha continuada dentro da string LSP. Aplicar a cursores, SQL_DefinirComando, ExecSQL e ExecSQLEx. Contar a indentação e a barra no limite de 81 colunas; preferir quebras entre campos, cláusulas ou condições, sem partir nomes ou parâmetros.
- Montar mensagens dinâmicas em variável alfa antes de chamar Mensagem; nunca concatenar dentro da função. Em webservices, comunicar resultados nos campos de retorno.
- Não gerar novos testes. Revisar o código e informar pendências de compilação e homologação no Senior.

## Testing Guidelines

No automated framework or coverage threshold is configured. Manually verify quotation creation, valid item insertion, missing inputs, insufficient stock, and affected transaction/warehouse branches. For simulation changes, compare persisted totals and installments with service results and exercise error rollback. Record inputs, expected outcomes, and actual results in the PR.

## Commit & Pull Request Guidelines

The available history contains only `fm`, so no established message convention is evident. Use descriptive imperative messages, for example `Corrige validacao de estoque do orcamento`. Keep commits focused. PRs should explain changed behavior, affected rules and tables, relevant issue links, and Senior validation results; include screenshots when screen behavior changes.

## Data Integrity

Preserve company, branch, and quotation filters and transaction rollback handling. Do not commit credentials or customer data. Document dependencies on environment-specific transaction and warehouse codes.

## Database Knowledge Base

Record every table identified or discussed during future work here, including confirmed fields, relationships, and business rules. Distinguish user-confirmed mappings from assumptions; do not infer undocumented schema.

| Table                           | Known usage in these rules                                                                                                                                                                                                                                                                                           |
| ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `E075PRO`                       | Product master, queried by `CODEMP` and `CODPRO`. `UNIMED` supplies the item unit. User confirmed that `DESPRO` supplies the item description/complement. `DEPPAD` supplies the default warehouse; `CODTST` participates in transaction selection.                                                                   |
| `USU_T119OCI`                   | Quotation items, scoped by `USU_CODEMP`, `USU_CODFIL`, `USU_NUMORC`, and `USU_SEQIPD`. Persist `E075PRO.UNIMED` in `USU_UNIMED` and `E075PRO.DESPRO` in `USU_CPLIPC` when adding an item. Simulation sends these as `itemProduto.uniMed` and `itemProduto.cplIpd`, respectively. Preserve the spelling `USU_CPLIPC`. |
| `USU_T119OCT`                   | Quotation headers; company, branch, quotation, customer, billing type, and simulated totals.                                                                                                                                                                                                                         |
| `USU_T119PAR`                   | Quotation installments; `USU_SEQPAR` identifies installments within a quotation.                                                                                                                                                                                                                                     |
| `E210EST`                       | Stock by company, product, and warehouse. Available quantity is `QTDEST - QTDBLO - QTDRES - QTDRAE`.                                                                                                                                                                                                                 |
| `E085CLI`                       | Customer master; fiscal attributes and default delivery address.                                                                                                                                                                                                                                                     |
| `E085HCL`                       | Customer data by company and branch; `CONFIN` and suggested `CODTRA`.                                                                                                                                                                                                                                                |
| `E085ENT`                       | Customer delivery addresses selected by `CODCLI` and `SEQENT`.                                                                                                                                                                                                                                                       |
| `E019SUB`                       | Tax substitution configuration used when selecting item transactions.                                                                                                                                                                                                                                                |
| `E001TNS`                       | Transactions; `USU_DSPSAC` is checked for billing type `SC`.                                                                                                                                                                                                                                                         |
| `E070EMP`, `E006PAI`            | Company country (`CODPAI`) and its currency (`CODMOE`).                                                                                                                                                                                                                                                              |
| `E073TRA`                       | Carrier; `USU_FREFIX` and `USU_VLRFRE` provide freight defaults.                                                                                                                                                                                                                                                     |
| `USU_TNEGCLIAGR`, `USU_TNEGCOM` | Custom negotiation tables consulted together during quotation initialization.                                                                                                                                                                                                                                        |

New items must have a nonempty unit and description before insertion. Existing items are not backfilled automatically by the insertion rule.

## Simulation State

Do not read `wsSim.pedido.itemProduto` after `Executar()` to recover sent values. Debugging confirmed that `seqIpd` read as zero while the original item-sequence variable (now `nItSeqIpd`) and database sequence were both one. Keep the original 17 item values in indexed variables (`itensOriginais`, a native LSP `Tabela` in memory, not a database table or `Lista`). Scalar item variables alone retain only the last item. Use one-based positions (`nQtd + 1` when saving, `nIndice + 1` when comparing or matching returns). The array currently has 100 positions; reject larger quotations before calling the service. A 9999-position declaration caused "Estouro no numero de variaveis" in the user's Senior compiler. The exact compiler limit is unconfirmed; validate compilation in the target environment before increasing capacity. The 100-item capacity is an implementation limit, not a confirmed business limit. Compare current database values with these originals and match returned items by sequence/product, retaining rollback and item/field diagnostics.

# Contabilista 3532 | Tela de orçamento e integração de pedidos

Referência de trabalho atualizada em 09/12/2026. Este bloco complementa as diretrizes do repositório. Em caso de divergência entre rascunhos, usar a decisão mais recente de Julio, o CBDS da instalação e a regra vigente. Registrar separadamente o que foi solicitado, o que existe em código e o que foi homologado.

## Objetivo e limites do projeto

Criar uma nova tela SGI de orçamento com o mesmo layout, atalhos e comportamento comercial da tela customizada de pedidos. Reaproveitar as regras existentes. Várias telas alterando o mesmo pedido provocam concorrência e locks. A edição passa para tabelas próprias. Um processo agendado gera ou altera o pedido depois da liberação.

A estimativa inicial de 53 horas mais 6,08 de análise considerava a readequação da tela. A leitura das ações e serviços expôs dependências de NumPed em frete, margem, memória, aprovações, carrinho e tabelas auxiliares. Essa é a razão da nova tela. Tratar aquela estimativa como histórica.

Fluxo esperado: iniciar orçamento → editar cabeçalho e itens → simular → cotar frete e recalcular quando afetar os valores → conferir margem, reserva e aprovações aplicáveis → liberar → processar fila → registrar pedido e equiparar. Alterações posteriores passam pela reabilitação e por nova liberação.

- Enquanto se edita o orçamento, gravar nas tabelas de orçamento. A tela não chama os serviços antigos de efetivação, manutenção de pedidos ou envio de ocorrências do TMS.
- Manter cadastros nativos compartilhados. Leituras de histórico e do pedido vinculado têm finalidade explícita. Nunca passar NumOrc em parâmetro NumPed.
- Preservar o fluxo antigo de produção. Não substituir indiscriminadamente referências textuais em SIT, SFR, consultas ou integrações. Verificar o vínculo do componente, a ação, a regra de tabela e o serviço chamado.
- Trabalhar com as fontes do diretório atual. Os arquivos de pedidos e versões anteriores servem de referência. Respeitar edições locais. Não publicar, executar integrações reais ou alterar dados do ERP ao preparar código.

## Fontes e estado do trabalho

| Fonte                                       | Como usar                                                                                                                                               |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `iniciaOrcamento.LSP`                       | Ação InserirNovoOrcamento do cabeçalho. A criação e a exibição do endereço foram testadas pelo usuário. Revalidar ajustes recentes de moeda e vendedor. |
| `AdicionarItemAoOrcamento.LSP`              | Inclusão local, cadastro do produto, estoque e função sugerirTransacaoItem.                                                                             |
| `SimularPedido.LSP`                         | Ação do botão de cálculo. A fonte atual usa versão 2, controles de concorrência e parcelas. Ver pendências abaixo.                                      |
| `webservices.frete.cotacao.lsp`             | Referência legada. Ainda consulta E120PED, E120IPD e USU_TCOTFRE. Não considerar o frete migrado.                                                       |
| `F_E120PED_Novo.sfr` e `I_E120PED_Novo.sit` | Formulário e interface originais. Comparar também VendaRapida, Ajuste, BipRapido, Carrinho, Consulta, Diversos e Parcelas.                              |
| Arquivos Novo_1                             | Migração parcial. Contêm vínculos antigos e código comentado. Conferir sempre o SGI atual.                                                              |
| `sapiens.tbs` de 04/12/2026                 | Dicionário fornecido em Documents. Confirmou as sete tabelas abaixo. O primeiro dicionário e as planilhas iniciais são anteriores à estrutura atual.    |

Ações de busca de preço, seleção de endereço e exclusão foram discutidas ou entregues separadamente. Conferir a versão instalada no SGI antes de substituí-las. Declaração de webservice ou bloco comentado não comprovam execução.

## Modelo físico confirmado no CBDS

A chave comum é `USU_CODEMP + USU_CODFIL + USU_NUMORC`. Usá-la inteira nos filtros, relacionamentos e comandos de gravação. Em levantamentos de campos, listar primeiro as chaves na ordem física, depois os demais campos com tipo, tamanho, decimais e origem. Conferir valores e impostos da E120IPD mesmo quando aparecem apenas na interface.

| Tabela      | Complemento da chave comum | Uso                                                                                            |
| ----------- | -------------------------- | ---------------------------------------------------------------------------------------------- |
| USU_T119OCT | Nenhum                     | Cabeçalho. USU_NUMPED é o vínculo com o pedido real.                                           |
| USU_T119OCI | USU_SEQIPD                 | Produtos. Permitir o mesmo produto em sequências diferentes.                                   |
| USU_T119PAR | USU_SEQPAR                 | Parcelas por orçamento.                                                                        |
| USU_T119CAR | USU_CODPRO + USU_QTDMAX    | Carrinho e faixas de preço. Conferir sessão por USU_HASH.                                      |
| USU_T119APV | USU_SEQAPV                 | Histórico de aprovação com USU_DATGER, USU_HORGER, USU_USUGER e USU_OBSAPV.                    |
| USU_T119OBS | USU_SEQOBS                 | Observação, área, motivo, decisão, usuário, solução, data/hora e sequência de item ou serviço. |
| USU_T119INT | USU_SEQINT                 | Fila e histórico de integração. Priorizar esta tabela sobre a antiga proposta USU_T119OCQ.     |

E120PED corresponde a USU_T119OCT. E120IPD e o apoio USU_TE120IPD cedem a edição à USU_T119OCI. E120PPD é referência para parcelas e E120OBS para observações. Os nomes USU_T140ORC e USU_T140IRC são históricos. A sequência correta é USU_SEQIPD, inclusive na exclusão. USU_SEQIPC e USU_SEQOCI apareceram em versões antigas.

Usar USU_QTDORC para quantidade orçada, USU_QTDABE para saldo, USU_QTDCAN para cancelamento e USU_QTDVEN conforme a semântica do orçamento. Mapear pedCli para USU_ORCCLI, seqPcl para USU_SEQPCL (alfa), obsPed para USU_OBSORC e cplIpd para USU_CPLIPC. Há colunas de nomes semelhantes na réplica. Conferir a descrição antes de mapear.

Campos de negócio devem possuir destino físico. Campos transitórios de digitação, LKP de outra tabela e cálculos de exibição podem ficar na interface. Para cada nova tabela ou campo, conferir primeiro o CBDS e a chave. Não criar cópias de cadastros apenas para exibir dados.

## Tela e inicialização

1. Aceitar zero e Enter na chave de orçamento. Reutilizar a ação de iniciar pelo botão e pelo evento aplicável, evitando dupla execução. Com número já preenchido, selecionar o registro existente.
2. Exigir empresa, filial e cliente. O operador informa o cliente para iniciar. Usar `nCodRepLogado` quando positivo, senão representante **1**. O vínculo vem de E099USU por empresa e CodUsu. A ausência de vendedor informado não bloqueia a criação. Exibir o vendedor via E090REP.
3. Padrões atuais: condição **001**, forma 1, venda N, cliente contrato 0, tipo e procedência do pedido 1, categoria 0, pagamento antecipado N, parcelas especiais N e aceite parcial S. Usar DatSis, HorSis e CodUsu para emissão e geração conforme o INSERT. Não reintroduzir a condição 000 dos exemplos antigos.
4. Buscar a moeda por E070EMP.CODPAI = E006PAI.CODPAI na empresa ativa, guardar em aCodMoe e gravar USU_CODMOE. Se ausente, informar o problema de cadastro. Verificar orçamentos antigos sem moeda antes de simular.
5. Venda normal: consultar USU_TNEGCLIAGR e USU_TNEGCOM por empresa, cliente agrupado e filial. Considerar cliente de contrato nos tipos A, AT e O. Obter E085HCL.CODTRA por empresa, filial e cliente. Para frete fixo consultar E073TRA.USU_FREFIX e USU_VLRFRE. Venda rápida inicia com transportadora 3, soma N, CIF/FOB F e fretes zerados.
6. Reutilizar `com.senior.cwb.utils.sugereTransacao` no cabeçalho com NumPed zero, empresa, filial, cliente e tipo de venda. Tratar ErroExecucao e transação vazia. A origem especial precisa do contexto de orçamento.
7. Numerar por empresa e filial. A regra atual tenta até três vezes, repetindo só quando a sequência avançou. Preservar PK, rollback e erro real. Após sucesso, manter InserirValoresSGI, atribuição do número gerado, registro corrente, endereço e foco em USU_TIPFAT. Testar dois usuários iniciando ao mesmo tempo.
8. Montar o endereço ao criar e ao selecionar. `CodOpe = "DepoisSelecionar"` pertence à regra da **tabela USU_T119OCT**. Limpar aEnderecoEntrega ao trocar registro. Com sequência, usar E085ENT por cliente e sequência. Sem sequência, usar entrega da E085CLI se CepEnt positivo, senão endereço principal. Formatar logradouro, número, complemento, bairro, cidade, UF e CEP. Conferir também ao trocar o endereço.
9. Conferir os dois lados das ligações e o campo efetivamente retornado pela pesquisa. Exemplo: USU_CODCPG no orçamento e CODCPG na E028CPG, com empresa, situação ativa, USU_USACLIC e aplicação A/V conforme o cadastro. Revisar ligações antigas de vendedor e endereços. Erros de autorreferência e Field not found exigem conferir interface e ajuda de ligação.
10. Adequar campos, permissões, filtros, AtualizarTabela, múltipla inclusão, Diversos, Parcelas, Consulta, Ajuste, BipRapido e Carrinho para a chave de orçamento. Datas e horas de emissão e geração são locais. Nota, fase nativa e dados do pedido dependem do vínculo real, inclusive consultas a USU_VDETPED. Habilitar o espelho RVPE151.GER somente com **USU_NUMPED > 1**.

## Preço, itens e estoque

- Na saída de filCodPro sugerir quantidade 1 quando vazia, descrição, tabela e preço. Usar filQtdPed, filCodTpr, filPreUni e filUltPre. A quantidade digitada deve continuar visível ao pressionar Tab. Se reaparece com Shift+Tab, revisar máscara, exibição e eventos. A tela original recalcula a faixa ao incluir o item. Evitar recálculo obrigatório na saída da quantidade.
- Preço considera quantidade digitada e linhas já gravadas do produto conforme o fluxo. Consultar USU_VCONCLI, USU_TNEGTPR e USU_V081ITP. Priorizar contrato ativo aplicável e a menor QTDMAX que atenda a quantidade. Padrão G ou R segundo CODRAM, sufixo SC na filial 4 e PR nas demais. Tipo SC usa TRV. Preservar o último preço e o histórico comercial do cliente.
- Incluir localmente após validar orçamento, cliente, produto, tabela, preço e quantidade positivos. E075PRO por empresa e produto fornece UNIMED → USU_UNIMED e DESPRO → USU_CPLIPC. Ambos obrigatórios. Não presumir preenchimento retroativo. Preservar derivação em branco no fluxo atual.
- Na venda normal criar nova sequência por orçamento. Gravar quantidade inicial e aberta, preço unitário, último preço, tabela, depósito, transação e ordem de compra. Se USU_ORCCLI estiver preenchido e diferente de zero, converter a sequência para USU_SEQPCL. Ao replicar ordem de compra, atualizar os itens locais e verificar duplicidade. Atualizar grid e voltar a filCodPro.
- Na venda rápida original, produto repetido com derivação em branco soma quantidade à primeira sequência e reavalia preço escalonado. Conferir essa paridade na nova ação. A implementação local atual insere linha nova. Carrinho e bipagem devem reaproveitar a mesma lógica comercial.
- A função local sugerirTransacaoItem usa E085CLI, E085HCL, E075PRO, E019SUB e E001TNS. Considerar UF, ramo, consumidor final, contribuinte, ZFM, SUFRAMA, ICMS ST, transação do cabeçalho e USU_ORCORI/USU_FILORI. Preservar exceções de 90117, 901AC, 9012T, 9012A e SC com USU_DSPSAC. Revisar constantes de empresa antes de generalizar.
- Referências locais de transação: N parte de 90100 ou 90115 com exceções fiscais. T usa 9010T, A/AT 9011A, O 9011C, AF 90122, CP 90125, D 9010D, E 9011E, F 9010F, I 90120, ZF 90115 e TA 9011T. Conferir a ordem dos tratamentos no arquivo.
- Depósitos: filial 1 usa E075PRO.DEPPAD ou 104, com 199 para 9012A. Filiais 2, 3, 4 e 5 usam 204, 304, 404 e 504. Filial 4 tem exceção 499. Respeitar sobrescritas por transação com finais 99, 04 e 06, e TA em 104.
- Saldo E210EST por empresa, produto e depósito = QTDEST − QTDBLO − QTDRES − QTDRAE. T na filial 4 verifica 104. D dispensa a checagem local. Distinguir aviso de bloqueio. A inclusão atual usa Mensagem(Retorna) em falta de vínculo ou saldo. Conferir USU_VALEST e diferenças da venda rápida no fechamento.
- A reserva deve considerar também quantidades dos orçamentos elegíveis. Definir situações que consomem saldo, abater cancelamentos e evitar contar simultaneamente orçamento e reserva nativa. Conciliar na conversão e liberação. Validar pedidos parciais.

## Exclusão e carrinho

- Vincular ExcluirItem à USU_T119OCI. Opções **Manter**, **Excluir selecionado** e **Excluir todos**. Manter é a primeira e não executa SQL de alteração. Mostrar orçamento, sequência, produto e quantidade. Conferir cabeçalho, bloqueio e vínculo novamente no banco. Para uma linha, conferir também produto, quantidade e preço. Proteger quantidades vendidas ou canceladas. Exclusão coletiva é integral, com rollback se qualquer linha estiver protegida.
- Com pedido vinculado exigir reabilitação confirmada. Registrar a solicitação de cancelamento do saldo para a fila e manter rastreabilidade até equiparar. Jamais apagar diretamente E120IPD ou E120PPD. Revalidar totais, frete, margem e aprovações afetadas após alterações.
- Adaptar pedidoVendas.geraCarinho (grafia original) ao orçamento. USU_T119CAR substitui o uso operacional de USU_TPEDPRO. Preservar seleções, sessão, filtros, faixas, promoções, contrato, estoques por filial, histórico e ordem de compra. Revisar E075PPC, USU_WPROEST e a origem de VE120PED. Ao trocar tipo ou cliente de contrato, limpar somente dados pertinentes à sessão e ao orçamento. Adicionar o selecionado à USU_T119OCI.

## Botão Simular orçamento

- Usar `interno.com.senior.g5.co.mcm.ven.pedidos.SimularPedidos_2`, síncrono. Conferir o contrato instalado. Mapas de versão 4 são históricos. Retirar vlrPli do mapeamento ativo. Na revisão de 09/12 ainda existiam a declaração cVlrPli e a atribuição SQL USU_VLRPLI sem valor lido. Corrigir na próxima revisão da regra para evitar zerar dados.
- Simular com cabeçalho e todos os produtos gravados, ordenados por CODPRO alfanumérico crescente e SEQIPD como desempate. Identificar e tratar edições de tela pendentes antes da chamada. A tela fornece a chave. A ação atual relê os registros persistidos. Nunca duplicar a linha selecionada em lugar da grid inteira.
- Conferir empresa, filial, cliente, tipo de pedido, representante, moeda, transação, data e hora, condição e forma de pagamento, frete, endereço, previsão, descontos, tipo de venda e reserva. A instalação já exigiu representante e moeda. Para o item conferir unidade, complemento, transação, depósito, quantidade, preço, derivação, tabela, descontos e data de entrega. Validar moeda do item quando cabível. Distinguir obrigatoriedade efetiva da instalação de sugestões de preenchimento.
- Copiar cabeçalho para variáveis antes de fechar o cursor. Para cada produto, ler em variáveis e chamar CriarLinha no mesmo Enquanto. Preservar as 17 entradas em `itensOriginais[100]`, uma Tabela LSP em memória. O retorno pode zerar a entrada do serviço. Após Executar nunca usar wsSim.pedido.itemProduto como cópia do que foi enviado. Não restaurar lstItensEnvio. A base do índice é 1 na Tabela e 0 nas linhas do serviço. Conferir o limite antes da escrita. Caso sejam incluídas entradas novas, ampliar a cópia e a conferência.
- Conferir erroExecucao, tipoRetorno e mensagemRetorno gerais. Ler tipoRetorno e retorno de **cada linha** de retornoPedido, retornoItemProduto, retornoItemServico, retornoObservacao e retornoParcela. Identificar grupo e sequência. Exibir primeiro o motivo específico, inclusive quando a mensagem geral diz apenas que ocorreram erros. Abortar antes de gravar em caso de erro.
- Validar um cabeçalho, empresa, filial, número de linhas e unicidade da sequência. Casar item por sequência e produto mesmo com produtos repetidos ou retorno fora de ordem. Verificar se os dados mudaram durante a chamada. Em divergência indicar item e campo, desfazer a transação e solicitar nova simulação. Hoje a ação restringe orçamento bloqueado ou com pedido. Ajustar essa guarda quando a reabilitação for implementada.
- Persistir os resultados compatíveis campo a campo no cabeçalho e itens, incluindo totais, rateios, bases, alíquotas, descontos, ICMS, ST, IPI, PIS, COFINS e FCP. Exemplo de nome diferente: perCsl corresponde a USU_PERCS1 do item pela descrição no CBDS. Ignorar campos e grupos sem destino, inclusive detalhes fiscais sem tabela própria. Não usar ausência de coluna para interromper a simulação. Preservar chaves, situação, vínculo real e auditoria local.
- Parcelas automáticas usam TEMPAR = N. Validar chaves e sequências repetidas. Atualizar ou inserir por chave completa em USU_T119PAR. Com retorno válido não vazio, remover sequências obsoletas só desse orçamento. Retorno vazio conserva as anteriores. Para CHECTA e CODSAC respeitar 7 caracteres e 4 dígitos. Validar parcelas especiais antes de substituir dados manuais. Gravar tudo em uma única transação após o retorno e atualizar a tela.
- Simular calcula o orçamento. GravarPedidos efetiva o pedido na fila. F120CAP e os serviços de fechamento nativo não substituem o botão de simulação.

## Serviços comerciais e frete

Os nomes abaixo identificam a origem em `com.senior.cwb`. Só considerar uma nova porta disponível após verificar a instalação. Reaproveitar cálculos e cadastros. Quando o serviço depende da chave de pedido, criar operação própria de orçamento ou extrair a lógica comum mantendo a assinatura legada.

| Origem                                          | Aplicação ao orçamento                                                                                   |
| ----------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| utils.sugereTransacao                           | Reutilizado no cabeçalho com NumPed zero. Itens usam função local com origem de orçamento.               |
| pedidoVendas.geraCarinho                        | Versão por NumOrc e USU_T119CAR.                                                                         |
| pedidoVendas.getCobraFrete                      | Adaptar modalidade para valores, cliente, endereço e Magento do orçamento.                               |
| pedidoVendas.cotarFrete                         | Adaptar a aplicação de frete fixo e variável, devolvendo dados ao cabeçalho local.                       |
| frete.cotacao                                   | Criar fluxo por orçamento na integração Lincros, com cotação e log identificados por orçamento.          |
| utils.validaTransBike                           | Criar versão por orçamento com itens locais e E075PRO.                                                   |
| precificacao.calculaMargem                      | Nova porta no serviço existente para orçamento. Preservar pedido e nota fiscal.                          |
| pedidoVendas.fechaPedido_v2                     | Extrair validações de pagamento, rota, estoque, frete e aprovação. Não chamar fechamento nativo da tela. |
| pedidoVendas.aprovaFinanceiro e aprovaVendas    | Decisões e histórico locais por área. Não passar NumOrc ao SID de pedido.                                |
| utils.reservaEstoque e utils.liberaPedido       | Reaproveitar critérios de reserva e liberação. Implementar controle local e integração agendada.         |
| pedidoVendas.alteraPedido e equiparaItensPedido | Separar manutenção nativa e equiparação pedido → orçamento. Não copiar exclusões do sincronismo antigo.  |
| frete.registraOcorrencia                        | O envio legado exige protocolo TMS e série PED. Fora das ações da nova tela.                             |

### Cotação e entrega

1. A cotação do documento exige orçamento com itens. Distinguir a cotação individual avulsa por cliente, produto e quantidade. Na integral, preservar E070FIL, E085CLI, E085HCL, E085ENT, E073TRA, E075PRO e E075DER. Conferir exclusão de 9010D, valor financeiro, CIF/FOB, ID Magento, previsão, valor bruto, complemento, peso, cubagem, embalagem e quantidades. Identificar a origem de atributos que não estejam na réplica.
2. Destino de frete segue redespacho, endereço pela sequência, endereço de entrega do cliente com CEP e endereço principal. Preservar listas de cidades e limites originais de getCobraFrete. Conferir modalidade 0 para Magento com CIF, cidades elegíveis acima de 250, regras da filial 4 e valor acima de 450. Demais casos seguem modalidade 1. Validar conversão em SomFre com o legado.
3. No código original, frete.cotacao trata o retorno da Lincros e chama gravaCotacao, que efetua o INSERT na USU_TCOTFRE. LimpaCotacao remove cotações anteriores pela chave do pedido. A operação cotarFrete consulta o resultado para a transportadora. Validar resposta antes de substituir cotações e impedir perda do conjunto anterior em falhas.
4. USU_TCOTFRE usa empresa, filial, NumPed e CodTra e permanece exclusiva do legado. Julio confirmou nesta implementação a existência de **USU_TCOTFRE2**, com **USU_NUMORC** no lugar de USU_NUMPED e os demais campos iguais. Usar empresa, filial, orçamento e transportadora. USU_TCOTOCT e USU_T119OCF são propostas superadas. **Não existe tabela de log de orçamento**, conforme confirmação do usuário; não gravar NumOrc em USU_TTMSLOGINT.USU_NUMPED nem em USU_TOCORPED. USU_T119OCL não foi criada.
5. Aplicar USU_CODTRA, USU_VLRFRE, USU_VLRFRD, USU_CIFFOB, USU_SOMFRE e USU_DATPRV. Preservar tratamentos de frete fixo versus variável e de frete destacado. No variável conferir a condição SomFre = S ou VlrFrd = 0. No fixo conferir a ramificação própria. Motoboy 2 força soma S na gravação legada. Conferir exceções de transportadoras e venda rápida. Falta de cotação da transportadora não comprova sucesso.
6. Bicicleta: somar USU_QTDORC × VOLPRO e × PESBRU, arredondar volume a quatro casas e peso a duas. Impedir dimensão acima de 0,6, peso total acima de 50 kg, volume total acima de 0,6 e mistura de LIM/LIL com MER/MEL. Confirmar unidade de volume antes de alterar a mensagem antiga. Acumular todos os motivos e devolver status.
7. Conferir combinações em USU_TFPGCPGTRA por empresa, forma, condição e transportadora. Adaptar pagamento e rota em operações específicas. Filial 1 trata transportadoras 1, 274 e 235 por faixa de CEP e E008CEP.USU_CODROE. Demais casos usam a regra do cliente e E073TRA.USU_CODROE. Conferir sequência 1, parametrizar exceções e investigar a exceção histórica do pedido 1114209 antes de transportar regras.

### Margem e memória

- Em precificacao.calculaMargem, calculaMargemItem e calculaMargemPedido tratam pedido. E140IDE, E140IPV e E140NFV participam do caminho de nota. A nova porta calcula pelos valores simulados e frete do orçamento. Para B2B/B2C usar a cotação local da transportadora. Preservar tratamento de soma de frete.
- Conferir E028CPG (USU_JRSMRG, QTDPAR, USU_PRZMAR, DIAME1), formas de pagamento, E066TOC.PERREP nas formas 6, 7 e 8 com operação, E081ITP, USU_V081ITP e E075DER.PREUEN/USU_PREUEN. Preservar faixas, filial, UF, reduções, impostos e arredondamentos. Validar casos de valor líquido zero.
- Atualizar USU_VLRMAR, USU_PERMAR, USU_PRECUS e USU_TAXFIN no item e USU_MARABS no cabeçalho. Conferir a ponderação por valor líquido com a regra original. Recalcular quando preço, quantidade, condição, impostos ou frete mudarem.
- Com salvaLog = 1, limpaMemoriaCalc e gravaMemoriaCalc usam USU_TMEMCAL. A chave contém USU_TIPMEM, USU_CODEMP, USU_CODFIL, USU_CHVORI e USU_SEQMEM. Gravar fator, base, alíquota e valor em USU_NOMFAT, USU_BASCAL, USU_ALQFAT e USU_VLRFAT. Pedido usa número e sequência separados por barra vertical. Nota inclui a série. Para orçamento propor tipo próprio e chave NumOrc + separador + SeqIpd. Na limpeza restringir por tipo, empresa, filial e chave delimitada, usando curinga só para todos os itens do documento.

## Aprovações e estados

- Gerar aprovação cria pendências do orçamento. Aprovar registra decisão, área, motivo, usuário, data, hora, texto e solução. Usar USU_T119OBS para detalhamento e USU_T119APV para o histórico conforme as colunas disponíveis. As portas antigas apenas resolvem pendências existentes em E120OBS via SID.PED.AnalisarObsBloArea. Levantar também quem gera os bloqueios.
- Verificar FIN e VEN com SITOBS = G e APRRPR = N, além de CPR/PCP conforme a origem. Conferir USU_VDETPED, E001TNS.USU_LIBFIN e USU_LIBVEN, margem, crédito, estoque e venda rápida. Não presumir aprovação nativa por já haver aprovação local.
- **USU_T119OCT.USU_SITORC** usa a enumeração customizada USU_LSitOrc confirmada no CBDS: 1 Em edição, 2 Aguardando aprovação, 3 Aprovado, 4 Liberado para integração, 5 Integrado, 6 Cancelado. Não usar a lista nativa LSitOrc nem SITPED para controlar o orçamento. Validar atribuição inicial e transições nos eventos. O INSERT atual não define explicitamente USU_SITORC.
- **USU_T119INT.USU_SITINT** é alfa de duas posições. NP indica pendente e ER indica erro. PR, OK e RC foram propostas para processamento, conclusão e reconciliação. Confirmar os demais códigos antes de adotá-los. A cópia do CBDS consultada não traz USU_SITINT no cabeçalho, apesar de aparecer em uma interface anterior.

## Fila, reabilitação e cancelamento

1. Centralizar a entrada manual e externa nas mesmas validações e fila. Registrar USU_ORIINT e USU_IDEEXT. Para Magento, revisar regra 703, USU_IDMAGENTO, edição na tela e pedidos históricos sem orçamento. Não duplicar pedidos existentes.
2. O botão Liberar para integração registra a solicitação. A regra agendada agrupa por empresa e filial, ajusta ambas no contexto e processa produtos em ordem alfanumérica crescente com desempate pela sequência. Não manter transação aberta durante chamada externa. Não depender de foco, diálogos ou barra de progresso no agendador.
3. Usar USU_T119INT. Registrar USU_DATGER, USU_HORGER, USU_USUGER, USU_DATPRC, USU_HORPRC, USU_USUPRC e USU_OBSPRC (200). USU_REQENV e USU_REQREC comportam 34.999 caracteres cada. Proteger credenciais e dados pessoais. Definir como identificar operações de alteração, reabilitação e cancelamento. O campo USU_TIPOPE era proposta e não aparece nesse CBDS.
4. Para criação pendente sem pedido, usar GravarPedidos na versão disponível. A tela original usava GravarPedidos_13. Após sucesso gravar o número real em USU_T119OCT.USU_NUMPED e no registro da fila, equiparar e atualizar estados. Para alteração exigir número de pedido e solicitação NP. Em erro marcar ER e registrar o motivo em USU_OBSPRC. Não substituir observação comercial pelo erro técnico.
5. Proteger contra dois executores, cliques duplicados, falhas parciais e respostas perdidas. Reivindicar uma solicitação atomicamente. Confirmar o vínculo antes de repetir criação. Reconciliar resposta incerta antes de reenviar. Definir correlação durável de sequências após geração, inclusive se a ordem dos itens mudar ou o produto se repetir.
6. Para reabilitar, exigir USU_NUMPED positivo. Encaminhar a operação nativa pelo fluxo de integração. Em erro interromper e exibir o motivo na tela, mantendo os campos bloqueados. Em sucesso equiparar cabeçalho, itens, saldos e parcelas pelo pedido, que prevalece. Preservar chaves e histórico locais. Liberar os campos pertinentes e habilitar nova liberação após alteração. Definir como a tela recebe o resultado agendado.
7. Cancelar pedido exige vínculo e segue as mesmas validações e tratamento de erro. Só após confirmação cancelar o orçamento e conciliar saldos e reservas. Definir separadamente a política de descarte integral de orçamento sem pedido. Cancelamento de saldo de item e cancelamento do documento são operações distintas.
8. O pedido prevalece na equiparação. Evitar sincronização que descarte alterações do orçamento ainda pendentes de envio. A antiga equiparaItensPedido sincroniza E120IPD com USU_TE120IPD e contém exclusões. Implementar comparação específica para orçamento.

## Padrão de desenvolvimento e homologação

- Escrever em português direto, sem travessões. Em textos para o cliente, usar escopo em negrito e tópicos curtos quando solicitado. Manter identificadores, codificação, formatação local e nomes dos arquivos.
- Nos cursores dinâmicos, sempre usar SQL_UsarAbrangencia(CURSOR, 0) e SQL_UsarSQLSenior2(CURSOR, 0). Esta orientação substitui a exigência anterior de SQL Senior 2 com valor 1. O marcador, o nome informado ao SQL_Definir e a variável devem coincidir, por exemplo `:nCodEmp`, `"nCodEmp"` e `nCodEmp`. Fechar cursores e destruir os dinâmicos inclusive em falha. Evitar concatenar valores na consulta.
- Preferir funções locais sem parâmetros quando a ação já fornece o contexto. Eventos independentes do SGI exigem ações próprias. Declarar variáveis conforme os padrões acima e guardar valores antes de preencher o webservice. Montar mensagens dinâmicas em variável alfa. Seguir a sintaxe de comentários aceita no editor da regra atual.
- Gravações relacionadas são atômicas. Verificar cada ExecSQLEx, desfazer em falha e apresentar a causa. Manter transações curtas. Avaliar os UPDATEs de bloqueio da simulação em testes de concorrência. Nenhum processo de orçamento deve manter bloqueios no pedido enquanto o usuário digita.
- Ao revisar código, registrar aqui novas tabelas, chaves, relações, regras, pendências e resultados realmente verificados. Respeitar a versão da instalação e alterações do usuário. Não declarar homologação com base apenas em leitura de código, teste de SQL isolado ou documentação de outra versão.

### Roteiro de aceite

1. Criar com zero e Botao Inicia Orçamento, com e sem representante vinculado, venda rápida e normal. Reabrir dois clientes e comparar endereço, moeda, frete, foco e registro atual.
2. Conferir produto, Tab, quantidade, faixa de preço, contrato, descrição, unidade, depósito, saldo, repetições e concorrência de sequência. Testar as três opções de exclusão e a proteção do pedido.
3. Simular itens repetidos, sequências com lacunas, retorno reordenado, item alterado por outra sessão, 100 e 101 itens e mensagens de cada lista. Comparar bases, tributos, frete, líquido e parcelas com a porta. Testar redução de parcelas, retorno vazio e rollback.
4. Conferir cotação fixa, variável, redespacho, bicicleta, rota, carrinho, margem, memória, aprovação e reserva. Garantir isolamento entre empresa, filial, orçamento e pedido de mesmo número.
5. Testar fila com duas filiais, nova tentativa, concorrência, alteração NP, erro ER, reabilitação, cancelamento de saldo, cancelamento total e origem externa. Conferir ausência de pedido duplicado e de reserva dupla.
6. Documentar cenários, evidências e pendências. Prever validação do usuário, acompanhamento, entrada em produção e repasse ao suporte.

## Implementação da cotação de frete por orçamento

Fonte nova: `webservices.frete.cotacaoOrcamento.lsp`. A fonte `webservices.frete.cotacao.lsp` permanece como referência legada, sem alterações. Estado: código preparado e verificado estaticamente; porta ainda não cadastrada/publicada nem homologada. Nenhuma chamada real à Lincros ou gravação no ERP foi executada durante o desenvolvimento.

### Tabelas e campos confirmados nesta implementação

- **USU_TCOTFRE2**, confirmada por Julio: chave `USU_CODEMP + USU_CODFIL + USU_NUMORC + USU_CODTRA`; demais campos iguais aos de USU_TCOTFRE: `USU_NOMTRA`, `USU_DIAENT`, `USU_VLRENT`, `USU_PREENT`, `USU_CIFFOB`, `USU_SOMFRE`. Tipos, tamanhos e decimais devem ser conferidos no CBDS antes de alterar o contrato físico. Não foi proposta nova tabela.
- **USU_T119OCT.USU_IDMAGENTO**: existência confirmada por Julio. O indicador é lido do orçamento; não é entrada independente da nova porta.
- **E070FIL**: filial por CODEMP/CODFIL, documento alfa `DocIde` e CEPFIL de origem.
- **E075DER**: derivação por CODEMP/CODPRO/CODDER; PESBRU para peso e VOLDER para cubagem, conforme fonte legada. E075PRO continua sendo cadastro compartilhado, com DESPRO na cotação avulsa.
- **E085HCL**: CODTRA indica transportadora sugerida e CODRED indica redespacho. **E073TRA**, também usado com alias E073RED, fornece DocIdeTra, nome, situação, CIF/FOB, cidade e CEP do redespacho. E073RED é alias, não tabela adicional.
- **USU_TCOTFRE** e **USU_TTMSLOGINT**: tabelas exclusivas do fluxo antigo nesta migração; a nova fonte não as consulta nem altera. Não existe tabela nova de log.

### Contrato da nova porta a cadastrar

Objeto LSP atual: CotarFrete, conforme a fonte do usuário. Conferir o namespace de publicação da cotação na instalação. A existência da porta não foi verificada na instalação. Criar operação separada; não substituir a assinatura `cotacao.NumPed` usada por pedidos.

| Direção        | Campo                          | Tipo lógico e finalidade                                                                                                                                                                                                                                      |
| -------------- | ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Entrada        | CodEmp, CodFil                 | Inteiro; empresa e filial obrigatórias.                                                                                                                                                                                                                       |
| Entrada        | NumOrc                         | Inteiro positivo para orçamento; zero exclusivamente para consulta avulsa.                                                                                                                                                                                    |
| Entrada        | CodCli, CodPro, CodDer, QtdIte | Cliente, produto, derivação alfa e quantidade decimal da consulta avulsa. CodDer vazio vira um espaço, indicando derivação em branco. QtdIte zero mantém o padrão legado de uma unidade; negativos são recusados. No orçamento, cliente e itens vêm do banco. |
| Entrada        | TokenLincros                   | Alfa; valor completo do cabeçalho Authorization, obtido de configuração segura pelo chamador. Não embutir credenciais na fonte.                                                                                                                               |
| Entrada        | UrlLincros                     | Alfa; endpoint de cotação configurado no servidor/chamador. Usar homologação durante os testes.                                                                                                                                                               |
| Saída          | statusProcesso                 | Inteiro: 1 para sucesso; 0 para falha. Em falha, descartar todas as linhas de Retorno.                                                                                                                                                                        |
| Saída          | mensagemProcesso               | Alfa; resultado ou motivo da falha.                                                                                                                                                                                                                           |
| Saída          | codigoHttp                     | Inteiro; resposta HTTP, zero quando não houve chamada.                                                                                                                                                                                                        |
| Saída          | requisicaoJson, respostaJson   | Alfa com capacidade compatível com o payload completo; diagnóstico transitório. Não contêm o token de autorização, mas podem conter documentos e dados comerciais. Não representam log persistido.                                                            |
| Saída repetida | Retorno                        | codTra (inteiro), desTra (alfa), diasEntrega (inteiro), prevEntrega (alfa DD/MM/YYYY), valorEntrega (decimal), CifFob e SomFre (alfa). Transportadora não cadastrada é identificada com codTra zero e não é gravada.                                          |

Configurar tipos/tamanhos da porta pelo contrato instalado e pelo CBDS. Não copiar cegamente limites de strings da interface para os JSONs. Após o fornecimento de `webservices.pedido.getCobraFrete.LSP`, a cotação passou a chamar a porta criada pelo usuário `orcamento.BuscaModalidadeFrete`, com CodEmp, CodFil, NumOrc, CidEnt e VlrFin. Ver o contrato abaixo. Não chamar a porta legada nem passar NumOrc em NumPed.

### Comportamento e decisões

- Documento: lê USU_T119OCT/USU_T119OCI pela chave completa; usa USU_QTDORC, USU_PREUNI, USU_CPLIPC e a derivação do item. Preserva produtos repetidos em sequências distintas e ordena por produto/seqüência. Exclui cabeçalho com transação 9010D e itens com quantidade não positiva.
- Destino: redespacho, endereço pela sequência do orçamento, entrega do cliente com CEP positivo e endereço principal, nesta ordem. Transportadora sugerida vem de E085HCL, como no legado, e não da transportadora já escolhida no cabeçalho.
- Mantém a fórmula efetivamente usada pelo legado para o parâmetro VlrFin: soma de quantidade × preço unitário. Não troca silenciosamente por USU_VLRFIN simulado. Magento CIF usa modalidade 0; a modalidade agora é centralizada em BuscaModalidadeFrete; redespacho 2 continua forçando modalidade 1 na cotação.
- Peso é quantidade × PESBRU da derivação. Cubagem permanece VOLDER unitário; peso cubado e volumes permanecem zero, conforme fonte original. Confirmar a semântica de cubagem/embalagem com a Lincros antes de mudar multiplicadores. Peso ausente/zero, quantidade ou valor não positivos bloqueiam o envio.
- Cotação avulsa consulta cliente/produto/derivação e devolve opções, sem gravar, apagar ou iniciar transação em USU_TCOTFRE2. Preserva o valor simbólico legado de 1,00; destina-se à consulta de prazo, não substitui cotação comercial do orçamento.
- HTTP diferente de 200, status JSON diferente de CALCULADO, lista vazia, prazo/valor inválido e falhas SQL geram status 0. O status é lido como propriedade JSON, não procurado como substring. Campos de cada transportadora são reinicializados; aspas, barras e quebras de linha nos produtos são escapadas para JSON.
- Somente após resposta válida inicia transação curta: bloqueia o cabeçalho local com UPDATE sem alteração, confirma sua existência, remove o conjunto antigo da chave e insere em USU_TCOTFRE2 com ExecSQLEx. Falha faz rollback de todo o conjunto. A chamada HTTP ocorre antes da transação. Não há bloqueio de tabelas de pedido.
- Preserva opções comerciais 382/383/384/385/3 e a opção FOB apenas após sucesso da API. Preserva primeira ocorrência por transportadora na gravação, como no legado; múltiplas modalidades da mesma transportadora precisam de revisão de chave antes de armazenar separadamente. Motoboy 2 força SomFre S tanto na gravação quanto no retorno regular.
- Preserva cálculo líquido de frete da fonte: dedução do movimento ICMS e percentuais de PIS/COFINS, com exceções 1/2/386. Trata-se de manutenção de regra existente, não de validação tributária nova. Revalidar valores com a área responsável.
- Esta porta **cota e armazena opções**, não escolhe transportadora nem aplica valores ao cabeçalho. A ação de escolha/cotarFrete deve ler USU_TCOTFRE2 e atualizar os campos locais, depois recalcular o orçamento. Não chamar o aplicador legado de pedidos.

### Verificação e pendências de homologação

Conferir a compilação na versão instalada, SQL Senior 2, tamanhos da porta, parsing de datas/JSON e contrato de getCobraFrete. Testar orçamento existente/ausente, 9010D, itens repetidos, derivação ausente, redespacho, Magento, avulsa, HTTP 401/500, lista vazia e transportadoras desconhecidas. Forçar falha no segundo INSERT para verificar restauração integral das cotações anteriores. Testar duas empresas/filiais e orçamento/pedido de mesmo número para confirmar isolamento. Testar duas cotações simultâneas e edição de itens durante a chamada: a trava serializa a substituição, mas não é uma comparação integral dos valores anteriores; após editar itens, cotar novamente antes de aplicar. Conferir limites de requisição/resposta e casas decimais na Lincros. Sem tabela de log, diagnóstico existe apenas no retorno da execução.
Verificação local disponível: `powershell -NoProfile -File .\tests\validar-cotacao-orcamento.ps1` (ou `& .\tests\validar-cotacao-orcamento.ps1` em PowerShell). Confere delimitadores/strings LSP, 11 comandos SQL, ausência de dependências de pedido e credenciais embutidas, chave completa, SQL Senior 2, funções declaradas, ausência de variáveis duplicadas e guardas de transação/retorno. Passou nesta revisão. Não executa SQL, LSP ou HTTP e não comprova compilação no Senior.

## Modalidade de frete por orçamento

Fonte fornecida nesta revisão: `webservices.pedido.getCobraFrete.LSP`, preservada sem alterações. Nova fonte: `webservices.orcamento.getCobraFrete.LSP`. Porta criada pelo usuário: **interno.com.senior.cwb.orcamento.BuscaModalidadeFrete**, objeto da regra `BuscaModalidadeFrete`. Preservar a grafia orcamento presente na fonte atual do usuário. A cotação declara essa porta como `wsGetModalidade`. Atualizar e compilar a regra da porta antes de recompilar a cotação; a criação informada pelo usuário não comprova a homologação das regras.

Entradas: `CodEmp` e `CodFil` inteiros positivos; `NumOrc` inteiro não negativo; `CidEnt` alfa; `VlrFin` decimal. Com NumOrc positivo, cidade e valor são lidos do banco e prevalecem sobre os parâmetros. Com NumOrc zero, utiliza cidade e valor informados, sem consultar orçamento; exige cidade preenchida e valor não negativo. Não reutilizar NumPed.

Saídas: `SomFre` alfa de um caractere, com **"0" = por conta do remetente** e **"1" = por conta do destinatário**, preservando o significado usado pela integração. Esse campo não é o indicador S/N do cabeçalho. `statusProcesso` inteiro 1/0 e `mensagemProcesso` alfa indicam sucesso/falha. Em erro, SomFre fica vazio. A cotação lê o status antes de utilizar a modalidade e interrompe o envio à Lincros em falha.

Consultas e regras confirmadas pela fonte fornecida:

- Cabeçalho `USU_T119OCT`: `USU_CODEMP + USU_CODFIL + USU_NUMORC`, `USU_CODCLI`, `USU_SEQENT`, `USU_IDMAGENTO`, `USU_CIFFOB`. Não foi necessário consultar USU_VLRLIQ: no legado, VLRLIQ era lido e depois sobrescrito pela soma dos itens.
- Itens `USU_T119OCI`: a mesma chave de orçamento; valor = `SUM(USU_QTDORC * USU_PREUNI)`. Preserva a soma de todos os itens do getCobraFrete legado, sem DISTINCT, sem arredondar antes da comparação e sem substituir pelo financeiro simulado. COUNT permite rejeitar orçamento sem itens. A cotação de produtos filtra quantidades positivas, mas este cálculo mantém a soma integral do legado; homologar eventual política para itens cancelados/negativos antes de alterar.
- Cadastros compartilhados `E085CLI`, `E085HCL`, `E085ENT`, `E073TRA`: cidade prioriza redespacho por HCL.CODRED, endereço da sequência do orçamento, entrega do cliente quando CEPENT positivo e cidade principal. RED é alias de E073TRA; OCT, CLI, HCL e ENT também são apenas aliases. Nenhuma tabela nova foi criada.
- Magento positivo: CIF C retorna 0; demais CIF/FOB retornam 1, mesmo acima de 450. Não aplicar regra regional ao Magento.
- Sem Magento: cidades da primeira lista original com valor **maior que 250** retornam 0. Segunda lista original, incluindo Joinville e região, requer filial 4 e valor **maior que 250**. Demais casos acima de 450 retornam 0; restantes retornam 1. Preservadas todas as cidades e variantes de acentuação da fonte. Exatamente 250 ou 450 não satisfazem o respectivo limite.
- Motoboy/redespacho 2 é exceção da cotação externa, não fazia parte de getCobraFrete. A aplicação dessa exceção permanece no chamador, após resultado válido da modalidade.
- Usa os valores iniciais padrão do LSP; limpa cidade e valor recebidos quando o orçamento deve prevalecer. Orçamento/cadastro não encontrado não reutiliza parâmetros enviados para fingir sucesso. Usa dois cursores dinâmicos distintos para resultados diferentes, SQL Senior 2 e parâmetros com nome idêntico ao da variável. Fecha e destrói ambos. Não há gravações nem transações nessa porta.

Verificação: `& .\tests\validar-modalidade-orcamento.ps1` passou, confirmando preservação literal do bloco comercial, isolamento de pedidos, binds, ciclo dos cursores e contrato do chamador. Modelo de regressão passou em dez cenários: limites de 250/450, filial 4 versus outras, cidades acentuadas e Magento CIF/FOB. O modelo não executa LSP nem SQL. A verificação de cotação anterior também passou novamente. Pendências: cadastrar as saídas de status na nova porta, compilar ambas no Senior, validar consultas reais e testar orçamento inexistente/sem itens e chamada avulsa.

Orientação atual do usuário: não gerar novos testes. Fazer revisão do código e registrar as pendências de validação no Senior. Os resultados dos scripts citados acima são históricos, anteriores à alteração do nome da porta; esses scripts não foram atualizados ou executados nesta alteração.

## Refatoração dos serviços de frete em 09/12/2026

Chamado 3532. As duas fontes de orçamento seguem os padrões acima. A cotação separa cabeçalho e itens, centraliza a conclusão do envio e usa cursores dinâmicos Senior 2 também para transportadoras, existência do orçamento e cotações. Mantém declarações numéricas por conter ExecSQLEx. BuscaModalidadeFrete é somente leitura e dispensa essas declarações. Foram preservadas as regras comerciais, as chaves completas, o contrato de retorno e o rollback. Nenhuma tabela foi adicionada. Revisão de código realizada; sem execução ou criação de testes e sem compilação/homologação no Senior. Resultados de scripts registrados anteriormente são históricos e não validam esta refatoração.

## Refatoração das ações SGI em 09/12/2026

- Chamado 3532: AdicionarItemAoOrcamento.LSP, iniciaOrcamento.LSP e SimularPedido.LSP seguem os padrões LSP definidos acima. São ações da tela, não implementações de portas. Preservar componentes SGI, foco, mensagens e campos públicos dos webservices.
- Todos os cursores dessas fontes são dinâmicos e usam SQL Senior 2. Campos retornados têm alias igual ao nome da variável. As três regras contêm ExecSQLEx e mantêm declarações numéricas.
- Inclusão mantém unidade UNIMED e descrição DESPRO de E075PRO, tratamento de nulos, estoque, sequência, transações e depósitos. As funções de abertura preparam a consulta e deixam o cursor aberto para o chamador fechar e destruir.
- Inicialização separa moeda, frete e sugestão de transação. Preserva representante logado ou 1, condição 001, venda rápida, tentativas de sequência e endereço de entrega. A consulta do endereço principal usa aliases iguais aos da entrega, preservando a escolha pelo CEPENT.
- Simulação separa leitura/montagem do cabeçalho, conferência de cabeçalho/itens e gravação de itens/cabeçalho/parcelas. Não lê a lista de envio depois de Executar. Mantém a Tabela itensOriginais[100], com os mesmos 17 campos por posição; nomes locais foram abreviados de Item para It (exemplo nItSeqIpd). A capacidade não foi ampliada.
- Na conferência do cabeçalho, guardar o valor anterior em nAnt/aAnt/dAnt antes de reler o campo na variável correspondente ao alias. Comparar imediatamente; não sobrescrever todos os originais antes da conferência. Evita outra cópia completa do cabeçalho. Itens continuam comparados com a Tabela original, com a mesma normalização nas duas leituras.
- Manter reinicializações que representam nova iteração, nova busca ou limpeza da tela. Não remover esses resets por confundi-los com inicialização redundante.
- Nenhuma tabela nova identificada nesta refatoração. Revisão de código realizada; não foram criados nem executados testes. Compilação, limites de variáveis e homologação das ações continuam pendentes no Senior.

## Atualização do padrão de cursores (09/12/2026)

Orientação mais recente de Julio, após suas alterações em cotacaoOrcamento e BuscaModalidadeFrete: sempre configurar ambas as opções com zero, para todo cursor dinâmico, antes de definir e executar a consulta:

    SQL_UsarAbrangencia(CITENS, 0);
    SQL_UsarSQLSenior2(CITENS, 0);

O parametro numero sempre precisa ser 0 e o nome do cursor vai de acordo com o nome da tabela que esta sendo chamada. Se for por exemplo USU_TINTTESTE o nome do cursor precisa ser C_TINTTESTE

## Diagnóstico de retorno da Lincros (09/12/2026)

Print do usuário: transportadora 274, frete 58,90 e statusProcesso 0 com mensagem de valor ausente/inválido. A fonte continuava a iteração depois de marcar erro na leitura numérica e publicava a linha mesmo assim. Corrigido para interromper a iteração em falha e publicar a linha regular somente após validar valor, prazo e data. O indicador aObteve é limpo antes de cada leitura numérica e normalizado depois. A mensagem informa transportadora, valor e indicador; manter a validação de sucesso S conforme documentação Senior. A causa do indicador divergente depende de capturar nValor/aObteve imediatamente após a leitura e conferir o JSON real; não foi confirmada apenas pelo print. Mantido rollback em falha e descarte de todo Retorno quando statusProcesso = 0. Sem testes ou execução no ERP. Referência: https://documentacao.senior.com.br/gestaoempresarialerp/5.10.4/regra_funcoes/listaregraobtervalornumero.htm

### Confirmação do indicador numérico na instalação

Em 09/12/2026, Julio confirmou a mensagem da transportadora W3: valor lido 58,9000 e aObteve N. Portanto, nesta execução o indicador N não significou ausência de valor numérico. A cotação agora reinicializa valor e prazo com -1 antes da leitura e aceita números positivos independentemente do indicador. Valores negativos são recusados; zero exige aObteve S para não aceitar como frete grátis ou entrega imediata uma leitura falha que produza zero. Zero com N continua exigindo investigação do JSON, sem conversão silenciosa para sucesso. Essa decisão substitui a exigência anterior de S para todo número positivo. Preservados rollback e interrupção de linha inválida. Alteração revisada no código, sem criação/execução de testes e ainda pendente de validação no Senior.

## Validação de bicicleta por orçamento (09/12/2026)

- Fonte nova: `webservices.orcamento.validaTransbike.lsp`. Referência legada `webservices.utilz.validaTransbike.lsp` preservada. Proposta de porta separada no serviço de orçamento: `validaTransBike`, ainda não cadastrada/publicada por esta alteração.
- Entradas: `CodEmp`, `CodFil`, `NumOrc`, inteiros positivos. Saídas preservadas: `statusBike` numérico (1 permitido, 0 bloqueado ou inválido) e `mensagemRetorno` alfa (vazio em sucesso; motivos em falha). Não passar orçamento em NumPed nem substituir a porta de pedidos.
- Consulta somente `USU_T119OCT` para existência e `USU_T119OCI` para itens, sempre pela chave empresa/filial/orçamento. Usa `USU_QTDORC`, `USU_CODPRO` e ordenação por `USU_SEQIPD`. Sem gravações, chamadas externas ou listas. Cursores C_T119OCT/C_T119OCI com Abrangencia e SQLSenior2 em 0; numéricas implícitas porque não há ExecSQL/ExecSQLEx.
- `E075PRO`: relação CODEMP/CODPRO; campos do legado VOLPRO, ALTPRO, COMPRO, LARPRO, PESBRU, CODORI e DESPRO. Mantém peso/volume do produto, sem trocar por E075DER. DESPRO identifica o produto na mensagem. LEFT JOIN permite bloquear cadastro ausente, em vez de ignorar o item.
- Preserva dimensões individuais maiores que 0,6, peso total maior que 50 (arredondado a duas casas), volume total maior que 0,6 (quatro casas) e proibição de misturar LIM/LIL com MER/MEL. Totais multiplicam quantidade por peso/volume, preservando itens repetidos. Igualdade ao limite não bloqueia.
- O texto legado dizia 60cm³ para o limite numérico 0,6 de VOLPRO. A unidade não foi confirmada: a mensagem nova informa 0,6 na unidade do cadastro; não houve conversão nem mudança do limite. Confirmar a unidade antes de substituir essa mensagem por m³ ou cm³.
- Proteções novas: rejeitar chaves inválidas, orçamento inexistente/sem itens, produto ausente e quantidade não positiva. Não filtra silenciosamente itens por transação ou situação. O legado não bloqueia peso/dimensões zerados; essa política foi preservada e deve ser avaliada separadamente.
- Preparado e revisado em código, sem criação/execução de testes. Pendente cadastrar a porta com NumOrc, compilar no Senior e homologar limites, cadastro e chamadas da tela. A cotação não foi alterada para chamar essa nova porta automaticamente.

## Padrões de ações de tela SGI (09/12/2026)

Orientações fornecidas por Julio para as próximas adaptações:

- Toda ação enviada da tela terá a nomenclatura `tela-acao-NomeDaAcao`, com a extensão da fonte, por exemplo `tela-acao-cotarFrete.lsp`. Tratar essas fontes como ações de tela, distinguindo-as de webservices e funções locais.
- O acesso ao valor de um campo da interface segue `TABELA_NOMECAMPO`. Atribuir um valor nesse formato é o padrão de atualização do campo, equivalente ao UPDATE no fluxo da tela, desde que o campo pertença à interface correspondente. Exemplo: `USU_T119OCT_USU_ALTCFR = "S";`. Conferir o vínculo do campo com a interface antes de usar essa atribuição.
- `InserirValoresSGI()` simula o botão Alterar ou Inserir da tela. Usar sempre que possível para efetivar os valores pelo fluxo SGI, conforme o estado da tela.
- `AtribuirFocoComponenteSGI` atribui foco ao campo correspondente. Usar o identificador do componente da interface; exemplo: `AtribuirFocoComponenteSGI("USU_T119OCT.USU_TIPFAT");`.
- Seguir todos os padrões de regras já definidos neste documento: cabeçalho com chamado/data/contexto, funções sem parâmetros quando possível, nomes curtos, chaves e indentação, aliases/parâmetros iguais às variáveis e cursores nomeados pela tabela com ambas as opções SQL em 0. Preservar a orientação de não gerar novos testes.
- Estas operações dependem do contexto da tela SGI; não transferi-las para implementações de webservices sem interface.

## Ação cotarFrete por orçamento (09/12/2026)

- `tela-acao-cotarFrete.lsp` adaptada no próprio arquivo. Continua sendo a função `cotarFrete()` da tela; manter sua chamada no evento SGI. Declarações devem ficar na área de declarações da regra ao incorporar a fonte.
- Cotação: `interno.com.senior.cwb.frete_2.CotarFrete`, conforme nome mostrado no print da execução do usuário. Modalidade: `interno.com.senior.cwb.orcamento.BuscaModalidadeFrete`. Bicicleta: declaração proposta `interno.com.senior.cwb.orcamento.validaTransBike`; confirmar cadastro/publicação antes de compilar a ação. Todas recebem NumOrc, nunca NumPed. Usa ModoExecucao 1 para obter o resultado antes de aplicar valores.
- Campos da interface: USU_T119OCT_USU_CODEMP/CODFIL/NUMORC/CODTRA/ALTCFR/SOMFRE/CIFFOB/DATPRV/VLRFRE/VLRFRD. Conferir sua presença na interface instalada. Persistir a edição com InserirValoresSGI antes das consultas dos serviços e depois de aplicar o frete; atualizar USU_T119OCT. Sem UPDATE direto nem gravação em tabelas de pedido.
- Auxiliares antigos FreFix, VlrFix e CFBTra não foram presumidos no orçamento. Consultar E073TRA por CODTRA: USU_FREFIX, USU_VLRFRE e CIFFOB. Cursores C_E073TRA e C_TCOTFRE2, ambas as opções SQL em 0. Numéricas implícitas, pois a ação não usa ExecSQL/ExecSQLEx.
- Variável: exigir sucesso de execução e statusProcesso 1 antes de consultar USU_TCOTFRE2 pela chave completa e transportadora. Cotação ausente interrompe a aplicação, sem reaproveitar valores antigos. Quando transportadora é 1, considerar 386 somente se constar na cotação atual e statusBike for 1; recusa comercial mantém 1, falha de comunicação interrompe.
- Fixo: usar o cadastro e consultar modalidade somente se ALTCFR não for S. Removida a chamada assíncrona à Lincros que o legado fazia sem aguardar/verificar resultado no ramo fixo. Não usar cotação antiga para trocar automaticamente a transportadora fixa por bicicleta.
- Aplicação: modalidade 0 vira SOMFRE N e 1 vira S. Preservar SOMFRE da tela quando ALTCFR S. VLRFRE recebe o valor somente com SOMFRE S; nos demais casos recebe zero. VLRFRD recebe o valor integral; DATPRV é atualizado apenas no variável, como na ação fornecida. nExigeCalcFrete fica 1 até concluir e 0 após salvar.
- Falhas interrompem com Mensagem(Erro, aMsg), sem depender da função GeraLog não fornecida. Nenhuma tabela de log criada. Esta ação não chama SimularPedido automaticamente: o fluxo da tela deve recalcular os totais após aplicar frete, conforme contrato geral, sem presumir um nome de ação SGI não confirmado.
- Revisão de código realizada; sem novos testes e sem execução no ERP. Conferir portas, contexto das declarações e campos da interface, compilar e homologar no Senior.

## Ação atualizaDadosCotacao por orçamento (09/12/2026)

- Fonte `tela-acao-atualizaDadosCotacao.lsp`, mantendo o nome da função fornecida `atualizarCotacao()`. O evento da interface deve continuar chamando essa função. Ao incorporar na mesma regra de cotarFrete, consolidar declarações compartilhadas, sem duplicá-las.
- Consulta somente USU_TCOTFRE2 por USU_CODEMP, USU_CODFIL, USU_NUMORC e USU_CODTRA. Lê USU_VLRENT, USU_PREENT, USU_CIFFOB e USU_SOMFRE; cursor C_TCOTFRE2 com ambas as opções em 0 e aliases iguais às variáveis. Não chama a Lincros nem consulta tabelas de pedido.
- Aplica CIFFOB, DATPRV, VLRFRE e VLRFRD nos campos da interface USU_T119OCT. ALTCFR nulo vira N; ALTCFR S preserva SOMFRE da tela. VLRFRE recebe o valor apenas quando SOMFRE S, senão zero; VLRFRD recebe o valor integral da cotação. Salva com InserirValoresSGI e atualiza USU_T119OCT.
- Chave ou transportadora inválida e cotação ausente interrompem a ação antes de alterar os campos de frete. nExigeCalcFrete fica 1 até concluir a gravação, depois 0. nAchou é reiniciado em cada chamada para impedir reutilização de uma busca anterior.
- Não cria cotação nem garante sua atualidade após edição de itens: o fluxo da tela deve recotar quando necessário e recalcular os totais após aplicar frete. Sem chamada automática de simulação nesta adaptação.
- Nenhuma tabela nova. Sem testes gerados ou executados; revisão de código concluída, compilação e homologação no Senior pendentes.

## Cotar sem transportadora selecionada (09/12/2026)

- Decisão confirmada por Julio: permitir cotação mesmo sem transportadora vinculada ao cliente ou selecionada no orçamento, como no fluxo antigo. Seleção é necessária apenas para aplicar os valores de uma opção, não para chamar a Lincros.
- `tela-acao-cotarFrete.lsp`: removido bloqueio de CODTRA não positivo. CODTRA nulo é tratado como ausência de seleção. Reiniciar aFreFix a cada chamada evita reutilizar a modalidade fixa de uma seleção anterior. Sem seleção, executar cotarVariavel, conferir sucesso e manter CODTRA/CIFFOB/SOMFRE/DATPRV/VLRFRE/VLRFRD sem aplicação de uma opção. A edição da tela continua sendo salva antes da chamada. nExigeCalcFrete é zerado depois do sucesso da cotação.
- Com transportadora selecionada, preservar consulta de frete fixo, validação da opção bicicleta e aplicação da cotação pela chave completa. `atualizarCotacao()` continua exigindo seleção porque sua finalidade é aplicar uma opção existente.
- `webservices.frete.cotacaoOrcamento.lsp`: manter LEFT JOIN dos cadastros opcionais de transportadora/redespacho e o JSON com transportadora vazia. Documento e CIF/FOB da transportadora ausente recebem espaço via COALESCE; redespacho ausente recebe zero. Opção FOB adicional exige documento preenchido. Aplicado tanto à consulta avulsa quanto à de orçamento, conforme os campos usados por cada uma.
- A ausência de transportadora em E085HCL não elimina o orçamento: não há filtro exigindo CODTRA. A existência do cadastro do cliente na empresa/filial continua sendo requisito das consultas por orçamento e da modalidade; isso é distinto de ter transportadora vinculada.
- A exigência de alguma opção retornada gravável no ERP permanece: refere-se às transportadoras devolvidas pela Lincros, não à seleção prévia do cliente/orçamento. Nenhuma opção é escolhida automaticamente quando CODTRA está vazio.
- Revisão de código e formatação, sem geração/execução de testes ou chamada real. Compilar e homologar no Senior os caminhos sem seleção, com seleção e frete fixo.

## EstaNulo em ações SGI (09/12/2026)

Orientação confirmada por Julio: EstaNulo funciona apenas com strings/alfa neste contexto; não usar com campos ou variáveis numéricas. Na ação cotarFrete, ler USU_T119OCT_USU_CODTRA diretamente em nCodTra e verificar nCodTra > 0 para decidir se há transportadora selecionada. Manter EstaNulo para USU_T119OCT_USU_ALTCFR, que é alfa. Esta correção substitui o tratamento anterior de CODTRA com EstaNulo; preservar a cotação sem transportadora.

## Barra de progresso na cotação (10/12/2026)

- Por solicitação explícita de Julio, `webservices.frete.cotacaoOrcamento.lsp` reproduz a barra da fonte legada fornecida: IniciaBarraProgresso(3), montagem da requisição com AtualizaBarraProgresso(..., "SIM", 3), comunicação com a Lincros e processamento do retorno com (..., "SIM", 2). Preservados os argumentos do legado.
- Abrir somente no fluxo de orçamento com validações iniciais aprovadas. Consulta avulsa permanece sem barra, como no legado. nBarra indica que houve abertura; atualizar e finalizar apenas nessa condição.
- FinalizaBarraProgresso fica na saída comum, após as opções comerciais e o commit/rollback, inclusive nos erros tratados por status. Não há garantia de fechamento em exceção não tratada do runtime. Não alterar transações nem retornos para controlar a barra.
- Esta é uma exceção solicitada ao padrão geral de não usar recursos visuais em webservices. A exibição depende do contexto de execução Senior; não foi verificada em chamada remota ou sem interface.
- Sem testes gerados ou executados. Revisão da colocação das chamadas realizada; compilação e exibição no Senior pendentes.

## Previsão de entrega da Lincros (10/12/2026)

- Print do orçamento 40 mostra duas opções no retorno e status 0 por previsão ausente/inválida. Essas linhas já passaram pela validação; o conteúdo da previsão da opção rejeitada não aparece no print. Não afirmar formato ou transportadora causadora sem capturar aDias/aNomTra/nDiasEntrega.
- A conversão anterior aceitava apenas texto de 10 caracteres e só calculava previsão vazia quando diasEntrega > 0. A função lerPrevisao agora trata DD/MM/YYYY e YYYY-MM-DD, admitindo horário após T ou espaço e preservando a data civil, sem conversão de fuso.
- Previsão vazia ou NULL usa DatSis + nDiasEntrega, conforme cálculo já existente, incluindo zero quando o prazo passou pela validação anterior. Não substituir uma data preenchida inválida por uma estimativa silenciosa. Retorno e persistência usam a mesma data, com prevEntrega em DD/MM/YYYY.
- Mensagem de falha informa transportadora, CNPJ, texto recebido e diasEntrega. Mantidos status 0 e rollback quando a previsão continua inválida; linhas parciais do Retorno não indicam confirmação da cotação inteira.
- Revisão sem testes novos e sem execução no Senior. O formato real que causou a falha ainda precisa ser confirmado no ambiente. Referência da função de recorte utilizada: https://documentacao.senior.com.br/tecnologia/5.10.4/lsp/funcoes/gerais/copiaralfa.htm

## Validação confirmada pelo usuário (10/12/2026)

Julio confirmou sucesso após o ajuste de lerPrevisao em webservices.frete.cotacaoOrcamento.lsp. O print da porta com.senior.cwb.frete_2@CotarFrete, empresa 1, filial 1, orçamento 40, mostra statusProcesso = 1 e mensagemProcesso = "Cotacao processada com sucesso.", incluindo as opções comerciais 3 e 382/383/384/385. Evidência restrita a essa execução informada pelo usuário; não confirma todos os cenários nem permite identificar qual formato de data causava a falha anterior. Não houve nova alteração de código ou execução de testes pelo agente neste registro.

### Quando iniciarmos a construção da fila de integração de pedidos

Fazer um cursor agrupando por empresa e filial
para essa empresa e filial, buscar todos os pedidos, popular os dados do cabeçalho do pedido com dados do orçamento
Dentro do cursor de pedido, pegar os itens do orçamento ordenando por produto \***_importante_**

## Margem do orçamento — implementação de 10/12/2026 (chamado 3532)

- Correção ORA-00932 em `buscarCabecalho`: `USU_T119OCT.USU_SITORC` usa o domínio `USU_LSitOrc` e deve ser lido como alfa (`aSitOrc`). Usar `COALESCE(USU_SITORC, ' ')`, `SQL_RetornarAlfa` e comparar com `"5"`/`"6"`. Os códigos da lista parecem números, mas não justificam misturar CHAR e NUMBER no SQL. A versão anterior usava `COALESCE(USU_SITORC, 0)` e leitura inteira; correção local, pendente de nova execução no Senior.

### Esquema conferido e contrato da porta

- O novo sapiens.tbs fornecido nesta data contém USU_T119OCT.USU_IDESIS, USU_MARABS, USU_VLRFRD, USU_VLRLPR e USU_VLRLIQ. USU_T119OCI contém USU_VLRMAR, USU_PERMAR, USU_PRECUS, USU_TAXFIN, USU_CODDER e os valores fiscais/descontos usados no cálculo. A existência física foi conferida no arquivo; não equivale à homologação da regra no ERP.
- Nova regra: webservices.orcamento.calculaMargem.lsp. Cadastrar a porta calculaMargemOrcamento no serviço interno.com.senior.cwb.precificacao antes de compilar SimularPedido.LSP. Entradas numéricas CodEmp, CodFil, NumOrc; saídas statusRetorno numérica (1 sucesso, 0 falha) e mensagemRetorno alfa. A regra sempre recalcula o orçamento inteiro e grava memória; não recebe NumPed, CodSnf, SeqIpd ou salvaLog. Esse é o contrato implementado, ainda não confirmado como publicado no Senior. A renomeação do arquivo não altera o contrato da porta.
- Manter webservices.precificacao.calculaMargem.lsp para pedidos e notas reais. Nunca usar NumOrc como NumPed/NumNfv. A nova porta lê apenas o orçamento, os cadastros de apoio e a cotação local.

### Cálculo, frete e memória

- Por item: venda = USU_PREUNI × USU_QTDORC; margem líquida = venda menos custo, despesas, frete absorvido, descontos e impostos. USU_VLRMAR recebe a margem por unidade; USU_PERMAR recebe a margem líquida / venda × 100. USU_PRECUS recebe o custo após redutor e USU_TAXFIN a taxa financeira aplicada.
- USU_MARABS guarda o percentual ponderado, não reais: somar USU_PERMAR × (líquido do item / líquido do cabeçalho), arredondando cada contribuição a duas casas, como no legado. Exigir cabeçalho líquido positivo, quantidade/preço positivos e tabela de preço preenchida; informar falha em vez de dividir por zero ou confirmar cálculo não realizado.
- E028CPG: CODEMP + CODCPG, USU_JRSMRG, QTDPAR e USU_PRZMAR. DIAME1 era selecionado, mas não utilizado no legado. E066FPG: CODEMP + CODFPG, CODOPE e TIPFPG. E066TOC: CODOPE + NUMPAR, PERREP para tipos 6, 7 e 8 quando a taxa da condição é zero.
- USU_V081ITP e E081ITP: relacionamento por CODEMP, CODTPR, DATINI, CODPRO, CODDER e QTDMAX; selecionar a primeira faixa que comporta a quantidade e ler PRECUS/USU_PERRED. E075DER: CODEMP + CODPRO + CODDER, PREUEN e USU_PREUEN; última entrada prevalece, custo alternativo positivo para UF diferente de PR ou filial 4. A nova regra filtra a derivação do item nas duas buscas; o legado fixava derivação em branco na última entrada. Não foi alterada a definição da view nem sua política de vigência. Custo zero continua permitido, conforme legado; não representa garantia de cadastro correto.
- E085CLI.SIGUFS é a UF usada no custo, pelo USU_CODCLI do cabeçalho. USU_IDESIS B2B/B2C habilita consulta a USU_TCOTFRE2 pela chave completa e transportadora selecionada. Sem transportadora/cotação positiva, preservar o frete simulado. Com cotação positiva: comparar total cotado e USU_VLRFRD do cabeçalho antes de ratear, usando a proporção líquido do item / USU_VLRLPR. Com SOMFRE = S, somente a diferença positiva é absorvida; nos demais casos, considerar o total cotado. Evitar a comparação antiga entre cotação total e frete de um único item.
- USU_TMEMCAL, confirmada também pelo memoria_calculo_1.csv: campos USU_CODEMP, USU_CODFIL, USU_CHVORI, USU_TIPMEM, USU_SEQMEM, USU_NOMFAT, USU_BASCAL, USU_ALQFAT, USU_VLRFAT. Usar tipo **Orcamento** e chave **NumOrc|SeqIpd**, mantendo fatores, bases, alíquotas e valores do legado. Reiniciar sequência por item após limpar o documento. DELETE sempre por empresa, filial, tipo e NumOrc|%; não atingir Pedido ou Nota Fiscal. A ordem física da chave no esquema é empresa, filial, origem, tipo, sequência.

### Simulação, falhas e notas fiscais

- SimularPedido grava primeiro os resultados simulados e invalida margem/memória anteriores na mesma transação. Depois do commit, chama a nova porta, que grava itens, cabeçalho e memória em transação própria. Isso evita consultar dados ainda não confirmados por outro serviço e mantém a regra de tela pequena, sem ampliar a Tabela de 100 itens.
- Falha no cálculo desfaz somente a transação da margem; a tela informa explicitamente que a simulação foi gravada e a margem ficou pendente. Atualizar as grids antes de exibir a falha. Zeros após falha não comprovam margem calculada: conferir statusRetorno e mensagem. Corrigir a causa e simular novamente.
- Não há transação única entre as duas portas nem marcador persistido de versão da simulação. A execução deve ocorrer sem edição concorrente; alterações posteriores em preço, quantidade, pagamento, impostos ou frete exigem nova simulação. Integração/aprovação futura deverá verificar a validade da margem, sem deduzi-la apenas de USU_MARABS = 0.
- Antes do faturamento, a margem é **projetada**, baseada nos impostos retornados por SimularPedidos_2. A fórmula preservada considera VLRICM, VLRPIF, VLRCFF e ICMVDE (o legado identifica este último fator como ICMS ST); não adicionar outros tributos automaticamente nem interpretar esse rótulo como nova regra fiscal.
- E140IDE (autorização/data e chave da nota), E140IPV (itens, quantidade faturada, impostos e margem) e E140NFV (cabeçalho e margem ponderada) permanecem no fluxo legado. Sem pedido/nota real não é possível apurar margem realizada, faturamento parcial, devoluções ou diferenças fiscais reais. Após faturar, manter cálculo da nota separado e sua memória Nota Fiscal com número, série e item; não sobrescrever a projeção do orçamento.
- Revisão local de código, mapeamentos no esquema e formato da memória realizada. Nenhum teste gerado/executado; compilação e homologação dependem do Senior e do cadastro da nova porta.
