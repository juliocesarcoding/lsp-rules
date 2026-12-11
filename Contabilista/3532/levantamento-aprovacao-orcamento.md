# Aprovação de orçamentos — levantamento e proposta

## Decisão vigente — priorizar geração do pedido, 11/12/2026

Atualização de implementação: preparada `tela-acao-liberarOrcamento.lsp`, para enfileirar a geração inicial e registrar histórico em transação única (SITINT=NP, SITORC="4", ORCBLO="S"). Não executa geração nem aprovação por área. Executar sobre orçamento salvo e simulado, fora de edição pendente. Configurar bloqueio das ações de alteração na SGI antes de implantar; a inclusão de itens recebeu conferência sob a mesma trava. Simulação atualizada ainda não possui marcador persistido, e a rota está em função local, não no serviço separado do escopo. Detalhes na seção Ação LiberarOrcamento do AGENTS.md. Compilação/homologação e processador pendentes. As declarações abaixo de ausência de implementação referem-se à mudança de direção anterior a esta ação.

Julio decidiu adiar a aprovação customizada por área no orçamento. Nesta primeira etapa, a aprovação/liberação do orçamento apenas autoriza sua geração como pedido; FIN/VEN/CPR/PCP permanecem no fluxo do pedido real. O levantamento abaixo é referência para evolução posterior, não requisito para implementar agora um workflow local.

Manter as consistências já confirmadas (transportadora, observação, quatro e-mails do cliente, rota e dados necessários à geração), sem transformá-las em decisões por área. A liberação registra solicitação na USU_T119INT e usa USU_SITORC="4"; não exige percorrer o ciclo local "2"/"3". Integrado ("5") não significa pedido aprovado em todas as áreas.

O próximo trabalho é liberação simples, processamento automático por empresa/filial, criação do pedido com itens ordenados por produto/sequência, vínculo real e equiparação. O fluxo deve prever fechamento para acionar as regras existentes do pedido; criar sem fechar não garante avaliação nativa. Não chamar rotinas de pedido com NumOrc nem aprovar áreas indiscriminadamente.

Preservar NumPed confirmado mesmo se o fechamento falhar ou houver pendências nativas. Separar erro de criação, erro posterior e aprovação pendente; nunca gerar outro pedido para corrigir falha de uma etapa posterior. Conferir contrato da porta de gravação, domínios da fila e mecanismo de reconciliação antes de implementar reenvio automático. Nenhuma geração real, regra de fila ou integração foi executada/implementada nesta mudança de direção.

O serviço de aprovação por área continua registrado como entrega do escopo original, agora adiada por orientação do usuário. Não considerar o adiamento como conclusão dessa entrega.

Chamado 3532 · 10/12/2026 · Levantamento, sem implantação de regras ou alterações no banco.

Atualização vigente de 11/12/2026: recebida `base_conhecimento/regra_190.lsp`, identificador VEN-120CNFEC01. A fonte esclarece a geração de CPR/212 e diversos bloqueios FIN/VEN antes não encontrados nas interfaces/webservices. As conclusões anteriores de ausência dessas fontes são históricas. Ver a matriz e as ressalvas da seção final sobre a regra 190; continuam pendentes a função getLimitCompra, domínios/permissões e decisões específicas de adaptação.

## Recomendação

Conferência com `base_conhecimento/escopo.txt` em 11/12/2026: a aprovação customizada por área está expressamente no combinado. O serviço único de aprovação é entrega obrigatória desde o início; serviços separados de pagamento, rota, sugestão de transação e simulação também são requisitos. A simplicidade da interface não elimina essa separação prevista. Ver conferência ao final do documento.

Usar **USU_T119OBS como registro das pendências e decisões**, USU_T119OCT.USU_SITORC como situação geral e USU_T119APV como histórico resumido. Não criar novas tabelas nesta primeira etapa. Reaproveitar os critérios comerciais existentes, mas executar as decisões localmente no orçamento: os serviços de aprovação de pedidos não podem receber NumOrc como NumPed.

É viável manter uma operação simples: **Gerar Aprovação → analisar pendências → Aprovar/Devolver → Liberar para integração**. A aprovação do cliente e as aprovações FIN/VEN devem permanecer distintas.

## O que foi encontrado no pedido

Fontes examinadas: interfaces e formulários em `base_conhecimento`, o novo `base_conhecimento/sapiens.tbs` e as fontes embutidas em `pedidoVendas.ssf`, já presente no repositório. A presença do código não confirma sua versão publicada no ERP.

| Etapa | Comportamento encontrado | Adequação ao orçamento |
| --- | --- | --- |
| Gerar Aprovação | `acGerarAprovacao`, habilitada com SITPED=9, chama `FechaPedido()` e `pedidoVendas.fechaPedido_v2`. | Salvar, validar, simular/calcular margem e gerar pendências locais. |
| Validações da tela | Observação, modalidade de entrega, e-mails, permissão da forma de pagamento e estoque. | Manter critérios aplicáveis, lendo cabeçalho/itens do orçamento. Não transformar todo erro cadastral em aprovação. |
| Fechamento | `fechaPedido_v2` chama `GravarPedidos_11` com `fecPed="S"`; depois consulta APRVEN/APRFIN em USU_VDETPED. | Julio confirmou em 11/12/2026 que os bloqueios são gerados pelo processo nativo do pedido. Customizar a geração de pendências do orçamento, sem executar fechamento nativo antes de existir pedido. |
| Aprovação por área | `aprovaFinanceiro` e `aprovaVendas` procuram E120OBS com SITOBS=G, APRRPR=N e área FIN/VEN. Resolvem via `SID.PED.AnalisarObsBloArea`, informando AprRpr=S e justificativa. | Atualizar somente as pendências autorizadas da USU_T119OBS, com rastreabilidade. |
| Automação por transação | E001TNS.USU_LIBVEN=S e USU_LIBFIN=S autorizam chamadas automáticas das respectivas áreas quando há pendência. | Preservar essas exceções explicitamente e registrar o motivo da aprovação automática. |
| Venda rápida | O serviço aprova VEN e chama a liberação do cliente; FIN pode continuar pendente. | Não interpretar venda rápida como aprovação irrestrita de todas as áreas. |
| Botão Aprovar | Condição encontrada: SITPED=1, APRCPR=N, APRVEN=S e APRPCP diferente de N. Valida estoque e chama `utils.liberaPedido`, Status=L, Origem=C, texto “Liberado pelo Cliente [Televendas]”. | Tratar como confirmação/liberação do cliente. Não usar esse clique para aprovar FIN/VEN indiscriminadamente. |

A análise posterior de `base_conhecimento/utils.ssf` confirmou o uso operacional de CPR para confirmação do cliente e PCP no caminho WebConta, conforme detalhado abaixo. A fonte da view recebida em 11/12/2026 esclarece os indicadores por área; não expandir o significado das siglas por suposição.

## Estrutura disponível no TBS

O novo TBS confirma estes campos vinculados à **USU_T119OBS**:

| Finalidade | Campos |
| --- | --- |
| Identificar a observação do orçamento | USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQOBS |
| Classificar | USU_TIPOBS, USU_CODMOT, USU_AREOBS, USU_TIPINF |
| Registrar a pendência | USU_OBSPED, USU_OBSUSU, USU_OBSDAT, USU_OBSHOR |
| Registrar a solução | USU_SOLOBS, USU_SOLUSU, USU_SOLDAT, USU_SOLHOR |
| Controlar a decisão | USU_SITOBS, USU_APRRPR |
| Relacionar ao item, se necessário | USU_SEQIPD, USU_SEQISP |

Apesar do nome `USU_OBSPED`, o texto pertence ao orçamento nessa tabela. Não é necessário renomeá-lo. As máscaras encontradas indicam 250 caracteres nos textos de observação/solução e três caracteres na área. Confirmar domínios e códigos permitidos no CBDS antes de implementar reprovação, cancelamento de pendência ou novos tipos.

**USU_T119APV** contém USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQAPV, USU_DATGER, USU_HORGER, USU_USUGER e USU_OBSAPV (máscara A[100]). Usá-la apenas para registrar eventos resumidos, como envio, devolução, conclusão e liberação; a decisão detalhada fica em OBS. Ela não possui, entre os campos identificados, área e decisão estruturadas para substituir OBS.

## Fluxo proposto

### Requisitos confirmados por Julio para gerar aprovação

- Ter transporte/modalidade de entrega informado no orçamento: USU_T119OCT.USU_CODTRA positivo.
- Ter observação preenchida: USU_T119OCT.USU_OBSORC não pode estar vazia nem conter apenas espaços.
- Confirmação ampliada por Julio em 11/12/2026: o cliente do orçamento deve possuir **E085CLI.INTNET, EMANFE, USU_EMANFE e USU_EMACON** preenchidos. Consultar por CODCLI do cliente do orçamento e tratar nulo, vazio ou somente espaços como ausência.

Na ausência de qualquer requisito, interromper a geração e informar o campo que precisa ser preenchido. São validações obrigatórias anteriores à geração de pendências. A lista de quatro e-mails substitui a confirmação anterior restrita a INTNET; USU_EMAENT não está incluído na confirmação. A exigência de transporte nesta etapa não altera a permissão de cotar frete sem transportadora selecionada.

Print fornecido em 11/12/2026, no contexto de Gerar Aprovação do pedido com transportadora 235: **"Houve um erro ao Fechar o Pedido. Detalhes: Regra 190: A Transportadora 235 não possui código da Rota informado!!"**. A regra 190, quando a rota do pedido está vazia, consulta E073TRA.USU_CODROE para 235; somente 1/274 usam CEP nesse trecho. Tratar ausência da rota aplicável como impedimento no validador próprio do orçamento, sem convertê-la em pendência aprovável. Reconciliar com AjustaRotaEntrega, que trata 235 por CEP na filial 1. Registro da evidência, sem consulta/alteração de cadastro ou execução do orçamento pelo agente.

1. **Em edição — SITORC="1".** Permitir alterações. Na conferência de 11/12/2026, iniciaOrcamento.LSP já define nSitOrc=1 e inclui USU_SITORC no INSERT. Conferir compatibilidade com o domínio alfa e homologar no Senior; a pendência anterior de ausência do campo no INSERT foi superada pela fonte atual.
2. **Gerar Aprovação.** Salvar pela SGI, executar simulação e margem com retorno confirmado, conferir pagamento, entrega e estoque conforme as regras aplicáveis. Erros de cadastro impedem o envio; exceções que exigem decisão geram pendências. Não concluir que margem zero significa cálculo ausente ou aprovado.
3. **Aguardando aprovação — "2".** Gravar uma pendência por área/motivo e item quando necessário. Aplicar somente as dispensas automáticas comprovadas da transação/venda rápida. Exibir a lista de pendências na própria tela, sem criar um módulo de workflow.
4. **Decidir.** Usuário autorizado seleciona a pendência e informa solução. Registrar usuário real, data e hora no servidor. Aprovar uma área não aprova as demais. Devolver para correção exige justificativa e retorna a "1"; preservar o histórico, sem apagar decisões anteriores.
5. **Aprovado — "3".** Somente quando todas as exigências do ciclo atual, inclusive a confirmação do cliente quando aplicável, estiverem satisfeitas. Ausência de linhas não comprova aprovação se a avaliação nem chegou a ocorrer.
6. **Liberado — "4".** Uma ação explícita libera para a futura integração. Não criar pedido dentro da aprovação. Estados "5" (integrado) e "6" (cancelado) seguem o contrato já registrado.

Sem pendências, a avaliação pode concluir diretamente em "3", registrando as dispensas e a conclusão no histórico. Isso pressupõe que todos os critérios tenham sido avaliados, não apenas FIN/VEN.

## Implementação simples e segura

- Proposta de três ações SGI: `tela-acao-gerarAprovacaoOrcamento.lsp`, `tela-acao-analisarAprovacaoOrcamento.lsp` e `tela-acao-liberarOrcamento.lsp`. A segunda atende aprovação/devolução com autorização por área; preservar o significado separado da confirmação do cliente. Nomes propostos, ainda sem arquivos executáveis.
- Conforme base_conhecimento/escopo.txt, implementar desde o início um webservice único de aprovação que receba a área e valide sua existência/validade e a autorização do usuário. Centralizar nele as decisões; a tela cuida de entrada, mensagens e atualização. Não criar uma porta de aprovação por área. A proposta anterior de expor serviço somente posteriormente foi substituída pelo escopo fornecido.
- Bloquear edição comercial enquanto aguarda aprovação ou está aprovado/liberado. Para mudar cliente, itens, quantidades, preços, frete ou pagamento, retornar à edição e invalidar as decisões do ciclo. Aplicar também nos serviços de escrita; bloquear apenas componentes da tela é insuficiente.
- Preservar observações históricas. Encerrar as pendências anteriores e gerar novas sequências ao reenviar, sem reutilizar uma aprovação antiga. Os códigos de encerramento dependem da confirmação dos domínios de SITOBS/APRRPR.
- Serializar operações pelo cabeçalho, com bloqueio da linha por empresa/filial/orçamento dentro de transação curta. Sob esse bloqueio, numerar SEQOBS/SEQAPV e conferir novamente situação e pendência antes de gravar. Todos os escritores devem seguir esse protocolo. Não manter transação aberta enquanto usuário decide ou serviço remoto executa.
- Repetir o clique não deve duplicar pendências; outra decisão sobre uma linha já resolvida deve ser recusada. Atualizar decisão, histórico e situação do cabeçalho na mesma transação.
- Não confiar na visibilidade do botão como autorização. Conferir acesso à empresa/filial/área na regra. O cadastro de permissões ainda precisa ser identificado; USU_VE066FPG comprova acesso a pagamento, não permissão para aprovar crédito ou margem.
- Seguir AGENTS.md: cursores em maiúsculas, ambas as opções SQL em 0, aliases/parâmetros iguais às variáveis, SQL quebrado com contrabarra até a coluna 81, funções pequenas sem parâmetros quando possível. Fechar a barra antes de AtualizarTabela. Sem novos testes gerados.

## Diferenças que não devem ser copiadas automaticamente

O estoque do pedido pode já estar reservado; orçamento ainda não tem reserva nativa. Consultar disponibilidade por empresa/produto/derivação/depósito, agregando itens repetidos, sem copiar SQL com empresa fixa 1. A política de reserva de orçamentos continua separada da aprovação.

Cotar frete sem transportadora continua permitido. Exigir uma modalidade escolhida no envio para aprovação é outra etapa, coerente com o fechamento antigo. A validação de divergência entre VLRFRE/VLRFRD precisa ser reconciliada com as modalidades atuais antes de ser copiada.

Uma aprovação local não elimina as validações nativas do pedido criado posteriormente. A integração deverá verificar novos bloqueios e manter erro/pendência visível, sem afirmar liberação apenas porque SITORC era "4".

## Definição vigente: geração customizada de bloqueios — 11/12/2026

Julio confirmou que o bloqueio é uma função nativa do pedido do sistema e que esse processo deverá ser customizado para o orçamento. Localizar fontes customizadas que gerem E120OBS deixou de ser pré-requisito. A geração local será implementada sobre os dados do orçamento e registrará pendências em USU_T119OBS; USU_T119APV mantém o histórico resumido e USU_SITORC controla o estado.

Essa decisão define a responsabilidade da nova regra, mas não confirma quais critérios serão exigidos. Antes de implementar cada bloqueio, definir condição de disparo, área, motivo, mensagem, abrangência (cabeçalho/item), eventuais dispensas e quem pode decidir. Não presumir limites de margem/crédito/desconto nem gerar CPR/212 para todos os orçamentos sem definição de quando a confirmação do cliente é exigida.

As validações já confirmadas de transportadora, observação e E085CLI.INTNET continuam anteriores à geração. Os serviços legados e a view servem de referência para resolução e consolidação das pendências. A aprovação local não suprime os controles nativos quando a integração criar o pedido real.

## O que falta para implementar a geração customizada

1. **Adaptação dos critérios da regra 190:** a fonte do identificador foi recebida e esclarece os bloqueios por área/motivo. Usar a matriz abaixo junto às dispensas dos serviços. Resolver somente as lacunas demonstradas: getLimitCompra, variáveis/condições divergentes do texto, abrangência financeira e tratamento de orçamentos/pedidos vinculados. Não gerar FIN/VEN indiscriminadamente.
2. **Conferência da fonte de USU_VDETPED no ambiente:** o SELECT recebido em `base_conhecimento/view_vdetped.sql` esclarece APRCPR/APRPCP/APRFIN/APRVEN. Falta confirmar se o `WHERE 1 = 0` final existe apenas na cópia fornecida e se as expressões correspondem à versão instalada. A fonte de `utils.liberaPedido` também já foi recebida e analisada.
3. **Permissões de aprovação e domínios:** identificar usuários/grupos/alçadas atuais e confirmar os valores de TIPOBS, SITOBS, APRRPR e TIPINF, incluindo devolução/encerramento.

Não é necessária uma tabela nova para começar o desenho. Implementar conforme os critérios confirmados para o orçamento, sem afirmar equivalência integral com o motor nativo do pedido. Nenhuma regra executável foi alterada neste levantamento.

## Complemento: utils.liberaPedido

Fonte recebida em `base_conhecimento/utils.ssf`. Análise estática da regra embutida da porta `liberaPedido`; não houve execução. A busca nas demais fontes extraídas não identificou outro uso de E120OBS/USU_VDETPED que explique a geração inicial dos bloqueios.

### Contrato e decisões observadas

Entradas utilizadas: CodEmp, CodFil, NumPed, SeqObs, Status, ObsApr e Origem. Saídas: statusProcesso e mensagemProcesso. Status aceita **L** ou **C**. O significado de C depende da origem; não equivale sempre a cancelar o documento.

| Caminho | Comportamento efetivo no serviço |
| --- | --- |
| L, origem diferente de W | Impede a liberação se existir E120OBS com SITOBS=G, AREOBS=VEN e APRRPR=N. Não exige que FIN já esteja aprovado. |
| L, origem diferente de W, SeqObs=0 | Procura a observação pendente mais recente de **CPR, CODMOT=212**, pela chave completa do pedido. Aprova essa sequência via SID com AprRpr=S. É o caminho usado pelo botão da tela com Origem=C. |
| L, origem W, SeqObs positivo | Usa área **PCP**, aprova a sequência recebida e não executa a validação VEN desse serviço. W corresponde ao WebConta nos textos e comentários da fonte. |
| L, fora de W, após sucesso | Reclassifica pendências FIN com motivo positivo para **222** e aplica as regras financeiras abaixo. |
| C, origem diferente de W | Chama SID.PED.Gravar com SITPED=9: é **reabilitação**, não cancelamento definitivo. |
| C, origem W | Chama CancelarPedidosBloqueados: é cancelamento pelo caminho WebConta. |

Se ObsApr vier vazia, a regra usa “Liberado no WebConta” para W e “Liberado pelo Cliente” para C. Outros valores de Origem não são explicitamente recusados pela fonte.

### Exceções financeiras encontradas

Depois da confirmação fora de W, a regra consulta E066FPG pelo pagamento do pedido. Aprova automaticamente observações FIN com **CODMOT=0 e SITOBS=G** quando qualquer condição abaixo é atendida:

- CODFPG = **6**;
- TIPFPG em **1, 6, 7, 8, 30, 31**;
- transação do cabeçalho = **90122**;
- USU_TIPFAT = **O**.

O filtro desse laço não restringe APRRPR=N, diferentemente de outras consultas da regra. Na adaptação, atuar apenas sobre pendências ainda não decididas.

Essas exceções **não aprovam todos os bloqueios financeiros**. Antes delas, os motivos FIN positivos pendentes são alterados para 222. Fora das exceções, também os motivos zero pendentes passam a 222. O código confirma esse tratamento, mas não fornece a descrição cadastral dos motivos 212/222 nem a origem de sua geração.

As dispensas por E001TNS.USU_LIBFIN/USU_LIBVEN pertencem ao `fechaPedido_v2`, analisado anteriormente. São um mecanismo adicional, não devem ser confundidas com as condições de pagamento deste serviço.

### Efeitos posteriores no pedido

Fora de W, após sucesso, a regra busca itens E120IPD com RESEST=N e pede reserva por GravarPedidos_11, preservando a rota do cabeçalho. A chamada antiga a utils.reservaEstoque está comentada; o pedido de reserva por GravarPedidos_11 está ativo. Não há conferência explícita do retorno dessa chamada no trecho analisado.

Também envia ocorrência **106, “Pedido confirmado”**, por frete.registraOcorrencia. Existe uma chamada condicionada a PEDBLO=N/SITPED=1 e outra no final sem essa verificação. Assim, o código pode solicitar a mesma ocorrência duas vezes e pode solicitá-la no segundo ponto mesmo sem satisfazer aquela condição. Não copiar essa duplicidade.

No orçamento, reservar estoque nativo e enviar ocorrência do pedido ficam para a integração, quando houver NumPed real. Confirmar o cliente não significa que FIN já aprovou nem que o orçamento está liberado para integração.

### Ajuste recomendado para o orçamento

1. Proposta: registrar a confirmação do cliente na **USU_T119OBS**, área CPR e motivo 212, preservando o significado observado. Definir com Julio quando essa pendência deve ser gerada no processo customizado; não inserir automaticamente esse motivo para todos os casos.
2. Antes de confirmar, exigir ausência de pendência VEN e autorização do usuário. Decidir a pendência específica e preencher solução, usuário, data e hora. Sem pendência correspondente, informar que não existe confirmação a processar; não retornar sucesso genérico.
3. Aplicar separadamente as exceções FIN comprovadas. Manter o orçamento em situação "2" enquanto houver qualquer aprovação exigida pendente. Somente então concluir "3"; a ação de liberar para integração define "4".
4. Para o primeiro fluxo de tela, usar a confirmação do cliente. O caminho W/PCP só deve ser exposto quando a integração WebConta de orçamento estiver definida; não aceitar uma origem fornecida livremente como autorização para ignorar VEN.
5. Separar **Reabilitar** de **Cancelar** na interface/contrato do orçamento. O primeiro volta a "1" e invalida o ciclo; o segundo usa "6". Não transportar a ambiguidade Status=C do legado.
6. Preservar o motivo original no histórico antes de qualquer reclassificação para 222. A descrição e a necessidade dessa reclassificação devem ser conferidas no cadastro; trocar motivos sem histórico dificulta explicar por que houve bloqueio.

### Cuidados observados na fonte

Além da ocorrência duplicada, a regra pode retornar sucesso sem achar CPR/212 (ou W sem sequência), não valida explicitamente os valores de Origem e não define a área no caminho não-W com SeqObs positivo. Não há validação própria de alçada visível nessa fonte; o SID e as configurações externas podem aplicar controles que não podem ser presumidos no novo UPDATE local.

Para o orçamento, validar origem/ação, existência e área da pendência, usuário autorizado e estado atual antes de gravar. Persistir decisão, histórico e situação em uma transação curta, sem os efeitos externos do pedido. As fontes recebidas esclarecem a **resolução** dos bloqueios; continuam faltando os critérios que os **geram**, os domínios/cadastros e as permissões. A definição dos indicadores de USU_VDETPED foi esclarecida pelo complemento abaixo.

## Complemento: USU_VDETPED — 11/12/2026

Fonte fornecida: `base_conhecimento/view_vdetped.sql`. O arquivo contém um SELECT, sem CREATE VIEW, e termina com `WHERE 1 = 0` na consulta interna. Executado literalmente, não retorna registros. A análise abaixo descreve as expressões fornecidas; confirmar o filtro final e a correspondência com a versão instalada. Nenhum SQL foi executado ou alterado.

### Indicadores de aprovação

| Indicador | Área de E120OBS | Retorno N | Retorno S |
| --- | --- | --- | --- |
| APRFIN | FIN | Existe observação com SITOBS=G e APRRPR=N | Não existe observação com esses filtros |
| APRVEN | VEN | Existe observação com SITOBS=G e APRRPR=N | Não existe observação com esses filtros |
| APRCPR | CPR | Existe observação com SITOBS=G e APRRPR=N | Não existe observação com esses filtros |
| APRPCP | PCP | Existe observação com SITOBS=G e APRRPR=N | Não existe observação com esses filtros |

Todas as consultas usam CODEMP/CODFIL/NUMPED do pedido original. O MAX(SEQOBS) considera somente observações da mesma área, situação e decisão: seleciona a última pendência, não a última decisão geral. Assim, aprovar uma observação mais recente não oculta outra antiga que permaneça G/N. Não há filtro por CODMOT, TIPOBS, item ou data/ciclo nesses quatro indicadores. CPR inclui qualquer motivo, enquanto utils.liberaPedido, no caminho da tela com SeqObs=0, procura especificamente o motivo 212. Resolver 212 não garante APRCPR=S se restar outro motivo pendente.

S significa ausência de pendência segundo esses filtros, inclusive quando nunca houve observação. A view não distingue aprovação explícita, dispensa e avaliação ainda não realizada. Não usar esse resultado isolado para concluir que o orçamento foi avaliado. Nenhuma expressão calcula limite de margem, crédito, desconto ou alçada.

### Texto de situação e precedência

O CASE externo aplica a primeira condição satisfeita, nesta ordem, sempre com SITPED=1:

1. PCP=N e PEDBLO=S: Aguardando Apr. WebConta.
2. CPR=N e VEN=N: Para Análise.
3. CPR=N e VEN=S: Liberado.
4. CPR=S e FIN=N: Análise Financeira.
5. PCP=S, CPR=S, FIN=S, VEN=S e PEDBLO=N: Aguardando Separação.

Nos demais casos, usa o texto calculado internamente pela situação do pedido e PEDBLO. O texto Liberado não comprova aprovação de todas as áreas: na terceira condição CPR ainda está pendente e FIN não é verificado. Não mapear esse texto diretamente para SITORC=4. O SITPED exposto pode vir de E120PED PEDGER, mas PEDBLO e os indicadores de aprovação vêm do pedido original; não copiar essa composição para o estado local do orçamento.

### Consequências para a implementação

- A consolidação por área já pode ser desenhada como existência de pendência G/N em USU_T119OBS, pela chave completa do orçamento, condicionada à confirmação dos domínios locais e à avaliação efetiva do ciclo.
- Na condição legada do botão Aprovar, APRPCP diferente de N equivale a S para registros retornados por essas expressões. Permanecem as exigências SITPED=1, CPR=N e VEN=S, além das validações executadas pela ação. Isso não concede autorização ao usuário.
- O levantamento da lógica dos quatro indicadores deixou de ser pendência. Permanecem a definição dos critérios da geração customizada, motivos/domínios, permissões/alçadas e a conferência da fonte instalada. Não é necessário portar a view inteira nem consultar pedidos por NumOrc.

### Outras dependências identificadas

- E120PED PEDGER é um segundo uso da tabela de pedidos, ligado por CODEMP e pelos campos USU_FILORI/USU_PEDORI à filial/número do pedido original. Fornece SITPED, FILREM e PEDREM; a fonte não comprova unicidade desse vínculo.
- USU_TOCORPED fornece a última ocorrência por data, hora e sequência, usando USU_CODEMP/USU_CODFIL/USU_NUMPED e USU_DESOCO/USU_DATOCO/USU_HOROCO/USU_SEQREG. Permanece no fluxo de pedido real. Para SITPED=9, Fase vem da última E120OBS com TIPOBS=M, SITOBS=G e APRRPR=A; esse uso não define sozinho os domínios completos.
- USU_TPEDCTR fornece USU_NUMNFV para tipo de faturamento O, por USU_EMPORI/USU_FILORI/USU_PEDORI. E140IPV fornece o menor NUMNFV por CODEMP/FILPED/NUMPED. São referências de faturamento do pedido.
- E085CLI fornece identificação do cliente; E090REP fornece NOMREP por CODREP; R910USU fornece NOMCOM por CODENT=E120PED.USUGER; E066FPG fornece DESFPG por CODEMP/CODFPG; E073TRA fornece NOMTRA por CODTRA. São leituras cadastrais, sem definição de alçada de aprovação nesta fonte.

Revisão estática e atualização documental apenas. Nenhuma regra executável modificada, nenhum teste gerado e nenhuma consulta executada no ERP.

## Revisão das interfaces atuais — 11/12/2026

Orientação de Julio: verificar as interfaces da base de conhecimento para determinar o comportamento existente antes de pedir novas definições. Foram pesquisados os arquivos SIT/SFR de Novo, VendaRapida, Consulta, Diversos, Parcelas, Ajuste, Carrinho e BipRapido. As ações de geração e confirmação encontradas concentram-se em I_E120PED_Novo.sit. Os números abaixo referem-se às linhas do texto embutido no arquivo original; os arquivos Senior contêm também metadados binários e foram apenas lidos.

### Caminhos da tela e condições verificadas

| Fonte/local | Condição ou ação observada | Consequência para o orçamento |
| --- | --- | --- |
| F_E120PED_Novo.sfr, linha 11 | Botões Gerar Aprovação e Aprovar ligados a acGerarAprovacao e acAprovar | Preservar a separação entre envio e confirmação do cliente |
| F_E120PED_Novo_VendaRapida.sfr, linhas 1 e 5 | Usa a mesma I_E120PED_Novo; botão Fechar chama acFecharVendaRapida | Venda rápida é um caminho específico da interface compartilhada |
| I_E120PED_Novo.sit, linhas 1643–1650 | Gerar Aprovação habilitado com SITPED=9; recusa VlrFre e VlrFrd ambos não zero e diferentes; chama FechaPedido | Adaptar habilitação ao estado de edição; reconciliar a validação de frete com o cálculo do orçamento |
| I_E120PED_Novo.sit, linhas 1758–1760 | Fechar venda rápida habilitado com SITPED=9; define isVendaRapida=1 e chama FechaPedido diretamente | Não passa pelo teste de divergência de frete de acGerarAprovacao |
| I_E120PED_Novo.sit, linhas 1684–1687 | Aprovar exige SITPED=1, APRCPR=N, APRVEN=S e APRPCP diferente de N; verifica divergência de frete e chama aprovaPedido | FIN não é condição de habilitação desse botão; ele não aprova todas as áreas |
| I_E120PED_Novo.sit, linhas 676–683 | aprovaPedido chama utils.liberaPedido com SeqObs=0, Status=L, Origem=C e texto Liberado pelo Cliente [Televendas] | Confirmação do cliente, conforme análise anterior do serviço |

### Validações de FechaPedido na interface

- Linhas 164–169: exige observação após LimpaEspacos somente se USU_IDMAGENTO=0 e isVendaRapida=0; exige CODTRA diferente de zero. Para o orçamento, continuam prevalecendo os requisitos já confirmados por Julio, sem importar automaticamente as dispensas do legado.
- Linhas 171–209: fora da venda rápida, verifica E085CLI.INTNET, EMANFE, USU_EMAENT, USU_EMACON e USU_EMANFE, após limpar espaços. A consulta usa CODCLI. Os textos do legado chamam USU_EMAENT e USU_EMACON de cobrança; isso é evidência da mensagem, não confirmação da semântica cadastral. Para orçamento, Julio confirmou em 11/12/2026 INTNET, EMANFE, USU_EMANFE e USU_EMACON; USU_EMAENT não está nessa lista.
- Linha 216: salva pela SGI antes de consultar pagamento e estoque.
- Linhas 237–250: exige registro em USU_VE066FPG por CODEMP/CODFPG/CODUSU. Venda rápida exige também USALOJ=S; venda normal mantém a exigência de acesso, sem exigir USALOJ. Esse cadastro autoriza uso da forma, não aprovação FIN/VEN.
- Linhas 252–318: seleciona itens cuja transação tem COALESCE(USU_VALEST,'S') diferente de N; compara QTDPED com QTDEST-QTDBLO-QTDRES-QTDRAE de E210EST por empresa/produto/depósito. Tipo D dispensa essa checagem; T na filial 4 usa depósito 104. Com mensagem de estoque, USU_RESEST diferente de S usa Mensagem(Retorna); S usa GeraLog. Preservar a distinção entre aviso e impedimento, validando o comportamento no Senior. A checagem é por linha e não agrega produtos repetidos.
- Linhas 320–348: chama pedidoVendas.fechaPedido_v2, passando chave, isVendaRapida e AltCFr quando aplicável; atualiza tabelas e verifica ErroExecucao/statusProcesso. Nenhuma geração local de E120OBS aparece nesse trecho da interface.
- Na confirmação, linhas 580–673: há consulta de saldo negativo do depósito 104 com referência fixa à empresa 1 em um trecho; depois verifica itens RESEST=N e transações com USU_VALEST diferente de N. Não transportar empresa fixa nem pressupor reserva nativa no orçamento.

### Continuação no serviço chamado

Releitura da fonte embutida de fechaPedido_v2 em pedidoVendas.ssf confirmou:

1. ValidaFpgCpgTra é chamada para conferir a combinação de pagamento em USU_TFPGCPGTRA. Os blocos de acesso a USU_VE066FPG e de checagem de estoque nessa versão do serviço estão comentados; as verificações descritas acima estão ativas na interface. Uma futura regra de negócio do orçamento precisa executar as validações aplicáveis também no servidor.
2. Fecha o pedido por GravarPedidos_11 com fecPed=S; somente após retorno OK consulta APRVEN/APRFIN em USU_VDETPED. A geração dos bloqueios ocorre no processo nativo confirmado por Julio.
3. Na venda rápida, se APRVEN for diferente de S, chama aprovarVendas; depois chama aprovaPedido. O fluxo admite mensagem de análise financeira pendente. A variável APRFIN foi lida antes dessas chamadas; a mensagem não substitui uma releitura final do estado.
4. Com statusProcesso=1, consulta E001TNS por CODEMP/CODTNS do cabeçalho. USU_LIBVEN=S e APRVEN=N acionam aprovação de vendas; USU_LIBFIN=S e APRFIN=N acionam aprovação financeira. Campos diferentes de S não geram pendência: apenas não acionam essa aprovação automática.

### Conclusão para a customização

As fontes permitem reproduzir as validações anteriores ao envio, a separação entre venda normal/rápida, as aprovações automáticas por transação e a confirmação do cliente. Não há, nas ações examinadas, regra dizendo para gerar FIN e VEN sempre, nem comparação de margem/crédito que defina a geração dessas pendências. USU_LIBFIN/USU_LIBVEN são condições de resolução automática, não os critérios nativos de criação do bloqueio.

Usar esse comportamento levantado como base da customização. Para completar a geração local, levantar a configuração nativa vigente dos bloqueios e motivos que não aparece nessas interfaces; não exigir código-fonte do motor nativo nem substituir essa lacuna por bloqueios universais. Nenhuma regra executável foi alterada ou executada nesta revisão.

## Backup dos webservices customizados — 11/12/2026

Fonte recebida: `base_conhecimento/webservices_backup.ssf`, contendo 27 serviços e 170 portas no índice. Realizada busca nas fontes embutidas por observações/bloqueios de pedido, motivos, aprovação por área, crédito, margem e alçadas, seguida de leitura dos trechos relevantes. É um levantamento direcionado à aprovação, não uma auditoria funcional de todas as portas. As fontes binárias foram preservadas; o backup não comprova quais versões estão publicadas no ERP.

### Novos achados

| Porta | Evidência observada | Aplicação ao orçamento |
| --- | --- | --- |
| com.senior.cwb.int.linx.novoPedido | Recebe PedBlo; grava/lê o indicador em USU_TWEBCPED.USU_PEDBLO. Com aPedBlo=S, chama FecharPedido e depois GeraObsBloPed com motivo 211, área PCP e texto de bloqueio por alçadas no WebConta | Bloqueio de origem externa identificado; não é critério de margem/crédito calculado nessa porta |
| com.senior.cwb.int.sabro.novoPedido | Mesmo caminho de indicador recebido, armazenamento intermediário e geração PCP/211, inclusive texto WebConta | Não presumir que todos os orçamentos de tela precisam de PCP |
| com.portalsync.wmw.geraPedidoWMW | Recebe pedido.PedBlo; com S, chama FecharPedido e GeraObsBloPed com PCP/211 e texto de alçadas WMW | A decisão de exigir alçada chega do consumidor externo; o cálculo da alçada não está demonstrado nesse trecho |
| com.senior.cwb.int.linx.liberaPedido e com.senior.cwb.int.sabro.liberaPedido | Com Status=L, procuram E120OBS por chave do pedido, AREOBS=PCP e CODMOT=211; passam a sequência para utils.liberaPedido com Origem=W | Esclarece a origem da sequência do caminho W. As consultas não filtram SITOBS/APRRPR nem ordenam as sequências; não copiar essa seleção sem validar pendência efetiva |
| com.senior.cwb.neg.comerciais.geraPedidos | Após gerar/fechar o pedido de destino, se aTnsDes=9012T, aprova via SID observações FIN com CODMOT=0 e SITOBS=G | Dispensa específica do fluxo de transferência; não generalizar a todos os orçamentos com 9012T sem verificar a aplicabilidade |
| com.senior.cwb.int.linx.contratoCliente | Retorna E085HCL.VLRLIM por empresa, filial e cliente como limiteCredito | Identifica o campo cadastral do limite. Não calcula crédito disponível nem demonstra como compromissos/títulos/pedidos entram no bloqueio |

Nas três chamadas de geração PCP, os argumentos observados são empresa fixa 1, filial, pedido, texto, 211, PCP, S e G. Não interpretar o penúltimo S como APRRPR nem atribuir domínios da USU_T119OBS apenas pela posição de argumentos dessa função. A chamada é uma função nativa de pedido: não passar NumOrc e não transportar empresa fixa. Em Linx/Sabro, a chamada de geração vem depois de FecharPedido sem uma nova condição explícita de status entre as duas instruções; a presença da chamada não comprova sucesso da execução.

O significado funcional do motivo 211 fica sustentado pelos textos das chamadas e pelo par de serviços de liberação. A descrição cadastral oficial do motivo ainda não foi fornecida. Para 212/CPR, continua localizado o consumo na confirmação do cliente, sem uma chamada customizada de geração encontrada nesta busca. Para 222/FIN, permanece o uso de reclassificação já descrito em utils.liberaPedido.

### Confirmações e limites

- Os corpos a partir da primeira declaração de utils.liberaPedido, pedidoVendas.aprovaFinanceiro e pedidoVendas.aprovaVendas coincidem com os arquivos individuais anteriormente recebidos. O trecho de decisão de fechaPedido_v2 confirma o fluxo já levantado: fechamento nativo, leitura de APRVEN/APRFIN, venda rápida e dispensas E001TNS.USU_LIBVEN/USU_LIBFIN.
- O serviço orcamento contém BuscaModalidadeFrete neste backup. Não foi identificada porta de geração/aprovação de orçamento nesse serviço. A ausência no backup não comprova ausência na instalação atual.
- Não foi localizada, nas fontes relevantes examinadas, regra customizada que gere FIN/VEN por limite de margem ou consumo de crédito. As ocorrências de limite de percentual em precificacao.calculaMargem são ajustes de valor calculado; as ocorrências de bloqueio em portas Nimbi são de integração de preços. Não tratá-las como critérios de aprovação do pedido.
- Não foi identificado cadastro de usuários/grupos/alçadas que autorize a aprovação local FIN/VEN. PedBlo recebido indica bloqueio de origem externa; não constitui autorização para aprovação nem revela como o sistema externo calculou a alçada.
- A revisão complementa a decisão de Julio: customizar os bloqueios do orçamento usando os comportamentos comprovados, mantendo controles nativos na futura integração. Permanecem necessários os critérios/configurações nativos de FIN/VEN e de geração CPR aplicáveis à tela, domínios e permissões; não exigir código-fonte do motor nativo.

### Conhecimento de tabelas complementado

- USU_TWEBCPED: armazenamento intermediário de pedidos externos; USU_SEQREG relaciona a carga aos itens de USU_TWEBCIPD. Foram observados USU_PEDWEB (identificação externa), USU_PEDBLO, USU_CODEMP, USU_CODFIL, USU_CODCLI, USU_NUMPED e USU_STATUS, além dos textos e datas/horas de registro. Essas referências não confirmam a chave física completa nem unicidade do identificador externo.
- USU_TWEBCIPD: itens da carga externa consultados/excluídos por USU_SEQREG nos serviços Linx/Sabro; não substituir a futura fila USU_T119INT por essas tabelas legadas.
- E085HCL.VLRLIM: limite cadastral retornado por contratoCliente, filtrado por CODEMP/CODFIL/CODCLI; não equivale a saldo disponível confirmado.
- E120OBS: geração PCP/211 nas integrações externas e resolução FIN/motivo zero no fluxo de transferência. E120PED.USU_RESEST recebe o indicador aPedBlo em Linx/Sabro/WMW; esse reaproveitamento legado não define a reserva do orçamento.
- E420OBS aparece em pedidoVendas.alteraPedido, apesar de o cursor se chamar CurE120OBS. Esse nome de cursor não comprova acesso à E120OBS nesse trecho; não usar a ocorrência como evidência de geração de bloqueio de venda. Sem novo mapeamento de orçamento derivado desse uso.

Somente revisão estática e documentação. Nenhum serviço, função de bloqueio, SQL ou integração foi executado; nenhuma regra executável foi modificada e nenhum teste foi gerado.

## Regra 190 / VEN-120CNFEC01 — 11/12/2026

Fonte recebida de Julio: `base_conhecimento/regra_190.lsp`. O cabeçalho identifica VEN-120CNFEC01 e descreve execução antes do fechamento, depois das consistências nativas. O corpo só entra com VSESTADO=FECHANDO e VSORIGEM=PED. Esta é a fonte de geração de bloqueios que não estava nas interfaces/webservices: agora há critérios concretos para adaptar ao orçamento. A análise não comprova a versão instalada nem que esta seja a única regra nativa envolvida.

### Matriz de geração observada

| Área / motivo | Condição no código | Referência na regra |
| --- | --- | --- |
| CPR / 212 | Transação 90130 ou tipo AT | Linhas 251–254 |
| CPR / 212 e FIN / 214 | Transação 90117: confirmação do cliente e espera de pagamento AF, com pedido de origem no texto | Linhas 257–264 |
| CPR / 212 | Transação preenchida, fora da lista de exceções e aObsCom ainda vazia | Linhas 267–272 |
| VEN / 208 | Transação BRINDE, 90114 ou 90113; salta o bloco financeiro posterior, mas continua a margem e a rota | Linhas 275–278 |
| FIN / 207 | Condição 015 ou E066FPG.USU_PEDBLQ=S, se não saiu pela dispensa de tipo de pagamento anterior; salta demais avaliações financeiras do cliente | Linhas 344–355 |
| FIN / 204 | E085CLI.CODMOT em 300, 302, 303, 304, 305 ou 306, dentro da condição financeira descrita abaixo | Linhas 361–398 |
| FIN / 205 | DatSis-DATCAD <= 7, dentro da mesma condição financeira | Linhas 400–404 |
| FIN / 206 | Tipo O/AT: getLimitCompra(nCodCli) menos nVlrLiq <= 0, dentro da mesma condição financeira; variável a esclarecer | Linhas 406–428 |
| FIN / 206 | Marketplace (CODCRP=M), com título AB/AS e atraso >= 5 dias; salta avaliações financeiras restantes | Linhas 438–470 |
| FIN / 206 | Valor líquido atual maior que limite menos títulos abertos menos pedidos abertos | Linhas 509–514 e 696–837 |
| FIN / 206 | Atraso > 1 dia para CODCRP=R ou, sem cliente contrato, CODCRP diferente de R/D; caso não saia, avaliação final com atraso > 29 dias | Linhas 516–546 e 642–692 |
| VEN / 201 | E090REP.USU_MARMIN > 0; produto com USU_MCCMIN > 0 e margem do item USU_PERMAR < USU_MCCMIN | Linhas 556–592 |
| VEN / 203 | Margem do cabeçalho USU_MARABS < E090REP.USU_MARMIN | Linhas 596–599 |

Os significados dos motivos acima são observados nas condições/mensagens, não descrições oficiais de cadastro. FIN/206 é compartilhado por crédito e atraso: não deduplicar somente por área/motivo e perder causas distintas. Para VEN/201, guardar também USU_SEQIPD no orçamento, pois o mesmo produto pode aparecer em várias linhas.

### Ordem e dispensas que alteram o resultado

- A confirmação CPR genérica exclui 90117, 90113, 90152, 9012T, 90114, 90190, 9011D, 9010F, 9011E, 9011F, 9010H e 90128, além de vazio/espaço. Só ocorre se aObsCom estiver vazia. Os testes específicos anteriores são independentes: AT com 90117 pode solicitar CPR duas vezes. Não transportar duplicidade para o novo ciclo.
- Cliente financeiro é USU_CLICON positivo quando lido para tipo diferente de N/T; caso contrário, VSCodCli. E085CLI/E085HCL fornecem os atributos desse cliente. Sem linha retornada, o bloco financeiro do cliente não executa no legado; não tratar ausência de cadastro como aprovação válida no novo fluxo.
- TIPFPG em 1/6/7/8 com USU_PEDBLQ diferente de S sai de todo o bloco financeiro do cliente antes de testar condição 015. Portanto, 015 não prevalece sobre essa dispensa na ordem atual. FIN/214 já gerado antes não é removido por esse salto.
- Se não dispensado e condição 015 ou USU_PEDBLQ=S, gera 207 e sai do restante do bloco financeiro. Não gera também crédito/atraso nesse caminho.
- O conjunto de motivos cadastrais, cliente novo e getLimitCompra só executa com VSCODFPG diferente de 6, TIPFPG fora de 1/6/7/8/30/31 e transação diferente de 90122. Essa condição não envolve o bloco posterior de crédito/atraso. Não confundir essa dispensa parcial com as aprovações posteriores de utils.liberaPedido.
- Para crédito e atraso geral, CODCRP=D/M ou ausência de grupo econômico implica cliente individual; demais casos usam CODGRE. O comentário de crédito diz que considera sempre o grupo, mas o código mantém as exceções D/M. Preservar o que foi observado e decidir conscientemente qualquer mudança.
- Depois de gerar as pendências locais, aplicar separadamente as aprovações automáticas já levantadas em fechaPedido_v2 e utils.liberaPedido. A regra 190 fornece geração; os serviços fornecem resolução/dispensas posteriores. Não trocar o motivo original sem histórico.

### Crédito e atraso: fórmulas e abrangência reais

F_BLOQUEIO_LIMITE_CRED compara VSVlrLiq > (nLimCre - nTitAbe - nPedAbe). Igualdade não bloqueia nessa função. Títulos: soma VLRABE positivo, SITTIT fora de CA/LQ, E002TPT.VENCAC=S e RECSOM diferente de C. Pedidos: soma E120IPD.VLRLIQ com cabeçalho/item em situações 1/2. Limite individual: MAX(E085HCL.VLRLIM); grupo: MAX(E069HGR.VLRLIM). As consultas dessa função não restringem empresa/filial. Não assumir abrangência local nem alterá-la silenciosamente na adaptação.

A exclusão do pedido atual usa apenas NUMPED diferente de VSNumero. Isso também exclui pedidos de mesmo número em outras empresas/filiais. No orçamento, jamais usar NumOrc nessa comparação: se houver pedido vinculado a excluir, usar sua chave real completa e definir a política de consumo de crédito por outros orçamentos elegíveis, evitando contagem dupla após integração.

F_BLOQUEIO_ATRASO considera empresa atual, todas as filiais, títulos AB/AS, E002TPT.RECSOM diferente de C e atraso em dias inteiros estritamente maior que o parâmetro. Parâmetro 1 significa 2 ou mais dias inteiros; 29 significa 30 ou mais, embora a mensagem final diga mais de 30. O teste especial Marketplace usa >=5, não filtra empresa/filial nem E002TPT. Sem título com >=5, o fluxo continua e pode atingir a condição geral >1 se não houver cliente contrato. Portanto, não afirmar que Marketplace sempre tem tolerância exclusiva de cinco dias; esse é um ponto de decisão antes de portar.

### Pontos de adaptação que permanecem

1. **getLimitCompra:** definição completa recebida e salva em base_conhecimento/getLimitCompra.sql; ver complemento abaixo. Continua pendente a subtração de nVlrLiq na regra 190, sem atribuição localizada nessa fonte, enquanto o cálculo geral usa VSVlrLiq. Não presumir que sejam a mesma variável. VSCODFPG também é usado sem declaração explícita no arquivo; conferir fornecimento pelo identificador e mapear expressamente a forma do orçamento.
2. **Margem por item:** USU_MCCMAX é lido, mas nunca comparado; USU_T075ESC aparece apenas no comentário. O código compara USU_PERMAR com E075PRO.USU_MCCMIN, sem cálculo de markup. VEN/203 não está dentro do teste USU_MARMIN>0: margem negativa pode bloquear mesmo com mínimo zero. A adaptação deve partir desses fatos, sem criar limite máximo não executado hoje.
3. **Domínios e autorização:** confirmar como preencher SITOBS/APRRPR/TIPOBS/TIPINF nas novas linhas e quem pode decidir cada área. O S final de GeraObsBloPed não deve ser interpretado como aprovação já concedida sem conferir o contrato da função e os domínios.
4. **Efeitos de pedido:** substituir o cálculo de margem de pedido pelo cálculo do orçamento com sucesso confirmado. Não chamar GeraObsBloPed nem neg.comerciais.monitoraPedido com NumOrc. O monitoramento do legado não é apenas um critério de aprovação local; seus efeitos devem permanecer separados.
5. **Validações impeditivas:** tipo de faturamento e tabela de preço obrigatórios conforme as listas de transações da fonte; falta de rota usa VSBLOITE=1 e GeraLog. Não transformar automaticamente erro cadastral em pendência aprovável. Rota vazia, com transportadora positiva, procura E008CEP para transportadoras 1/274 e E073TRA nos demais casos; não atribui a rota nesse trecho.

### Tabelas e campos identificados nesta regra

| Tabela | Mapeamento observado |
| --- | --- |
| E090REP | CODREP do cabeçalho; USU_MARMIN é o mínimo para margem geral e habilita a avaliação dos itens |
| E075PRO | CODEMP/CODPRO; USU_MCCMIN é comparado com margem do item; USU_MCCMAX somente lido |
| E066FPG | CODEMP/CODFPG; DESFPG, TIPFPG e USU_PEDBLQ controlam conferência/dispensa financeira |
| E085CLI | CODCLI; CODMOT, DATCAD, CODGRE, NOMCLI; CODRAM e USU_ULTPED são lidos, sem decidir os bloqueios mostrados |
| E085HCL | CODEMP/CODFIL/CODCLI na leitura do cliente; CODCRP seleciona tratamento financeiro e VLRLIM participa do limite. CODTRA/CODRED participam do CEP de destino |
| E069HGR | CODGRE e VLRLIM; MAX do limite do grupo sem filtro de empresa/filial na fonte |
| E301TCR | CODEMP/CODFIL/NUMTIT/CODTPT, CODCLI, VCTPRO, SITTIT e VLRABE nas consultas de atraso/crédito; chave física não inferida desta leitura |
| E002TPT | CODTPT ligado aos títulos; RECSOM e VENCAC filtram sua participação |
| E120PED / E120IPD | Dados atuais, margem e pedidos em aberto; manter leituras financeiras de pedidos reais, sem substituir NumPed por NumOrc |
| E085ENT / E073TRA / E008CEP | CEP por endereço/redespacho/cliente; E073RED é alias de E073TRA. E008CEP.CEPINI/CEPFIM/USU_CODROE e E073TRA.USU_CODROE validam rota |
| DUAL | Suporte à chamada getLimitCompra(nCodCli), cuja definição completa foi recebida em 11/12/2026 |
| USU_T075ESC | Somente citada no comentário, sem consulta ativa ou campos confirmados por esta regra |

cE062ROE é nome de cursor, não evidência de consulta à tabela E062ROE: seus comandos usam E008CEP/E073TRA.

Revisão estática e atualização documental. A regra 190 e as regras do orçamento foram preservadas. Nenhum teste gerado, chamada de serviço ou SQL executado; adaptação, compilação e homologação continuam por fazer.

## getLimitCompra — definição completa recebida em 11/12/2026

Fonte completa fornecida por Julio via ALL_SOURCE e salva em `base_conhecimento/getLimitCompra.sql`, substituindo o trecho truncado. Somente formatação e inclusão de CREATE OR REPLACE e terminador /; lógica preservada, sem execução no banco. A definição deixou de ser pendência; referências anteriores à sua ausência são históricas.

- Busca E085CLI.CODRAM/CODGRE por CODCLI. Ramo diferente de D com grupo positivo usa E069HGR; caso contrário usa E085HCL.
- Saldo inicial: COALESCE(VLRLIM + SALCRE - SALDUP - SALOUT, 0), sempre CODEMP=1/CODFIL=1, por grupo ou cliente. Os quatro campos estão confirmados nas consultas das duas tabelas; a composição cadastral dos saldos não foi demonstrada.
- Deduz SUM(E120PED.VLRLIQ) de pedidos da empresa 1, todas as filiais, SITPED 1/2. CODGRE=0 soma cliente; CODGRE>0 soma grupo independentemente do ramo. Assim, ramo D com grupo usa limite individual, mas desconta pedidos de todo o grupo.
- Não exclui pedido atual e não recebe empresa/filial/documento. Verificar composição dos saldos, pedido vinculado e consumo por outros orçamentos antes de adaptar, evitando dupla contagem. Não presumir o que SALDUP/SALOUT já incluem.
- COALESCE envolve a expressão inteira: um operando nulo leva o resultado da expressão a zero. FETCH de cadastro ausente não é tratado explicitamente; não há garantia de retorno não nulo em todos os caminhos.
- A função usa CODRAM; o cálculo geral da regra 190 usa CODCRP para escolher cliente/grupo. São critérios distintos no legado. A fonte completa não resolve nVlrLiq sem atribuição na regra 190. Não alterar essas diferenças silenciosamente ao adaptar.

Nenhuma regra executável do orçamento modificada ou teste gerado. Script de referência não executado no Oracle.

## Conferência com o escopo fornecido — 11/12/2026

Referência: `base_conhecimento/escopo.txt`. Comparação com as fontes locais atuais, TBS fornecido e registros de homologação; ausência de artefato local não comprova ausência na instalação. O escopo cita anexos com horas e levantamento anterior, mas eles não estão identificados neste texto: não concluir prazo, saldo de horas ou percentual de conclusão a partir dele.

| Entrega combinada | Evidência atual | Situação para fechamento do escopo |
| --- | --- | --- |
| Tabelas de cabeçalho, itens, observações, fila e carrinho, reaproveitando CBDS | Estruturas USU_T119OCT/OCI/OBS/INT/CAR já registradas no TBS; criação/inclusão local nas regras | Alinhado na estrutura. Não comprovada paridade campo a campo de todos os dados do pedido nem todos os fluxos de carrinho |
| Equiparação com pedido prevalecendo e fila automática | Diretriz documentada; sem implementação nova localizada entre as regras do orçamento | Pendente de implementação/comprovação e homologação; não substituir por equiparaItensPedido legado |
| Cotação local e validação transbike próprias | USU_TCOTFRE2 e fontes cotacaoOrcamento/validaTransbike/BuscaModalidadeFrete | Alinhado em código; sucesso de cotação confirmado somente nos cenários registrados |
| Configuração Lincros por tabela e tela | CotacaoOrcamento lê USU_TOKEN/USU_LINK de USU_TCONFFRE por USU_CODEMP | Leitura configurável já implementada; tela não localizada entre os artefatos fornecidos. Comentário/contrato antigo que diz receber token/URL do chamador está desatualizado |
| Configuração de exclusão de transportadoras, cabeçalho por empresa e tela | Nome USU_TEXCTRA consta no TBS; não há referência a ela no serviço local de cotação | Não comprovada integração da exclusão nem telas/cabeçalho. Confirmar esquema antes de criar tabelas adicionais; não confundir lista comercial 382/383/384/385/3 ainda fixa com configuração de exclusão |
| Webservice único de aprovação recebendo área válida | Matriz de geração e resolução levantada; ainda sem regra executável local | Previsto expressamente no escopo. Implementar serviço desde o início, sem uma porta por área; corrigida a proposta documental anterior |
| Critérios FIN G/N e situações/STATUS da view | View e regra 190 analisadas | Alinhado no levantamento. Preservar critérios e comportamento comercial; texto Liberado da view não equivale automaticamente a SITORC=4. Escopo escreve USU_TDETPED em um ponto, fonte recebida é USU_VDETPED |
| Webservices separados de pagamento e rota | Regras legadas localizadas em fechaPedido_v2/regra 190; sem fontes próprias do orçamento localizadas | Entregas pendentes. Não absorver somente em função de tela ou na porta de aprovação |
| Webservice de sugestão de transação do orçamento | Inicialização usa utils.sugereTransacao; inclusão possui função local | Resultado parcialmente reaproveitado, mas serviço próprio previsto ainda não comprovado |
| Serviço de margem do orçamento, taxas/quantidades atuais e atualização em tempo real | calculaMargem local e chamada após simulação; usuário confirmou atualização da tela | Serviço alinhado. Atualização demonstrada após simular; recálculo automático após toda edição não comprovado. Não declarar requisito de tempo real integralmente entregue |
| Webservice que simula e grava orçamento | SimularPedido.LSP é ação SGI que chama SimularPedidos_2 e persiste resultados | Funcionalidade implementada na tela, mas arquitetura ainda difere do escopo. Separar serviço de simulação/persistência da ação SGI |
| Telas de orçamento e venda rápida com paridade de layout/comportamento | Regras de tela e relatos de execução; SIT/SFR da base são referências de pedido | Implantação completa não verificável só pelos arquivos atuais; conferir telas instaladas, carrinho e atalhos. Preservar aprovação da venda rápida sem impor cotação de frete normal |
| Magento: levantamento com usuários, geração de orçamento, ID e pedidos sem orçamento | USU_IDMAGENTO conhecido e lido em regras comerciais; sem entrega completa da integração localizada | Campo existente não comprova migração. Permanecem integração e tratamento dos pedidos históricos |
| Testes | Confirmações pontuais de frete e atualização após simulação | Falta homologação integrada do escopo. Orientação atual de não gerar testes automatizados não elimina testes funcionais no Senior |

O uso de USU_T119APV já existente para histórico resumido é apoio à rastreabilidade; não exige módulo novo. Criar workflow genérico, novas tabelas de etapas ou regras de negócio diferentes das existentes seria ampliação desnecessária. Ajustes de abrangência de crédito, Marketplace e regras divergentes devem ser explicitados e aprovados como decisões comerciais antes de mudar comportamento.

Prioridade para retomar: manter o serviço único de aprovação por área, com validadores próprios de pagamento e rota conforme escopo; planejar a extração da simulação para serviço; fechar configurações/telas de frete, sugestão de transação, fila/equiparação, Magento e paridade das telas. Não tratar análise concluída como código entregue ou homologado. Revisão documental somente, sem alterações nas regras executáveis.
