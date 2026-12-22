# Chamado 3532 · Roteiro de homologação de erros

[Voltar às pendências](pendencias.md) · Item **9.2** · 21/12/2026

**120 cenários manuais** nos fluxos de orçamento normal, venda rápida e integração V3. Inclui controles de regressão para distinguir uma recusa correta de uma falha. Magento ficou fora desta rodada conforme o checklist. O roteiro não registra execuções.

## Por onde começar

1. **Chave e filial** — CH-01 a CH-03. Anote empresa, filial e orçamento antes de abrir cada tela auxiliar.
2. **Perda de dados** — BP-06, DS-04, DS-06 e SM-09. Confira valores antes e depois de atualizar a tela.
3. **Pedido duplicado ou incorreto** — LB-10, IN-08, IN-12, IN-13, IN-15 e AL-09. Use ambiente isolado para provocar falhas.
4. **Cancelamento e reserva** — AL-10 a AL-12, PC-05 e PC-06. Compare o pedido real com o estado da fila.

| Bloco | Casos | Quantidade |
|---|---|---:|
| [Chaves e abertura](#ch) | CH-01 a CH-10 | 10 |
| [Produtos, estoque e carrinho](#it) | IT-01 a IT-15 | 15 |
| [Bipe Rápido](#bp) | BP-01 a BP-08 | 8 |
| [Descontos e parcelas](#ds) | DS-01 a DS-13 | 13 |
| [Simulação e margem](#sm) | SM-01 a SM-12 | 12 |
| [Frete, Lincros e Transbike](#fr) | FR-01 a FR-14 | 14 |
| [Liberação e fila](#lb) | LB-01 a LB-11 | 11 |
| [Processamento da fila e falhas do gerador V3](#in) | IN-01 a IN-18 | 18 |
| [Alteração, tratamento de erro e cancelamento](#al) | AL-01 a AL-12 | 12 |
| [Aprovações e reserva após fechamento](#pc) | PC-01 a PC-07 | 7 |

## Preparação

Use uma base de homologação sem comunicação com produção. Registre versão da SGI, usuário, data, empresa, filial, orçamento e, quando houver, sequência de integração e número do pedido. Use uma cópia independente por variante. Varie uma condição por vez, mantendo os demais cadastros válidos.

| Perfil | Ponto de partida |
|---|---|
| Normal | Tela normal em edição, cliente com quatro e-mails, representante, moeda, transação, condição, forma, transportadora, rota e observação válidos. |
| Rápida | Orçamento rápido salvo, com empresa e filial conferidas. Use códigos de barras de quantidade conhecida. |
| Simulado | Orçamento em edição com dois produtos disponíveis e simulação válida. Anote líquido, bruto, descontos e parcelas. |
| Vinculado | Pedido exclusivo de homologação confirmado no ERP. Para alterar, use Duplicar com pedido e trabalhe na nova chave. |
| Duas sessões | A e B são sessões independentes. Mantenha a chave visível nas duas e registre a ordem das ações. |
| Dados preparados | Use cadastros ou cópias de homologação que já apresentem a condição. Quando a tela impedir a preparação, registre o bloqueio. Não force a gravação para passar pela validação. |
| Técnico | Requer suporte e respostas controladas em ambiente isolado. Use simulador da porta ou ambiente de falhas de teste. Sem recurso adequado, registre como bloqueado. Não provoque falhas em produção. |

**Processar** significa executar o gerador V3 uma vez sobre a fila isolada de homologação. Ele percorre os registros NP de todas as empresas e filiais disponíveis. Antes de executar, confirme que não há solicitações alheias ao teste nem outra execução agendada.

## Como avaliar e encerrar cada caso

- Marque a caixa somente após conferir o resultado de todas as variantes. Se o botão já estiver desabilitado, registre a proteção de tela separadamente da validação do serviço.
- Registre o primeiro ponto de falha, a mensagem exata e a evidência antes/depois. Uma mensagem correta com gravação parcial reprova o caso. Não copie tokens ou dados pessoais para o relatório.
- **Restaurar** — descarte alterações ainda abertas, feche sessões auxiliares, restaure o cadastro exclusivo alterado e remova a simulação de falha. Use outro orçamento no próximo caso. Para dados já gravados, restaure a cópia isolada com o responsável pela homologação. Não apague histórico nem edite a fila à mão.
- **Retorno incerto** — suspenda novas tentativas no ambiente de teste, confira o ERP e o histórico da chamada antes de retomar. Nunca conclua que o pedido não existe apenas porque o número local está vazio.
- **ER com vínculo confirmado** — preserve o original, duplique com pedido, corrija a cópia, simule e libere. Sem número confirmado, a duplicação com vínculo fica indisponível. Cancelar Orçamento altera apenas o orçamento.

### Conferência dos estados

| Ponto | O que observar |
|---|---|
| Antes da liberação | USU_T119OCT em 1, desbloqueado. Uma liberação recusada não cria nova linha na USU_T119INT. |
| Liberado | Situação 4, bloqueio S e fila NP. Uma solicitação NP pode já ter sido enviada se houve interrupção. |
| Erro registrado antes de fechar | Geralmente 4 e ER. Conferir USU_OBSPRC, USU_REQREC e o número nas duas tabelas. Uma falha de persistência pode impedir o registro de ER. |
| Fechamento confirmado | Situação 5 e PR. Verificar separadamente aprovações e reserva, inclusive mensagens posteriores. |
| Cancelamento local | Situação 6. Nenhum cancelamento automático do pedido vinculado. |

### Consultas de apoio

Somente leitura. Preencha os três parâmetros com a chave da cópia em teste. Reexecute após cada etapa relevante.

```sql
SELECT USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SITORC, USU_ORCBLO,
       USU_NUMPED, USU_VLRLIQ, USU_VLRDPR
  FROM USU_T119OCT
 WHERE USU_CODEMP = :empresa AND USU_CODFIL = :filial AND USU_NUMORC = :orcamento;

SELECT USU_SEQIPD, USU_CODPRO, USU_QTDORC, USU_QTDABE, USU_PREUNI,
       USU_PERDSC, USU_VLRDSC, USU_VLRBRU, USU_VLRLIQ
  FROM USU_T119OCI
 WHERE USU_CODEMP = :empresa AND USU_CODFIL = :filial AND USU_NUMORC = :orcamento
 ORDER BY USU_SEQIPD;

SELECT USU_SEQINT, USU_ORIINT, USU_SITINT, USU_NUMPED, USU_USUPRC,
       USU_DATPRC, USU_HORPRC, USU_OBSPRC
  FROM USU_T119INT
 WHERE USU_CODEMP = :empresa AND USU_CODFIL = :filial AND USU_NUMORC = :orcamento
 ORDER BY USU_SEQINT DESC;
```

Para o pedido, use o **número confirmado no ERP** em `:pedido`. Confira as parcelas em USU_T119PAR e E120PAR pelas respectivas chaves.

```sql
SELECT NUMPED, CODCLI, SITPED, VLRLIQ, VLRDPR
  FROM E120PED
 WHERE CODEMP = :empresa AND CODFIL = :filial AND NUMPED = :pedido;

SELECT SEQIPD, CODPRO, QTDPED, QTDABE, PREUNI, VLRDSC, VLRLIQ
  FROM E120IPD
 WHERE CODEMP = :empresa AND CODFIL = :filial AND NUMPED = :pedido
 ORDER BY SEQIPD;
```

## Registro de execução

Copie uma linha por tentativa. Use Aprovado, Reprovado ou Bloqueado. Se não houve execução, deixe a caixa vazia.

| ID e variante | Data e executor | Empresa / filial / orçamento | Fila / pedido | Resultado observado e evidência | Situação |
|---|---|---|---|---|---|
| | | | | | |

<a id="ch"></a>

## CH · Chaves e abertura

- [ ] **CH-01 · Chave da empresa na venda rápida** · Rápida

  1. Anote empresa e filial logadas antes de abrir a venda rápida.
  2. Inicie com cliente válido e anote o orçamento.
  3. Abra Diversos e Bipe, volte e confira o cabeçalho persistido.

  **Resultado esperado** — A mesma chave aparece em todas as consultas. Se a empresa ficar vazia, anote a primeira tela e o evento em que aconteceu.

- [ ] **CH-02 · Filial diferente da logada** · Normal

  1. Selecione outra filial autorizada e salve um orçamento.
  2. Abra Carrinho e Diversos.
  3. Volte e confira os itens pela chave original.

  **Resultado esperado** — A tela mantém a filial escolhida ou bloqueia explicitamente. Não carrega outro registro.

- [ ] **CH-03 · Número repetido entre empresas** · Dados preparados

  1. Separe dois orçamentos de mesmo número em empresas distintas e clientes diferentes.
  2. Abra cada um no contexto autorizado e simule apenas o primeiro.
  3. Consulte itens, parcelas e totais de ambos.

  **Resultado esperado** — Só o primeiro muda. Conferir também o ID de empresa enviado ao serviço.

- [ ] **CH-04 · Chave incompleta** · Dados preparados

  1. Use uma chamada de homologação com empresa zero.
  2. Repita com filial zero e depois com orçamento zero, um por vez.
  3. Execute a consulta de margem ou cotação.

  **Resultado esperado** — Cada chamada rejeita a chave sem gravar dados.

- [ ] **CH-05 · Registro inexistente** · Dados preparados

  1. Escolha número ausente na filial.
  2. Consulte a cotação com a chave inexistente.
  3. Confira a resposta e volte a um número válido.

  **Resultado esperado** — Falha identificável e nenhum orçamento criado pela consulta.

- [ ] **CH-06 · Cliente ausente** · Normal

  1. Abra um novo orçamento e deixe cliente vazio.
  2. Clique em Iniciar.
  3. Consulte a lista de orçamentos.

  **Resultado esperado** — Não criar cabeçalho sem cliente.

- [ ] **CH-07 · Moeda ausente** · Dados preparados

  1. Use empresa de teste com país sem moeda válida.
  2. Inicie orçamento com cliente válido.
  3. Confira retorno e cabeçalho.

  **Resultado esperado** — Início interrompido por moeda inválida.

- [ ] **CH-08 · Transação não determinada** · Dados preparados

  1. Use cenário de cliente e operação sem transação sugerida.
  2. Inicie orçamento.
  3. Confira o retorno da sugestão.

  **Resultado esperado** — Não prosseguir com transação inválida.

- [ ] **CH-09 · Sequência inválida** · Técnico

  1. Em cópia isolada substitua o retorno da sequência por 0 e depois 100000000.
  2. Acione Iniciar em cada execução.
  3. Consulte o cabeçalho.

  **Resultado esperado** — Rejeitar número fora do intervalo, sem alterar a sequência real.

- [ ] **CH-10 · Orçamento bloqueado** · Normal

  1. Abra orçamento liberado em consulta.
  2. Tente alterar cabeçalho, adicionar, excluir e replicar ordem.
  3. Reabra o documento.

  **Resultado esperado** — Dados inalterados. Repetir com integrado e cancelado.

[Voltar ao índice](#por-onde-começar)

<a id="it"></a>

## IT · Produtos, estoque e carrinho

- [ ] **IT-01 · Produto em branco** · Normal

  1. Abra orçamento em edição.
  2. Deixe o produto vazio e clique em Adicionar.
  3. Confira quantidade de linhas.

  **Resultado esperado** — Nenhuma inclusão. Na rápida sair do campo vazio não deve gerar item.

- [ ] **IT-02 · Quantidade ou preço inválido** · Normal

  1. Informe produto válido.
  2. Tente quantidade zero, negativa e depois preço zero separadamente na inclusão manual.
  3. Confira a grade após cada tentativa.

  **Resultado esperado** — Nenhuma linha com valor inválido. Na rápida, quantidade não positiva pode assumir o padrão 1.

- [ ] **IT-03 · Produto sem faixa de preço** · Rápida

  1. Escolha produto sem preço na tabela aplicável.
  2. Saia do campo produto.
  3. Repita com quantidade acima da maior faixa disponível.

  **Resultado esperado** — Mensagem de preço e ausência de inclusão indevida.

- [ ] **IT-04 · Unidade ou descrição ausente** · Dados preparados

  1. Separe dois produtos de teste, um sem unidade e outro sem descrição.
  2. Tente incluir cada produto.
  3. Confira o código indicado no erro.

  **Resultado esperado** — Bloquear os dois cadastros incompletos.

- [ ] **IT-05 · Depósito ou transação ausente** · Dados preparados

  1. Escolha operação sem depósito ou transação aplicável.
  2. Adicione o produto.
  3. Confira se surgiu sequência.

  **Resultado esperado** — Recusar inclusão sem os dois dados.

- [ ] **IT-06 · Sem vínculo de estoque** · Dados preparados

  1. Use produto sem ligação com o depósito sugerido e tipo diferente de D.
  2. Inclua uma unidade.
  3. Compare o depósito informado com o cadastro.

  **Resultado esperado** — Não gravar o item sem vínculo.

- [ ] **IT-07 · Saldo insuficiente** · Normal

  1. Use produto com 3 unidades disponíveis e tipo normal.
  2. Tente adicionar 4 unidades.
  3. Consulte o saldo e a grade.

  **Resultado esperado** — Avisar falta de saldo e não gravar quantidade indevida.

- [ ] **IT-08 · Saldo acumulado** · Rápida

  1. Com saldo 3, inclua 2 unidades.
  2. Tente mais 2 do mesmo produto.
  3. Reabra o orçamento.

  **Resultado esperado** — A segunda inclusão não deve elevar o total a 4.

- [ ] **IT-09 · Repetição com negociação** · Rápida

  1. Use uma linha com preço negociado ou desconto.
  2. Bipe ou digite o mesmo produto na inclusão rápida.
  3. Compare sequência, preço e desconto da linha original.

  **Resultado esperado** — A inclusão rápida não sobrescreve a negociação existente. Distinguir da grade temporária do Bipe.

- [ ] **IT-10 · Ordem de compra opcional** · Normal

  1. Deixe a ordem vazia e inclua produto.
  2. Informe uma ordem e replique nos itens.
  3. Altere e replique novamente.

  **Resultado esperado** — Campo vazio não impede inclusão. Última ordem nos itens, sem mudar a sequência do cliente.

- [ ] **IT-11 · Carrinho sem seleção** · Normal

  1. Abra o carrinho.
  2. Não marque nenhum produto e clique em Finalizar.
  3. Confira o orçamento.

  **Resultado esperado** — Informar ausência de seleção e não inserir itens.

- [ ] **IT-12 · Faixa já selecionada** · Dois usuários

  1. Abra o mesmo carrinho com usuários distintos A e B.
  2. Em A marque e salve uma faixa. Em B tente a mesma faixa.
  3. Confira a seleção de A.

  **Resultado esperado** — B não pode assumir ou finalizar a seleção de A. Ao reabrir com o mesmo usuário A, a seleção gravada continua disponível.

- [ ] **IT-13 · Preço alterado durante seleção** · Dados preparados

  1. Selecione uma faixa no carrinho.
  2. Em cadastro exclusivo de teste altere o preço vigente após a seleção.
  3. Finalize e consulte os itens.

  **Resultado esperado** — Recusar preço desatualizado, sem lote parcial. Restaurar o preço de teste.

- [ ] **IT-14 · Lote com uma linha inválida** · Dados preparados

  1. Selecione dois produtos disponíveis.
  2. Em homologação torne o segundo indisponível antes de finalizar.
  3. Finalize e consulte as duas sequências.

  **Resultado esperado** — O primeiro também não pode ser gravado se o segundo falhar.

- [ ] **IT-15 · Limite no carrinho** · Normal

  1. Prepare 99 itens gravados.
  2. Selecione dois produtos novos no carrinho.
  3. Finalize e conte as linhas.

  **Resultado esperado** — Recusar o lote que ultrapassa 100 e manter 99.

[Voltar ao índice](#por-onde-começar)

<a id="bp"></a>

## BP · Bipe Rápido

- [ ] **BP-01 · Abertura sem mestre** · Rápida

  1. Abra venda rápida sem iniciar orçamento.
  2. Tente abrir Bipe Rápido.
  3. Confira se surgiu algum registro.

  **Resultado esperado** — Abertura impedida ou botão desabilitado. Nenhuma gravação avulsa.

- [ ] **BP-02 · Grade vazia e sessão** · Rápida

  1. Abra orçamento salvo com itens anteriores.
  2. Abra o Bipe e saia do código vazio.
  3. Feche e abra de novo.

  **Resultado esperado** — Grade vazia, sem erro de chave, avisos repetidos ou itens de outra sessão.

- [ ] **BP-03 · Código desconhecido** · Rápida

  1. Abra Bipe e leia código ausente de barras, derivação e produto.
  2. Saia do campo.
  3. Leia em seguida um produto válido.

  **Resultado esperado** — A leitura inválida não entra. O leitor continua utilizável.

- [ ] **BP-04 · Quantidade de embalagem** · Rápida

  1. Use código unitário e outro com embalagem conhecida.
  2. Leia duas vezes cada um e depois um terceiro produto.
  3. Confira a grade antes de finalizar.

  **Resultado esperado** — Uma linha por produto. Quantidade unitária 2 e embalagem somada duas vezes.

- [ ] **BP-05 · Troca de faixa** · Rápida

  1. Selecione produto com duas faixas conhecidas.
  2. Leia até ultrapassar a primeira faixa.
  3. Confira preço e número de linhas.

  **Resultado esperado** — Uma linha na faixa correta, sem duplicar a quantidade anterior.

- [ ] **BP-06 · Cancelar bipagem** · Rápida

  1. Anote itens e líquido de orçamento simulado.
  2. Leia dois produtos, repita um e feche sem finalizar.
  3. Reabra o Bipe e o orçamento.

  **Resultado esperado** — Grade vazia, itens e líquido originais preservados. Conferir também a saída pelo X.

- [ ] **BP-07 · Finalizar sem leituras** · Rápida

  1. Abra o Bipe vazio.
  2. Clique em Finalizar.
  3. Consulte os itens.

  **Resultado esperado** — Não criar linha ou invalidar simulação por lote vazio.

- [ ] **BP-08 · Falha na confirmação** · Técnico

  1. Prepare duas leituras e simule recusa da porta de confirmação antes da gravação.
  2. Finalize.
  3. Confira grade, orçamento e seleção da sessão.

  **Resultado esperado** — Tela permanece aberta, sem inclusão parcial. Retomar somente após confirmar ausência de gravação.

[Voltar ao índice](#por-onde-começar)

<a id="ds"></a>

## DS · Descontos e parcelas

- [ ] **DS-01 · Desconto antes da simulação** · Normal

  1. Inclua produto sem simular.
  2. Abra Diversos, marque Informar Desconto e digite 10.
  3. Tente gravar e consulte os itens.

  **Resultado esperado** — Solicitar simulação antes do rateio.

- [ ] **DS-02 · Percentual fora do intervalo** · Simulado

  1. Marque Informar Desconto.
  2. Tente 101 e depois valor negativo se a máscara permitir.
  3. Confira cabeçalho e itens.

  **Resultado esperado** — Impedir percentual inválido na máscara ou regra.

- [ ] **DS-03 · Desconto em valor excessivo** · Simulado

  1. Desmarque desconto percentual.
  2. Informe valor maior que o líquido sem desconto anterior.
  3. Salve e reabra.

  **Resultado esperado** — Recusar valor superior à base e não alterar os itens.

- [ ] **DS-04 · Desconto perdido após simular** · Simulado

  1. Use dois itens com base de R$ 23,70 e sem desconto. Marque Informar Desconto e digite 10.
  2. Salve, confira a soma de USU_VLRDSC e tente liberar antes de simular.
  3. Simule novamente, libere, processe e compare E120IPD.VLRDSC.

  **Resultado esperado** — Bloquear a liberação antecipada. Preservar R$ 2,37 após simular e gerar. No exemplo homologado, R$ 0,22 e R$ 2,15.

- [ ] **DS-05 · Resíduo de centavos** · Simulado

  1. Use três itens de mesmo valor.
  2. Rateie R$ 0,10 em valor e salve.
  3. Some as três linhas antes e depois de simular.

  **Resultado esperado** — Soma de R$ 0,10, com ajuste na última linha do rateio e sem desconto negativo.

- [ ] **DS-06 · Desconto na cópia vinculada** · Vinculado

  1. Duplique com pedido e tente descontar antes de simular.
  2. Simule a cópia e aplique desconto em Diversos.
  3. Salve e simule novamente.

  **Resultado esperado** — O vínculo sozinho não bloqueia o rateio. O pedido original só muda após processamento da alteração.

- [ ] **DS-07 · Desconto concorrente** · Duas sessões

  1. Abra Diversos em A e B no mesmo orçamento simulado.
  2. A altera e salva o desconto. B salva outro sem atualizar.
  3. Reabra e confira o rateio.

  **Resultado esperado** — Não sobrescrever silenciosamente o valor de A.

- [ ] **DS-08 · SAC ausente ou inválido** · Simulado

  1. Use operação que exige SAC e parcelas especiais.
  2. Informe processo inexistente ou vazio em Diversos.
  3. Tente alterar e confirmar parcelas.

  **Resultado esperado** — Bloquear quando exigido pela regra de SAC.

- [ ] **DS-09 · Forma sem permissão** · Dados preparados

  1. Use usuário sem acesso à forma escolhida.
  2. Atribua a forma a uma parcela.
  3. Confirme e reabra.

  **Resultado esperado** — Forma indisponível ou gravação recusada.

- [ ] **DS-10 · Parcela inválida** · Simulado

  1. Abra parcelas especiais.
  2. Em execuções separadas tente dias negativos, vencimento vazio, valor zero e forma vazia.
  3. Salve e confirme.

  **Resultado esperado** — Dados inválidos rejeitados ou corrigidos pelo cálculo previsto. Conferir datas e valores persistidos.

- [ ] **DS-11 · Crédito insuficiente** · Dados preparados

  1. Separe cliente com crédito disponível conhecido.
  2. Use forma 11 em duas parcelas cuja soma exceda o disponível.
  3. Confirme o conjunto.

  **Resultado esperado** — Recusar consumo acima do crédito, considerando o que já foi utilizado.

- [ ] **DS-12 · Última parcela sem valor** · Simulado

  1. Use líquido de R$ 100 e duas parcelas.
  2. Configure a primeira com R$ 100 e a segunda com valor positivo.
  3. Confirme o ajuste do total.

  **Resultado esperado** — Não permitir que o ajuste deixe a última parcela em zero ou negativa.

- [ ] **DS-13 · Parcelas divergentes na liberação** · Dados preparados

  1. Use cópia simulada com parcelas especiais cuja soma difere do líquido em R$ 0,01.
  2. Tente liberar.
  3. Consulte a fila.

  **Resultado esperado** — Recusar até confirmar parcelas compatíveis com o líquido.

[Voltar ao índice](#por-onde-começar)

<a id="sm"></a>

## SM · Simulação e margem

- [ ] **SM-01 · Orçamento vazio** · Normal

  1. Salve apenas o cabeçalho.
  2. Execute Simular.
  3. Consulte totais e parcelas.

  **Resultado esperado** — Recusar simulação sem itens.

- [ ] **SM-02 · Limite de itens** · Dados preparados

  1. Separe orçamentos com 100 e 101 itens válidos.
  2. Simule cada um.
  3. Compare contagem e retorno.

  **Resultado esperado** — 100 deve passar pela validação de limite. 101 deve ser recusado integralmente.

- [ ] **SM-03 · Serviço sem resposta** · Técnico

  1. Configure indisponibilidade do simulador de teste.
  2. Simule um orçamento novo.
  3. Confira a mensagem, a barra de progresso e os totais.

  **Resultado esperado** — Falha identificada e nenhum resultado parcial liberado.

- [ ] **SM-04 · Cabeçalho de retorno incorreto** · Técnico

  1. Prepare respostas com zero e com dois cabeçalhos.
  2. Execute uma simulação por resposta.
  3. Confira persistência.

  **Resultado esperado** — Exigir exatamente um cabeçalho.

- [ ] **SM-05 · Chave de retorno incorreta** · Técnico

  1. Retorne outra empresa e depois outra filial, em execuções isoladas.
  2. Simule.
  3. Compare dados das duas chaves.

  **Resultado esperado** — Rejeitar o retorno sem alterar outro orçamento.

- [ ] **SM-06 · Item ausente ou repetido** · Técnico

  1. Simule dois itens com sequências distintas.
  2. Devolva só um, depois dois com a mesma sequência, depois código trocado.
  3. Reabra e compare linhas.

  **Resultado esperado** — Recusar quantidade, sequência ou produto divergente sem atualização parcial.

- [ ] **SM-07 · Retorno em ordem inversa** · Técnico

  1. Use produto repetido em sequências não consecutivas com preços diferentes.
  2. Inverta a ordem dos itens na resposta mantendo as chaves.
  3. Compare preço e desconto por sequência.

  **Resultado esperado** — Não trocar valores entre linhas por posição.

- [ ] **SM-08 · Parcela de retorno inconsistente** · Técnico

  1. Prepare parcelas com sequência repetida ou filial divergente.
  2. Execute uma resposta de cada vez.
  3. Confira parcelas já existentes.

  **Resultado esperado** — Rejeitar e preservar o conjunto anterior.

- [ ] **SM-09 · Alteração durante simulação** · Duas sessões

  1. A inicia simulação com resposta retardada em homologação.
  2. B altera cabeçalho, preço, quantidade, desconto ou número de itens, uma variante por tentativa.
  3. A recebe retorno e atualiza a tela.

  **Resultado esperado** — Recusar resposta desatualizada e preservar a edição de B. Se B for bloqueado, registrar a proteção observada.

- [ ] **SM-10 · Falha na gravação de item** · Técnico

  1. Simule erro controlado de persistência no segundo item.
  2. Execute a simulação.
  3. Compare primeiro item, cabeçalho e parcelas com o estado inicial.

  **Resultado esperado** — Desfazer toda a gravação da simulação.

- [ ] **SM-11 · Margem indisponível** · Técnico

  1. Faça somente a porta de margem retornar falha.
  2. Simule e confira líquido e memória.
  3. Restaure a porta e simule novamente.

  **Resultado esperado** — Informar que a simulação foi gravada e a margem falhou. Não apresentar margem antiga como atual.

- [ ] **SM-12 · Margem em documento inválido** · Dados preparados

  1. Separe um documento sem simulação e outro cancelado.
  2. Solicite cálculo de margem para cada chave.
  3. Confira resposta e memória.

  **Resultado esperado** — Rejeitar o cálculo sem sobrescrever dados.

[Voltar ao índice](#por-onde-começar)

<a id="fr"></a>

## FR · Frete, Lincros e Transbike

- [ ] **FR-01 · Sem configuração de integração** · Dados preparados

  1. Use empresa isolada sem URL ou token de homologação.
  2. Clique em Cotar.
  3. Consulte a mensagem e cotações anteriores.

  **Resultado esperado** — Solicitar configuração. Não expor credenciais nas evidências.

- [ ] **FR-02 · Sem itens elegíveis** · Dados preparados

  1. Separe orçamento vazio e outro com transação 9010D.
  2. Cote cada um.
  3. Confira USU_TCOTFRE2.

  **Resultado esperado** — Recusar cotação sem substituir dados anteriores.

- [ ] **FR-03 · Dados de entrega ausentes** · Dados preparados

  1. Use cliente sem CEP aplicável, depois sem cidade ou documento válido.
  2. Solicite cotação em cada caso.
  3. Confira mensagem e cotações.

  **Resultado esperado** — Indicar dados incompletos e não aplicar frete inválido.

- [ ] **FR-04 · Peso ou cubagem inválidos** · Dados preparados

  1. Use produto com peso ou cubagem inválidos no cadastro de teste.
  2. Cote o orçamento.
  3. Confira identificação do produto.

  **Resultado esperado** — Impedir o envio de dados inválidos conforme a regra da modalidade.

- [ ] **FR-05 · Modalidade inválida** · Técnico

  1. Faça a porta de modalidade retornar valor diferente de 0 e 1.
  2. Cote o orçamento.
  3. Confira valores antes e depois.

  **Resultado esperado** — Informar falha sem aplicar modalidade inválida.

- [ ] **FR-06 · Erro HTTP ou resposta vazia** · Técnico

  1. Parta de cotação válida salva.
  2. Simule separadamente erro HTTP, erro de negócio e lista vazia.
  3. Cote e consulte cotações anteriores.

  **Resultado esperado** — Sinalizar a falha e preservar as cotações válidas.

- [ ] **FR-07 · Transportadoras sem correspondência** · Técnico

  1. Retorne somente transportadoras sem cadastro correspondente no ERP.
  2. Cote e tente aplicar.
  3. Consulte a tabela de cotações.

  **Resultado esperado** — Nenhuma opção inválida gravada ou aplicada.

- [ ] **FR-08 · Frete ou prazo ilegível** · Técnico

  1. Devolva opção válida e outra com valor ausente, negativo ou prazo ilegível.
  2. Repita por variante.
  3. Confira todas as cotações do orçamento.

  **Resultado esperado** — Não substituir parcialmente as cotações nem interpretar ausência como frete grátis.

- [ ] **FR-09 · Gravação de cotação interrompida** · Técnico

  1. Parta de duas cotações válidas.
  2. Induza falha controlada ao salvar a segunda opção nova.
  3. Reconsulte ambas.

  **Resultado esperado** — Restaurar o conjunto anterior por rollback.

- [ ] **FR-10 · Transportadora sem cotação** · Simulado

  1. Cote com transportadora que não esteja entre as opções retornadas.
  2. Tente aplicar o resultado dessa transportadora.
  3. Confira valor e previsão.

  **Resultado esperado** — Recusar aplicação de cotação inexistente. Cotar sem transportadora previamente escolhida é cenário válido.

- [ ] **FR-11 · Frete fixo inválido** · Dados preparados

  1. Use transportadora com modalidade fixa e valor inválido.
  2. Solicite a aplicação.
  3. Compare líquido e frete.

  **Resultado esperado** — Não aplicar valor inválido ou usar outra transportadora silenciosamente.

- [ ] **FR-12 · Transbike acima do peso** · Dados preparados

  1. Prepare um orçamento com peso total 50 e outro acima de 50 mantendo demais critérios válidos.
  2. Valide bicicleta nos dois.
  3. Compare os motivos.

  **Resultado esperado** — O limite exato não falha por peso. Acima dele, recusar bicicleta.

- [ ] **FR-13 · Transbike por medidas** · Dados preparados

  1. Teste uma dimensão acima de 0,6 e depois volume total acima de 0,6 na unidade do cadastro.
  2. Valide cada orçamento separadamente.
  3. Leia os motivos.

  **Resultado esperado** — Identificar a restrição de dimensão ou volume.

- [ ] **FR-14 · Transbike por incompatibilidade** · Dados preparados

  1. Combine um produto de origem LIM ou LIL com outro de origem MER ou MEL.
  2. Solicite entrega por bicicleta.
  3. Confira o motivo e a modalidade.

  **Resultado esperado** — Recusar a combinação incompatível.

[Voltar ao índice](#por-onde-começar)

<a id="lb"></a>

## LB · Liberação e fila

- [ ] **LB-01 · Observação vazia** · Simulado

  1. Use orçamento normal com observação em branco ou só espaços.
  2. Tente liberar.
  3. Repita na venda rápida com demais dados válidos.

  **Resultado esperado** — Bloquear a venda normal. A rápida não exige observação.

- [ ] **LB-02 · E-mails obrigatórios** · Dados preparados

  1. Prepare quatro clientes, cada um sem apenas um campo de E085CLI entre INTNET, EMANFE, USU_EMANFE e USU_EMACON.
  2. Simule e libere uma venda normal por cliente.
  3. Repita na rápida.

  **Resultado esperado** — Identificar o campo ausente na normal. A rápida dispensa os quatro e-mails.

- [ ] **LB-03 · Sem transportadora** · Simulado

  1. Use orçamento sem transportadora.
  2. Tente liberar na normal e na rápida.
  3. Confira a fila.

  **Resultado esperado** — Ambas exigem transportadora mesmo quando a cotação é dispensada.

- [ ] **LB-04 · Dados comerciais incompletos** · Dados preparados

  1. Separe documentos sem condição, forma, moeda ou transação, um campo por vez.
  2. Tente liberar cada um.
  3. Verifique se houve solicitação.

  **Resultado esperado** — Impedir documento incompleto. Registrar se a própria tela já bloquear o campo.

- [ ] **LB-05 · Sem simulação válida** · Normal

  1. Inclua um item e tente liberar antes de simular.
  2. Simule, altere um item e tente liberar novamente.
  3. Repita na venda rápida.

  **Resultado esperado** — Líquido zerado impede a liberação nas duas modalidades.

- [ ] **LB-06 · Item sem valor bruto** · Dados preparados

  1. Use massa isolada com cabeçalho positivo e um item sem USU_VLRBRU.
  2. Tente liberar.
  3. Simule novamente e confira o item.

  **Resultado esperado** — Recusar antes de recalcular o bruto.

- [ ] **LB-07 · Item incompleto ou movimentado** · Dados preparados

  1. Separe itens sem tabela, depósito, unidade, descrição ou com quantidade vendida ou cancelada positiva.
  2. Tente liberar um caso de cada vez.
  3. Confira a fila.

  **Resultado esperado** — Recusar dados incompletos ou envio integral de itens já movimentados.

- [ ] **LB-08 · Rota via CEP ausente** · Dados preparados

  1. Sem rota preenchida, use transportadora 1 ou 274 e CEP sem rota aplicável.
  2. Libere e repita com redespacho de teste.
  3. Confira qual CEP foi considerado.

  **Resultado esperado** — Recusar ausência de rota. Conferir prioridade do redespacho sobre a entrega.

- [ ] **LB-09 · Rota da transportadora ausente** · Dados preparados

  1. Use outra transportadora sem rota própria e sem rota no orçamento.
  2. Tente liberar.
  3. Confira a mensagem.

  **Resultado esperado** — Impedir envio sem rota válida.

- [ ] **LB-10 · Clique duplicado** · Duas sessões

  1. Abra o mesmo orçamento simulado em A e B.
  2. Libere quase simultaneamente nas duas sessões.
  3. Conte registros da fila pela chave completa.

  **Resultado esperado** — Uma única solicitação e cabeçalho 4 bloqueado. Nunca dois pedidos.

- [ ] **LB-11 · Falha entre fila e bloqueio** · Técnico

  1. Simule erro de gravação do cabeçalho após a inserção na fila.
  2. Clique em Liberar.
  3. Consulte orçamento e fila.

  **Resultado esperado** — Reverter a operação inteira. Não deixar fila órfã nem cabeçalho bloqueado sem fila.

[Voltar ao índice](#por-onde-começar)

<a id="in"></a>

## IN · Processamento da fila e falhas do gerador V3

- [ ] **IN-01 · Combinação de pagamento recusada** · Dados preparados

  1. Use forma com restrição cadastrada em USU_TFPGCPGTRA.
  2. Escolha condição fora das permitidas, mantendo transportadora válida.
  3. Simule, libere e execute o gerador.

  **Resultado esperado** — Impedir criação. Se chegar ao gerador, conferir ER e motivo de condição não permitida.

- [ ] **IN-02 · Transportadora incompatível** · Dados preparados

  1. Use condição válida e forma restrita a outras transportadoras.
  2. Selecione transportadora com rota válida fora da lista.
  3. Simule, libere e processe.

  **Resultado esperado** — Recusar a combinação sem criar pedido. Distinguir da falta de rota.

- [ ] **IN-03 · Fila com cabeçalho incompatível** · Dados preparados

  1. Use massa isolada NP com cabeçalho fora de 4 ou sem bloqueio S.
  2. Execute o gerador uma vez.
  3. Consulte a tentativa e o ERP.

  **Resultado esperado** — ER por falta de liberação 4/S. Não criar pedido.

- [ ] **IN-04 · Pedido divergente entre fila e orçamento** · Dados preparados

  1. Use massa NP com número positivo na fila diferente do cabeçalho.
  2. Processe.
  3. Confira os dois pedidos envolvidos.

  **Resultado esperado** — ER de vínculo. Nenhum pedido alterado.

- [ ] **IN-05 · Representante ausente** · Dados preparados

  1. Prepare orçamento de teste liberado sem representante válido.
  2. Processe a fila.
  3. Confira o retorno do cabeçalho.

  **Resultado esperado** — Recusar antes do envio. Não gerar pedido.

- [ ] **IN-06 · Lote misto** · Dados preparados

  1. Libere dois orçamentos na mesma filial, um válido e outro com combinação de pagamento recusada.
  2. Processe o lote uma vez.
  3. Compare fila e pedido de cada orçamento.

  **Resultado esperado** — Somente o válido gera pedido. A falha deve aparecer na chave correta.

- [ ] **IN-07 · Separação de filiais** · Dados preparados

  1. Prepare dois documentos em filiais distintas, com uma falha em apenas uma filial.
  2. Processe o lote.
  3. Compare cliente, filial, itens e número em cada retorno.

  **Resultado esperado** — Sem troca de vínculos ou dados entre filiais.

- [ ] **IN-08 · Concorrência no envio** · Duas sessões

  1. Em ambiente isolado deixe só uma solicitação NP e use serviço simulado com resposta retardada.
  2. Execute dois processadores em paralelo.
  3. Conte as chamadas de criação antes e depois do retorno.

  **Resultado esperado** — Critério de aceite de uma única criação. Se houver duas chamadas, interromper e registrar falha mesmo se só uma terminar em PR.

- [ ] **IN-09 · Retorno ausente ou duplicado** · Técnico

  1. Simule lote com dois documentos.
  2. Para um deles remova a resposta individual e depois repita com duas respostas para a mesma chave.
  3. Confronte identificadores e mensagens.

  **Resultado esperado** — Não atribuir por posição. Reconciliar a chave ambígua antes de nova execução.

- [ ] **IN-10 · Pedido retornado inválido** · Técnico

  1. Faça o simulador de gravação devolver sucesso sem número positivo, depois filial incorreta.
  2. Processe cada variante.
  3. Confira orçamento, fila e consulta do ERP.

  **Resultado esperado** — Não considerar integrado nem preencher vínculo incorreto.

- [ ] **IN-11 · Falha individual em grade** · Técnico

  1. Faça o serviço recusar produto, parcela, serviço ou observação em execuções separadas.
  2. Processe a solicitação.
  3. Confira USU_OBSPRC e USU_REQREC.

  **Resultado esperado** — Identificar o detalhe da grade recusada sem indicar sucesso indevido.

- [ ] **IN-12 · Resposta perdida após gravação** · Técnico

  1. No simulador confirme a criação e suprima a resposta ao gerador.
  2. Interrompa novas execuções no ambiente isolado.
  3. Confronte a chamada registrada com cabeçalho, fila e pedido.

  **Resultado esperado** — Tratar como resultado incerto. Não reenviar com base apenas em número ausente.

- [ ] **IN-13 · Queda entre envio e vínculo** · Técnico

  1. Use simulador que registre chamadas e suspenda o executor após envio, antes da gravação local.
  2. Com o agendamento isolado, consulte NP, usuário, hora e pedido real ou simulado.
  3. Conte as criações e reconcilie antes de retomar.

  **Resultado esperado** — Uma tentativa NP pode já ter sido enviada. Não assumir que a marca de usuário impede novo envio.

- [ ] **IN-14 · Divergência de itens após criação** · Técnico

  1. Retorne número de pedido real de teste com produto, quantidade ou sequência divergente.
  2. Execute a conferência do gerador.
  3. Compare E120IPD e USU_T119OCI por sequência.

  **Resultado esperado** — Não confirmar fechamento de pedido divergente. Registrar o número conhecido para conciliação.

- [ ] **IN-15 · Falha de fechamento com pedido gravado** · Técnico

  1. Confirme a criação em homologação e provoque recusa apenas no fechamento.
  2. Processe uma vez.
  3. Consulte NUMPED nas duas tabelas e a situação real do pedido.

  **Resultado esperado** — Manter número nas duas tabelas, fila ER e orçamento 4. Não criar outro pedido.

- [ ] **IN-16 · Fechamento sem confirmação efetiva** · Técnico

  1. Devolva sucesso do fechamento mantendo SITPED fora de 1 e 2.
  2. Processe a tentativa.
  3. Confira o estado persistido.

  **Resultado esperado** — Não concluir como PR por mensagem de sucesso isolada.

- [ ] **IN-17 · Erro de persistência local** · Técnico

  1. Simule falha de escrita do vínculo ou do resultado após resposta do ERP.
  2. Suspenda o lote isolado.
  3. Consulte o ERP antes de decidir nova ação.

  **Resultado esperado** — Registrar divergência. Pode faltar ER se a própria gravação falhou. Não executar criação novamente.

- [ ] **IN-18 · Reprocessamento de ER e PR** · Dados preparados

  1. Separe uma tentativa ER e outra PR sem outros NP.
  2. Execute o gerador novamente.
  3. Compare números e contagem de pedidos.

  **Resultado esperado** — Não reenviar ER nem PR. O gerador seleciona NP.

[Voltar ao índice](#por-onde-começar)

<a id="al"></a>

## AL · Alteração, tratamento de erro e cancelamento

- [ ] **AL-01 · Duplicar com pedido inexistente** · Normal

  1. Selecione orçamento sem USU_NUMPED positivo.
  2. Clique em Duplicar com pedido.
  3. Confira se houve nova chave.

  **Resultado esperado** — Recusar a operação. Não fabricar número de pedido.

- [ ] **AL-02 · Pedido de outro cliente** · Dados preparados

  1. Use cópia de homologação com cliente divergente do pedido vinculado.
  2. Processe a alteração.
  3. Consulte o pedido original.

  **Resultado esperado** — Não alterar pedido de outra chave ou cliente.

- [ ] **AL-03 · Situação incompatível** · Dados preparados

  1. Separe pedido vinculado fora das situações 1, 2 e 9.
  2. Encaminhe a alteração pela cópia.
  3. Consulte fila e situação real.

  **Resultado esperado** — Recusar alteração automática e preservar o pedido original.

- [ ] **AL-04 · Quantidade menor que a baixada** · Dados preparados

  1. Use pedido com 10 unidades e saldo aberto 4.
  2. Tente reduzir a quantidade total para 5 na cópia.
  3. Confirme o primeiro bloqueio ou processe se permitido.

  **Resultado esperado** — Recusar redução abaixo de 6. Nenhuma baixa ou reserva desfeita indevidamente.

- [ ] **AL-05 · Reabilitação recusada** · Técnico

  1. Prepare alteração de pedido em situação 1.
  2. Simule recusa da reabilitação e depois sucesso sem SITPED 9.
  3. Consulte situação e chamada posterior.

  **Resultado esperado** — Interromper antes de alterar os itens em ambas as variantes.

- [ ] **AL-06 · Alteração recusada após reabilitar** · Técnico

  1. Confirme reabilitação para 9 e recuse a alteração.
  2. Execute uma vez.
  3. Confira a situação real, número e mensagem da fila.

  **Resultado esperado** — Indicar reabilitação sem alteração confirmada. Não presumir que o pedido voltou ao estado anterior.

- [ ] **AL-07 · Divergência após alteração** · Vinculado

  1. Registre cabeçalho, itens, saldos e parcelas originais.
  2. Altere a cópia, simule, libere e processe.
  3. Compare os quatro grupos com o mesmo pedido no ERP.

  **Resultado esperado** — Detectar sequência ou parcela ausente, valor ou saldo divergente. Registrar diferenças para 6.3.

- [ ] **AL-08 · Indicador de erro residual** · Dados preparados

  1. Abra orçamento 4 com fila ER.
  2. Navegue para outro 4 com apenas NP, depois 5 e 6.
  3. Volte ao primeiro.

  **Resultado esperado** — Exibir Erro na integração somente em 4 com ER. Limpar o campo entre registros.

- [ ] **AL-09 · Correção com vínculo** · Dados preparados

  1. Selecione orçamento em ER com pedido confirmado.
  2. Duplique com pedido, corrija a causa, simule e libere a cópia.
  3. Processe e compare as duas chaves.

  **Resultado esperado** — Mesmo pedido alterado, original bloqueado e histórico ER preservado.

- [ ] **AL-10 · Cancelamento indevido** · Dados preparados

  1. Abra documentos em edição, integrado e 4 com última tentativa NP.
  2. Tente Cancelar Orçamento em cada um.
  3. Reconsulte cabeçalho e fila.

  **Resultado esperado** — Ação impedida nos três casos.

- [ ] **AL-11 · Cancelamento após ER** · Dados preparados

  1. Use orçamento 4 com última tentativa ER e pedido de teste vinculado.
  2. Clique em Cancelar Orçamento e confirme.
  3. Reabra e compare o pedido e o histórico.

  **Resultado esperado** — Somente o orçamento passa a 6. Pedido, saldo e histórico permanecem.

- [ ] **AL-12 · Histórico com ER antigo** · Dados preparados

  1. Use massa com duas sequências, primeira ER e última NP, cabeçalho 4.
  2. Selecione a chave e veja o indicador.
  3. Tente cancelar.

  **Resultado esperado** — A regra visual procura qualquer ER, mas cancelar exige o último ER. Registrar eventual aviso antigo sem permitir cancelamento.

[Voltar ao índice](#por-onde-começar)

<a id="pc"></a>

## PC · Aprovações e reserva após fechamento

- [ ] **PC-01 · Consulta comercial inválida** · Técnico

  1. Após fechar, simule USU_VDETPED vazia, duplicada ou com indicador inválido.
  2. Processe cada variante.
  3. Confira mensagem comercial e vínculo.

  **Resultado esperado** — Manter PR e 5 se fechamento confirmado. Não executar aprovação baseada em indicador inválido.

- [ ] **PC-02 · Venda normal com cliente pendente** · Dados preparados

  1. Prepare venda normal que gere pendência CPR.
  2. Feche o pedido.
  3. Consulte o pedido na F120LIM e os indicadores.

  **Resultado esperado** — Sem confirmação automática de cliente pela origem SGI. Pesquisar manualmente na F120LIM.

- [ ] **PC-03 · Venda rápida com impedimento** · Dados preparados

  1. Use venda rápida com CPR pendente e PCP pendente ou VEN não liberada.
  2. Processe a fila.
  3. Leia o detalhe comercial.

  **Resultado esperado** — Não confirmar cliente sem condições. Conferir também SITPED 1.

- [ ] **PC-04 · Aprovação automática recusada** · Técnico

  1. Use pedido elegível para liberação automática.
  2. Simule recusa ou indicador ainda pendente após VEN, FIN e CPR, uma área por vez.
  3. Releia a situação comercial e a fila.

  **Resultado esperado** — Registrar falha comercial sem recriar pedido nem perder o vínculo.

- [ ] **PC-05 · Reserva sem saldo ou incompleta** · Dados preparados

  1. Use pedido de teste com reserva solicitada e VEN liberada.
  2. Reduza a disponibilidade em homologação antes da reserva ou use resposta parcial simulada.
  3. Compare quantidade aberta, reservada e mensagem por item.

  **Resultado esperado** — Registrar saldo ainda sem reserva. Não tratar PR como prova de reserva completa.

- [ ] **PC-06 · Reserva duplicada** · Dados preparados

  1. Use venda rápida com confirmação de cliente e reserva solicitada.
  2. Acompanhe as chamadas de confirmação e reserva.
  3. Compare saldo antes e depois por item.

  **Resultado esperado** — Se a confirmação já solicita reserva, não disparar uma segunda reserva independente.

- [ ] **PC-07 · Abertura da F120LIM recusada** · Dados preparados

  1. Use perfil de teste sem acesso à tela.
  2. Acione Aprovação por área.
  3. Confira a mensagem e a fila.

  **Resultado esperado** — Informar indisponibilidade ou negar acesso, sem alterar aprovação ou integração.

[Voltar ao índice](#por-onde-começar)

## Fontes locais para investigar divergências

- [Checklist do chamado](pendencias.md) e [decisões técnicas](AGENTS.md).
- [Inicialização](iniciaOrcamento.LSP), [inclusão rápida](tela-acao-adicionarProdutoRapido.lsp), [Bipe](tela-acao-adicionarBipRapido.lsp) e [carrinho](webservices.orcamento.geraCarrinho.lsp).
- [Rateio](evento-tabela-usu_t119oct-diversos.lsp), [parcelas](evento-tabela-usu_t119par.lsp), [simulação](SimularPedido.LSP) e [margem](webservices.orcamento.calculaMargem.lsp).
- [Cotação](webservices.frete.cotacaoOrcamento.lsp), [Transbike](webservices.orcamento.validaTransbike.lsp), [liberação V3](tela-acao-liberarOrcamento3.lsp) e [gerador V3](webservices.orcamento.gerarPedidosOrcamento3.lsp).
- [Indicador de erro](evento-tabela-usu_t119oct-status.lsp) e [cancelamento local](tela-acao-cancelarOrcamento.lsp).

A versão publicada pode diferir dos fontes locais. Em DS-04, conferir especificamente se a ação instalada envia vlrDsc ao simulador quando perDsc é zero.
