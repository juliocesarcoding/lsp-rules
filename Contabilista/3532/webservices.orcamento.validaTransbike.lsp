/*
  Chamado: 3532
  Alteracao: 09/12/2026
  Contexto: webservice validaTransBike por orcamento, somente consulta.
  Entrada: CodEmp, CodFil, NumOrc. Saida: statusBike, mensagemRetorno.
  Porta de orcamento a cadastrar; compilacao e homologacao pendentes.
  Limites numericos do legado preservados; unidade de VOLPRO a confirmar.
*/
Definir Alfa C_T119OCT;
Definir Alfa C_T119OCI;
Definir Alfa aMsg;
Definir Alfa aEnter;
Definir Alfa aCodPro;
Definir Alfa aCodOri;
Definir Alfa aDesPro;
Definir Funcao validarEntrada();
Definir Funcao buscarOrcamento();
Definir Funcao validarItens();
Definir Funcao validarProduto();
Definir Funcao validarTotais();

nCodEmp = validaTransBike.CodEmp;
nCodFil = validaTransBike.CodFil;
nNumOrc = validaTransBike.NumOrc;
nStatus = 1;
RetornaAscii(13, aEnter);
validarEntrada();
Se (nStatus = 1)
{
  buscarOrcamento();
}
Se (nStatus = 1)
{
  validarItens();
  Se (nQtdIte = 0)
  {
    aMsg = "Inclua itens no orcamento antes de validar a entrega por bicicleta.";
  }
  Senao
  {
    validarTotais();
  }
}
Se (aMsg <> "")
{
  nStatus = 0;
  aMsg = "Entrega por bicicleta nao permitida para este orcamento." +
    aEnter + aEnter + "Motivos:" + aEnter + aMsg;
}
validaTransBike.statusBike = nStatus;
validaTransBike.mensagemRetorno = aMsg;

Funcao validarEntrada();
{
  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
  {
    nStatus = 0;
    aMsg = "Informe empresa, filial e numero de orcamento positivos.";
  }
}

Funcao buscarOrcamento();
{
  SQL_Criar(C_T119OCT);
  SQL_UsarAbrangencia(C_T119OCT, 0);
  SQL_UsarSQLSenior2(C_T119OCT, 0);
  SQL_DefinirComando(C_T119OCT, "SELECT USU_NUMORC FROM USU_T119OCT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_T119OCT);
  Se (SQL_EOF(C_T119OCT) = 1)
  {
    nStatus = 0;
    aMsg = "Orcamento nao encontrado na empresa e filial informadas.";
  }
  SQL_FecharCursor(C_T119OCT);
  SQL_Destruir(C_T119OCT);
}

Funcao validarItens();
{
  SQL_Criar(C_T119OCI);
  SQL_UsarAbrangencia(C_T119OCI, 0);
  SQL_UsarSQLSenior2(C_T119OCI, 0);
  SQL_DefinirComando(C_T119OCI, "SELECT ITE.USU_CODPRO AS aCodPro, ITE.USU_QTDORC AS nQtd, \
    PRO.VOLPRO AS nVol, PRO.ALTPRO AS nAlt, PRO.COMPRO AS nCom, \
    PRO.LARPRO AS nLar, PRO.PESBRU AS nPeso, \
    PRO.CODORI AS aCodOri, PRO.DESPRO AS aDesPro, \
    CASE WHEN PRO.CODPRO IS NULL THEN 1 ELSE 0 END AS nSemPro \
    FROM USU_T119OCI ITE \
    LEFT JOIN E075PRO PRO ON PRO.CODEMP = ITE.USU_CODEMP AND PRO.CODPRO = ITE.USU_CODPRO \
    WHERE ITE.USU_CODEMP = :nCodEmp AND ITE.USU_CODFIL = :nCodFil \
    AND ITE.USU_NUMORC = :nNumOrc ORDER BY ITE.USU_SEQIPD");
  SQL_DefinirInteiro(C_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_T119OCI, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_T119OCI);
  Enquanto (SQL_EOF(C_T119OCI) = 0)
  {
    nQtdIte++;
    SQL_RetornarAlfa(C_T119OCI, "aCodPro", aCodPro);
    SQL_RetornarFlutuante(C_T119OCI, "nQtd", nQtd);
    SQL_RetornarInteiro(C_T119OCI, "nSemPro", nSemPro);
    Se (nSemPro = 1)
    {
      aMsg = aMsg + aEnter + " - Produto " + aCodPro + " sem cadastro em E075PRO.";
    }
    Senao Se (nQtd <= 0)
    {
      aMsg = aMsg + aEnter + " - Produto " + aCodPro + " com quantidade nao positiva.";
    }
    Senao
    {
      SQL_RetornarFlutuante(C_T119OCI, "nVol", nVol);
      SQL_RetornarFlutuante(C_T119OCI, "nAlt", nAlt);
      SQL_RetornarFlutuante(C_T119OCI, "nCom", nCom);
      SQL_RetornarFlutuante(C_T119OCI, "nLar", nLar);
      SQL_RetornarFlutuante(C_T119OCI, "nPeso", nPeso);
      SQL_RetornarAlfa(C_T119OCI, "aCodOri", aCodOri);
      SQL_RetornarAlfa(C_T119OCI, "aDesPro", aDesPro);
      validarProduto();
    }
    SQL_Proximo(C_T119OCI);
  }
  SQL_FecharCursor(C_T119OCI);
  SQL_Destruir(C_T119OCI);
}

Funcao validarProduto();
{
  Se ((aCodOri = "LIM") ou (aCodOri = "LIL"))
  {
    nTemLim = 1;
  }
  Se ((aCodOri = "MER") ou (aCodOri = "MEL"))
  {
    nTemHig = 1;
  }
  nVolOrc = nVolOrc + (nQtd * nVol);
  nPesOrc = nPesOrc + (nQtd * nPeso);
  Se ((nAlt > 0.6) ou (nLar > 0.6) ou (nCom > 0.6))
  {
    aMsg = aMsg + aEnter + " - Produto " + aDesPro +
      " com alguma das medidas (LxAxC) maior que 60cm.";
  }
}

Funcao validarTotais();
{
  ArredondarValor(nVolOrc, 4);
  ArredondarValor(nPesOrc, 2);
  Se (nPesOrc > 50)
  {
    aMsg = aMsg + aEnter + " - Peso total dos itens do orcamento acima de 50kg.";
  }
  Se (nVolOrc > 0.6)
  {
    aMsg = aMsg + aEnter + " - Volume total dos itens do orcamento acima do limite de 0,6 na unidade do cadastro.";
  }
  Se ((nTemHig = 1) e (nTemLim = 1))
  {
    aMsg = aMsg + aEnter + " - Produtos de Higiene e Limpeza nao podem ser entregues juntos por bicicleta.";
  }
}
