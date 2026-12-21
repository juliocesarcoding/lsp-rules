/*
  Chamado 3532 - 21/12/2026. ORCAMENTO_PEDIDO_BIP, ao fechar.
  Finalizar limpa aHashSession antes de fechar. Nao fechar novamente aqui.
*/
Definir Alfa aHashSession;
Definir Alfa aErro;
Se (aHashSession <> "")
{
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  ExecSQLEx("UPDATE USU_T119CAR SET USU_PROSEL = 'F', USU_HASH = ' ', \
    USU_ADDPED = 'N', USU_PROQTD = 1, USU_PEDCLI = ' ', USU_SEQPCL = 0 \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_HASH = :aHashSession", nErro, aErro);
  Se (nErro <> 0)
  {
    Mensagem(Erro, aErro);
  }
  aHashSession = "";
}
