/*
  Chamado 3532 - 17/12/2026. SGI Cancelar/Sair sem confirmar.
  Executar apos cancelar edicao da grade. Nao chamar ao fechar recursivamente.
*/
Definir Alfa aErroCar;
Definir Alfa aHashSession;
Se ((nParamCodEmp <> USU_T119OCT_USU_CODEMP) ou
    (nParamCodFil <> USU_T119OCT_USU_CODFIL) ou
    (nParamNumOrc <> USU_T119OCT_USU_NUMORC) ou
    (nParamNumOrc <= 0) ou (aHashSession = ""))
{
  Mensagem(Retorna, "Reabra o carrinho do orcamento.");
}
IniciarTransacao();
ExecSQLEx("UPDATE USU_T119CAR SET USU_PROSEL = 'F', USU_HASH = ' ', \
  USU_ADDPED = 'N', USU_PROQTD = 1, USU_PEDCLI = ' ', USU_SEQPCL = 0, \
  USU_FILTER = 0 WHERE USU_CODEMP = :nParamCodEmp \
  AND USU_CODFIL = :nParamCodFil AND USU_NUMORC = :nParamNumOrc \
  AND USU_HASH = :aHashSession", nErroCar, aErroCar);
Se (nErroCar <> 0)
{
  DesfazerTransacao();
  Mensagem(Retorna, aErroCar);
}
FinalizarTransacao();
nCarPronto = 0;
FecharFormularioSGI();
