/*
  Chamado: 3532
  Alteracao: 09/12/2026
  Contexto: funcao atualizarCotacao da tela SGI de orcamento.
  Aplica a cotacao existente da transportadora selecionada, sem chamar a Lincros.
  Manter atualizarCotacao() no evento correspondente da interface.
  Compilacao e homologacao pendentes no Senior.
*/
Definir Alfa C_TCOTFRE2;
Definir Alfa aCifFob;
Definir Alfa aSomFre;
Definir Data dPreEnt;
Definir Funcao atualizarCotacao();

Funcao atualizarCotacao();
{
  nExigeCalcFrete = 1;
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  nCodTra = USU_T119OCT_USU_CODTRA;
  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
  {
    Mensagem(Erro, "Selecione um orcamento gravado antes de aplicar a cotacao.");
  }
  Se (nCodTra <= 0)
  {
    Mensagem(Erro, "Selecione a transportadora para aplicar a cotacao.");
  }
  /* Reiniciar a busca porque a funcao pode ser chamada novamente na tela. */
  nAchou = 0;
  SQL_Criar(C_TCOTFRE2);
  SQL_UsarAbrangencia(C_TCOTFRE2, 0);
  SQL_UsarSQLSenior2(C_TCOTFRE2, 0);
  SQL_DefinirComando(C_TCOTFRE2, "SELECT USU_VLRENT AS nVlrEnt, USU_PREENT AS dPreEnt, \
    USU_CIFFOB AS aCifFob, USU_SOMFRE AS aSomFre FROM USU_TCOTFRE2 \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODTRA = :nCodTra");
  SQL_DefinirInteiro(C_TCOTFRE2, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_TCOTFRE2, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_TCOTFRE2, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(C_TCOTFRE2, "nCodTra", nCodTra);
  SQL_AbrirCursor(C_TCOTFRE2);
  Se (SQL_EOF(C_TCOTFRE2) = 0)
  {
    nAchou = 1;
    SQL_RetornarFlutuante(C_TCOTFRE2, "nVlrEnt", nVlrEnt);
    SQL_RetornarData(C_TCOTFRE2, "dPreEnt", dPreEnt);
    SQL_RetornarAlfa(C_TCOTFRE2, "aCifFob", aCifFob);
    SQL_RetornarAlfa(C_TCOTFRE2, "aSomFre", aSomFre);
  }
  SQL_FecharCursor(C_TCOTFRE2);
  SQL_Destruir(C_TCOTFRE2);
  Se (nAchou = 0)
  {
    Mensagem(Erro, "A transportadora selecionada nao possui cotacao para este orcamento. Cote o frete antes de aplicar.");
  }
  EstaNulo(USU_T119OCT_USU_ALTCFR, nNulo);
  Se (nNulo = 1)
  {
    USU_T119OCT_USU_ALTCFR = "N";
  }
  USU_T119OCT_USU_CIFFOB = aCifFob;
  Se (USU_T119OCT_USU_ALTCFR <> "S")
  {
    USU_T119OCT_USU_SOMFRE = aSomFre;
  }
  USU_T119OCT_USU_DATPRV = dPreEnt;
  Se (USU_T119OCT_USU_SOMFRE = "S")
  {
    USU_T119OCT_USU_VLRFRE = nVlrEnt;
  }
  Senao
  {
    USU_T119OCT_USU_VLRFRE = 0;
  }
  USU_T119OCT_USU_VLRFRD = nVlrEnt;
  InserirValoresSGI();
  AtualizarTabela("USU_T119OCT");
  nExigeCalcFrete = 0;
}
