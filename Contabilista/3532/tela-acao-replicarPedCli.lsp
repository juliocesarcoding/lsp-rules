/*
  Chamado 3532 - 18/12/2026
  Contexto: acao SGI replicarPedCli no cabecalho do orcamento.
*/
Definir Alfa C_USU_T119OCT;
Definir Alfa aPedCli;
Definir Alfa aErro;
Definir Alfa aMsg;

nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
aPedCli = USU_T119OCT_USU_PEDCLI;
LimpaEspacos(aPedCli);
Se ((aPedCli <> "") e (aPedCli <> "0"))
{
  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
  {
    Mensagem(Erro, "Selecione um orcamento.");
  }

  InserirValoresSGI();
  IniciarTransacao();
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_NUMORC FROM USU_T119OCT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND TRIM(USU_PEDCLI) = :aPedCli \
    AND USU_SITORC = '1' AND COALESCE(USU_ORCBLO, 'N') <> 'S' \
    AND NOT EXISTS (SELECT 1 FROM USU_T119INT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc) FOR UPDATE");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_DefinirAlfa(C_USU_T119OCT, "aPedCli", aPedCli);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 1)
  {
    SQL_FecharCursor(C_USU_T119OCT);
    SQL_Destruir(C_USU_T119OCT);
    DesfazerTransacao();
    Mensagem(Erro, "Orcamento bloqueado, em fila ou ordem nao confirmada.");
  }
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);

  @ Substituir somente a ordem de compra, preservando a sequencia do cliente. @
  ExecSQLEx("UPDATE USU_T119OCI SET USU_PEDCLI = :aPedCli \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);
  Se (nErro <> 0)
  {
    DesfazerTransacao();
    aMsg = "Erro ao replicar a ordem de compra. " + aErro;
    Mensagem(Erro, aMsg);
  }
  FinalizarTransacao();
  AtualizarTabela("USU_T119OCI");
  AtribuirFocoComponenteSGI("USU_T119OCT.filCodPro");
}
