# Chamado 3532 · Orçamento e pedidos

**19 pendências** · Atualizado em 21/12/2026

| Área                                  | Em aberto | Itens pendentes                   |
| ------------------------------------- | --------: | --------------------------------- |
| 1. Banco de dados                     |         0 | Concluída                         |
| 2. Orçamento                          |         0 | Concluída                         |
| 3. Orçamento rápido                   |         1 | 3.5                               |
| 4. Frete e transportadoras            |         2 | 4.3, 4.4                          |
| 5. Webservices                        |         0 | Concluída                         |
| 6. Integração e manutenção de pedidos |         4 | 6.3, 6.4, 6.5, 6.9                |
| 7. Magento                            |         7 | 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7 |
| 8. Aprovações                         |         0 | Concluída                         |
| 9. Entrega                            |         5 | 9.1, 9.2, 9.3, 9.4, 9.5           |

## Pendências

### 2. Orçamento

- [ ] **2.1** Erro ao validar chaves. Verificar se a empresa está preenchendo corretamente

### 3. Orçamento rápido

- [ ] **3.5** Homologar cancelamento da bipagem.

### 4. Frete e transportadoras

- [ ] **4.3** Confirmar tela de exclusão de transportadoras.
- [ ] **4.4** Conferir retirada dos códigos fixos de transportadoras das regras.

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

## Itens dispensados

| Item | Decisão                                                                              |
| ---- | ------------------------------------------------------------------------------------ |
| 5.1  | Dispensado o webservice de equiparação.                                              |
| 5.5  | Mantida a simulação na SGI, sem serviço separado.                                    |
| 6.2  | Dispensada a equiparação com prevalência do pedido. A validação 6.3 segue em aberto. |

## Histórico de decisões e homologações

- **21/12/2026** · 2.3 homologado. Julio marcou Informar Desconto e digitou 10%. O desconto de R$ 2,37 foi distribuído entre dois itens (R$ 0,22 e R$ 2,15) e mantido no pedido gerado.

- **21/12/2026** · 2.3 em homologação. Julio confirmou a aplicação do desconto em valor.

- **21/12/2026** · 2.3 em homologação. Julio relatou bloqueio de desconto em cópia com pedido. Evento revisado para indicar a causa específica. Validar novamente após simular a cópia.

- **21/12/2026** · 2.3 atualizado. A tela calcula o desconto percentual sobre o líquido simulado, distribui o valor nos itens ao salvar e exige nova simulação.

- **21/12/2026** · Homologados o campo de erro e o cancelamento do orçamento. Em caso de erro com pedido vinculado, a correção ocorre por duplicação com o número do pedido. O original preserva o histórico da fila.
- **21/12/2026** · Confirmados 6.6, 6.7 e 6.8. O total caiu de 23 para 20 pendências.
- **21/12/2026** · Primeira revisão dos itens numerados, com 17 confirmações e 3 dispensas.
- **18/12/2026** · A aprovação por área ficou no ERP, com acesso pela F120LIM.

[Escopo original](base_conhecimento/escopo.txt) · [Notas técnicas](AGENTS.md)
