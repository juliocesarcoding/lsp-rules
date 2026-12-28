# Chamado 3532 · Orçamento e pedidos

**23 pendências** · Atualizado em 28/12/2026

| Área                                  | Em aberto | Itens pendentes                   |
| ------------------------------------- | --------: | --------------------------------- |
| 1. Banco de dados                     |         0 | Concluída                         |
| 2. Orçamento                          |         2 | 2.1, 2.8                          |
| 3. Orçamento rápido                   |         1 | 3.5                               |
| 4. Frete e transportadoras            |         3 | 4.3, 4.4, 4.5                     |
| 5. Webservices                        |         1 | 5.5                               |
| 6. Integração e manutenção de pedidos |         4 | 6.3, 6.4, 6.5, 6.9                |
| 7. Magento                            |         7 | 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7 |
| 8. Aprovações                         |         0 | Concluída                         |
| 9. Entrega                            |         5 | 9.1, 9.2, 9.3, 9.4, 9.5           |

## Pendências

### 2. Orçamento

- [ ] **2.1** Erro ao validar chaves. Verificar se a empresa está preenchendo corretamente
- [ ] **2.8** Carrinho convencional com finalização confirmada. Resta testar duas pesquisas, alteração da última quantidade sem trocar de linha, sequências na USU_T119OCI e repetição sem duplicar. Conferir reabertura pelo X, outro vendedor, bipe no mesmo orçamento e CodUsu na tela e na porta C.

### 3. Orçamento rápido

- [ ] **3.5** Homologar cancelamento da bipagem.

### 4. Frete e transportadoras

- [ ] **4.3** Confirmar tela de exclusão de transportadoras.
- [ ] **4.4** Conferir retirada dos códigos fixos de transportadoras das regras.
- [ ] **4.5** Homologar novo orçamento do cliente 365581 com transportadora 143 e frete zero. Antes de calcular frete, conferir a linha em USU_TCOTFRE2 e salvar o cabeçalho sem erro de referência. Conferir também frete fixo positivo e recotação.

### 5. Webservices

- [ ] **5.5** Cadastrar e compilar simularPedidoOrcamento e a ação curta. Homologar nas duas telas, verificar a leitura após salvar, o rollback e a falha de margem após gravação. Medir a abertura antes e depois.

### 6. Integração e manutenção de pedidos

- [ ] **6.3** Validar sincronização de cabeçalho, itens, saldos e parcelas.
- [ ] **6.4** Homologar reserva de estoque.

### 7. Magento - ignorar por enquanto

- [ ] **7.1** Confirmar edição ou finalização de pedidos Magento na tela atual.
- [ ] **7.2** Adaptar integração Magento para gerar orçamento.
- [ ] **7.3** Encaminhar orçamentos Magento para a fila.
- [ ] **7.4** Confirmar exibição do ID Magento.
- [ ] **7.5** Garantir replicação do ID Magento.
- [ ] **7.6** Tratar pedidos históricos sem orçamento.
- [ ] **7.7** Validar migração sem duplicar pedidos.

### 9. Entrega

- [ ] **9.1** Homologar fluxos normal e rápido de forma integrada.
- [ ] **9.2** Homologar cenários de erro. [Roteiro passo a passo com 120 cenários](roteiro-erros.md).
- [ ] **9.3** Finalizar documentação.
- [ ] **9.4** Validar com usuários.
- [ ] **9.5** Implantar em produção.

## Homologados ou confirmados

- [x] **1.1** Configuração de transportadoras por empresa.
- [x] **1.2** Tabela de exclusão de transportadoras.
- [x] **2.1** Replicação da ordem de compra.
- [x] **2.2** Parcelas especiais.
- [x] **2.3** Desconto em valor e percentual em [Diversos](ORCAMENTO_PEDIDO_DIVERSOS.sit), com rateio por item e desconto preservado no pedido.
- [x] **2.4** Duplicação com e sem pedido.
- [x] **2.5** Margem absoluta em tempo real.
- [x] **2.6** Espelho do pedido vinculado.
- [x] **2.7** Cliente Contrato implementado. Pagamento no cabeçalho e validação de negociação ativa na liberação e na V3.
- [x] **3.1** Leitura de código de barras.
- [x] **3.2** Agrupamento de produtos repetidos.
- [x] **3.3** Quantidade por embalagem.
- [x] **3.4** Finalização do Bipe Rápido.
- [x] **4.1** Validação da Transbike.
- [x] **4.2** Tela de configuração da Lincros.
- [x] **5.2** Validação de condições de pagamento.
- [x] **5.3** Validação de rota.
- [x] **5.4** Sugestão de transação.
- [x] **6.1** Alteração de pedido existente por orçamento duplicado.
- [x] **6.6** Cancelamento de saldo.
- [x] **6.7** Reprocessamento de erros sem duplicidade.
- [x] **6.8** Processamento concorrente da fila.

### Entregas confirmadas sem numeração

- [x] Estrutura de orçamento, itens, parcelas, observações, fila, carrinho e cotação.
- [x] Criação de orçamento, inclusão e exclusão de produtos, carrinho e bloqueio de edição.
- [x] Simulação, invalidação após alterações e margem percentual dos itens.
- [x] Cotação de frete e integração com a Lincros.
- [x] Liberação para a fila, geração, fechamento e reabilitação do pedido.
- [x] Venda rápida com simulação obrigatória, observação e e-mails opcionais.
- [x] Abertura do Bipe Rápido pelo orçamento rápido.
- [x] Aprovação por área na F120LIM com pesquisa manual.
- [x] Campo de erro de integração e botão Cancelar Orçamento.

## Testes do Cliente Contrato · 2.7

Use dois clientes contrato com condições e formas de pagamento diferentes na E085HCL da empresa e filial em teste. Após salvar, confira USU_CODCPG e USU_CODFPG no cabeçalho. O evento AntesAlterar executa na gravação.

- [ ] **CC-01** Criar orçamento com cliente agrupado e conferir se o pagamento do contrato foi carregado automaticamente.
- [ ] **CC-02** Selecionar tipo A, informar o contrato e salvar. Conferir os dois campos de pagamento contra a E085HCL.
- [ ] **CC-03** Trocar para o segundo contrato e salvar. Conferir se ambos os campos passaram a refletir o novo contrato.
- [ ] **CC-04** Repetir CC-02 e CC-03 com os tipos AT e O. Esperar os mesmos resultados.
- [ ] **CC-05** Alterar somente a observação e salvar. O pagamento deve permanecer igual.
- [ ] **CC-06** Remover o cliente contrato e salvar. O pagamento deve permanecer igual.
- [ ] **CC-07** Em homologação, usar contrato já gravado sem negociação ativa na empresa. A liberação deve exibir o erro e impedir a entrada na fila.
- [ ] **CC-08** Liberar com negociação ativa e processar a V3. Conferir fila PR, cliente comprador, USU_CLICON e pagamento no pedido gerado.

## Itens dispensados

| Item | Decisão                                                                              |
| ---- | ------------------------------------------------------------------------------------ |
| 5.1  | Dispensado o webservice de equiparação.                                              |
| 6.2  | Dispensada a equiparação com prevalência do pedido. A validação 6.3 segue em aberto. |

## Histórico de decisões e homologações

- **28/12/2026** · 5.5 reaberto a pedido de Julio. Criados os fontes do serviço e da ação SGI para reduzir o código incorporado na interface. Publicação e medição pendentes.

- **22/12/2026** · 2.8 parcialmente homologado. Julio confirmou que Finalizar fechou o formulário sem erro e os itens apareceram no orçamento. A causa da falha anterior não foi isolada.

- **22/12/2026** · 2.8 em investigação. Após Finalizar no orçamento 106, filial 1, os produtos 37428, 37429 e 37433 permaneceram marcados com prefixo K1: e a consulta de itens não retornou linhas. Conferir a empresa, o vínculo da ação Finalizar e o retorno da porta geraCarrinho.

- **22/12/2026** · 2.8 preparado nos fontes. C finaliza por orçamento e usuário. F mantém o bipe por GUID. Seleções antigas sem identificação de origem exigem conferência antes da troca de versão.

- **22/12/2026** · 4.5 preparado em iniciaOrcamento.LSP para gravar frete fixo junto com o cabeçalho na venda normal.

- **22/12/2026** · Registrados oito testes do item 2.7 para execução. A contagem de pendências permanece por item.

- **22/12/2026** · Julio confirmou a implementação do item 2.7. Não houve relato de homologação das parcelas especiais.

- **22/12/2026** · 2.7 preparado nos fontes. Julio ajustou o tipo de faturamento nas interfaces. O resumo voltou a contar o erro de chaves 2.1 já listado em aberto. Mantidos 6.5 e 6.9 conforme o resumo anterior.

- **21/12/2026** · 2.3 homologado. Julio marcou Informar Desconto e digitou 10%. O desconto de R$ 2,37 foi distribuído entre dois itens (R$ 0,22 e R$ 2,15) e mantido no pedido gerado.

- **21/12/2026** · 2.3 em homologação. Julio confirmou a aplicação do desconto em valor.

- **21/12/2026** · 2.3 em homologação. Julio relatou bloqueio de desconto em cópia com pedido. Evento revisado para indicar a causa específica. Validar novamente após simular a cópia.

- **21/12/2026** · 2.3 atualizado. A tela calcula o desconto percentual sobre o líquido simulado, distribui o valor nos itens ao salvar e exige nova simulação.

- **21/12/2026** · Homologados o campo de erro e o cancelamento do orçamento. Em caso de erro com pedido vinculado, a correção ocorre por duplicação com o número do pedido. O original preserva o histórico da fila.
- **21/12/2026** · Confirmados 6.6, 6.7 e 6.8. O total caiu de 23 para 20 pendências.
- **21/12/2026** · Primeira revisão dos itens numerados, com 17 confirmações e 3 dispensas.
- **18/12/2026** · A aprovação por área ficou no ERP, com acesso pela F120LIM.

[Escopo original](base_conhecimento/escopo.txt) · [Notas técnicas](AGENTS.md)
