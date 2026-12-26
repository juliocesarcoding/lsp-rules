/*
  Chamado 3532 - 21/12/2026. SGI Cancelar Orcamento.
  Executar em consulta, apos confirmacao do usuario na tela.
  Cancela somente o orcamento liberado cuja ultima tentativa falhou.
*/
Definir Alfa C_USU_T119OCT;
Definir Alfa C_USU_T119INT;
Definir Alfa aSitInt;
Definir Alfa aErro;

nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  Mensagem(Retorna, "Selecione um orcamento gravado.");
}

IniciarTransacao();
@ Mesma ordem de bloqueio do gerador: cabecalho e depois fila. @
SQL_Criar(C_USU_T119OCT);
SQL_UsarAbrangencia(C_USU_T119OCT, 0);
SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_NUMORC FROM USU_T119OCT \
  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
  AND USU_NUMORC = :nNumOrc AND USU_SITORC = '4' FOR UPDATE");
SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
SQL_AbrirCursor(C_USU_T119OCT);
Se (SQL_EOF(C_USU_T119OCT) = 1)
{
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
  DesfazerTransacao();
  Mensagem(Retorna, "O orcamento nao esta liberado para integracao.");
}
SQL_FecharCursor(C_USU_T119OCT);
SQL_Destruir(C_USU_T119OCT);

SQL_Criar(C_USU_T119INT);
SQL_UsarAbrangencia(C_USU_T119INT, 0);
SQL_UsarSQLSenior2(C_USU_T119INT, 0);
SQL_DefinirComando(C_USU_T119INT, "SELECT USU_SEQINT, USU_SITINT FROM USU_T119INT \
  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
  AND USU_NUMORC = :nNumOrc ORDER BY USU_SEQINT DESC FOR UPDATE");
SQL_DefinirInteiro(C_USU_T119INT, "nCodEmp", nCodEmp);
SQL_DefinirInteiro(C_USU_T119INT, "nCodFil", nCodFil);
SQL_DefinirInteiro(C_USU_T119INT, "nNumOrc", nNumOrc);
SQL_AbrirCursor(C_USU_T119INT);
aSitInt = "";
Se (SQL_EOF(C_USU_T119INT) = 0)
{
  SQL_RetornarInteiro(C_USU_T119INT, "USU_SEQINT", nSeqInt);
  SQL_RetornarAlfa(C_USU_T119INT, "USU_SITINT", aSitInt);
}
SQL_FecharCursor(C_USU_T119INT);
SQL_Destruir(C_USU_T119INT);
Se (aSitInt <> "ER")
{
  DesfazerTransacao();
  Mensagem(Retorna, "A ultima tentativa de integracao precisa estar em erro.");
}

ExecSQLEx("UPDATE USU_T119OCT SET USU_SITORC = '6' \
  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
  AND USU_NUMORC = :nNumOrc AND USU_SITORC = '4'", nErro, aErro);
Se (nErro <> 0)
{
  DesfazerTransacao();
  Mensagem(Erro, aErro);
}
ExecSQLEx("UPDATE USU_T119OCI SET USU_SITIPD = '6' \
  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
  AND USU_NUMORC = :nNumOrc", nErro, aErro);
Se (nErro <> 0)
{
  DesfazerTransacao();
  Mensagem(Erro, aErro);
}
ExecSQLEx("UPDATE USU_T119INT SET USU_SITINT = 'IG' \
  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
  AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt \
  AND USU_SITINT = 'ER'", nErro, aErro);
Se (nErro <> 0)
{
  DesfazerTransacao();
  Mensagem(Erro, aErro);
}
FinalizarTransacao();
AtualizarTabela("USU_T119OCT");
AtualizarTabela("USU_T119OCI");
Mensagem(Retorna, "Orcamento cancelado. Nenhum pedido foi alterado.");
