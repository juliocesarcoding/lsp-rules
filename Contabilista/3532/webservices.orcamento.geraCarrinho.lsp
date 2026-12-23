/*
  Chamado 3532 - 17/12/2026
  Webservice com.senior.cwb.orcamento.geraCarrinho
  Entradas numericas: CodEmp, CodFil, NumOrc. Alfa: HashSession e Acao.
  G ou vazio gera o catalogo. F confirma o bipe por GUID.
  C confirma as marcacoes do usuario no orcamento, inclusive de pesquisas anteriores.
  Saidas: statusRetorno (1/0), mensagemRetorno (alfa).
  Gera o catalogo. A selecao e a inclusao no orcamento sao etapas distintas.
*/
Definir Alfa C_USU_T119OCT;
Definir Alfa C_USU_T119CAR;
Definir Alfa C_USU_VCONCLI;
Definir Alfa C_USU_TNEGTPR;
Definir Alfa aTabela;
Definir Funcao contextoFiscal();
Definir Alfa aAcao;
Definir Alfa aHash;
Definir Alfa aUsuarioCar;
Definir Alfa aHashLinha;
Definir Alfa aCodPro;
Definir Alfa aCodDep;
Definir Alfa aDepEst;
Definir Alfa aUniMed;
Definir Alfa aCplIpc;
Definir Alfa aPedCab;
Definir Alfa aPedCli;
Definir Alfa aSeqPcl;
Definir Alfa aTnsPro;
Definir Alfa aRetTns;
Definir Alfa aFatItem;
Definir Alfa aOrigem;
Definir Alfa aSigUfs;
Definir Alfa aConFin;
Definir Alfa aCliCon;
Definir Data dDatSuf;
Definir Alfa C_USU_T119OCI;
Definir Alfa C_USU_V081ITP;
Definir Alfa C_E210EST;
Definir Alfa C_E085CLI;
Definir Alfa C_E019SUB;
Definir Alfa C_E001TNS;
Definir Funcao confirmar();
Definir Funcao incluirItem();
Definir Funcao conferirPreco();
Definir Funcao conferirSaldo();
Definir Funcao sugerirTransacao();
Definir Alfa aTipFat;
Definir Alfa aCodRam;
Definir Alfa aTprCon;
Definir Alfa aPadrao;
Definir Alfa aCodTpr;
Definir Alfa aPreCon;
Definir Alfa aErro;
Definir Alfa aMsg;
Definir Data dHoje;
Definir Funcao lerOrcamento();
Definir Funcao buscarTabelas();
Definir Funcao gerarFaixas();

nCodEmp = geraCarrinho.CodEmp;
nCodFil = geraCarrinho.CodFil;
nNumOrc = geraCarrinho.NumOrc;
aHash = geraCarrinho.HashSession;
aAcao = geraCarrinho.Acao;
nStatus = 0;
nErro = 0;
LimpaEspacos(aAcao);
LimpaEspacos(aHash);
Se (aAcao = "")
{
  aAcao = "G";
}
dHoje = DatSis;

Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  aMsg = "Informe empresa, filial e numero do orcamento.";
}
Senao Se (((aAcao <> "G") e (aAcao <> "F") e (aAcao <> "C")) ou
          ((aAcao = "C") e (CodUsu <= 0)) ou
          ((aAcao = "F") e (aHash = "")))
{
  aMsg = "Acao invalida ou confirmacao sem sessao.";
}
Senao
{
  IniciarTransacao();
  @ Mesma trava usada pela simulacao e pela liberacao. @
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SITORC = '1' \
    AND COALESCE(USU_ORCBLO, 'N') <> 'S'", nErro, aErro);
  Se (nErro = 0)
  {
    lerOrcamento();
  }
  Se ((nErro = 0) e (nCodCli > 0))
  {
    buscarTabelas();
  }
  Se ((nErro = 0) e (nCodCli > 0) e ((aAcao = "F") ou (aAcao = "C")))
  {
    contextoFiscal();
    Se (nErro = 0)
    {
      confirmar();
    }
  }
  Se ((nErro = 0) e (nCodCli > 0) e (aAcao = "G"))
  {
    @ A grade atribui o hash ao selecionar. Preservar outras sessoes. @
    ExecSQLEx("DELETE FROM USU_T119CAR \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_PROSEL = 'F' \
      AND (TRIM(USU_HASH) IS NULL OR USU_HASH = :aHash)", nErro, aErro);
    Se ((nErro = 0) e (aTprCon <> "") e (aTprCon <> " "))
    {
      aCodTpr = aTprCon;
      aPreCon = "Sim";
      nCliente = nCliCon;
      gerarFaixas();
    }
    Se (nErro = 0)
    {
      aCodTpr = aPadrao;
      aPreCon = "Não";
      nCliente = nCodCli;
      gerarFaixas();
    }
    Se (nErro = 0)
    {
      SQL_Criar(C_USU_T119CAR);
      SQL_UsarAbrangencia(C_USU_T119CAR, 0);
      SQL_UsarSQLSenior2(C_USU_T119CAR, 0);
      SQL_DefinirComando(C_USU_T119CAR, "SELECT USU_CODPRO FROM USU_T119CAR \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNumOrc AND ROWNUM = 1");
      SQL_DefinirInteiro(C_USU_T119CAR, "nCodEmp", nCodEmp);
      SQL_DefinirInteiro(C_USU_T119CAR, "nCodFil", nCodFil);
      SQL_DefinirInteiro(C_USU_T119CAR, "nNumOrc", nNumOrc);
      SQL_AbrirCursor(C_USU_T119CAR);
      Se (SQL_EOF(C_USU_T119CAR) <> 0)
      {
        nErro = 1;
        aErro = "Nenhum produto encontrado. Confira as tabelas de preco.";
      }
      SQL_FecharCursor(C_USU_T119CAR);
      SQL_Destruir(C_USU_T119CAR);
    }
    Se (nErro = 0)
    {
      ExecSQLEx("UPDATE USU_T119OCT SET USU_DATCAR = :dHoje \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNumOrc", nErro, aErro);
    }
  }
  Se ((nErro <> 0) ou (nCodCli <= 0))
  {
    DesfazerTransacao();
    aMsg = "Confira o cliente, a situacao, o bloqueio e a fila do orcamento.";
    Se (nErro <> 0)
    {
      aMsg = "Carrinho: " + aErro;
    }
  }
  Senao
  {
    FinalizarTransacao();
    nStatus = 1;
    aMsg = "Carrinho do orcamento atualizado.";
    Se ((aAcao = "F") ou (aAcao = "C"))
    {
      aMsg = "Itens incluidos. Simule novamente o orcamento.";
    }
  }
}
geraCarrinho.statusRetorno = nStatus;
geraCarrinho.mensagemRetorno = aMsg;

Funcao lerOrcamento();
{
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_CODCLI, USU_TIPFAT, \
    USU_CLICON, USU_PEDCLI, USU_TNSPRO, USU_ORCORI, USU_FILORI \
    FROM USU_T119OCT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SITORC = '1' \
    AND COALESCE(USU_ORCBLO, 'N') <> 'S' \
    AND NOT EXISTS (SELECT 1 FROM USU_T119INT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc)");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 0)
  {
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CODCLI", nCodCli);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TIPFAT", aTipFat);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CLICON", nCliCon);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_PEDCLI", aPedCab);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TNSPRO", aTnsPro);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_ORCORI", nOrcOri);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_FILORI", nFilOri);
    LimpaEspacos(aPedCab);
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

Funcao gerarFaixas();
{
  @ Preservar a faixa selecionada. Nunca misturar duas tabelas no produto. @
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
      AND NOT EXISTS (SELECT 1 FROM USU_T119CAR \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNumOrc \
        AND USU_CODPRO = ITP.CODPRO \
        AND (USU_CODTPR <> ITP.CODTPR OR USU_QTDMAX = ITP.QTDMAX))",
    nErro, aErro);
}

Funcao confirmar();
{
  SQL_Criar(C_USU_T119OCI);
  SQL_UsarAbrangencia(C_USU_T119OCI, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
  SQL_DefinirComando(C_USU_T119OCI, "SELECT SUM(X.ativo) AS nItens, MAX(X.seq) AS nSeqItem FROM ( \
    SELECT COUNT(*) AS ativo, COALESCE(MAX(USU_SEQIPD), 0) AS seq FROM USU_T119OCI \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    UNION ALL SELECT 0, COALESCE(MAX(P.SEQIPD), 0) FROM USU_T119OCT O \
    JOIN E120IPD P ON P.CODEMP = O.USU_CODEMP AND P.CODFIL = O.USU_CODFIL AND P.NUMPED = O.USU_NUMPED \
    WHERE O.USU_CODEMP = :nCodEmp AND O.USU_CODFIL = :nCodFil \
    AND O.USU_NUMORC = :nNumOrc AND O.USU_NUMPED > 0) X");
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCI);
  SQL_RetornarInteiro(C_USU_T119OCI, "nItens", nItens);
  SQL_RetornarInteiro(C_USU_T119OCI, "nSeqItem", nSeqItem);
  SQL_FecharCursor(C_USU_T119OCI);
  SQL_Destruir(C_USU_T119OCI);

  @ O filtro visual nao limita o lote. Bloquear somente a selecao atual. @
  Se (aAcao = "C")
  {
    IntParaAlfa(CodUsu, aUsuarioCar);
    LimpaEspacos(aUsuarioCar);
    aHash = "K" + aUsuarioCar + ":%";
  }
  SQL_Criar(C_USU_T119CAR);
  SQL_UsarAbrangencia(C_USU_T119CAR, 0);
  SQL_UsarSQLSenior2(C_USU_T119CAR, 0);
  SQL_DefinirComando(C_USU_T119CAR, "SELECT USU_CODPRO, USU_QTDMAX, \
    USU_PROQTD, USU_PROPRE, USU_CODTPR, USU_PREANT, USU_PEDCLI, USU_SEQPCL, USU_HASH \
    FROM USU_T119CAR WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    AND ((:aAcao = 'C' AND USU_HASH LIKE :aHash) \
      OR (:aAcao = 'F' AND USU_HASH = :aHash AND USU_HASH NOT LIKE 'K%')) \
    AND USU_PROSEL = 'T' \
    AND COALESCE(USU_ADDPED, 'N') <> 'S' \
    ORDER BY USU_SEQPCL, USU_CODPRO, USU_QTDMAX FOR UPDATE");
  SQL_DefinirInteiro(C_USU_T119CAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119CAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119CAR, "nNumOrc", nNumOrc);
  SQL_DefinirAlfa(C_USU_T119CAR, "aHash", aHash);
  SQL_DefinirAlfa(C_USU_T119CAR, "aAcao", aAcao);
  SQL_AbrirCursor(C_USU_T119CAR);
  Se (SQL_EOF(C_USU_T119CAR) <> 0)
  {
    nErro = 1;
    aErro = "Selecione produtos nesta sessao antes de confirmar.";
    Se (aAcao = "C")
      aErro = "Nenhum produto marcado para este usuario e orcamento. Confira a gravacao da grade.";
  }
  Enquanto ((SQL_EOF(C_USU_T119CAR) = 0) e (nErro = 0))
  {
    SQL_RetornarAlfa(C_USU_T119CAR, "USU_CODPRO", aCodPro);
    SQL_RetornarAlfa(C_USU_T119CAR, "USU_HASH", aHashLinha);
    SQL_RetornarAlfa(C_USU_T119CAR, "USU_CODTPR", aCodTpr);
    SQL_RetornarFlutuante(C_USU_T119CAR, "USU_QTDMAX", nQtdMax);
    SQL_RetornarFlutuante(C_USU_T119CAR, "USU_PROQTD", nQtdOrc);
    SQL_RetornarFlutuante(C_USU_T119CAR, "USU_PROPRE", nPreUni);
    SQL_RetornarFlutuante(C_USU_T119CAR, "USU_PREANT", nUltPre);
    SQL_RetornarAlfa(C_USU_T119CAR, "USU_PEDCLI", aPedCli);
    SQL_RetornarInteiro(C_USU_T119CAR, "USU_SEQPCL", nSeqPcl);
    nItens = nItens + 1;
    nSeqItem = nSeqItem + 1;
    Se (nSeqItem > 9999)
    {
      nErro = 1;
      aErro = "Limite de sequencias do pedido atingido.";
    }
    Senao Se (nItens > 100)
    {
      nErro = 1;
      aErro = "O limite da simulacao e de 100 itens por orcamento.";
    }
    Senao Se ((nQtdOrc <= 0) ou (nPreUni <= 0))
    {
      nErro = 1;
      aErro = "Informe quantidade e preco positivos.";
    }
    Senao
    {
      conferirPreco();
    }
    Se (nErro = 0)
    {
      sugerirTransacao();
      conferirSaldo();
    }
    Se (nErro = 0)
    {
      incluirItem();
    }
    Se (nErro <> 0)
    {
      aErro = aCodPro + " - " + aErro;
    }
    Senao
    {
      SQL_Proximo(C_USU_T119CAR);
    }
  }
  SQL_FecharCursor(C_USU_T119CAR);
  SQL_Destruir(C_USU_T119CAR);
  Se (nErro = 0)
  {
    @ Impedir liberacao com totais da simulacao anterior. @
    ExecSQLEx("UPDATE USU_T119OCT SET USU_VLRLIQ = 0, USU_MARABS = 0 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc", nErro, aErro);
  }
}

Funcao incluirItem();
{
  LimpaEspacos(aPedCli);
  Se ((aPedCli = "") ou (aPedCli = "0"))
  {
    aPedCli = aPedCab;
  }
  aSeqPcl = " ";
  Se ((aPedCli <> "") e (aPedCli <> "0"))
  {
    Se (nSeqPcl <= 0)
    {
      nSeqPcl = nSeqItem;
    }
    IntParaAlfa(nSeqPcl, aSeqPcl);
  }
  Senao
  {
    aPedCli = " ";
  }
  ExecSQLEx("INSERT INTO USU_T119OCI \
    (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQIPD, USU_CODPRO, \
     USU_CODDER, USU_CODDEP, USU_TNSPRO, USU_CODTPR, USU_QTDORC, \
     USU_QTDABE, USU_PREUNI, USU_ULTPRE, USU_PEDCLI, USU_SEQPCL, \
     USU_UNIMED, USU_CPLIPC, USU_SITIPD) \
    VALUES (:nCodEmp, :nCodFil, :nNumOrc, :nSeqItem, :aCodPro, ' ', \
      :aCodDep, :aRetTns, :aCodTpr, :nQtdOrc, :nQtdOrc, :nPreUni, \
      :nUltPre, :aPedCli, :aSeqPcl, :aUniMed, :aCplIpc, '1')", nErro, aErro);
  Se (nErro = 0)
  {
    ExecSQLEx("UPDATE USU_T119CAR SET USU_PROSEL = 'F', USU_HASH = ' ', \
      USU_PROQTD = 1, USU_PEDCLI = ' ', USU_SEQPCL = 0, USU_ADDPED = 'N' \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
      AND USU_QTDMAX = :nQtdMax AND USU_HASH = :aHashLinha \
      AND USU_PROSEL = 'T'", nErro, aErro);
  }
}

Funcao conferirPreco();
{
  @ Considerar as linhas anteriores do mesmo produto, inclusive deste lote. @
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
  nTotal = nAnterior + nQtdOrc;

  @ Revalidar a prioridade do contrato antes de aceitar o preco exibido. @
  SQL_Criar(C_USU_V081ITP);
  SQL_UsarAbrangencia(C_USU_V081ITP, 0);
  SQL_UsarSQLSenior2(C_USU_V081ITP, 0);
  SQL_DefinirComando(C_USU_V081ITP, "SELECT ITP.CODTPR, ITP.PREBAS, \
    ITP.QTDMAX, PRO.UNIMED, PRO.DESPRO, PRO.DEPPAD \
    FROM USU_V081ITP ITP INNER JOIN E075PRO PRO \
    ON PRO.CODEMP = ITP.CODEMP AND PRO.CODPRO = ITP.CODPRO \
    WHERE ITP.CODEMP = :nCodEmp AND ITP.CODPRO = :aCodPro \
    AND ITP.CODDER = ' ' AND ITP.CODTPR IN (:aPadrao, :aTprCon) \
    ORDER BY CASE WHEN ITP.CODTPR = :aTprCon THEN 0 ELSE 1 END, \
    ITP.QTDMAX");
  SQL_DefinirInteiro(C_USU_V081ITP, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(C_USU_V081ITP, "aCodPro", aCodPro);
  SQL_DefinirAlfa(C_USU_V081ITP, "aPadrao", aPadrao);
  SQL_DefinirAlfa(C_USU_V081ITP, "aTprCon", aTprCon);
  SQL_AbrirCursor(C_USU_V081ITP);
  nValido = 0;
  aCodDep = "";
  Enquanto ((SQL_EOF(C_USU_V081ITP) = 0) e (nValido = 0))
  {
    SQL_RetornarAlfa(C_USU_V081ITP, "CODTPR", aTabela);
    SQL_RetornarFlutuante(C_USU_V081ITP, "QTDMAX", nFaixa);
    Se ((nFaixa >= nTotal) ou (aTabela <> aCodTpr))
    {
      aUniMed = "";
      aCplIpc = "";
      SQL_RetornarFlutuante(C_USU_V081ITP, "PREBAS", nPreco);
      SQL_RetornarAlfa(C_USU_V081ITP, "UNIMED", aUniMed);
      SQL_RetornarAlfa(C_USU_V081ITP, "DESPRO", aCplIpc);
      SQL_RetornarAlfa(C_USU_V081ITP, "DEPPAD", aCodDep);
      LimpaEspacos(aUniMed);
      LimpaEspacos(aCplIpc);
      LimpaEspacos(aCodDep);
      nValido = -1;
      Se ((aTabela = aCodTpr) e (nPreco = nPreUni) e (nFaixa = nQtdMax)
          e (aUniMed <> "") e (aCplIpc <> ""))
      {
        nValido = 1;
      }
    }
    Senao
    {
      SQL_Proximo(C_USU_V081ITP);
    }
  }
  SQL_FecharCursor(C_USU_V081ITP);
  SQL_Destruir(C_USU_V081ITP);
  Se (nValido <> 1)
  {
    nErro = 1;
    aErro = "Confira cadastro, tabela, preco e faixa da quantidade acumulada.";
  }
}

Funcao conferirSaldo();
{
  Se ((aRetTns = "") ou (aCodDep = ""))
  {
    nErro = 1;
    aErro = "Transacao ou deposito nao encontrado.";
  }
  Se ((nErro = 0) e (aFatItem <> "D"))
  {
    aDepEst = aCodDep;
    Se ((aFatItem = "T") e (nCodFil = 4))
    {
      aDepEst = "104";
    }
    SQL_Criar(C_E210EST);
    SQL_UsarAbrangencia(C_E210EST, 0);
    SQL_UsarSQLSenior2(C_E210EST, 0);
    SQL_DefinirComando(C_E210EST, "SELECT \
      QTDEST - QTDBLO - QTDRES - QTDRAE AS nSaldo FROM E210EST \
      WHERE CODEMP = :nCodEmp AND CODPRO = :aCodPro \
      AND CODDEP = :aDepEst AND CODDER = ' '");
    SQL_DefinirInteiro(C_E210EST, "nCodEmp", nCodEmp);
    SQL_DefinirAlfa(C_E210EST, "aCodPro", aCodPro);
    SQL_DefinirAlfa(C_E210EST, "aDepEst", aDepEst);
    SQL_AbrirCursor(C_E210EST);
    nSaldo = 0;
    Se (SQL_EOF(C_E210EST) = 0)
    {
      SQL_RetornarFlutuante(C_E210EST, "nSaldo", nSaldo);
    }
    SQL_FecharCursor(C_E210EST);
    SQL_Destruir(C_E210EST);
    Se (nSaldo < nTotal)
    {
      nErro = 1;
      aErro = "Saldo insuficiente no deposito " + aDepEst;
    }
  }
}

Funcao contextoFiscal();
{
  aFatItem = aTipFat;
  LimpaEspacos(aFatItem);
  LimpaEspacos(aTnsPro);
  Se (aFatItem = "")
  {
    aFatItem = "N";
  }
  SQL_Criar(C_E085CLI);
  SQL_UsarAbrangencia(C_E085CLI, 0);
  SQL_UsarSQLSenior2(C_E085CLI, 0);
  SQL_DefinirComando(C_E085CLI, "SELECT CLI.SIGUFS, CLI.CODRAM, CLI.CLICON, \
    CLI.ZONFRA, CLI.DATSUF, HCL.CONFIN, \
    CASE WHEN CLI.CODSUF IS NULL THEN 1 ELSE 0 END AS nNulSuf \
    FROM E085CLI CLI INNER JOIN E085HCL HCL ON HCL.CODCLI = CLI.CODCLI \
    WHERE CLI.CODCLI = :nCodCli AND HCL.CODEMP = :nCodEmp \
    AND HCL.CODFIL = :nCodFil");
  SQL_DefinirInteiro(C_E085CLI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E085CLI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E085CLI, "nCodCli", nCodCli);
  SQL_AbrirCursor(C_E085CLI);
  Se (SQL_EOF(C_E085CLI) = 0)
  {
    SQL_RetornarAlfa(C_E085CLI, "SIGUFS", aSigUfs);
    SQL_RetornarAlfa(C_E085CLI, "CODRAM", aCodRam);
    SQL_RetornarAlfa(C_E085CLI, "CLICON", aCliCon);
    SQL_RetornarAlfa(C_E085CLI, "CONFIN", aConFin);
    SQL_RetornarInteiro(C_E085CLI, "ZONFRA", nZonFra);
    SQL_RetornarInteiro(C_E085CLI, "nNulSuf", nNulSuf);
    SQL_RetornarData(C_E085CLI, "DATSUF", dDatSuf);
    Se ((nZonFra >= 1) e (nZonFra <= 3) e (nNulSuf = 0) e (dDatSuf <> 0))
    {
      nZfm = 1;
    }
  }
  Senao
  {
    nErro = 1;
    aErro = "Confira o cadastro do cliente na filial.";
  }
  SQL_FecharCursor(C_E085CLI);
  SQL_Destruir(C_E085CLI);
  Se ((aFatItem = "N") e (nOrcOri > 0))
  {
    SQL_Criar(C_USU_T119OCT);
    SQL_UsarAbrangencia(C_USU_T119OCT, 0);
    SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
    SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_TIPFAT FROM USU_T119OCT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nFilOri \
      AND USU_NUMORC = :nOrcOri");
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_T119OCT, "nFilOri", nFilOri);
    SQL_DefinirInteiro(C_USU_T119OCT, "nOrcOri", nOrcOri);
    SQL_AbrirCursor(C_USU_T119OCT);
    Se (SQL_EOF(C_USU_T119OCT) = 0)
    {
      SQL_RetornarAlfa(C_USU_T119OCT, "USU_TIPFAT", aOrigem);
    }
    SQL_FecharCursor(C_USU_T119OCT);
    SQL_Destruir(C_USU_T119OCT);
  }
  Se (aFatItem = "SC")
  {
    SQL_Criar(C_E001TNS);
    SQL_UsarAbrangencia(C_E001TNS, 0);
    SQL_UsarSQLSenior2(C_E001TNS, 0);
    SQL_DefinirComando(C_E001TNS, "SELECT COUNT(*) AS nSac \
      FROM E001TNS WHERE CODEMP = :nCodEmp AND CODTNS = :aTnsPro \
      AND USU_DSPSAC = 'S'");
    SQL_DefinirInteiro(C_E001TNS, "nCodEmp", nCodEmp);
    SQL_DefinirAlfa(C_E001TNS, "aTnsPro", aTnsPro);
    SQL_AbrirCursor(C_E001TNS);
    SQL_RetornarInteiro(C_E001TNS, "nSac", nSac);
    SQL_FecharCursor(C_E001TNS);
    SQL_Destruir(C_E001TNS);
  }
}

@ Mesmos tipos e depositos de AdicionarItemAoOrcamento, sem NumPed. @
Funcao sugerirTransacao();
{
  aRetTns = "90100";
  Se (nZfm = 1)
  {
    aRetTns = "90115";
  }
  Se ((aFatItem = "N") e (aSigUfs <> "PR") e (aCodRam <> "R")
      e (aConFin = "S") e (aCliCon = "S"))
  {
    SQL_Criar(C_E019SUB);
    SQL_UsarAbrangencia(C_E019SUB, 0);
    SQL_UsarSQLSenior2(C_E019SUB, 0);
    SQL_DefinirComando(C_E019SUB, "SELECT PRO.CODPRO FROM E075PRO PRO \
      INNER JOIN E019SUB SUB ON SUB.CODEMP = PRO.CODEMP \
      AND SUB.CODTST = PRO.CODTST WHERE PRO.CODEMP = :nCodEmp \
      AND PRO.CODPRO = :aCodPro AND PRO.CODTST <> 'IND' \
      AND SUB.CODFIL = :nCodFil AND SUB.SIGUFS = :aSigUfs \
      AND SUB.APLSUB = 'S'");
    SQL_DefinirInteiro(C_E019SUB, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_E019SUB, "nCodFil", nCodFil);
    SQL_DefinirAlfa(C_E019SUB, "aCodPro", aCodPro);
    SQL_DefinirAlfa(C_E019SUB, "aSigUfs", aSigUfs);
    SQL_AbrirCursor(C_E019SUB);
    Se (SQL_EOF(C_E019SUB) = 0)
    {
      aRetTns = "90110";
      Se (aTnsPro = "90117")
      {
        aRetTns = "901AC";
      }
      Se (nZfm = 1)
      {
        aRetTns = "9015C";
      }
    }
    SQL_FecharCursor(C_E019SUB);
    SQL_Destruir(C_E019SUB);
  }
  Se ((aFatItem = "N") e (aTnsPro <> "90100") e (aTnsPro <> "90110"))
  {
    Se (aOrigem = "T")
    {
      aRetTns = "9012T";
    }
    Se (aOrigem = "A")
    {
      aRetTns = "9012A";
    }
  }
  Se (aFatItem = "T")
  {
    aRetTns = "9010T";
  }
  Se (aFatItem = "A")
  {
    aRetTns = "9011A";
  }
  Se (aFatItem = "AT")
  {
    aRetTns = "9011A";
  }
  Se (aFatItem = "O")
  {
    aRetTns = "9011C";
  }
  Se (aFatItem = "AF")
  {
    aRetTns = "90122";
  }
  Se (aFatItem = "CP")
  {
    aRetTns = "90125";
  }
  Se (aFatItem = "D")
  {
    aRetTns = "9010D";
  }
  Se (aFatItem = "E")
  {
    aRetTns = "9011E";
  }
  Se (aFatItem = "F")
  {
    aRetTns = "9010F";
  }
  Se (aFatItem = "I")
  {
    aRetTns = "90120";
  }
  Se (aFatItem = "ZF")
  {
    aRetTns = "90115";
  }
  Se (aFatItem = "SC")
  {
    aRetTns = "9011E";
    Se (aTnsPro <> "")
    {
      aRetTns = "9010H";
      Se (nSac > 0)
      {
        aRetTns = aTnsPro;
      }
    }
  }
  Se (aFatItem = "TA")
  {
    aRetTns = "9011T";
  }
  Se (nCodFil=1)
  {
    Se ((aCodDep = "") ou (aCodDep = " "))
    {
      aCodDep="104";
    }
    Se (aRetTns = "9012A")
    {
      aCodDep = "199";
    }
  }
  Se (nCodFil=2)
  {
    aCodDep = "204";
  }
  Se (nCodFil=3)
  {
    aCodDep = "304";
  }
  Se (nCodFil=5)
  {
    aCodDep = "504";
  }
  Se (nCodFil=4)
  {
    aCodDep = "404";
    Se ((aRetTns = "9010A") ou (aRetTns = "9010T"))
    {
      aCodDep = "499";
    }
  }
  Se ((aRetTns="9010D") ou
    (aRetTns="9010F") ou
    (aRetTns="9011D") ou
    (aRetTns="9011F") ou
    (aRetTns="90129") ou
    (aRetTns="9012D") ou
    (aRetTns="90159") ou
    (aRetTns="PND"))
  {
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"99";
  }
  Se ((aRetTns="9010H") ou
    (aRetTns="90113") ou
    (aRetTns="90115") ou
    (aRetTns="9011E") ou
    (aRetTns="90152") ou
    (aRetTns="90125") ou
    (aRetTns="90127"))
  {
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"04";
  }
  Se ((aRetTns="9010G") ou
    (aRetTns="90114") ou
    (aRetTns="90126") ou
    (aRetTns="90128"))
  {
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"06";
  }
  Se (aFatItem = "TA")
  {
    aCodDep = "104";
  }
}
