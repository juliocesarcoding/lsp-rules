/*
  Chamado: 3532
  Alteracao: 10/12/2026
  Contexto: nova porta interno.com.senior.cwb.precificacao.calculaMargemOrcamento.
  Entradas numericas: CodEmp, CodFil, NumOrc.
  Saidas: statusRetorno (1 sucesso / 0 falha), mensagemRetorno (alfa).
  Recalcula todos os itens; memoria obrigatoria, tipo Orcamento.
  Usa valores persistidos pela simulacao; nao consulta pedidos/notas.
  Campos conferidos no sapiens.tbs fornecido em 10/12/2026.
  Correcao ORA-00932: USU_SITORC lido como alfa, conforme USU_LSitOrc.
  Compilacao, cadastro da porta e homologacao pendentes no Senior.
*/
Definir Funcao conferirSql();
Definir Funcao buscarCabecalho();
Definir Funcao buscarItem();
Definir Funcao calcularItens();
Definir Funcao calcularFrete();
Definir Funcao calcularTaxa();
Definir Funcao buscarCusto();
Definir Funcao gravarMemoria();
Definir Funcao calcularMargem();
Definir Numero nAlqFat;
Definir Numero nBasCal;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nCodFpg;
Definir Numero nCodOpe;
Definir Numero nCodTra;
Definir Numero nCusFor;
Definir Numero nErro;
Definir Numero nFreCab;
Definir Numero nFreReal;
Definir Numero nIcmVde;
Definir Numero nLiqCab;
Definir Numero nMarAbs;
Definir Numero nMarTot;
Definir Numero nNumOrc;
Definir Numero nNumPed;
Definir Numero nPerMar;
Definir Numero nPerRed;
Definir Numero nPesoMar;
Definir Numero nPreCus;
Definir Numero nPreUni;
Definir Numero nPrzMed;
Definir Numero nQtdOrc;
Definir Numero nQtdPar;
Definir Numero nSeqIpd;
Definir Numero nSeqMem;
Definir Alfa aSitOrc;
Definir Numero nSomFre;
Definir Numero nStatus;
Definir Numero nTaxFin;
Definir Numero nTemItem;
Definir Numero nTipFpg;
Definir Numero nTotCus;
Definir Numero nTotDsc;
Definir Numero nTotImp;
Definir Numero nTotOut;
Definir Numero nTotPro;
Definir Numero nVlrCff;
Definir Numero nVlrDs1;
Definir Numero nVlrDs2;
Definir Numero nVlrDs3;
Definir Numero nVlrDs4;
Definir Numero nVlrDs5;
Definir Numero nVlrDsc;
Definir Numero nVlrEnc;
Definir Numero nVlrFat;
Definir Numero nVlrFre;
Definir Numero nVlrIcm;
Definir Numero nVlrLiq;
Definir Numero nVlrLpr;
Definir Numero nVlrMar;
Definir Numero nVlrOut;
Definir Numero nVlrPif;
Definir Numero nVlrTaxa;
Definir Alfa aChvOri;
Definir Alfa aCodCpg;
Definir Alfa aCodDer;
Definir Alfa aCodPro;
Definir Alfa aCodTpr;
Definir Alfa aErro;
Definir Alfa aIdeSis;
Definir Alfa aMsg;
Definir Alfa aNomFat;
Definir Alfa aOrcBlo;
Definir Alfa aSeq;
Definir Alfa aSigUfs;
Definir Alfa aSomFre;
Definir Alfa aTipMem;
Definir Alfa C_T119OCT;
Definir Alfa C_TCOTFRE2;
Definir Alfa C_T119OCI;
Definir Alfa C_E028CPG;
Definir Alfa C_E066FPG;
Definir Alfa C_E066TOC;
Definir Alfa C_V081ITP;
Definir Alfa C_E075DER;

nCodEmp = calculaMargemOrcamento.CodEmp;
nCodFil = calculaMargemOrcamento.CodFil;
nNumOrc = calculaMargemOrcamento.NumOrc;
nStatus = 1;
aTipMem = "Orcamento";
aMsg = "Margem do orcamento calculada com sucesso.";
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  nStatus = 0;
  aMsg = "Informe empresa, filial e orcamento validos.";
}
Se (nStatus = 1)
{
  IniciarTransacao();
  /* Mesma ordem de bloqueio da simulacao: cabecalho, depois itens. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_MARABS = USU_MARABS WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
  Se (nStatus = 1)
  {
    ExecSQLEx("UPDATE USU_T119OCI SET USU_PERMAR = USU_PERMAR WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
    conferirSql();
  }
  Se (nStatus = 1)
  {
    buscarCabecalho();
  }
  Se (nStatus = 1)
  {
    IntParaAlfa(nNumOrc, aChvOri);
    LimpaEspacos(aChvOri);
    aChvOri = aChvOri + "|%";
    ExecSQLEx("DELETE FROM USU_TMEMCAL WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_TIPMEM = :aTipMem AND USU_CHVORI LIKE :aChvOri", nErro, aErro);
    conferirSql();
  }
  Se (nStatus = 1)
  {
    calcularItens();
  }
  Se (nStatus = 1)
  {
    ExecSQLEx("UPDATE USU_T119OCT SET USU_MARABS = :nMarAbs WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
    conferirSql();
  }
  Se (nStatus = 1)
  {
    FinalizarTransacao();
  }
  Senao
  {
    DesfazerTransacao();
  }
}
calculaMargemOrcamento.statusRetorno = nStatus;
calculaMargemOrcamento.mensagemRetorno = aMsg;

Funcao conferirSql();
{
  Se (nErro <> 0)
  {
    nStatus = 0;
    aMsg = "Falha ao gravar margem/memoria do orcamento: " + aErro;
  }
}

Funcao buscarCabecalho();
{
  SQL_Criar(C_T119OCT);
  SQL_UsarAbrangencia(C_T119OCT, 0);
  SQL_UsarSQLSenior2(C_T119OCT, 0);
  SQL_DefinirComando(C_T119OCT, "SELECT COALESCE(OCT.USU_CODCPG, ' ') AS aCodCpg, \
    COALESCE(OCT.USU_CODFPG, 0) AS nCodFpg, \
    COALESCE(OCT.USU_CODTRA, 0) AS nCodTra, \
    COALESCE(OCT.USU_SOMFRE, ' ') AS aSomFre, \
    COALESCE(OCT.USU_IDESIS, ' ') AS aIdeSis, \
    COALESCE(OCT.USU_VLRFRD, 0) AS nFreCab, \
    COALESCE(OCT.USU_VLRLIQ, 0) AS nLiqCab, \
    COALESCE(OCT.USU_VLRLPR, 0) AS nVlrLpr, \
    COALESCE(OCT.USU_NUMPED, 0) AS nNumPed, \
    COALESCE(OCT.USU_SITORC, ' ') AS aSitOrc, \
    COALESCE(OCT.USU_ORCBLO, ' ') AS aOrcBlo, \
    COALESCE(CLI.SIGUFS, ' ') AS aSigUfs \
    FROM USU_T119OCT OCT INNER JOIN E085CLI CLI ON CLI.CODCLI = OCT.USU_CODCLI \
    WHERE OCT.USU_CODEMP = :nCodEmp AND OCT.USU_CODFIL = :nCodFil AND OCT.USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_T119OCT);
  Se (SQL_EOF(C_T119OCT) = 0)
  {
    SQL_RetornarAlfa(C_T119OCT, "aCodCpg", aCodCpg);
    SQL_RetornarInteiro(C_T119OCT, "nCodFpg", nCodFpg);
    SQL_RetornarInteiro(C_T119OCT, "nCodTra", nCodTra);
    SQL_RetornarAlfa(C_T119OCT, "aSomFre", aSomFre);
    SQL_RetornarAlfa(C_T119OCT, "aIdeSis", aIdeSis);
    SQL_RetornarFlutuante(C_T119OCT, "nFreCab", nFreCab);
    SQL_RetornarFlutuante(C_T119OCT, "nLiqCab", nLiqCab);
    SQL_RetornarFlutuante(C_T119OCT, "nVlrLpr", nVlrLpr);
    SQL_RetornarInteiro(C_T119OCT, "nNumPed", nNumPed);
    SQL_RetornarAlfa(C_T119OCT, "aSitOrc", aSitOrc);
    SQL_RetornarAlfa(C_T119OCT, "aOrcBlo", aOrcBlo);
    SQL_RetornarAlfa(C_T119OCT, "aSigUfs", aSigUfs);
  }
  Senao
  {
    nStatus = 0;
    aMsg = "Orcamento ou cliente nao encontrado.";
  }
  SQL_FecharCursor(C_T119OCT);
  SQL_Destruir(C_T119OCT);
  Se (nStatus = 1)
  {
    Se ((nNumPed > 0) ou (aSitOrc = "5") ou (aSitOrc = "6") ou (aOrcBlo = "S"))
    {
      nStatus = 0;
      aMsg = "Orcamento bloqueado, integrado ou cancelado. Margem nao alterada.";
    }
    Senao
    {
      Se (nLiqCab <= 0)
      {
        nStatus = 0;
        aMsg = "Simule o orcamento com valor liquido positivo antes de calcular a margem.";
      }
    }
  }
  Se ((nStatus = 1) e ((aIdeSis = "B2B") ou (aIdeSis = "B2C")) e (nCodTra > 0))
  {
    SQL_Criar(C_TCOTFRE2);
    SQL_UsarAbrangencia(C_TCOTFRE2, 0);
    SQL_UsarSQLSenior2(C_TCOTFRE2, 0);
    SQL_DefinirComando(C_TCOTFRE2, "SELECT USU_VLRENT AS nFreReal FROM USU_TCOTFRE2 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_CODTRA = :nCodTra");
    SQL_DefinirInteiro(C_TCOTFRE2, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_TCOTFRE2, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_TCOTFRE2, "nNumOrc", nNumOrc);
    SQL_DefinirInteiro(C_TCOTFRE2, "nCodTra", nCodTra);
    SQL_AbrirCursor(C_TCOTFRE2);
    Se (SQL_EOF(C_TCOTFRE2) = 0)
    {
      SQL_RetornarFlutuante(C_TCOTFRE2, "nFreReal", nFreReal);
    }
    SQL_FecharCursor(C_TCOTFRE2);
    SQL_Destruir(C_TCOTFRE2);
    Se ((nFreReal > 0) e (nVlrLpr <= 0))
    {
      nStatus = 0;
      aMsg = "Valor liquido dos produtos invalido para ratear a cotacao do frete.";
    }
  }
}

Funcao buscarItem();
{
  SQL_Criar(C_T119OCI);
  SQL_UsarAbrangencia(C_T119OCI, 0);
  SQL_UsarSQLSenior2(C_T119OCI, 0);
  SQL_DefinirComando(C_T119OCI, "SELECT COALESCE(USU_SEQIPD, 0) AS nSeqIpd, \
    COALESCE(USU_CODPRO, ' ') AS aCodPro, \
    COALESCE(USU_CODDER, ' ') AS aCodDer, \
    COALESCE(USU_CODTPR, ' ') AS aCodTpr, \
    COALESCE(USU_PREUNI, 0) AS nPreUni, \
    COALESCE(USU_QTDORC, 0) AS nQtdOrc, \
    COALESCE(USU_VLRFRD, 0) AS nVlrFre, \
    COALESCE(USU_VLRLIQ, 0) AS nVlrLiq, \
    COALESCE(USU_VLRENC, 0) AS nVlrEnc, \
    COALESCE(USU_VLROUT, 0) AS nVlrOut, \
    COALESCE(USU_VLRDSC, 0) AS nVlrDsc, \
    COALESCE(USU_VLRDS1, 0) AS nVlrDs1, \
    COALESCE(USU_VLRDS2, 0) AS nVlrDs2, \
    COALESCE(USU_VLRDS3, 0) AS nVlrDs3, \
    COALESCE(USU_VLRDS4, 0) AS nVlrDs4, \
    COALESCE(USU_VLRDS5, 0) AS nVlrDs5, \
    COALESCE(USU_VLRICM, 0) AS nVlrIcm, \
    COALESCE(USU_ICMVDE, 0) AS nIcmVde, \
    COALESCE(USU_VLRPIF, 0) AS nVlrPif, \
    COALESCE(USU_VLRCFF, 0) AS nVlrCff \
    FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQIPD > :nSeqIpd \
    ORDER BY USU_SEQIPD");
  SQL_DefinirInteiro(C_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_T119OCI, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(C_T119OCI, "nSeqIpd", nSeqIpd);
  SQL_AbrirCursor(C_T119OCI);
  Se (SQL_EOF(C_T119OCI) = 0)
  {
    nTemItem = 1;
    SQL_RetornarInteiro(C_T119OCI, "nSeqIpd", nSeqIpd);
    SQL_RetornarAlfa(C_T119OCI, "aCodPro", aCodPro);
    SQL_RetornarAlfa(C_T119OCI, "aCodDer", aCodDer);
    SQL_RetornarAlfa(C_T119OCI, "aCodTpr", aCodTpr);
    SQL_RetornarFlutuante(C_T119OCI, "nPreUni", nPreUni);
    SQL_RetornarFlutuante(C_T119OCI, "nQtdOrc", nQtdOrc);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrFre", nVlrFre);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrLiq", nVlrLiq);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrEnc", nVlrEnc);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrOut", nVlrOut);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrDsc", nVlrDsc);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrDs1", nVlrDs1);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrDs2", nVlrDs2);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrDs3", nVlrDs3);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrDs4", nVlrDs4);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrDs5", nVlrDs5);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrIcm", nVlrIcm);
    SQL_RetornarFlutuante(C_T119OCI, "nIcmVde", nIcmVde);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrPif", nVlrPif);
    SQL_RetornarFlutuante(C_T119OCI, "nVlrCff", nVlrCff);
  }
  Senao
  {
    nTemItem = 0;
  }
  SQL_FecharCursor(C_T119OCI);
  SQL_Destruir(C_T119OCI);
}

Funcao calcularItens();
{
  buscarItem();
  Se (nTemItem = 0)
  {
    nStatus = 0;
    aMsg = "Orcamento sem itens para calcular a margem.";
  }
  Enquanto ((nTemItem = 1) e (nStatus = 1))
  {
    nSeqMem = 0;
    nVlrMar = 0;
    nPerMar = 0;
    nPreCus = 0;
    nTaxFin = 0;
    IntParaAlfa(nNumOrc, aChvOri);
    IntParaAlfa(nSeqIpd, aSeq);
    LimpaEspacos(aChvOri);
    LimpaEspacos(aSeq);
    aChvOri = aChvOri + "|" + aSeq;
    ArredondarValor(nPreUni, 4);
    Se ((nQtdOrc <= 0) ou (nPreUni <= 0))
    {
      nStatus = 0;
      aMsg = "Item " + aSeq + ": quantidade e preco devem ser positivos para calcular a margem.";
    }
    Se (nStatus = 1)
    {
      calcularFrete();
      calcularTaxa();
      LimpaEspacos(aCodTpr);
      Se (aCodTpr <> "")
      {
        buscarCusto();
        Se (nStatus = 1)
        {
          calcularMargem();
        }
      }
      Senao
      {
        nStatus = 0;
        aMsg = "Item " + aSeq + ": informe a tabela de preco para calcular a margem.";
      }
    }
    Se (nStatus = 1)
    {
      ExecSQLEx("UPDATE USU_T119OCI SET USU_VLRMAR = :nVlrMar, USU_PERMAR = :nPerMar, USU_PRECUS = :nPreCus, USU_TAXFIN = :nTaxFin WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQIPD = :nSeqIpd", nErro, aErro);
      conferirSql();
      /* Equivale ao SUM(CAST(percentual * peso AS NUMERIC(...,2))) do legado. */
      nPesoMar = nPerMar * (nVlrLiq / nLiqCab);
      ArredondarValor(nPesoMar, 2);
      nMarAbs = nMarAbs + nPesoMar;
    }
    Se (nStatus = 1)
    {
      buscarItem();
    }
  }
}

Funcao calcularFrete();
{
  nSomFre = 1;
  Se (aSomFre = "S")
  {
    nSomFre = 0;
  }
  Se (nFreReal > 0)
  {
    /* Cotacao e frete pago sao totais do documento: comparar antes do rateio. */
    nVlrFre = nFreReal;
    Se (aSomFre = "S")
    {
      nVlrFre = nFreReal - nFreCab;
      Se (nVlrFre < 0)
      {
        nVlrFre = 0;
      }
    }
    nSomFre = 1;
    nVlrFre = nVlrFre * (nVlrLiq / nVlrLpr);
    ArredondarValor(nVlrFre, 2);
  }
}

Funcao calcularTaxa();
{
  nTaxFin = 0;
  nQtdPar = 1;
  nPrzMed = 0;
  SQL_Criar(C_E028CPG);
  SQL_UsarAbrangencia(C_E028CPG, 0);
  SQL_UsarSQLSenior2(C_E028CPG, 0);
  SQL_DefinirComando(C_E028CPG, "SELECT USU_JRSMRG AS nTaxFin, QTDPAR AS nQtdPar, USU_PRZMAR AS nPrzMed \
    FROM E028CPG WHERE CODEMP = :nCodEmp AND CODCPG = :aCodCpg");
  SQL_DefinirInteiro(C_E028CPG, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(C_E028CPG, "aCodCpg", aCodCpg);
  SQL_AbrirCursor(C_E028CPG);
  Se (SQL_EOF(C_E028CPG) = 0)
  {
    SQL_RetornarFlutuante(C_E028CPG, "nTaxFin", nTaxFin);
    SQL_RetornarInteiro(C_E028CPG, "nQtdPar", nQtdPar);
    SQL_RetornarFlutuante(C_E028CPG, "nPrzMed", nPrzMed);
  }
  SQL_FecharCursor(C_E028CPG);
  SQL_Destruir(C_E028CPG);
  Se (nTaxFin = 0)
  {
    nCodOpe = 0;
    nTipFpg = 0;
    SQL_Criar(C_E066FPG);
    SQL_UsarAbrangencia(C_E066FPG, 0);
    SQL_UsarSQLSenior2(C_E066FPG, 0);
    SQL_DefinirComando(C_E066FPG, "SELECT CODOPE AS nCodOpe, TIPFPG AS nTipFpg FROM E066FPG \
      WHERE CODEMP = :nCodEmp AND CODFPG = :nCodFpg");
    SQL_DefinirInteiro(C_E066FPG, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_E066FPG, "nCodFpg", nCodFpg);
    SQL_AbrirCursor(C_E066FPG);
    Se (SQL_EOF(C_E066FPG) = 0)
    {
      SQL_RetornarInteiro(C_E066FPG, "nCodOpe", nCodOpe);
      SQL_RetornarInteiro(C_E066FPG, "nTipFpg", nTipFpg);
    }
    SQL_FecharCursor(C_E066FPG);
    SQL_Destruir(C_E066FPG);
    Se (((nTipFpg = 6) ou (nTipFpg = 7) ou (nTipFpg = 8)) e (nCodOpe > 0))
    {
      SQL_Criar(C_E066TOC);
      SQL_UsarAbrangencia(C_E066TOC, 0);
      SQL_UsarSQLSenior2(C_E066TOC, 0);
      SQL_DefinirComando(C_E066TOC, "SELECT PERREP AS nTaxFin FROM E066TOC WHERE CODOPE = :nCodOpe AND NUMPAR = :nQtdPar");
      SQL_DefinirInteiro(C_E066TOC, "nCodOpe", nCodOpe);
      SQL_DefinirInteiro(C_E066TOC, "nQtdPar", nQtdPar);
      SQL_AbrirCursor(C_E066TOC);
      Se (SQL_EOF(C_E066TOC) = 0)
      {
        SQL_RetornarFlutuante(C_E066TOC, "nTaxFin", nTaxFin);
      }
      SQL_FecharCursor(C_E066TOC);
      SQL_Destruir(C_E066TOC);
    }
  }
  Senao
  {
    aNomFat = "Prazo Médio";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nPrzMed;
    gravarMemoria();
    aNomFat = "Taxa Financeira por Dia";
    nBasCal = nTaxFin;
    nAlqFat = 30;
    nVlrFat = nTaxFin / 30;
    ArredondarValor(nVlrFat, 3);
    gravarMemoria();
    nTaxFin = (nTaxFin / 30) * nPrzMed;
    ArredondarValor(nTaxFin, 3);
    aNomFat = "Tx. Financ. * Prazo Médio";
    nBasCal = nVlrFat;
    nAlqFat = nPrzMed;
    nVlrFat = nTaxFin;
    gravarMemoria();
  }
}

Funcao buscarCusto();
{
  nPreCus = 0;
  nPerRed = 0;
  nCusFor = 0;
  SQL_Criar(C_V081ITP);
  SQL_UsarAbrangencia(C_V081ITP, 0);
  SQL_UsarSQLSenior2(C_V081ITP, 0);
  SQL_DefinirComando(C_V081ITP, "SELECT V.PRECUS AS nPreCus, I.USU_PERRED AS nPerRed \
    FROM USU_V081ITP V INNER JOIN E081ITP I ON I.CODEMP = V.CODEMP \
    AND I.CODTPR = V.CODTPR AND I.DATINI = V.DATINI AND I.CODPRO = V.CODPRO \
    AND I.CODDER = V.CODDER AND I.QTDMAX = V.QTDMAX \
    WHERE V.CODEMP = :nCodEmp AND V.CODTPR = :aCodTpr \
    AND V.CODPRO = :aCodPro AND V.CODDER = :aCodDer AND V.QTDMAX >= :nQtdOrc \
    ORDER BY V.QTDMAX");
  SQL_DefinirInteiro(C_V081ITP, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(C_V081ITP, "aCodTpr", aCodTpr);
  SQL_DefinirAlfa(C_V081ITP, "aCodPro", aCodPro);
  SQL_DefinirAlfa(C_V081ITP, "aCodDer", aCodDer);
  SQL_DefinirFlutuante(C_V081ITP, "nQtdOrc", nQtdOrc);
  SQL_AbrirCursor(C_V081ITP);
  Se (SQL_EOF(C_V081ITP) = 0)
  {
    SQL_RetornarFlutuante(C_V081ITP, "nPreCus", nPreCus);
    SQL_RetornarFlutuante(C_V081ITP, "nPerRed", nPerRed);
  }
  SQL_FecharCursor(C_V081ITP);
  SQL_Destruir(C_V081ITP);
  /* Prioridade do custo de ultima entrada preservada; derivacao do item. */
  SQL_Criar(C_E075DER);
  SQL_UsarAbrangencia(C_E075DER, 0);
  SQL_UsarSQLSenior2(C_E075DER, 0);
  SQL_DefinirComando(C_E075DER, "SELECT COALESCE(PREUEN, 0) AS nPreCus, COALESCE(USU_PREUEN, 0) AS nCusFor FROM E075DER \
    WHERE CODEMP = :nCodEmp AND CODPRO = :aCodPro AND CODDER = :aCodDer");
  SQL_DefinirInteiro(C_E075DER, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(C_E075DER, "aCodPro", aCodPro);
  SQL_DefinirAlfa(C_E075DER, "aCodDer", aCodDer);
  SQL_AbrirCursor(C_E075DER);
  Se (SQL_EOF(C_E075DER) = 0)
  {
    SQL_RetornarFlutuante(C_E075DER, "nPreCus", nPreCus);
    SQL_RetornarFlutuante(C_E075DER, "nCusFor", nCusFor);
    Se (((aSigUfs <> "PR") ou (nCodFil = 4)) e (nCusFor > 0))
    {
      nPreCus = nCusFor;
    }
  }
  SQL_FecharCursor(C_E075DER);
  SQL_Destruir(C_E075DER);
}

Funcao gravarMemoria();
{
  Se (nStatus = 1)
  {
    nSeqMem++;
    ExecSQLEx("INSERT INTO USU_TMEMCAL (USU_TIPMEM, USU_CODEMP, USU_CODFIL, USU_CHVORI, USU_SEQMEM, USU_NOMFAT, USU_BASCAL, USU_ALQFAT, USU_VLRFAT) VALUES (:aTipMem, :nCodEmp, :nCodFil, :aChvOri, :nSeqMem, :aNomFat, :nBasCal, :nAlqFat, :nVlrFat)", nErro, aErro);
    conferirSql();
  }
}

Funcao calcularMargem();
{
  aNomFat = "Preço de Custo";
  nBasCal = 0;
  nAlqFat = 0;
  nVlrFat = nPreCus;
  gravarMemoria();

  Se (nPerRed > 0)
  {
    nBasCal = nPreCus;
    nPreCus = nPreCus - (nPreCus * (nPerRed/100));

    aNomFat = "Redutor no Preço";
    nAlqFat = nPerRed;
    nVlrFat = nPreCus;
    gravarMemoria();
  }
  nTotCus   = nPreCus * nQtdOrc;

  aNomFat = "Total Custos";
  nBasCal = nPreCus;
  nAlqFat = nQtdOrc;
  nVlrFat = nTotCus;
  gravarMemoria();

  nTotPro  = nPreUni * nQtdOrc;

  aNomFat = "Valor Venda";
  nBasCal = nPreUni;
  nAlqFat = nQtdOrc;
  nVlrFat = nTotPro;
  gravarMemoria();

  Se (nSomFre=1)
  {
    nBasCal = ((nTotPro + nVlrFre) - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5));
    nVlrTaxa = ((nTotPro + nVlrFre) - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5)) * (nTaxFin/100);
  }
  Senao
  {
    nBasCal = (nTotPro  - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5));
    nVlrTaxa = (nTotPro  - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5)) * (nTaxFin/100);
  }
  ArredondarValor(nVlrTaxa,2);
  Se (nVlrTaxa > 0)
  {
    aNomFat = "Valor Taxa Financeira";
    nAlqFat = nTaxFin;
    nVlrFat = nVlrTaxa;
    gravarMemoria();
  }
  nTotImp = nVlrIcm + nVlrPif + nVlrCff + nIcmVde;
  ArredondarValor(nTotImp,2);
  Se (nVlrIcm > 0)
  {
    aNomFat = "ICMS";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nVlrIcm;
    gravarMemoria();
  }
  Se (nVlrPif > 0)
  {
    aNomFat = "PIS";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nVlrPif;
    gravarMemoria();
  }
  Se (nVlrCff > 0)
  {
    aNomFat = "COFINS";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nVlrCff;
    gravarMemoria();
  }
  Se (nIcmVde > 0)
  {
    aNomFat = "ICMS ST";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nIcmVde;
    gravarMemoria();
  }

  aNomFat = "Total Impostos";
  nBasCal = 0;
  nAlqFat = 0;
  nVlrFat = nTotImp;
  gravarMemoria();

  nTotDsc = nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5;
  ArredondarValor(nTotDsc,2);
  Se (nTotDsc > 0)
  {
    aNomFat = "Total Descontos";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nTotDsc;
    gravarMemoria();
  }
  nTotOut   = nVlrOut + nVlrEnc + nVlrTaxa;
  ArredondarValor(nTotOut,2);
  Se ((nVlrOut + nVlrEnc)>0)
  {
    aNomFat = "Total Outros Acrésc.";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nVlrOut + nVlrEnc;
    gravarMemoria();
  }
  Se (nSomFre=1)
  {
    nTotOut = nTotOut + nVlrFre;

    aNomFat = "Valor Frete";
    nBasCal = 0;
    nAlqFat = 0;
    nVlrFat = nVlrFre;
    gravarMemoria();
  }

  aNomFat = "Total Custo";
  nBasCal = 0;
  nAlqFat = 0;
  nVlrFat = nTotImp + nTotOut + nTotCus;
  ArredondarValor(nVlrFat,2);
  gravarMemoria();

  nMarTot = nTotPro - nTotCus - nTotOut - nTotDsc - nTotImp;
  ArredondarValor(nMarTot,2);

  aNomFat = "Margem Líquida";
  nBasCal = 0;
  nAlqFat = 0;
  nVlrFat = nMarTot;
  gravarMemoria();

  nVlrMar = nMarTot / nQtdOrc;
  ArredondarValor(nVlrMar,2);

  aNomFat = "Margem Por item";
  nBasCal = nMarTot;
  nAlqFat = nQtdOrc;
  nVlrFat = nVlrMar;
  gravarMemoria();

  nPerMar = ((nMarTot / nTotPro) *100);
  ArredondarValor(nPerMar,2);

  aNomFat = "Resultado Margem -----------------------";
  nBasCal = nMarTot;
  nAlqFat = nTotPro;
  nVlrFat = nPerMar;
  gravarMemoria();

  Se (nVlrMar>99999999.99)
  {
    nVlrMar=99999999.99;
  }
  Se (nVlrMar<-99999999.99)
  {
    nVlrMar=-99999999.99;
  }

  Se (nPerMar > 999.99)
  {
    nPerMar = 999.99;
  }
  Se (nPerMar < -999.99)
  {
    nPerMar = -999.99;
  }
}
