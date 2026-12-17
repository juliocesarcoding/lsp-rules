/*
  Chamado 3532 - 17/12/2026. SGI acSalvaParam do carrinho.
  Apos carregar a chave e nos botoes Filial e Orcamento.
*/
Se (nParamNumOrc = 0)
{
  nParamCodEmp = USU_T119OCT_USU_CODEMP;
  nParamCodFil = USU_T119OCT_USU_CODFIL;
  nParamNumOrc = USU_T119OCT_USU_NUMORC;
}
Senao
{
  USU_T119OCT_USU_CODEMP = nParamCodEmp;
  USU_T119OCT_USU_CODFIL = nParamCodFil;
  USU_T119OCT_USU_NUMORC = nParamNumOrc;
}
