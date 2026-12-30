# Histórico de alterações

## 2026-12-30

- Omitimos o campo opcional `cidade` na coleta e na entrega da simulação com transportadora. A rota atual exige um número e rejeitou o nome da cidade enviado na pré-nota.

- A simulação com transportadora reutiliza os endereços de retirada e entrega do JSON enviado na pré-nota e salvo em USU_OBSPRE. Inclui os campos opcionais preenchidos e deixa de usar os CEPs do emitente e do destinatário.

- A simulação com transportadora passa a enviar os CEPs do emitente e do destinatário em `trechos[0].enderecoColeta.cep` e `trechos[0].enderecoEntrega.cep` para atender à validação da API.

- Em `SimulaFrete_2.lsp`, removemos apenas o prefixo de 15 caracteres de `USU_OBSPRE` para preservar o JSON da pré-nota além dos 999 caracteres antes copiados.
