/*
  Chamado 3532 - 21/12/2026. SGI BipRapido, acAdicionar.
  Ao sair de filCodBar. Grade somente leitura, filtrada pela sessao.
*/
Definir Alfa aHashSession;
Definir Alfa aCodBar;
Definir Alfa aCodPro;
Definir Funcao lerOrcamento();
Definir Funcao buscarTabelas();
Definir Funcao inserirFaixa();
Definir Alfa C_USU_T119OCT;
Definir Alfa C_USU_VCONCLI;
Definir Alfa C_USU_TNEGTPR;
Definir Alfa C_USU_V081ITP;
Definir Alfa aTipFat;
Definir Alfa aCodRam;
Definir Alfa aTprCon;
Definir Alfa aPadrao;
Definir Alfa aCodTpr;
Definir Alfa aTabela;
Definir Alfa aPreCon;
Definir Alfa aErro;
Definir Alfa C_E075BAR;
Definir Alfa C_USU_T119OCI;
Definir Alfa C_USU_T119CAR;
aCodBar = "";
EstaNulo(USU_T119OCT_filCodBar, nNuloBar);
Se (nNuloBar = 0)
{
  aCodBar = USU_T119OCT_filCodBar;
  LimpaEspacos(aCodBar);
}
Se (aCodBar <> "")
{
  Se (USU_T119OCT_USU_CODEMP <= 0)
  {
    Mensagem(Retorna, "Adicionar - Empresa ausente na chave do Bipe.");
  }
  Se (USU_T119OCT_USU_CODFIL <= 0)
  {
    Mensagem(Retorna, "Adicionar - Filial ausente na chave do Bipe.");
  }
  Se (USU_T119OCT_USU_NUMORC <= 0)
  {
    Mensagem(Retorna, "Adicionar - Orcamento ausente na chave do Bipe.");
  }
  Se (aHashSession = "")
  {
    Mensagem(Retorna, "Adicionar - Sessao do Bipe nao inicializada.");
  }
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  aCodPro = aCodBar;
  nQtdEmb = 1;
  SQL_Criar(C_E075BAR);
  SQL_UsarAbrangencia(C_E075BAR, 0);
  SQL_UsarSQLSenior2(C_E075BAR, 0);
  SQL_DefinirComando(C_E075BAR, "SELECT CODPRO, USU_QTDEMB, 1 AS nOrdem \
    FROM E075BAR WHERE CODEMP = :nCodEmp AND CODBAR = :aCodBar \
    UNION ALL SELECT CODPRO, 1, 2 FROM E075DER \
    WHERE CODEMP = :nCodEmp AND CODBA2 = :aCodBar ORDER BY nOrdem");
  SQL_DefinirInteiro(C_E075BAR, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(C_E075BAR, "aCodBar", aCodBar);
  SQL_AbrirCursor(C_E075BAR);
  Se (SQL_EOF(C_E075BAR) = 0)
  {
    SQL_RetornarAlfa(C_E075BAR, "CODPRO", aCodPro);
    SQL_RetornarFlutuante(C_E075BAR, "USU_QTDEMB", nQtdEmb);
    Se (nQtdEmb <= 0)
    {
      nQtdEmb = 1;
    }
  }
  SQL_FecharCursor(C_E075BAR);
  SQL_Destruir(C_E075BAR);

  IniciarTransacao();
  lerOrcamento();
  Se (nCodCli <= 0)
  {
    DesfazerTransacao();
    Mensagem(Retorna, "Orcamento indisponivel para bipagem.");
  }
  buscarTabelas();
  SQL_Criar(C_USU_T119OCI);
  SQL_UsarAbrangencia(C_USU_T119OCI, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
  SQL_DefinirComando(C_USU_T119OCI, "SELECT \
    COALESCE(SUM(USU_QTDABE), 0) AS nAnterior FROM USU_T119OCI \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
    AND USU_CODDER = ' '");
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
  SQL_DefinirAlfa(C_USU_T119OCI, "aCodPro", aCodPro);
  SQL_AbrirCursor(C_USU_T119OCI);
  SQL_RetornarFlutuante(C_USU_T119OCI, "nAnterior", nAnterior);
  SQL_FecharCursor(C_USU_T119OCI);
  SQL_Destruir(C_USU_T119OCI);

  @ Somente as leituras da sessao entram no lote. @
  nQtdBip = nQtdEmb;
  nFaixaAnt = 0;
  SQL_Criar(C_USU_T119CAR);
  SQL_UsarAbrangencia(C_USU_T119CAR, 0);
  SQL_UsarSQLSenior2(C_USU_T119CAR, 0);
  SQL_DefinirComando(C_USU_T119CAR, "SELECT USU_PROQTD, USU_QTDMAX \
    FROM USU_T119CAR \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
    AND USU_HASH = :aHashSession AND USU_PROSEL = 'T'");
  SQL_DefinirInteiro(C_USU_T119CAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119CAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119CAR, "nNumOrc", nNumOrc);
  SQL_DefinirAlfa(C_USU_T119CAR, "aCodPro", aCodPro);
  SQL_DefinirAlfa(C_USU_T119CAR, "aHashSession", aHashSession);
  SQL_AbrirCursor(C_USU_T119CAR);
  Se (SQL_EOF(C_USU_T119CAR) = 0)
  {
    SQL_RetornarFlutuante(C_USU_T119CAR, "USU_PROQTD", nLida);
    SQL_RetornarFlutuante(C_USU_T119CAR, "USU_QTDMAX", nFaixaAnt);
    nQtdBip = nQtdBip + nLida;
  }
  SQL_FecharCursor(C_USU_T119CAR);
  SQL_Destruir(C_USU_T119CAR);

  nTotal = nAnterior + nQtdBip;
  SQL_Criar(C_USU_V081ITP);
  SQL_UsarAbrangencia(C_USU_V081ITP, 0);
  SQL_UsarSQLSenior2(C_USU_V081ITP, 0);
  SQL_DefinirComando(C_USU_V081ITP, "SELECT CODTPR, QTDMAX, PREBAS \
    FROM USU_V081ITP WHERE CODEMP = :nCodEmp AND CODPRO = :aCodPro \
    AND CODDER = ' ' AND CODTPR IN (:aPadrao, :aTprCon) \
    ORDER BY CASE WHEN CODTPR = :aTprCon THEN 0 ELSE 1 END, QTDMAX");
  SQL_DefinirInteiro(C_USU_V081ITP, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(C_USU_V081ITP, "aCodPro", aCodPro);
  SQL_DefinirAlfa(C_USU_V081ITP, "aPadrao", aPadrao);
  SQL_DefinirAlfa(C_USU_V081ITP, "aTprCon", aTprCon);
  SQL_AbrirCursor(C_USU_V081ITP);
  nFaixa = 0;
  aCodTpr = "";
  nFim = 0;
  Enquanto ((SQL_EOF(C_USU_V081ITP) = 0) e (nFaixa < nTotal) e (nFim = 0))
  {
    SQL_RetornarAlfa(C_USU_V081ITP, "CODTPR", aTabela);
    Se ((aCodTpr <> "") e (aCodTpr <> aTabela))
    {
      nFim = 1;
    }
    Senao
    {
      aCodTpr = aTabela;
      SQL_RetornarFlutuante(C_USU_V081ITP, "QTDMAX", nFaixa);
      SQL_RetornarFlutuante(C_USU_V081ITP, "PREBAS", nPreco);
      SQL_Proximo(C_USU_V081ITP);
    }
  }
  SQL_FecharCursor(C_USU_V081ITP);
  SQL_Destruir(C_USU_V081ITP);
  Se ((nFaixa < nTotal) ou (nPreco <= 0))
  {
    DesfazerTransacao();
    aErro = "Produto sem preco para a quantidade lida: " + aCodPro;
    USU_T119OCT_filCodBar = "";
    AtribuirFocoComponenteSGI("USU_T119OCT.filCodBar");
    Mensagem(Retorna, aErro);
  }
  aPreCon = "Não";
  nCliente = nCodCli;
  Se (aCodTpr = aTprCon)
  {
    aPreCon = "Sim";
    nCliente = nCliCon;
  }
  nErro = 0;
  Se (nFaixaAnt <> nFaixa)
  {
    inserirFaixa();
  }
  Se ((nErro = 0) e (nFaixaAnt > 0) e (nFaixaAnt <> nFaixa))
  {
    ExecSQLEx("UPDATE USU_T119CAR SET USU_PROSEL = 'F', USU_HASH = ' ', \
      USU_PROQTD = 1, USU_ADDPED = 'N' \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
      AND USU_HASH = :aHashSession AND USU_QTDMAX <> :nFaixa", nErro, aErro);
  }
  Se (nErro = 0)
  {
    ExecSQLEx("UPDATE USU_T119CAR SET USU_PROSEL = 'T', \
      USU_HASH = :aHashSession, USU_PROQTD = :nQtdBip, USU_ADDPED = 'N', \
      USU_PROPRE = :nPreco, USU_CODTPR = :aCodTpr, USU_PRECON = :aPreCon, \
      USU_PEDCLI = ' ', USU_SEQPCL = 0 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
      AND USU_QTDMAX = :nFaixa \
      AND (TRIM(USU_HASH) IS NULL OR USU_HASH = :aHashSession)", nErro, aErro);
  }
  Se (nErro <> 0)
  {
    DesfazerTransacao();
    Mensagem(Retorna, aErro);
  }
  SQL_Criar(C_USU_T119CAR);
  SQL_UsarAbrangencia(C_USU_T119CAR, 0);
  SQL_UsarSQLSenior2(C_USU_T119CAR, 0);
  SQL_DefinirComando(C_USU_T119CAR, "SELECT USU_PROQTD FROM USU_T119CAR \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
    AND USU_HASH = :aHashSession AND USU_PROSEL = 'T'");
  SQL_DefinirInteiro(C_USU_T119CAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119CAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119CAR, "nNumOrc", nNumOrc);
  SQL_DefinirAlfa(C_USU_T119CAR, "aCodPro", aCodPro);
  SQL_DefinirAlfa(C_USU_T119CAR, "aHashSession", aHashSession);
  SQL_AbrirCursor(C_USU_T119CAR);
  Se (SQL_EOF(C_USU_T119CAR) = 1)
  {
    SQL_FecharCursor(C_USU_T119CAR);
    SQL_Destruir(C_USU_T119CAR);
    DesfazerTransacao();
    aErro = "Produto indisponivel ou em uso em outra sessao: " + aCodPro;
    Mensagem(Retorna, aErro);
  }
  SQL_FecharCursor(C_USU_T119CAR);
  SQL_Destruir(C_USU_T119CAR);
  FinalizarTransacao();
  USU_T119OCT_filCodBar = "";
  AtualizarTabela("USU_T119CAR");
  AtribuirFocoComponenteSGI("USU_T119OCT.filCodBar");
}

Funcao lerOrcamento();
{
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_CODCLI, USU_TIPFAT, \
    USU_CLICON \
    FROM USU_T119OCT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SITORC = '1' \
    AND COALESCE(USU_ORCBLO, 'N') <> 'S' \
    AND NOT EXISTS (SELECT 1 FROM USU_T119INT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc) FOR UPDATE");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 0)
  {
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CODCLI", nCodCli);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TIPFAT", aTipFat);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CLICON", nCliCon);

  }
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
}

Funcao buscarTabelas();
{
  SQL_Criar(C_USU_VCONCLI);
  SQL_UsarAbrangencia(C_USU_VCONCLI, 0);
  SQL_UsarSQLSenior2(C_USU_VCONCLI, 0);
  SQL_DefinirComando(C_USU_VCONCLI, "SELECT CODRAM, TPRCON \
    FROM USU_VCONCLI WHERE CODCLI = :nCodCli");
  SQL_DefinirInteiro(C_USU_VCONCLI, "nCodCli", nCodCli);
  SQL_AbrirCursor(C_USU_VCONCLI);
  Se (SQL_EOF(C_USU_VCONCLI) = 0)
  {
    SQL_RetornarAlfa(C_USU_VCONCLI, "CODRAM", aCodRam);
    SQL_RetornarAlfa(C_USU_VCONCLI, "TPRCON", aTprCon);
  }
  SQL_FecharCursor(C_USU_VCONCLI);
  SQL_Destruir(C_USU_VCONCLI);

  aPadrao = "G";
  Se (aCodRam = "R")
  {
    aPadrao = "R";
  }
  Se (nCodFil = 4)
  {
    aPadrao = aPadrao + "SC";
  }
  Senao
  {
    aPadrao = aPadrao + "PR";
  }
  Se (aTipFat = "SC")
  {
    aPadrao = "TRV";
  }
  Se (((aTipFat = "AT") ou (aTipFat = "A") ou (aTipFat = "O"))
      e (nCliCon > 0))
  {
    SQL_Criar(C_USU_TNEGTPR);
    SQL_UsarAbrangencia(C_USU_TNEGTPR, 0);
    SQL_UsarSQLSenior2(C_USU_TNEGTPR, 0);
    SQL_DefinirComando(C_USU_TNEGTPR, "SELECT USU_CODTPR FROM USU_TNEGTPR \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODCLI = :nCliCon \
      AND USU_SITTPR = 'A' AND USU_DATINI <= TRUNC(SYSDATE) \
      ORDER BY USU_DATINI DESC");
    SQL_DefinirInteiro(C_USU_TNEGTPR, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_TNEGTPR, "nCliCon", nCliCon);
    SQL_AbrirCursor(C_USU_TNEGTPR);
    Se (SQL_EOF(C_USU_TNEGTPR) = 0)
    {
      SQL_RetornarAlfa(C_USU_TNEGTPR, "USU_CODTPR", aTprCon);
    }
    SQL_FecharCursor(C_USU_TNEGTPR);
    SQL_Destruir(C_USU_TNEGTPR);
  }
  Senao
  {
    nCliCon = nCodCli;
  }
}

Funcao inserirFaixa();
{
  ExecSQLEx("INSERT INTO USU_T119CAR \
    (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_CODPRO, USU_PROSEL, USU_PROQTD, \
     USU_PROPRE, USU_QTDMAX, USU_FILTER, USU_DESPRO, USU_PRECON, USU_COMQTD, \
     USU_ULTPRE, USU_PREPRO, USU_DATVAL, USU_ESTMTZ, USU_ESTFL2, USU_ESTFL3, \
     USU_ESTFL4, USU_ESTFL5, USU_ORDMTZ, USU_CODTPR, USU_PREANT, USU_PROCLI, \
     USU_PEDCLI, USU_SEQPCL, USU_CLAFIS, USU_QTDMASTER, USU_DATULT, \
     USU_ADDPED, USU_HASH) \
    SELECT DISTINCT ITP.CODEMP, :nCodFil, :nNumOrc, ITP.CODPRO, 'F', 1, \
      ITP.PREBAS, ITP.QTDMAX, 0, ITP.DESPRO, :aPreCon, \
      COALESCE((SELECT MAX(QTDMAX) + 1 FROM VE081ITPQTDDMAX \
        WHERE VE081ITPQTDDMAX.CODEMP = ITP.CODEMP \
          AND VE081ITPQTDDMAX.CODTPR = ITP.CODTPR \
          AND VE081ITPQTDDMAX.CODPRO = ITP.CODPRO \
          AND VE081ITPQTDDMAX.CODDER = ITP.CODDER \
          AND VE081ITPQTDDMAX.QTDMAX < ITP.QTDMAX), 1) \
        || ' até ' || ITP.QTDMAX, \
      CASE WHEN ITP.TIPPRE = 'P' THEN COALESCE(( \
        SELECT MAX(E081ITP.PREBAS) KEEP (DENSE_RANK LAST ORDER BY DATINI) \
        FROM E081ITP WHERE E081ITP.CODEMP = ITP.CODEMP \
        AND E081ITP.CODTPR = ITP.CODTPR AND E081ITP.CODPRO = ITP.CODPRO \
        AND E081ITP.CODDER = ITP.CODDER AND E081ITP.QTDMAX = ITP.QTDMAX \
        AND E081ITP.SITREG = 'A' AND E081ITP.DATINI < ITP.DATINI), 0) \
        ELSE 0 END, \
      CASE WHEN ITP.TIPPRE = 'P' THEN 'Sim' ELSE 'Não' END, \
      CASE WHEN ITP.TIPPRE = 'P' THEN 'Valido até ' || \
        TO_CHAR(ITP.DATFIM, 'DD/MM/YYYY') ELSE ' ' END, \
      EST.ESTMTZ, EST.ESTFL2, EST.ESTFL3, EST.ESTFL4, EST.ESTFL5, EST.ORDMTZ, \
      ITP.CODTPR, COALESCE(PED.PREUNI, 0), PPC.PROCLI, ' ', 0, ITP.CLAFIS, \
      COALESCE((SELECT MAX(QTDEMB) FROM VE075BAR \
        WHERE CODEMP = ITP.CODEMP AND CODPRO = ITP.CODPRO \
        AND CODDER = ITP.CODDER), 0), \
      COALESCE(PED.DATEMI, DATE '1900-12-31'), 'N', ' ' \
    FROM USU_V081ITP ITP \
    INNER JOIN USU_VWPROEST EST ON EST.CODPRO = ITP.CODPRO \
    LEFT JOIN E075PPC PPC ON PPC.CODEMP = ITP.CODEMP \
      AND PPC.CODPRO = ITP.CODPRO AND PPC.CODDER = ITP.CODDER \
      AND PPC.CODCLI = :nCliente \
    LEFT JOIN VE120PED PED ON PED.CODEMP = ITP.CODEMP \
      AND PED.CODPRO = ITP.CODPRO AND PED.CODDER = ITP.CODDER \
      AND PED.CODCLI = :nCliente \
    WHERE ITP.CODEMP = :nCodEmp AND ITP.CODTPR = :aCodTpr \
      AND ITP.CODDER = ' ' \
      AND ITP.CODPRO = :aCodPro AND ITP.QTDMAX = :nFaixa \
      AND NOT EXISTS (SELECT 1 FROM USU_T119CAR \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
        AND USU_QTDMAX = :nFaixa)",
    nErro, aErro);
}
