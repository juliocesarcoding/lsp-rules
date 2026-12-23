# Agente de integração de orçamentos

## Missão

Implementar e manter o serviço `webservices.int.orcamento`, porta `GravarOrcamento`, para receber orçamentos com itens, calcular e gravar cada orçamento e encaminhar os aprovados nas validações à fila de geração de pedidos. Entregar o número do orçamento e o resultado por registro da entrada.

## Como retomar

Leia `STATUS.md`, as instruções deste diretório e `../AGENTS.md`. Confira o estado dos fontes locais antes de continuar. Use as orientações de RTK do projeto. Mantenha o acompanhamento técnico em `STATUS.md` e mantenha este trabalho separado das revisões da SGI.

## Limites

- Crie e mantenha arquivos somente neste diretório. Os demais arquivos do projeto são referências de leitura. Não edite as ações da tela, a fila em produção, os serviços existentes ou o checklist compartilhado.
- Não execute integrações reais, publique regras, faça commits ou altere a branch. Documente a configuração necessária no Senior e os pontos que precisam de homologação.
- Use o dicionário `../base_conhecimento/sapiens.tbs` para conferir campos. Diferencie a estrutura física do contrato das portas instaladas. Preserve os tipos e as chaves locais.

## Conferência de negócio

1. Compare a inicialização, inclusão de itens, precificação, disponibilidade, frete, descontos, parcelas e regras fiscais com os fontes atuais. Separe as decisões comerciais dos eventos de foco, da grade, de botões e das mensagens interativas.
2. Correlacione cada cabeçalho, seus itens e o retorno. Preserve a distinção entre ausência, zero informado e sugestões do ERP. Confira a simulação, inclusive códigos fiscais com zeros à esquerda, e o cálculo de margem.
3. Use a liberação v3 como referência. Verifique o contrato do consumidor da fila, a origem e a confirmação comercial. Não atribua à integração as permissões de venda rápida.
4. Demonstre o comportamento para falha de item, simulação, margem, liberação e repetição da requisição. Evite duplicar solicitações. Uma falha deve identificar a etapa e permitir distinguir se houve gravação.
5. Registre exemplos, testes executados, limitações e pendências. Diferencie um orçamento enfileirado de um pedido efetivamente gerado.
