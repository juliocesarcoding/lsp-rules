#Regras LSP.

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
- Usar nomes curtos e claros. Cursores em MAIÚSCULAS. Sempre configurar SQL_UsarAbrangencia(NOMETABELA, 0) e SQL_UsarSQLSenior2(NOMETABELA, 0), conforme a orientação mais recente do usuário. Comandos, tabelas e colunas SQL em maiúsculas.

## Plano aprovado para integração individual de colaboradores

O CPF identifica a pessoa e permanece em `descricaoIntegracao`. O campo
`USU_CODINT` guarda o ID do usuário na Umentor. No Senior, a combinação
`NUMEMP + TIPCOL + NUMCAD` identifica o vínculo empregatício.

### Geração de pendências — `geraPendenciaColaboradores.lsp`

- Consultar o histórico de integração pelo CPF para identificar recontratações.
- Gerar inclusão (`I`) para a primeira contratação. Na recontratação com
  integração anterior confirmada, recuperar o `USU_CODINT` e gerar atualização
  (`U`) para a nova matrícula, preservando os vínculos anteriores.
- Substituir o e-mail padrão `colabrh@jacomar.com.br` no cadastro do funcionário
  pelo CPF com 11 dígitos seguido de `@jacomarsm.com.br`. Enviar esse mesmo
  endereço à Umentor e preservar os e-mails válidos.

### Envio e retorno — `integraColaboradores.lsp`

- Obter o token uma vez por empresa e percorrer as pendências com um cursor simples.
- Antes do envio, verificar se o vínculo é o vigente. Impedir que um desligamento
  antigo sobrescreva uma recontratação ativa do mesmo CPF.
- Executar um PUT por vínculo, com um único elemento no array `colaboradores`.
  Na recontratação ativa, enviar os dados atualizados com `desligamento = false`
  para reativar o usuário existente.
- Gravar o sucesso (`PR`) ou erro (`ER`) em `USU_TINT34FUN` pela chave completa
  do registro enviado, usando `USU_NUMEMP`, `USU_TIPCOL` e `USU_NUMCAD` do cursor.
  Nunca atualizar registros apenas pelo CPF retornado pela API.
- Gravar o log individual e prosseguir para o próximo funcionário.

O saneamento histórico em massa fica fora deste plano.
