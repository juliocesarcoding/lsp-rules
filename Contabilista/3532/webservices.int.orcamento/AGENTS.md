# Agente GravarOrcamento

Manter USU_UNIMED e USU_UNIVEN no INSERT dos produtos, ambas com a unidade validada de E075PRO quando não há conversão de venda. A porta envia uniMed e uniVen separadamente e não deve gravar unidade de venda vazia por ausência de retorno.

No SQL embutido em LSP, montar datas de referência com MontaData e vincular uma variável Data. Evitar literais ANSI DATE seguidos de string, que podem falhar na compilação do ExecSQLEx.

Nos cursores comuns (Definir Cursor e .SQL), usar tabelas separadas por vírgulas e relacionamentos no WHERE, sem JOIN explícito, aliases ou COALESCE. Quando a consulta exigir SQL nativo, usar cursor dinâmico com SQL_UsarSQLSenior2 e SQL_UsarAbrangencia em 0, parâmetros vinculados e fechamento e destruição em todos os caminhos.

Leia AGENTE.md e ../AGENTS.md. Trabalhe só nos arquivos desta pasta. Respeite o RTK. Mantenha a porta independente da tela, sem execução no ERP, publicação ou alteração em arquivos compartilhados. Registre a continuidade em STATUS.md.

Ao sincronizar a lógica de ../SimularPedido.LSP, mantenha os campos fiscais alfa com zeros iniciais, as condições de envio dos opcionais e o tratamento de erros. Não introduza commits intermediários. Confira a cópia local do cálculo de margem contra ../webservices.orcamento.calculaMargem.lsp e as validações de ../tela-acao-liberarOrcamento3.lsp. Consulte o mapa de máscaras antes de trocar tipos. Execute testes.ps1 e documente o resultado.
