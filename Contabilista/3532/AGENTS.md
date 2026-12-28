# Repository Guidelines

## Acompanhamento do chamado 3532

28/12/2026. Item 5.5 reaberto. webservices.orcamento.simularPedidoOrcamento.lsp recebe CodEmp, CodFil e NumOrc numéricos. A ação tela-acao-simularPedidoWS.lsp salva antes da chamada síncrona e atualiza OCT e OCI quando statusRetorno for 1 (sucesso) ou 2 (simulação gravada com falha na margem). Zero indica falha antes da confirmação. mensagemRetorno é alfa. Preservado SimularPedido.LSP. Conferência estática local. Homologar visibilidade dos dados entre transações, acesso por empresa e filial, chamadas internas SimularPedidos_2 e calculaMargemOrcamento, retorno de erros e tempo de abertura.

Venda rápida, 23/12/2026. Julio relatou "Informe a moeda de reajuste do pedido". SimularPedido.LSP valida a moeda do preço no cabeçalho antes do envio. Quando vazios, omite CODMCP e dados de cotação no cabeçalho e item, CODFCR e sua data no cabeçalho e CODMOE com sua cotação no item. Não copiar CODMOE para CODMCP. Hipótese de envio vazio ainda pendente de confirmação na instalação.

23/12/2026. Julio relatou erro ao enviar qtdVen zero. Na montagem da entrada de SimularPedido.LSP, controlar opcionais por valor a cada linha. QtdPed vem de USU_QTDORC. Só atribuir qtdVen e preVen quando positivos. Preservar os zeros explícitos do frete do cabeçalho e do desconto. Com percentual, omitir vlrDsc. CodStr continua sendo enviado mesmo vazio. A contagem de campos é de mapeamentos possíveis. Homologar duas linhas consecutivas, a primeira com qtdVen positiva e a segunda vazia, conferindo a requisição real.

23/12/2026. Conferidas as máscaras e colunas de base_conhecimento/sapiens.tbs para OCT (284), OCI (249), PAR (47) e OBS (20). Detalhes em testes/antes-simulacao-231226/mapa.md. USU_CODSTR U[3], USU_SITIPD A[1]. O TBS documenta o esquema local, sem confirmar o contrato de SimularPedidos_2.

23/12/2026. Ampliação restrita a SimularPedido.LSP. Referência anterior, mapa por coluna e consulta de leitura em testes/antes-simulacao-231226. O mapa substitui a contagem anterior. A ação envia os 96 campos diretos do cabeçalho e 88 do produto mapeados, inclusive valores vazios, mais os dois personalizados. Envia as 7 entradas das parcelas especiais e 8 das observações. Revalida dados antes de persistir. Sugestões novas completam lacunas, sem trocar o vínculo, a situação local, a auditoria ou as parcelas manuais. A cópia de código é anterior à ampliação e não contém linhas de produção. Validação estática e SQL adaptado em SQLite. Confirmar nomes e tipos no contrato instalado SimularPedidos_2, pois a referência pública está na versão 4. Homologar principalmente intermediador, documentos, datas vazias, seqCvp, cmpKit, codFpg da parcela, listas, desconto e frete repetindo a simulação. USU_VLRPLI permanece fora do mapeamento.

23/12/2026. Revisão em retorno-simulacao.md. Removidos cVlrPli e a gravação sem atribuição de USU_VLRPLI no cabeçalho. Preservar o valor existente. A documentação pública não confirma os campos da porta SimularPedidos_2 instalada.

23/12/2026. SimularPedido.LSP lê retornoItemProduto.codStr em iCodStr por sequência e preenche USU_T119OCI.USU_CODSTR somente se vazio e com retorno preenchido. Para homologar com item sem código, comparar itensOriginais[nPosItemSim].aItemCodStr e iCodStr após LimpaEspacos, depois conferir a gravação e o envio em produto.codStr. A sugestão na instalação ainda não foi confirmada.

23/12/2026. ExcluirItens aceita cópia com pedido em edição, desbloqueada e sem fila. A exclusão local invalida total e margem. Para linha real com saldo integral, grava no mesmo commit o evento EXCIPD|orcamento|pedido|sequencia|tamanho:produto|derivacao| em USU_T119APV.USU_OBSAPV (100), com sequência por empresa, filial e orçamento sob trava do cabeçalho. O número da cópia no texto impede que histórico herdado autorize exclusões. A inclusão direta, rápida e por carrinho/bipe usa o maior sequencial entre cópia e pedido. gerarPedidosOrcamento3 envia produto.opeExe E com seqIpd somente em alteração, com evento correspondente, ausência na cópia e saldo integral. O total esperado após gravar considera só os itens atuais. Nunca excluir diretamente de E120IPD. Validar na SGI e Oracle a troca do último item por outro, a exclusão coletiva seguida de inclusão, o bloqueio após liberar, a baixa parcial e o retorno da porta GravarPedidos_18. Testes das consultas em SQLite com dados fictícios não homologam a integração.

23/12/2026. USU_T119OCI.USU_SITIPD acompanha USU_T119OCT.USU_SITORC por empresa, filial e orçamento. Inclusão e cópia usam 1, liberação v3 usa 4, integração v3 concluída usa 5 e cancelamento usa 6. ER mantém 4. Na SGI substituir ExcluirItens da USU_T119OCI por tela-acao-excluirItens.lsp e usar USU_SITIPD = '1' na habilitação após sincronizar os dados existentes. A ação trava o cabeçalho e verifica a fila inclusive para excluir todos. Conferir sincronizar-situacao-itens.sql por empresa e filial antes de aplicar. Pendente homologar na SGI, incluindo tela desatualizada, rollback da liberação, exclusão coletiva e cálculos de margem que testam USU_SITIPD nulo.

2.8 em 22/12/2026. Julio confirmou o fechamento do carrinho sem erro e a inclusão dos itens no orçamento. A regra tests/diagnostico-finalizar-sgi.lsp apenas exibe a chave e não substitui a ação definitiva.

4.5 em 22/12/2026. Iniciar orçamento normal com transportadora padrão de frete fixo grava USU_TCOTFRE2 na transação do cabeçalho, inclusive com valor zero. A cotação usa prazo inicial zero e data do sistema como nas retiradas. Homologar na SGI.

Implementação do item 2.7 confirmada por Julio em 22/12/2026. O evento de pagamento pertence ao cabeçalho da tela principal, em arquivo separado da invalidação do catálogo. Homologação não informada.

Cliente Contrato 2.7 em 22/12/2026. Em iniciaOrcamento.LSP e no AntesAlterar de evento-tabela-usu_t119oct-cliente-contrato.lsp, copiar CODCPG e CODFPG da E085HCL por empresa, filial e contrato A/AT/O. Preservar o pagamento se faltar cadastro ou se o contrato for removido. Não recriar parcelas especiais. Em liberarOrcamento3 e gerarPedidosOrcamento3 validar USU_TNEGCOM ativa por empresa e cliente positivo, sem filial conforme o legado. Homologar na SGI.

Diversos 2.3 em 21/12/2026. Cópia ORCAMENTO_PEDIDO_DIVERSOS.sit na pasta do chamado preparada a partir da exportação em base_conhecimento. CalculaDesconto usa tela-acao-calculaDesconto.lsp com nVlrDesc. Edição de USU_VLRDPR quando USU_SITORC = '1' AND (nCheckDesc=0 OR nVlrDesc=0). Evento da tabela em evento-tabela-usu_t119oct-diversos.lsp permite cópia com pedido em edição, desbloqueada e sem fila. Homologar importação, compilação e transação da SGI antes de publicar.

Usar [pendencias.md](pendencias.md) como checklist vigente. A cada atualização de escopo ou homologação, atualizar nesse arquivo os itens, o resumo, a data e o histórico. Preservar a numeração original e manter abertos os itens não mencionados. Registrar aqui as decisões técnicas.

Status visual na SGI em evento-tabela-usu_t119oct-status.lsp. Preservar o evento de endereço e a situação normal do banco. Limpar CALC_STATUSINT (fil_statusInt) a cada DepoisSelecionar. Apenas na situação 4, exibir “Erro na integração” se existir ER em USU_T119INT para empresa, filial e orçamento. Homologado por Julio em 21/12/2026.

Tratamento de ER definido por Julio em 21/12/2026. Preservar o original bloqueado e a fila com o erro. Para corrigir pedido vinculado, usar duplicarOrcamentoComPedido e liberar a cópia como alteração. Sem USU_NUMPED positivo essa ação não se aplica. O botão Cancelar Orçamento usa tela-acao-cancelarOrcamento.lsp em consulta, após confirmação na SGI, para situação 4 e última integração ER. Altera somente USU_SITORC para 6. Não cancela o pedido do item 6.5. Homologado por Julio em 21/12/2026.

## Bipe rápido — 21/12/2026, chamado 3532

- Abrir com a grade vazia, sem gerar catálogo ou executar a ação G. Cada leitura acrescenta uma unidade ou a quantidade da embalagem, agrupando por produto na sessão. Consultar somente o produto lido e gravar a faixa correspondente em USU_T119CAR. Somente Finalizar transfere as leituras para USU_T119OCI.

- ORCAMENTO_PEDIDO_RAPIDA abre ORCAMENTO_PEDIDO_BIP por tela-acao-abrirBipRapido.lsp. Capturar a chave antes de salvar. Usar a interface legada adaptada recebida em 21/12, com USU_T119OCT como mestre. Conferir se os valores logados de empresa e filial coincidem com a chave recebida.
- Substituir o evento inicial inteiro por tela-acao-inicializarBipRapido.lsp, que inclui nCodEmpLogado e nCodFilLogado. Compartilhar aHashSession alfa 32 entre ações. Ler a chave diretamente do mestre, mantido fixo. Não usar salvaParamCarrinho.
- Vincular USU_T119CAR a USU_T119OCT por empresa, filial e orçamento. Grade somente leitura com USU_PROSEL = 'T' e USU_HASH da sessão, sem filtrar por USU_FILTER. Mostrar produto, descrição, quantidade e preço.
- Criar filCodBar alfa 20 em USU_T119OCT. Associar tela-acao-adicionarBipRapido.lsp somente ao sair do campo. O leitor deve avançar o foco após a leitura. A quantidade da faixa considera também o saldo aberto do produto no orçamento.
- acFinalizar usa tela-acao-finalizarBipRapido.lsp e geraCarrinho F. Ao fechar, usar tela-acao-cancelarBipRapido.lsp antes de descarregar o mestre. Simular novamente após inclusão.
- Em 21/12/2026 Julio confirmou a abertura, a leitura, o agrupamento de repetidos, a quantidade por embalagem e a finalização. Pendente o cancelamento.

## Ordem de compra — 18/12/2026, chamado 3532

USU_PEDCLI é opcional. Com o cabeçalho vazio ou igual a zero, replicarPedCli não altera os itens e não exibe erro.

Julio confirmou USU_PEDCLI no cabeçalho e nos itens do orçamento. A ação SGI replicarPedCli substitui a ordem de todos os itens sem verificar duplicidade e preserva USU_SEQPCL. Inclusão manual, carrinho, simulação e gerador V3 usam USU_PEDCLI para pedCli. O gerador anterior permanece intacto.

## Margem percentual dos itens resolvida — 18/12/2026, chamado 3532

Julio adicionou a margem percentual à grade de itens do orçamento e confirmou a resolução dessa pendência. A atualização em tempo real da margem total do orçamento continua a confirmar separadamente.

## Aprovação por área resolvida — 18/12/2026, chamado 3532

Julio confirmou o encerramento da pendência de aprovação nesta etapa. A ação SGI AbriAprovacaoArea abre a F120LIM sem parâmetros para pesquisa manual do pedido e aprovação por área no ERP. Nos testes de Julio na SGI e no webservice, a tela abriu sem preencher os filtros. O botão não altera a fila nem executa aprovações automaticamente.

## Gerador de pedidos 3 — 18/12/2026, chamado 3532

Julio confirmou que testou o webservice gerarPedidosOrcamento3 com sucesso. Não detalhou os cenários executados. A reabilitação com opeExe = "A" e sitPed = 9 já foi homologada e substitui a orientação antiga de usar R.

- Preservar orçamento, fila e pedido nessa ordem. A versão 3 usa GravarPedidos_18 e valida USU_TFPGCPGTRA antes da reabilitação ou do envio. A ação tela-acao-liberarOrcamento3.lsp grava VENDA_RAPIDA apenas com isVendaRapida = 1. A venda normal usa SGI e mantém a confirmação manual do cliente.
- PR confirma o fechamento. Conferir USU_OBSPRC e USU_REQREC separadamente para VEN, FIN, CPR e reserva. Não reenfileirar um pedido fechado para corrigir uma falha comercial. As versões 2 e 3 consomem a mesma fila e não devem executar simultaneamente.
- A confirmar em homologação, se ainda não cobertos pelo teste informado, os dois tipos de venda, liberações por transação, reserva, recusas e falhas posteriores ao fechamento. A cópia local de view_vdetped.sql termina com WHERE 1 = 0. Conferir a visão instalada se faltar retorno comercial.

## Testes confirmados por Julio em 18/12/2026, chamado 3532

Julio confirmou a execução dos testes das cinco funcionalidades abaixo. Esta atualização substitui as indicações anteriores de teste pendente para esses itens.

- Carrinho de produtos.
- Exclusão de itens do orçamento.
- Bloqueio de edição conforme a situação do orçamento.
- Invalidação da simulação após alterações.
- Cotação de frete.

## Gerador de pedidos — 17/12/2026, chamado 3532

- Diretriz vigente de Julio para a fila. Processar NP, inclusive ao retornar de ER com histórico preenchido. Ignorar ER e PR. USU_USUPRC, USU_DATPRC, USU_HORPRC, USU_REQENV, USU_REQREC e USU_OBSPRC não determinam elegibilidade. O estado 4/S do orçamento é validado, com erro explícito se incompatível. O vínculo do cabeçalho determina inclusão (zero) ou alteração (positivo). Uma referência positiva conflitante na fila exige conferência. Não converter alteração em criação. A duplicação para revisão substituiu o requisito de equiparação.
- Fonte webservices.orcamento.gerarPedidosOrcamento.lsp. Preservados os parâmetros de saída de gerarPedidosOrcamento2. Validar proposta e reler NP sob trava por solicitação. Para alterar, reler E120PED pela empresa, filial, pedido e cliente. Em 1/2 validar quantidades contra QTDPED menos QTDABE e solicitar R em GravarPedidos_13. Verificar chave retornada e SITPED 9 antes de enviar A. Em 9 dispensar R, mantendo a conferência das quantidades. Outras situações e recusas vão para ER sem enviar o pedido no lote. O Senior decide as demais restrições comerciais e fiscais. Fechar individualmente após conferir a gravação. PR exige fechamento confirmado, sem aprovar áreas.
- Nenhuma tabela adicional. A lista em memória evita enviar o mesmo orçamento ou pedido duas vezes no lote da empresa/filial. A segunda solicitação fica NP para a próxima passagem. A trava da fila termina antes das chamadas ao ERP. Evitar sobreposição do agendador e da execução manual, pois executores distintos podem ler o mesmo NP.
- Se houver interrupção após criar um pedido e antes de registrar seu vínculo, conferir o ERP e recuperar o vínculo antes de retomar. Se R funcionou e a alteração falhou, o pedido pode estar em 9. Conferir retornos incertos em ER antes de voltar para NP. IdeExt correlaciona o retorno do lote e não garante deduplicação no ERP.
- Revisão local, sem DDL, compilação ou integração real. Homologar a operação R e o contrato da versão instalada, situações 1/2/9, pedido cancelado, concorrência, retorno fora de ordem, falha após reabertura, retomada e fechamento.

## Carrinho de orçamento — 17/12/2026, chamado 3532

Parte da tela de orçamento do escopo vigente. Referências na base de conhecimento, ações acSalvaParam, Atualizar e Finalizar, evento AntesAlterar de I_E120PED_Carrinho.sit e regras geraCarrinho e wsAdicionaCarrinhoParcial. O arquivo adicionaCarrinhoParcial.lsp está vazio. Não cadastrar portas adicionais para a pesquisa ou inclusão parcial.

### Contrato e ligação no Senior

- Cadastrar uma porta com.senior.cwb.orcamento.geraCarrinho com a regra webservices.orcamento.geraCarrinho.lsp. Entradas numéricas CodEmp, CodFil e NumOrc, alfa Acao de um caractere e HashSession de 32 caracteres. Saídas statusRetorno numérica (1 sucesso, 0 erro) e mensagemRetorno alfa. G ou vazio gera o catálogo. F confirma o bipe com GUID obrigatório. C confirma o carrinho convencional por chave do orçamento e CodUsu. A porta interna deve executar com o mesmo usuário da SGI. Publicar o serviço antes da tela. A SGI usa ModoExecucao 1 e confere também ErroExecucao.
- Na tela principal, associar tela-acao-abrirCarrinho.lsp ao botão Carrinho. Salvar e conferir no banco cliente, situação em edição, desbloqueio e ausência de fila, inclusive na cópia com pedido. Somente esse botão chama G, sem hash, quando não há linhas ou USU_DATCAR não é de hoje. Abrir ORCAMENTO_PEDIDO_CARRINHO com a chave USU_CODEMP, USU_CODFIL e USU_NUMORC e foco em filDesPro. Atualizar cabeçalho e itens ao retornar.
- Na USU_T119OCT da tela principal, integrar evento-tabela-usu_t119oct-carrinho.lsp ao AntesAlterar. Disponibilizar USU_DATCAR na tabela da SGI. Alterar cliente, cliente de contrato ou tipo de faturamento invalida a data na própria gravação. Outros escritores desses campos devem igualmente invalidar a data. Alterações externas de preço no mesmo dia não invalidam automaticamente o catálogo. O serviço reconfere os preços antes da inclusão.
- Inicializar o hash vazio em tela-eventos-interface-carrinho.lsp. Executar tela-acao-salvaParamCarrinho.lsp após carregar a chave de abertura e nos botões Filial e Orçamento. Na primeira execução captura nParamCodEmp, nParamCodFil e nParamNumOrc. Nas demais restaura a chave, sem chamar serviço. Vincular USU_T119OCT e USU_T119CAR pela chave completa. A cada pesquisa gerar nova marca em aHashSession. Gravar K<usuario>: seguido da marca. O prefixo separa os usuários e o bipe. Janelas do mesmo usuário compartilham a seleção.
- Na grade, usar USU_FILTER = 1 e o campo auxiliar USU_T119OCT_Filter da ligação original. Em uma grade de selecionados, restringir USU_PROSEL = 'T' e USU_HASH ao prefixo do usuário. Liberar somente seleção, quantidade, ordem de compra e sequência para edição. Vincular evento-tabela-usu_t119car.lsp a AntesAlterar, dentro da transação SGI. A chave da linha inclui produto e QTDMAX. Não copiar o catálogo ou o hash ao duplicar o orçamento.
- Atualizar/Pesquisar usa tela-acao-atualizarCarrinho.lsp com filDesPro, filPreCon, filPrePro, filProEst e nFilUltimos. Pesquisa por código ou prefixo de descrição/código no cliente, contrato, promoção, estoque da matriz e compras nos últimos 90 dias. Sem critérios limpa a grade. A seleção sobrevive às pesquisas.
- Finalizar usa tela-acao-finalizarCarrinho.lsp. Salvar a grade antes da execução síncrona de C. Em erro manter a tela aberta. Ao retornar, atualizar USU_T119OCT e USU_T119OCI no formulário principal. Não vincular Cancelar nem AoCancelar. O X preserva marcações gravadas. Conferir seleções antigas antes da implantação. GUIDs antigos são indistinguíveis dos do bipe.
- Não acionar GravarPedidos ao pesquisar ou finalizar. Cada linha selecionada gera nova sequência em USU_T119OCI conforme a inclusão normal, sem sobrescrever por produto. A confirmação limpa somente as linhas processadas, invalida USU_VLRLIQ e USU_MARABS e exige nova simulação. Limite atual de 100 linhas. Erros revertem o lote inteiro.

### Dependências e homologação

- USU_VCONCLI fornece CODRAM e TPRCON. Para A/AT/O com cliente de contrato, priorizar a negociação ativa mais recente já iniciada em USU_TNEGTPR. USU_V081ITP fornece faixas e preços, VE081ITPQTDDMAX a faixa anterior, E081ITP o preço anterior à promoção. E075PPC fornece o código do produto no cliente, VE120PED a última compra, VE075BAR a embalagem. USU_VWPROEST é a grafia da porta original, com vínculo por CODPRO. Confirmar isolamento por empresa dessa visão e unicidade das linhas por produto/faixa no Senior.
- USU_T119OCT.USU_DATCAR é atualizado apenas na geração. E085CLI/E085HCL, E019SUB, E001TNS, E075PRO e E210EST seguem a lógica da inclusão manual. A confirmação confere tabela, preço e faixa pela quantidade aberta acumulada, depósito e saldo. Seleção divergente exige revisão pelo vendedor. Manter a lógica fiscal alinhada com AdicionarItemAoOrcamento.LSP ao alterar qualquer um dos dois fontes.
- Revisão estática. Faltam cadastro, compilação, vínculos e homologação no Senior. Conferir SYS_GUID, persistência dos parâmetros, FOR UPDATE na transação SGI, preços por faixa, cópia com pedido, rollback e concorrência. USU_FILTER é compartilhado nas linhas sem seleção, portanto duas pesquisas simultâneas no mesmo orçamento podem mudar a grade uma da outra. A chave não inclui sessão. Uma interrupção fora da saída normal pode deixar seleções pendentes, conferir antes de liberar linhas de outra sessão.

## Alteração por orçamento duplicado — 16/12/2026, chamado 3532

- Julio confirmou que o orçamento com pedido a alterar é uma cópia com nova chave. A simulação admite a cópia em edição, desbloqueada e sem fila. A liberação mantém uma solicitação por orçamento e copia USU_T119OCT.USU_NUMPED para USU_T119INT.USU_NUMPED.
- A porta gerarPedidosOrcamento relê NP sob trava, confere o vínculo e usa inclusão para zero e alteração para número positivo. Confere E120PED por CODEMP/CODFIL/NUMPED/CODCLI. Nunca converte erro de alteração em inclusão. qtdGerados continua contando apenas criações vinculadas.
- E120IPD por CODEMP/CODFIL/NUMPED/SEQIPD e E120PAR por CODEMP/CODFIL/NUMPED/SEQPAR correspondem às sequências preservadas em USU_T119OCI e USU_T119PAR. E120PAR.SEQPAR consta em tela-eventos-parcela-e120par.lsp. A montagem distingue alteração e inclusão de linhas. Ausência de item existente, divergência de produto/derivação e ausência de parcela existente no envio especial exigem conferência.
- Revisão estática, sem integração. Homologar GravarPedidos_13, inclusive edição de parcelas. Reabilitação, controle de alterações concorrentes do pedido, equiparação completa e adequação dos demais escritores da SGI continuam pendentes. PR indica o processamento da porta e não comprova equiparação ou aprovação.

## Direção vigente — geração de pedidos primeiro

Decisão de Julio em 11/12/2026: adiar a implementação das aprovações customizadas por área no orçamento e priorizar a geração do pedido. Nesta etapa, aprovar/liberar o orçamento significa autorizar seu envio para geração, não aprovar FIN, VEN, CPR ou PCP. Os controles de aprovação permanecem no pedido real, executados pelo fluxo nativo e pelas regras/serviços já existentes. O levantamento anterior fica como referência para eventual implementação posterior e não deve bloquear a geração por falta de um workflow local.

- Fluxo desta etapa: editar e simular orçamento → validar e liberar para integração → registrar solicitação em USU_T119INT → processo automático gerar o pedido → registrar vínculo real → executar/conferir fechamento e aprovações no pedido → equiparar conforme resultado, mantendo o pedido como majoritário. Não executar integração real durante o desenvolvimento.
- Usar a situação existente Liberado para integração (USU_SITORC="4") para a solicitação autorizada. Não exigir ciclo local "2"/"3" nem ausência de pendências locais FIN/VEN como pré-condição nesta primeira etapa. Não alterar os significados dos domínios nem tratar "5" (Integrado) como pedido comercial/financeiramente aprovado.
- Preservar os requisitos cadastrais já confirmados: transportadora, observação, E085CLI.INTNET/EMANFE/USU_EMANFE/USU_EMACON e validação da rota aplicável. Essas consistências não são uma aprovação por área e não foram dispensadas. Preservar venda rápida e suas diferenças de frete, sem inventar aprovação irrestrita do pedido.
- Prioridade de implementação: liberação simples e fila, geração inicial, vínculo, tratamento de falhas e equiparação. Processador agrupa empresa/filial, troca contexto e envia itens ordenados por produto e sequência. A referência da interface usa GravarPedidos_13; conferir contrato instalado antes de compilar. A simulação não cria pedido.
- Não chamar SID de aprovação, GeraObsBloPed ou fechaPedido_v2 passando NumOrc. Rotinas de pedido só recebem NumPed real. Prever fechamento do pedido para acionar o fluxo existente; criar pedido sem fechar não comprova que os bloqueios nativos foram avaliados. Não aprovar áreas genericamente para fazer a integração passar.
- Distinguir falha de criação, pedido criado com erro de fechamento e pedido criado com pendências de aprovação. Havendo número real confirmado, preservar o vínculo mesmo que uma etapa posterior falhe; nunca recriar automaticamente. Resposta incerta exige reconciliação antes de nova tentativa. Registrar mensagem técnica na fila, sem sobrescrever observação comercial.
- A tabela USU_T119OBS e o levantamento da regra 190/getLimitCompra ficam disponíveis para evolução futura. USU_T119APV pode registrar o evento resumido de liberação, sem gerar decisões fictícias por área. Domínios de processamento/conclusão da fila, correlação de itens e identificação idempotente da criação precisam ser conferidos para a implementação; PR foi confirmado por Julio em 14/12/2026 como processado; Julio dispensou situação em processamento; não inventar código de reconciliação.
- Esta decisão altera a prioridade registrada no escopo: aprovação por área no orçamento fica adiada por orientação explícita do usuário. Não descartar o escopo original nem marcar essa entrega como concluída. Registro e preparação do fluxo somente; geração/fila ainda não implementadas ou homologadas nesta atualização.

## Pedido como mandatário e alteração do orçamento — 14/12/2026

- Julio reafirmou que o pedido real é sempre o mandatário. Equiparação é obrigatória após criação e alteração; apenas gravar NUMPED ou conferir sequência/produto/quantidade não atende ao requisito.
- Com pedido vinculado, uma nova liberação deve alterar esse mesmo pedido, nunca criar outro. Comparar as alterações propostas no orçamento com os dados atuais do pedido, aplicar as operações permitidas pelo fluxo nativo e então reler o pedido para atualizar o orçamento com o resultado efetivo.
- Antes de editar um documento vinculado, reabilitar conforme o fluxo nativo e equiparar a base. Durante edição ou envio pendente, não sobrescrever silenciosamente a proposta local; divergência com alteração concorrente do pedido exige conferência antes do envio.
- Após a operação, o pedido prevalece para cabeçalho, itens, quantidades/saldos, valores, tributos e parcelas. Preservar chaves e histórico do orçamento, vínculo real e correlação dos itens. Exclusões/cancelamentos e itens faturados devem respeitar as regras nativas, sem DELETE direto em tabelas de pedido.
- Falhas posteriores à criação/alteração não desfazem por suposição o pedido real nem autorizam outra criação. Conferir o resultado efetivo e registrar a falha; não marcar a integração como concluída se a equiparação obrigatória falhar.
- Estado nesta atualização: diretriz registrada; o gerador atual ainda implementa somente criação inicial, vínculo e fechamento. Equiparação completa, alteração do pedido vinculado, reabilitação e nova liberação continuam pendentes. Nenhuma integração executada.

## Ação LiberarOrcamento — 11/12/2026, chamado 3532

Esta atualização sucede o registro acima: o enfileiramento foi preparado; processamento e geração do pedido continuam pendentes.

- Fonte: `tela-acao-liberarOrcamento.lsp`, botão LiberarOrcamento do cabeçalho. Executar fora de inclusão/alteração pendente, após salvar e simular. Lê dados persistidos e não chama InserirValoresSGI. A configuração dos estados da interface depende do SGI instalado.
- Primeira geração integral somente: situação alfa "1", desbloqueado, sem pedido e sem qualquer registro anterior em USU_T119INT, inclusive erro. Não implementa reenvio ou reabilitação. Exige de 1 a 100 itens, sem quantidade vendida/cancelada; 100 é a capacidade técnica atual da simulação.
- Confere cabeçalho, quantidade/preço e campos necessários dos itens, observação, transportadora e E085CLI.INTNET/EMANFE/USU_EMANFE/USU_EMACON sem espaços em branco. Total líquido positivo não prova simulação/margem atualizadas. Ainda não há marcador persistido dessa validade; alterações exigem nova simulação e o futuro processador deve revalidar antes de criar o pedido.
- Rota: preserva USU_CODROE preenchido; na ausência, transportadoras 1/274 usam CEP de redespacho/entrega via E085HCL.CODRED, E073TRA.CEPTRA, E085ENT.CEPENT, E085CLI.CEPENT/CEPCLI e E008CEP.CEPINI/CEPFIM/USU_CODROE. Demais usam E073TRA.USU_CODROE, inclusive 235, conforme regra 190. Não unificar silenciosamente com AjustaRotaEntrega, que inclui 235 no caminho de CEP da filial 1. Esta ação contém função local; o serviço separado de rota do escopo continua pendente.
- Trava o cabeçalho pela chave completa, relê situação/fila e trava itens existentes. Grava em transação única: USU_T119INT com SEQINT=1/SITINT=NP, USU_T119APV com histórico sem decisão por área e cabeçalho com SITORC="4"/ORCBLO="S" e rota. Falhas SQL tratadas desfazem a transação. Atualiza a tela após commit.
- Campos conferidos no TBS da fila: USU_ORIINT A[20] (valor escolhido: SGI), USU_IDEEXT A[20] (IDMAGENTO quando positivo), USU_SITINT U[2], USU_OBSPRC A[200], USU_REQENV/REQREC A[34999], chave, USU_NUMPED e datas/horas/usuários de geração e processamento. Grava NUMPED=0 e dados de geração; não simula processamento nem preenche requisição/retorno. ID externo não significa integração Magento implementada.
- `AdicionarItemAoOrcamento.LSP` obtém a mesma trava e confere estado, vínculo e ausência de fila antes de inserir. Cabeçalhos antigos sem situação "1" também são recusados; não corrigir estados em massa sem conferir histórico.
- Pré-condição de implantação: desabilitar edição, exclusão, cotação/aplicação de frete e demais alterações fora da situação "1" ou com ORCBLO="S"; cada escritor deve revalidar no banco sob a trava. O marcador sozinho não impede gravações de outras ações/telas. Demais escritores e vínculos SGI não foram todos adequados nesta entrega.
- Nenhuma chamada de criação/fechamento/aprovação de pedido. Processador, reconciliação e equiparação pendentes. Revisão estática e de formatação; sem novos testes ou execução no ERP. Compilar e homologar no Senior, incluindo clique repetido, concorrência e rollback.

## Project Structure & Module Organization

Parcelas (11/12/2026): Julio descartou a adaptação anterior e forneceu três regras atuais; preservadas como referência. Novas fontes: `tela-eventos-interface-orcamento-parcela.lsp` (somente inicialização das variáveis de pesquisa), `evento-tabela-usu_t119par.lsp` (edição com todas as funções locais), `evento-tabela-usu_t119oct-diversos.lsp` (rateio independente, com funções locais na própria regra de Diversos) e `tela-acao-confirmarParcelasOrcamento.lsp` (ajuste final com todas as funções locais). Eventos usam a transação da SGI; botão de confirmação usa transação própria fora de edição pendente. Homologar atomicidade/rollback dos eventos antes de implantar. Não chamar a antiga gravarPedido em DepoisSelecionar. Sem webservice novo. Rateio invalida líquido até simular; simulação inclui desconto em valor na cópia/conferência dos itens (18 campos) e preserva parcelas especiais. Liberação confere total das parcelas. Recalcular tributos continua responsabilidade da simulação, não do SQL local.

Cadastros compartilhados de parcelas: USU_TSACPRO por USU_CODEMP/USU_NROPRO valida SAC; USU_VE066FPG por CODEMP/CODFPG/CODUSU restringe formas. E301TCR fornece crédito por CODEMP/CODCLI, CODTPT=DEV, SITTIT=AB, VLRABE>0 e CODTNS<>90330; E120PAR/E120PED fornecem consumo real por CODFPG=11/SITPED=1. Somar as demais parcelas forma 11 do próprio orçamento; reserva entre outros orçamentos não definida. Sem escrita em pedidos. Compilação e homologação pendentes, sem testes novos.

This directory (`Contabilista/3532` within the parent Git repository) contains Senior LSP business rules for quotation workflows. Source files live directly in this directory:

- `iniciaOrcamento.LSP`: ação do botão InserirNovoOrcamento, com sequence e INSERT direto. As tentativas de inicialização por eventos permanecem apenas como histórico.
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
- Orientação mais recente de Julio (11/12/2026): numéricas dispensam declaração explícita e iniciam em zero por padrão, inclusive nas regras com ExecSQL/ExecSQLEx. Substitui a orientação anterior que exigia declaração nessas regras. Alfa e demais tipos continuam declarados.
- Não inicializar numerais com zero ou alfas com vazio apenas por padrão. Reinicializar quando houver reutilização entre iterações, consultas ou substituição de valores recebidos.
- Evitar auxiliares genéricos reutilizados para campos diferentes. Quando a conversão exigir auxiliar, usar um por valor, com nome correspondente (nVlrFre → aVlrFre, nVlrSeg → aVlrSeg), sem compartilhar aAux. Não confundir inicialização redundante com reset entre orçamentos/itens ou mudança efetiva de estado.
- Preferir consultas simples e funções locais sem parâmetros. Evitar variáveis auxiliares e listas desnecessárias. Na cotação, manter as listas existentes somente para interpretar os arrays JSON de transportadoras e movimentos; não copiar itens para listas.
- Usar dois espaços por nível de indentação, chaves alinhadas e blocos com chaves em Se/Senao/Enquanto. Separar consulta, cálculo, montagem, envio e persistência em funções quando melhorar a leitura.
- Quebrar instruções SQL que ultrapassem a coluna 81, colocando a barra de continuação `\` ao final de cada linha continuada dentro da string LSP. Aplicar a cursores, SQL_DefinirComando, ExecSQL e ExecSQLEx. Contar a indentação e a barra no limite de 81 colunas; preferir quebras entre campos, cláusulas ou condições, sem partir nomes ou parâmetros.
- Montar mensagens dinâmicas em variável alfa antes de chamar Mensagem; nunca concatenar dentro da função. Em webservices, comunicar resultados nos campos de retorno.
- Não gerar novos testes. Revisar o código e informar pendências de compilação e homologação no Senior.
- Montar SQLs sem apelidos, direto com o nome do campo, exemplo: SELECT CAMPO FROM TABELANATIVA, ou SELECT USU_CAMPOUSUARIO FROM USU_TABELAUSUARIO
- Na definição SQL_RETORna.. MANTER (CUROR,NOME DO CAMPO DO SELECT, nome da variavel no padrão LSP ja definido)
- Sem nomes longos ou nomes sem sentidos nas variaveis
- Cursor sempre deve ter o nome C_NOMETABELA
- Os selects não devem ter compexidade.
- Caso haja necessidade de ter apelido na tabela, sempre utilizar os 3 ultimos caracteres do nome da tabela
- nunca usar apelidos nos campos se não for necessário

## Testing Guidelines

No automated framework or coverage threshold is configured. Manually verify quotation creation, valid item insertion, missing inputs, insufficient stock, and affected transaction/warehouse branches. For simulation changes, compare persisted totals and installments with service results and exercise error rollback. Record inputs, expected outcomes, and actual results in the PR.

## Commit & Pull Request Guidelines

The available history contains only `fm`, so no established message convention is evident. Use descriptive imperative messages, for example `Corrige validacao de estoque do orcamento`. Keep commits focused. PRs should explain changed behavior, affected rules and tables, relevant issue links, and Senior validation results; include screenshots when screen behavior changes.

## Data Integrity

- Numeração de orçamento (10/12/2026, chamado 3532): o botão em `iniciaOrcamento.LSP` usa `USU_SEQ_T119OCT.NEXTVAL` em DUAL, ambas as opções SQL em 0. Sequence global entre empresas/filiais, limite 99999999; manter chave completa nas tabelas. `criar_sequence_orcamento.sql` prepara sua criação única acima do maior orçamento existente. Não recriar/resetar uma sequence existente. Rollback pode deixar lacunas. A ação grava por ExecSQLEx em transação própria e atualiza a tela após commit; não chama InserirValoresSGI nem depende de eventos. Script não executado pelo agente.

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

## Levantamento de aprovação — 10/12/2026, chamado 3532

**Atualização vigente de 11/12/2026:** recebida `base_conhecimento/regra_190.lsp`, IR VEN-120CNFEC01. A geração de CPR/212 e bloqueios FIN/VEN agora está documentada. As pendências históricas abaixo de localizar critérios foram parcialmente resolvidas; consultar a seção Regra 190 e a matriz em levantamento-aprovacao-orcamento.md. Permanecem getLimitCompra, pontos específicos de adaptação, domínios e permissões.

- Complemento recebido: `base_conhecimento/utils.ssf`, porta liberaPedido analisada estaticamente. Esta fonte deixou de ser pendência; consultar a seção correspondente de `levantamento-aprovacao-orcamento.md`. Atualização de 11/12/2026: indicadores de USU_VDETPED esclarecidos; geração de bloqueios será customizada para orçamento conforme decisão de Julio. Faltam critérios, domínios/motivos e permissões.
- liberaPedido: L fora de W impede VEN pendente; com SeqObs=0 procura E120OBS pendente CPR/CODMOT=212 mais recente e aprova via SID. W com sequência usa PCP e não verifica VEN nesse serviço. Não presumir que isso autoriza clientes do futuro serviço de orçamento a escolher livremente W.
- FIN fora de W: motivos positivos pendentes são reclassificados para 222. Motivo zero/SITOBS=G é aprovado automaticamente se CODFPG=6, TIPFPG em (1,6,7,8,30,31), TNSPRO=90122 ou USU_TIPFAT=O; fora dessas condições, motivo zero pendente também passa a 222. E066FPG fornece TIPFPG por CODEMP/CODFPG. Descrições cadastrais de 212/222 não confirmadas. Preservar motivo original no histórico na adaptação.
- Status=C fora de W reabilita pedido (SITPED=9); com W chama CancelarPedidosBloqueados. No orçamento, separar reabilitar e cancelar; não copiar essa ambiguidade. Confirmar cliente não equivale a resolver FIN nem liberar integração.
- E120PED: lê CODFPG/TNSPRO/USU_TIPFAT/CODROE/PEDBLO/SITPED no fluxo; E120IPD: busca SEQIPD com RESEST=N e solicita reserva por GravarPedidos_11. E120OBS: usa SEQOBS/SITOBS/AREOBS/APRRPR/CODMOT/OBSPED para decisão/reclassificação. Nenhuma dessas gravações de pedido deve receber NumOrc.
- Legado solicita ocorrência 106 por frete.registraOcorrencia em dois pontos, um condicionado a PEDBLO=N/SITPED=1 e outro sem essa condição; pode duplicar a solicitação. Reserva nativa e ocorrência ficam fora da aprovação local. Ausência de pendência pode retornar sucesso no legado; novo fluxo deve verificar decisão efetiva e autorização no servidor. Nenhuma regra executável foi modificada nesta análise.

- Requisitos confirmados por Julio para **Gerar Aprovação**, ampliados em 11/12/2026: transporte informado (USU_T119OCT.USU_CODTRA positivo), observação preenchida (USU_T119OCT.USU_OBSORC) e os quatro campos de E085CLI preenchidos: **INTNET, EMANFE, USU_EMANFE e USU_EMACON**. Consultar pelo cliente do orçamento (CODCLI). Textos nulos, vazios ou somente com espaços não atendem ao requisito. Interromper antes de gerar pendências e informar o campo ausente. Esta decisão substitui a confirmação anterior restrita a INTNET; USU_EMAENT não foi incluído na lista confirmada. Exigir transporte ao gerar aprovação não impede cotar frete sem transportadora selecionada. Registro documental; nenhuma validação executável adicionada nesta atualização.

- Proposta em `levantamento-aprovacao-orcamento.md`, baseada nas telas e no TBS de `base_conhecimento` e nas fontes embutidas em `pedidoVendas.ssf`. Sem implementação/homologação de aprovação neste levantamento.
- USU*T119OBS: confirmados no novo TBS USU_CODEMP/CODFIL/NUMORC/SEQOBS, TIPOBS, CODMOT, OBSPED, OBSUSU/OBSDAT/OBSHOR, SOLOBS, SOLUSU/SOLDAT/SOLHOR, SITOBS, AREOBS, APRRPR, SEQIPD, SEQISP e TIPINF (todos com prefixo USU*). Textos com máscaras A[250], área A[3]. Usar para pendências e decisões; confirmar domínios antes de escolher códigos de reprovação/encerramento.
- USU*T119APV: confirmados USU_CODEMP/CODFIL/NUMORC/SEQAPV, DATGER/HORGER/USUGER e OBSAPV (prefixo USU*); máscara do texto A[100]. Proposta: histórico resumido, sem duplicar as decisões detalhadas da OBS.
- Gerar Aprovação da tela antiga chama fechaPedido_v2, que fecha por GravarPedidos_11/fecPed=S e consulta USU_VDETPED. aprovaFinanceiro/aprovaVendas resolvem E120OBS (SITOBS=G, APRRPR=N, área FIN/VEN) via SID.PED.AnalisarObsBloArea. Não geram os critérios originais dos bloqueios.
- E001TNS.USU_LIBFIN/USU_LIBVEN controlam aprovações automáticas. Venda rápida aprova VEN e chama liberação do cliente; não dispensa necessariamente FIN. O botão Aprovar chama utils.liberaPedido com Origem=C e Status=L; não equivale a aprovar indistintamente todas as áreas.
- Dependências ainda necessárias: definição dos critérios da geração customizada de bloqueios, permissões/alçadas e domínios de decisão. utils.liberaPedido foi recebido e analisado; o SELECT de USU_VDETPED foi recebido em 11/12/2026 e seus indicadores foram esclarecidos, com ressalva sobre o filtro final e a versão instalada. Não inventar limite de margem/crédito.
- Cadastros consultados no fluxo: USU_VE066FPG (acesso a pagamento por CODEMP/CODFPG/CODUSU, USALOJ), USU_TFPGCPGTRA (combinações USU_CODEMP/CODFPG/CODCPG/CODTRA). E120OBS é observação/bloqueio do pedido, não gravar nela por NumOrc. E073RED, E008CEP e E000LOG aparecem na fonte de fechamento como dependências de rota/log; não migrar suas operações automaticamente para aprovação. E085CLI/E085ENT/E085HCL, E073TRA, E075PRO e E210EST continuam cadastros compartilhados.
- Proposta sem novas tabelas: OBS para pendência/solução, APV para histórico e SITORC para estado. Bloquear edição fora de edição e reavaliar após alterações; serializar decisões pelo cabeçalho com transação curta. Aprovação local não substitui validações nativas na integração futura.

## Complemento da aprovação — USU_VDETPED, 11/12/2026

- Fonte recebida: `base_conhecimento/view_vdetped.sql`, SELECT sem CREATE VIEW. Termina com WHERE 1 = 0, portanto não retorna registros se executado literalmente. Confirmar se o filtro pertence apenas à cópia fornecida e se as expressões correspondem à instalação. Fonte preservada, sem execução no banco.
- APRFIN/APRVEN/APRCPR/APRPCP retornam N quando existe E120OBS da respectiva área FIN/VEN/CPR/PCP com SITOBS=G e APRRPR=N, por CODEMP/CODFIL/NUMPED; retornam S na ausência. MAX(SEQOBS) é restrito à mesma área/situação/decisão, portanto uma aprovação mais recente não elimina outra pendência antiga. Não há filtro de motivo, tipo, item ou ciclo. S não distingue aprovação explícita, dispensa e avaliação nunca realizada.
- APRCPR considera todos os motivos CPR, enquanto liberaPedido com SeqObs=0 fora de W resolve CPR/212. Outra pendência CPR pode manter o indicador N. A definição dos quatro indicadores deixou de ser pendência; os critérios da geração customizada, domínios/motivos e permissões continuam necessários.
- STATUS externo prioriza, com SITPED=1: PCP=N/PEDBLO=S → Aguardando Apr. WebConta; CPR=N/VEN=N → Para Análise; CPR=N/VEN=S → Liberado; CPR=S/FIN=N → Análise Financeira; todas as quatro áreas S/PEDBLO=N → Aguardando Separação. Demais casos usam o texto interno. Liberado não equivale a aprovação integral nem a SITORC=4. Não usar o texto da view para liberar orçamento.
- E120PED PEDGER é alias da própria tabela, vinculado por CODEMP e USU_FILORI/USU_PEDORI à filial/pedido original; fornece SITPED/FILREM/PEDREM. PEDBLO e aprovações continuam do pedido original. Unicidade do vínculo não demonstrada pela fonte.
- USU_TOCORPED: ocorrências por USU_CODEMP/USU_CODFIL/USU_NUMPED; última por USU_DATOCO/USU_HOROCO/USU_SEQREG, exibindo USU_DESOCO. E120OBS fornece Fase para SITPED=9 pela última sequência TIPOBS=M/SITOBS=G/APRRPR=A, sem confirmar todo o domínio desses campos. Não migrar ocorrências nativas para NumOrc.
- USU_TPEDCTR: USU_NUMNFV consultado para tipo O por USU_EMPORI/USU_FILORI/USU_PEDORI. E140IPV: menor NUMNFV por CODEMP/FILPED/NUMPED. E090REP: NOMREP por CODREP. R910USU: NOMCOM por CODENT=E120PED.USUGER. E085CLI identifica cliente; E066FPG fornece DESFPG por CODEMP/CODFPG; E073TRA fornece NOMTRA por CODTRA. Mapeamentos observados no SQL fornecido, sem validação no banco nem comprovação de alçada.
- Detalhamento em `levantamento-aprovacao-orcamento.md`. Somente documentação atualizada; nenhuma regra executável modificada ou teste gerado.

## Geração customizada dos bloqueios — decisão de Julio, 11/12/2026

- Julio confirmou que o bloqueio é uma função nativa do pedido e que será necessário customizar esse processo para o orçamento. Não manter a localização de fontes geradoras de E120OBS como pré-requisito para prosseguir.
- Implementar geração local de pendências em USU_T119OBS, histórico resumido em USU_T119APV e estado em USU_T119OCT.USU_SITORC. Definir antes de cada implementação: condição de disparo, área, motivo, mensagem, abrangência por cabeçalho/item, dispensas e autorização de decisão. A decisão de customizar não confirma limites de margem/crédito/desconto nem obrigatoriedade universal de CPR/212.
- Transportadora, observação e E085CLI.INTNET permanecem requisitos já confirmados anteriores à geração. View e serviços legados são referência para consolidação/resolução. A integração futura continua sujeita aos bloqueios nativos do pedido real; aprovação local não os dispensa automaticamente.
- Atualização documental, sem implementação ou homologação de regras de aprovação.

## Revisão das interfaces para aprovação — 11/12/2026

- Orientação de Julio: consultar primeiro as interfaces atuais da base de conhecimento para identificar como o processo funciona. Não pedir que redefina regras já demonstradas nas fontes. Revisados SIT/SFR de Novo, VendaRapida, Consulta, Diversos, Parcelas, Ajuste, Carrinho e BipRapido; ações de geração/confirmação encontradas em I_E120PED_Novo.sit, compartilhada pelos formulários normal e venda rápida. Detalhes e linhas em levantamento-aprovacao-orcamento.md.
- acGerarAprovacao exige SITPED=9, verifica VLRFRE/VLRFRD ambos não zero e divergentes e chama FechaPedido. acFecharVendaRapida exige SITPED=9, define isVendaRapida=1 e chama FechaPedido diretamente. acAprovar exige SITPED=1, CPR=N, VEN=S e PCP diferente de N, sem condição FIN; chama confirmação do cliente, não aprovação geral.
- FechaPedido: observação obrigatória no legado se Magento=0 e venda rápida=0; CODTRA diferente de zero; fora da venda rápida verifica E085CLI.INTNET/EMANFE/USU_EMAENT/USU_EMACON/USU_EMANFE por CODCLI. Para o orçamento, a confirmação mais recente exige observação, transporte e INTNET/EMANFE/USU_EMANFE/USU_EMACON. Não importar automaticamente dispensas nem acrescentar USU_EMAENT à lista confirmada.
- USU_VE066FPG: acesso por CODEMP/CODFPG/CODUSU, com USALOJ=S adicional na venda rápida. E001TNS.USU_VALEST diferente de N (nulo tratado como S) seleciona itens para checagem de estoque; tipo D dispensa, T/filial 4 usa 104. Com falta de saldo, USU_RESEST diferente de S usa Mensagem(Retorna), S usa GeraLog. Validar semântica no Senior e preservar distinção aviso/impedimento. Estoque no fechamento é por linha; orçamento deve considerar repetições e sua política de reserva.
- fechaPedido_v2 tem os blocos de acesso a pagamento e estoque comentados, mas a interface os executa; ValidaFpgCpgTra permanece chamada no serviço. Fecha por GravarPedidos_11/fecPed=S e consulta indicadores depois. Venda rápida aprova VEN quando diferente de S e confirma cliente; FIN pode permanecer pendente. Com sucesso, USU_LIBVEN=S/APRVEN=N e USU_LIBFIN=S/APRFIN=N acionam aprovações automáticas.
- Não há evidência nessas ações de FIN/VEN obrigatórias para todo orçamento. USU_LIBFIN/USU_LIBVEN diferentes de S não criam bloqueio; apenas não acionam aprovação automática. Critérios de geração ausentes das interfaces devem ser levantados na configuração nativa vigente, sem exigir fonte do motor ou inventar limites. Somente análise/documentação; fontes executáveis preservadas.

## Backup de webservices e aprovação — 11/12/2026

- Recebido base_conhecimento/webservices_backup.ssf: índice com 27 serviços e 170 portas. Busca direcionada nas fontes embutidas e leitura dos caminhos relacionados à aprovação; não é auditoria integral nem comprovação de publicação no ERP. Detalhes em levantamento-aprovacao-orcamento.md.
- int.linx.novoPedido e int.sabro.novoPedido recebem PedBlo e armazenam/leem USU_TWEBCPED.USU_PEDBLO; portalsync.wmw.geraPedidoWMW recebe pedido.PedBlo. Com S, chamam FecharPedido e GeraObsBloPed com motivo 211/área PCP, textos de alçadas WebConta/WMW. As chamadas usam empresa fixa 1 e argumentos finais S/G; não inferir APRRPR pelo argumento S nem passar NumOrc à função nativa. A origem externa informa a necessidade de bloqueio, sem revelar o cálculo da alçada.
- int.linx.liberaPedido e int.sabro.liberaPedido, Status=L, procuram PCP/211 por empresa/filial/pedido e chamam utils.liberaPedido com Origem=W. Não filtram situação/decisão nem ordenam sequências. Novo processo deve selecionar pendência efetiva e conferir autorização. Motivo 211 tem significado funcional observado nos textos, sem descrição cadastral oficial confirmada.
- neg.comerciais.geraPedidos aprova FIN/CODMOT=0/SITOBS=G após fechamento do pedido de destino quando aTnsDes=9012T. Essa exceção pertence ao fluxo de transferência; não generalizar automaticamente para toda cotação. Não foi localizada geração customizada FIN/VEN por crédito/margem nem geração CPR/212 na busca; permanecem configurações/critérios nativos aplicáveis, domínios e permissões.
- USU_TWEBCPED: carga externa com USU_SEQREG, USU_PEDWEB, USU_PEDBLO, USU_CODEMP/CODFIL/CODCLI/NUMPED e USU_STATUS observados. USU_TWEBCIPD: itens consultados/excluídos por USU_SEQREG. Relação de carga observada, sem confirmação de chave física ou unicidade; não substituir USU_T119INT. E085HCL.VLRLIM é retornado por int.linx.contratoCliente com CODEMP/CODFIL/CODCLI; não comprova cálculo de crédito disponível. E120PED.USU_RESEST recebe aPedBlo nessas integrações; não copiar essa associação como política de reserva local.
- E420OBS aparece em pedidoVendas.alteraPedido sob cursor chamado CurE120OBS; não confundir o nome do cursor com a tabela nem interpretar como geração de bloqueio de venda. Nenhum novo mapeamento de orçamento confirmado por esse uso.
- Corpos de utils.liberaPedido e pedidoVendas.aprovaFinanceiro/aprovaVendas coincidem com as fontes individuais a partir da primeira declaração. fechaPedido_v2 confirma o fluxo anteriormente analisado. O serviço orcamento deste backup contém BuscaModalidadeFrete; não identificada porta de aprovação nesse serviço. Nenhuma regra executável alterada ou chamada real realizada; somente documentação.

## Regra 190 / VEN-120CNFEC01 — 11/12/2026

- Fonte fornecida por Julio: base_conhecimento/regra_190.lsp. Entra com VSESTADO=FECHANDO/VSORIGEM=PED; recalcula margem do pedido, valida cadastros, chama monitoraPedido e gera observações. Agora há fonte dos critérios de CPR/FIN/VEN; não continuar pedindo genericamente todos esses critérios como se estivessem ausentes. Matriz detalhada e ordem dos saltos em levantamento-aprovacao-orcamento.md. Nenhuma implementação/homologação de orçamento nesta análise.
- CPR/212: 90130 ou tipo AT; também 90117; caso geral quando aObsCom vazia e transação não vazia fora das exceções 90117/90113/90152/9012T/90114/90190/9011D/9010F/9011E/9011F/9010H/90128. Testes específicos independentes podem duplicar CPR em AT+90117. 90117 também gera FIN/214 para pagamento AF. BRINDE/90114/90113 geram VEN/208 e saltam a análise financeira posterior, mantendo margem/rota.
- Cliente financeiro: USU_CLICON positivo é lido para tipos diferentes de N/T; caso contrário usa o cliente do documento. TIPFPG 1/6/7/8 com USU_PEDBLQ diferente de S dispensa o bloco financeiro do cliente antes da condição 015. Sem essa saída, condição 015 ou USU_PEDBLQ=S gera FIN/207 e salta o restante; FIN/214 já gerado não é desfeito.
- FIN/204: CODMOT do cliente 300/302/303/304/305/306; FIN/205: DatSis-DATCAD<=7; FIN/206 de contrato O/AT por getLimitCompra. Esse conjunto depende de CODFPG diferente de 6, TIPFPG fora de 1/6/7/8/30/31 e transação diferente de 90122. A condição não abrange os testes de crédito/atraso posteriores.
- FIN/206 geral: VSVlrLiq > limite - títulos abertos - pedidos abertos. Cliente individual para CODCRP D/M ou sem CODGRE; demais por grupo. Limite MAX(E085HCL.VLRLIM) individual ou MAX(E069HGR.VLRLIM) do grupo. Títulos VLRABE>0, SITTIT fora CA/LQ, E002TPT.VENCAC=S/RECSOM diferente de C. Pedidos/itens em situações 1/2, soma E120IPD.VLRLIQ. Essas consultas não filtram empresa/filial e excluem somente NUMPED=VSNumero. Não usar NumOrc nessa exclusão; definir chave real do pedido vinculado, abrangência e consumo por orçamentos sem dupla contagem.
- FIN/206 atraso: Marketplace CODCRP=M usa >=5 dias, AB/AS, sem filtro de empresa/filial ou tipo do título; se não encontra, continua e pode cair no >1 dia para não contrato. Função geral filtra empresa atual, todas as filiais, AB/AS e RECSOM diferente de C; >1 dia para R ou sem contrato e CODCRP fora R/D; teste final >29 (30 ou mais dias inteiros), apesar da mensagem mais de 30. Confirmar diferenças antes de portar, sem corrigir silenciosamente.
- VEN/201 por item somente quando E090REP.USU_MARMIN>0, E075PRO.USU_MCCMIN>0 e E120IPD.USU_PERMAR abaixo do mínimo. USU_MCCMAX é lido mas não testado. USU_T075ESC só aparece no comentário, não em consulta. VEN/203 compara USU_MARABS < USU_MARMIN independentemente de mínimo positivo. Registrar sequência do item no orçamento; FIN/206 possui causas distintas, não deduplicar apenas por área/motivo.
- Novos campos/tabelas observados: E090REP.CODREP/USU_MARMIN; E075PRO.CODEMP/CODPRO/USU_MCCMIN/USU_MCCMAX; E066FPG.CODEMP/CODFPG/DESFPG/TIPFPG/USU_PEDBLQ; E085CLI.CODCLI/CODMOT/DATCAD/CODGRE/NOMCLI (CODRAM e USU_ULTPED lidos sem decidir esses bloqueios); E085HCL.CODCRP/VLRLIM por cliente/empresa/filial; E069HGR.CODGRE/VLRLIM; E301TCR.CODEMP/CODFIL/NUMTIT/CODTPT/CODCLI/VCTPRO/SITTIT/VLRABE; E002TPT.CODTPT/RECSOM/VENCAC. Não inferir chave física completa dos títulos pelo SELECT.
- E085ENT/E073TRA (E073RED é alias) fornecem CEP; E008CEP.CEPINI/CEPFIM/USU_CODROE ou E073TRA.USU_CODROE validam rota. Cursor cE062ROE não consulta E062ROE. Falta de rota usa VSBLOITE=1/GeraLog, não pendência por área. Tipo/tabela de preço ausentes também são erros impeditivos conforme listas de transações da fonte.
- Pendências específicas: fonte SQL getLimitCompra chamada em DUAL; nVlrLiq subtraído nesse trecho sem atribuição encontrada (diferente de VSVlrLiq); VSCODFPG usado sem declaração explícita, conferir variável do identificador e mapear do orçamento; abrangência financeira, Marketplace e contagem de documentos; domínios e autorização por área. Não interpretar argumento S de GeraObsBloPed como APRRPR. Substituir cálculo de margem por serviço do orçamento e persistir OBS local; não chamar GeraObsBloPed ou monitoraPedido com NumOrc. Aplicar separadamente as aprovações automáticas já levantadas em fechaPedido_v2/utils.liberaPedido, preservando motivos originais no histórico.

## getLimitCompra — fonte completa recebida em 11/12/2026

- Julio forneceu a definição completa via ALL_SOURCE, salva em base_conhecimento/getLimitCompra.sql. Substitui o registro parcial truncado. A fonte da função deixou de ser pendência; referências anteriores à sua ausência são históricas. DDL formatado, sem mudança de lógica ou execução no Oracle.
- E085CLI.CODRAM/CODGRE por CODCLI: ramo diferente de D e grupo positivo usa E069HGR, senão E085HCL. Ambas consultam CODEMP=1/CODFIL=1 e calculam COALESCE(VLRLIM+SALCRE-SALDUP-SALOUT,0), filtrando grupo/cliente. Novos campos confirmados na fonte: SALCRE/SALDUP/SALOUT nas duas tabelas, sem inferir composição cadastral dos saldos.
- Deduz SUM(E120PED.VLRLIQ), empresa 1, todas as filiais, SITPED 1/2. CODGRE=0 soma cliente; CODGRE>0 soma grupo, inclusive se ramo D fez escolher limite individual. Não exclui pedido atual. Função não recebe empresa/filial/documento e usa CODRAM, diferente de CODCRP no cálculo geral da regra 190.
- COALESCE é da expressão inteira; ausência de cadastro no FETCH não tem tratamento explícito. Ainda pendentes nVlrLiq sem atribuição na regra 190, abrangência cliente/grupo, composição de saldos/dupla contagem e política de crédito dos orçamentos. Fonte preservada; nenhuma regra de aprovação implementada nesta atualização.

## Conferência do escopo — 11/12/2026

### Evidência de erro de rota e requisitos cadastrais — 11/12/2026

- Julio confirmou os quatro e-mails obrigatórios em E085CLI: INTNET, EMANFE, USU_EMANFE e USU_EMACON, conforme requisito atualizado acima. São impedimentos de cadastro antes de gerar aprovação, não pendências que uma aprovação por área possa dispensar.
- Print fornecido da tela de pedidos, no contexto de Gerar Aprovação com transportadora 235, apresenta: **"Houve um erro ao Fechar o Pedido. Detalhes: Regra 190: A Transportadora 235 não possui código da Rota informado!!"**. Evidência do cenário do pedido legado, não de execução do orçamento customizado.
- A regra 190 valida rota quando VSCodTra>0 e VSCodRoe vazia. Para transportadoras 1/274 consulta E008CEP.USU_CODROE pela faixa de CEP; para as demais, inclusive 235, consulta E073TRA.USU_CODROE por CODTRA. Sem resultado, define VSBLOITE=1 e informa erro. O print confirma a falha relatada, sem consulta direta ao cadastro pelo agente.
- O serviço separado de validação de rota do orçamento deve tratar ausência da rota aplicável como impedimento antes de gerar pendências. Não gerar uma aprovação FIN/VEN para contornar cadastro sem rota. Reconciliar a diferença entre AjustaRotaEntrega (inclui 235 no tratamento por CEP da filial 1) e a regra 190 (235 no caminho de E073TRA), sem escolher um código de rota arbitrariamente.
- Somente registro documental; nenhuma correção de cadastro, alteração executável ou homologação realizada.

- Fonte de compromisso recebida: base_conhecimento/escopo.txt. Aprovação customizada está no escopo: webservice único recebe área existente/válida e concentra as decisões. Corrigida a proposta de serviço opcional futuro; ações SGI são chamadoras. Não criar serviço por área nem workflow genérico adicional.
- Escopo exige serviços separados de validação USU_TFPGCPGTRA, rota com E008CEP.USU_CODROE, sugestão de transação do orçamento e simulação/persistência via SimularPedidos. Fontes atuais: simulação está em ação SGI; sugestão usa utils.sugereTransacao e função local. Essas entregas de serviço ainda precisam implementação/comprovação. Não interpretar ausência local como prova de ausência na instalação.
- USU_TCONFFRE: código atual de cotacaoOrcamento consulta USU_TOKEN/USU_LINK por USU_CODEMP; leitura já configurável, comentários/contrato antigos de token e URL recebidos do chamador ficaram desatualizados. Nome USU_TEXCTRA consta no TBS, mas campos/chave não confirmados nesta leitura e serviço local não a consulta. Telas de configuração/cabeçalho de exclusão não localizadas. Não criar outra tabela antes de conferir CBDS nem confundir opções comerciais fixas com filtro de exclusão.
- Aprovação, fila/equiparação com pedido prevalecendo, migração Magento (inclusive históricos), paridade de carrinho/telas e homologação completa continuam entregas pendentes de implementação/comprovação. Fonte atual de iniciaOrcamento já inclui USU_SITORC via nSitOrc=1; registro antigo de ausência do campo foi superado. Conferir domínio alfa no Senior.
- Margem atual atualiza após simulação; não comprovado recálculo automático após toda edição para o requisito tempo real. Venda rápida deve seguir à aprovação sem exigir o cálculo de frete do fluxo normal. Testes funcionais previstos no escopo continuam necessários; não gerar testes automatizados conforme orientação vigente. Anexos de horas citados no escopo não identificados no texto recebido, sem conclusão de prazo/percentual.
- Matriz de escopo/evidências em levantamento-aprovacao-orcamento.md. Apenas documentação alinhada nesta revisão, fontes executáveis preservadas.

## Histórico da atualização da simulação

Validação do usuário em 10/12/2026: Julio confirmou "Deu boa" após mover
encerrarProgresso para antes de AtualizarTabela em SimularPedido.LSP.
Manter a ordem: calcular margem, fechar a barra e atualizar cabeçalho/itens.
Essa confirmação se refere ao cenário relatado de atualização da tela após
simulação; não equivale à homologação de todos os cenários da regra.

Na ação SimularPedido, salvar a edição com InserirValoresSGI após validar a
chave e antes das consultas, da barra e da transação. Após o serviço de margem,
encerrarProgresso deve preceder AtualizarTabela do cabeçalho e dos itens.
Em 10/12/2026, Julio relatou margem visível somente ao reabrir o orçamento e
botão Alterar ainda habilitado. A fonte atualizava as tabelas antes de fechar
a barra; a ordem foi revista, mas a causa e o resultado ainda dependem de
homologação no Senior. Não salvar novamente dados antigos da interface após
o cálculo para tentar corrigir a exibição. AtualizarTabela recarrega os dados
e descarta edições não salvas; não funciona com o depurador como tela ativa.
Referência: https://documentacao.senior.com.br/tecnologia/5.10.3/lsp/funcoes/sgi/atualizartabela.htm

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

Usar USU_QTDORC para quantidade orçada, USU_QTDABE para saldo, USU_QTDCAN para cancelamento e USU_QTDVEN conforme a semântica do orçamento. Mapear pedCli para USU_PEDCLI, seqPcl para USU_SEQPCL (alfa), obsPed para USU_OBSORC e cplIpd para USU_CPLIPC.

Campos de negócio devem possuir destino físico. Campos transitórios de digitação, LKP de outra tabela e cálculos de exibição podem ficar na interface. Para cada nova tabela ou campo, conferir primeiro o CBDS e a chave. Não criar cópias de cadastros apenas para exibir dados.

## Tela e inicialização

1. Navegação: filial → cliente → orçamento. Decisão vigente: iniciar pelo botão com `iniciaOrcamento.LSP`, somente com número zero. Não vincular inicialização a Passar pela seção chave, eventos da tabela ou saídas dos campos.
2. Exigir empresa, filial e cliente. O operador informa o cliente para iniciar. Usar `nCodRepLogado` quando positivo, senão representante **1**. O vínculo vem de E099USU por empresa e CodUsu. A ausência de vendedor informado não bloqueia a criação. Exibir o vendedor via E090REP.
3. Padrões atuais: condição **001**, forma 1, venda N, cliente contrato 0, tipo e procedência do pedido 1, categoria 0, pagamento antecipado N, parcelas especiais N e aceite parcial S. Usar DatSis, HorSis e CodUsu para emissão e geração conforme o INSERT. Não reintroduzir a condição 000 dos exemplos antigos.
4. Buscar a moeda por E070EMP.CODPAI = E006PAI.CODPAI na empresa ativa, guardar em aCodMoe e gravar USU_CODMOE. Se ausente, informar o problema de cadastro. Verificar orçamentos antigos sem moeda antes de simular.
5. Venda normal: consultar USU_TNEGCLIAGR e USU_TNEGCOM por empresa, cliente agrupado e filial. Considerar cliente de contrato nos tipos A, AT e O. Obter E085HCL.CODTRA por empresa, filial e cliente. Para frete fixo consultar E073TRA.USU_FREFIX e USU_VLRFRE. Venda rápida inicia com transportadora 3, soma N, CIF/FOB F e fretes zerados.
6. Reutilizar `com.senior.cwb.utils.sugereTransacao` no cabeçalho com NumPed zero, empresa, filial, cliente e tipo de venda. Tratar ErroExecucao e transação vazia. A origem especial precisa do contexto de orçamento.
7. O botão obtém USU_SEQ_T119OCT.NEXTVAL após validar os dados e sugestões, grava o cabeçalho por INSERT e confirma a transação. Depois atribui o número na tela, atualiza USU_T119OCT, monta endereço e posiciona o foco. Não usar InserirValoresSGI após esse INSERT.
8. Montar o endereço ao criar e ao selecionar. `CodOpe = "DepoisSelecionar"` pertence à regra da **tabela USU_T119OCT**. Limpar aEnderecoEntrega ao trocar registro. Com sequência, usar E085ENT por cliente e sequência. Sem sequência, usar entrega da E085CLI se CepEnt positivo, senão endereço principal. Formatar logradouro, número, complemento, bairro, cidade, UF e CEP. Conferir também ao trocar o endereço.
9. Conferir os dois lados das ligações e o campo efetivamente retornado pela pesquisa. Exemplo: USU_CODCPG no orçamento e CODCPG na E028CPG, com empresa, situação ativa, USU_USACLIC e aplicação A/V conforme o cadastro. Revisar ligações antigas de vendedor e endereços. Erros de autorreferência e Field not found exigem conferir interface e ajuda de ligação.
10. Adequar campos, permissões, filtros, AtualizarTabela, múltipla inclusão, Diversos, Parcelas, Consulta, Ajuste, BipRapido e Carrinho para a chave de orçamento. Datas e horas de emissão e geração são locais. Nota, fase nativa e dados do pedido dependem do vínculo real, inclusive consultas a USU_VDETPED. Habilitar o espelho RVPE151.GER somente com **USU_NUMPED > 1**.

## Preço, itens e estoque

- Na saída de filCodPro sugerir quantidade 1 quando vazia, descrição, tabela e preço. Usar filQtdPed, filCodTpr, filPreUni e filUltPre. A quantidade digitada deve continuar visível ao pressionar Tab. Se reaparece com Shift+Tab, revisar máscara, exibição e eventos. A tela original recalcula a faixa ao incluir o item. Evitar recálculo obrigatório na saída da quantidade.
- Preço considera quantidade digitada e linhas já gravadas do produto conforme o fluxo. Consultar USU_VCONCLI, USU_TNEGTPR e USU_V081ITP. Priorizar contrato ativo aplicável e a menor QTDMAX que atenda a quantidade. Padrão G ou R segundo CODRAM, sufixo SC na filial 4 e PR nas demais. Tipo SC usa TRV. Preservar o último preço e o histórico comercial do cliente.
- Incluir localmente após validar orçamento, cliente, produto, tabela, preço e quantidade positivos. E075PRO por empresa e produto fornece UNIMED → USU_UNIMED e DESPRO → USU_CPLIPC. Ambos obrigatórios. Não presumir preenchimento retroativo. Preservar derivação em branco no fluxo atual.
- Na venda normal criar nova sequência por orçamento. Gravar quantidade inicial e aberta, preço unitário, último preço, tabela, depósito, transação e ordem de compra. Se USU_PEDCLI estiver preenchido e diferente de zero, converter a sequência para USU_SEQPCL. Ao replicar ordem de compra, atualizar os itens locais sem verificar duplicidade. Atualizar grid e voltar a filCodPro.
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
- **USU_T119INT.USU_SITINT** é alfa de duas posições. NP indica pendente e ER indica erro. PR foi confirmado por Julio em 14/12/2026 como processado, reafirmando ER para erro. Julio dispensou situação em processamento; RC não foi confirmado para reconciliação. A cópia do CBDS consultada não traz USU_SITINT no cabeçalho, apesar de aparecer em uma interface anterior.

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

- Na ação SGI `SimularPedido.LSP`, abrir a barra após validar/ler o cabeçalho. Mostrar preparação dos itens, espera pelo serviço, conferência do retorno, gravação da simulação e cálculo da margem. Reutilizar os argumentos do padrão da cotação: `IniciaBarraProgresso(3)`, primeira atualização com `"SIM", 3` e demais com `"SIM", 2`. São indicações de etapa, sem estimativa de percentual interno dos serviços. `encerrarProgresso()` usa `nBarra` para finalizar uma única vez, no sucesso e antes de todas as mensagens de erro tratadas após a abertura; desfazer a transação antes de fechar em falha de gravação. Exceções não tratadas do runtime continuam sem garantia de fechamento. Manter a barra na ação de tela, sem incluí-la no serviço de margem.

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

**Ordem obrigatória confirmada por Julio em 11/12/2026:** primeiro cursor da USU_T119INT com GROUP BY USU_CODEMP, USU_CODFIL; dentro dele, selecionar os orçamentos daquela empresa/filial; dentro do cursor de orçamentos, selecionar os itens e popular GravarPedidos com ORDER BY USU_CODPRO ASC, USU_SEQIPD ASC. Não montar uma lista global de itens nem inverter esses níveis. A sequência desempata produtos repetidos, sem agrupá-los.

Fonte preparada: `webservices.orcamento.gerarPedidosOrcamento.lsp`, porta proposta `com.senior.cwb.orcamento.gerarPedidosOrcamento`. CGRU → CORC → CITE implementam essa ordem. Processa somente fila NP de orçamento liberado (4), bloqueado para edição e sem pedido; não percorre orçamentos em edição. Troca contexto por grupo e restaura o original nas saídas tratadas. Uma chamada síncrona de GravarPedidos_13 por orçamento, com cabeçalho, produtos ordenados e parcelas especiais em sequência. Limpa as listas entre chamadas por LinhaAtual/ExcluirLinha.

Contrato corrigido em 14/12/2026: Julio esclareceu que PR significa processado, não em processamento; ER significa erro. A seleção continua exclusivamente NP. A regra fixa PR na conclusão com criação e fechamento confirmados e remove a entrada SitConcluido. Julio dispensou situação em processamento: removida também a entrada SitProcessando. Porta sem parâmetros de entrada. Não marcar PR ao reivindicar a solicitação. A fila permanece NP durante a execução; USU_USUPRC positivo, gravado sob trava com data/hora antes da chamada, identifica tentativa iniciada. Seleção e reivindicação exigem USU_USUPRC nulo/zero; outra tentativa do orçamento com usuário preenchido também impede geração. CodUsu deve ser positivo. Queda após reivindicar exige reconciliação, sem limpar automaticamente o usuário de processamento. Adequar o cadastro da porta ao compilar; sem execução de integração ou homologação nesta atualização. Saídas statusRetorno (1/0), mensagemRetorno alfa, qtdGerados/qtdErros/qtdIgnorados numéricas. qtdGerados conta vínculos reais gravados, inclusive quando houver erro posterior de fechamento; consultar também qtdErros.

Reivindica a fila sob trava do cabeçalho e da solicitação, confirma a transação antes do serviço e não reenvia estados diferentes de NP. Se houver outra tentativa não pendente no orçamento, não gera novamente. Retorno incerto ou queda após reivindicar exige reconciliação; nunca limpar automaticamente USU_USUPRC nem reabilitar a tentativa. USU_REQENV/REQREC guardam resumo técnico desta implementação, não envelope XML completo. Persistência de vínculo ocorre antes de tentar fechar; erro posterior mantém NUMPED no cabeçalho e na fila. Compara quantidade de itens, sequência, produto, derivação e quantidade com E120IPD antes de fechar; kits/renumeração divergentes exigem conciliação.

Fechamento separado por GravarPedidos_13/fecPed=S com número real; sucesso exige retorno válido e E120PED.SITPED em (1,2). Não resolve aprovações por área. Conclusão marca a fila com PR (processado) e cabeçalho 5; erro tratado marca ER, preservando pedido existente. Equiparação completa dos valores/saldos/memória, alteração, cancelamento e reprocessamento não implementados nesta porta. Não confundir geração integrada com aprovação de todas as áreas ou equiparação concluída.

Revisão estática realizada, sem testes novos, publicação ou execução de integração. Compilar e homologar no Senior: contrato instalado, duas empresas/filiais, listas limpas, itens repetidos, parcelas, executores concorrentes, falha de gravação e falha após criação. TrocaEmpresaFilial é para execução em serviço, sem telas ativas ([referência Senior](https://documentacao.senior.com.br/gestaoempresarialerp/5.10.4/regra_funcoes/trocaempresafilial/)); listas usam operações documentadas da [implementação de portas](https://documentacao.senior.com.br/tecnologia/5.10.3/editor-de-web-services/regraporta.htm).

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

## Inicialização em Passar pela seção chave (10/12/2026, chamado 3532)

**Abordagem reprovada na execução do usuário.** Os itens abaixo descrevem
a tentativa anterior, não uma orientação válida de implantação. Não vincular
essa fonte enquanto o fluxo da chave não for revisto.

- A SGI retornou: "Não é possível atribuir valor para campo da chave quando um registro estiver sendo incluído ou alterado." A atribuição relevante é `USU_T119OCT_USU_NUMORC = nProxOrc`, na função iniciaOrcamento. O número da sequence já foi obtido antes dessa atribuição; falhas podem deixar lacunas, sem justificar reiniciar a sequence.
- A documentação de [InserirValoresSGI](https://documentacao.senior.com.br/tecnologia/5.10.3/lsp/funcoes/sgi/inserirvaloressgi.htm) restringe seu uso quando a regra troca valores da seção chave e orienta usar o botão Inserir manualmente nesse caso. Apenas mover a atribuição para antes da chamada não resolve o bloqueio do campo.
- Não presumir que AntesInserir, saída do campo ou Passar pela seção chave permitem trocar uma chave já bloqueada. Confirmar a configuração de geração da chave na interface antes de propor outro evento. A criação automática por zero + Enter permanece pendente; o cabeçalho da fonte registra a reprovação. Código executável preservado para revisão, sem nova tentativa não validada.

### Histórico da tentativa substituída pela restrição acima

- Orientação mais recente de Julio: usar o evento **Passar pela seção chave**. Zero + Enter apenas habilitava o botão Inserir; a abordagem pela saída do campo e a dependência de AntesInserir/DepoisInserir foram substituídas. O comportamento relatado da instalação prevalece sobre as hipóteses anteriores.
- Vincular `tela-acao-iniciarOrcamentoSecaoChave.lsp` somente a esse evento. Número zero valida empresa, filial e cliente, prepara moeda, vendedor, frete e transação, obtém USU_SEQ_T119OCT.NEXTVAL e atribui os campos da interface. Em seguida chama InserirValoresSGI, monta o endereço e posiciona em USU_TIPFAT. Número positivo não executa gravação nem consome sequence; a consulta permanece com a SGI. Número negativo informa erro.
- A inicialização completa está nessa regra e não depende de chamar outra ação por nome. A função local iniciaOrcamento apenas prepara o registro e atribui o número. O INSERT e a transação são controlados pela SGI, sem ExecSQL manual ou commit/rollback próprio. Todos os campos atribuídos precisam estar presentes e vinculados na interface.
- O número é atribuído antes de InserirValoresSGI: uma nova passagem com número positivo não dispara nova inclusão. Se a gravação falhar depois dessa atribuição, corrigir a causa e tentar novamente pelo botão Inserir, preservando o número reservado; não zerar automaticamente.
- `evento-tabela-usu_t119oct.lsp` contém apenas a montagem de endereço em DepoisSelecionar. A regra da seção chave monta endereço ao iniciar, sem depender de DepoisInserir. Preservar outros tratamentos existentes ao integrar o arquivo na interface.
- `tela-acao-confirmarClienteOrcamento.lsp`, `tela-acao-confirmarNumeroOrcamento.lsp` e `iniciaOrcamento.LSP` permanecem como referências anteriores, sem vínculo para iniciar no fluxo atual. Retirar as chamadas anteriores dos campos e do botão antigo para evitar execução duplicada.
- Nomenclatura de eventos de tabela definida por Julio: evento-tabela-nomeTabela.lsp, com nome da tabela em minúsculas. Para USU_T119OCT, usar evento-tabela-usu_t119oct.lsp. Ações da tela seguem tela-acao-NomeDaAcao.lsp.
- Revisão local sem novos testes. Ainda dependem de homologação no Senior: vínculo e ordem do evento Passar pela seção chave, estado de inclusão ao chamar InserirValoresSGI, manutenção do número gerado e seleção normal de orçamento existente. Não considerar o fluxo homologado apenas pela revisão do código.

## Retorno ao botão de iniciar orçamento (10/12/2026, chamado 3532)

- Decisão mais recente de Julio substitui a tentativa por eventos: usar somente o botão. Fonte vigente: `iniciaOrcamento.LSP`, ação InserirNovoOrcamento. Não vincular a inicialização às saídas de cliente/número, seção chave, AntesInserir ou DepoisInserir.
- Preservadas as sugestões de moeda, vendedor, negociação, frete e transação da versão anterior do botão. Número zero cria; número positivo não grava nem consome sequence. Substituída a busca ordenada do maior número e suas tentativas por uma leitura de NEXTVAL.
- Gravação única por ExecSQLEx, commit no sucesso e rollback no erro. Removido InserirValoresSGI após o INSERT para não solicitar outra gravação pela SGI. Após sucesso, aplicar número e AtualizarTabela, montar endereço e dar foco em TIPFAT.
- A atribuição do número na interface foi preservada do fluxo anterior do botão; sua execução fora do contexto de inclusão dos eventos precisa ser homologada no Senior. Esta adaptação não demonstra que uma chave bloqueada possa ser alterada. Não executar em evento de inclusão/alteração.
- Fontes das tentativas por eventos preservadas apenas como histórico. Sem novos testes e sem execução no ERP; revisão local de código e formatação.
- ultimas alterações relatam que utilizar o parametro opeExe como A e mudar a situação do pedido, faz o pedido reabilitar. Testado e homologado.
