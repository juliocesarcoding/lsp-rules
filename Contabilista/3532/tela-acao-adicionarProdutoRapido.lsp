/*
Chamado 3532 - 21/12/2026. Acao SGI AdicionarProdutoRapido.
Somente na saida de filCodPro do ORCAMENTO_PEDIDO_RAPIDA.
Substitui BuscaPrecoVenda nessa saida. Nao encadear o botao Adicionar.
*/
Definir Alfa C_USU_T119OCT;
Definir Alfa C_USU_T119OCI;
Definir Funcao sugerirTransacaoItem();
Definir Cursor curOrigem;
Definir Cursor curE085CLI;
Definir Cursor curE019SUB;
Definir Cursor curE075PRO;
Definir Cursor curE001TNS;
Definir Cursor curSaldo;
Definir Alfa C_SEQ_ORC;
Definir Cursor curUnidadeProduto;
Definir Alfa aCodPro;
Definir Alfa aUniMed;
Definir Alfa aCplIpc;
Definir Alfa aCodTpr;
Definir Alfa aCodDep;
Definir Alfa aDepEst;
Definir Alfa aTnsPro;
Definir Alfa aRetTns;
Definir Alfa aTipFatItem;
Definir Alfa aTipFat;
Definir Alfa aSigUfs;
Definir Alfa aCodRam;
Definir Alfa aConFin;
Definir Alfa aCliCon;
Definir Alfa aPedCli;
Definir Alfa aErro;
Definir Data dDatSuf;
Definir ALfa aMsg;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nCodCli;
Definir Numero nOrcOri;
Definir Numero nFilOri;
Definir Numero nQtdOrc;
Definir Numero nPreUni;
Definir Numero nUltPre;
Definir Numero nSeqItem;
Definir Alfa aSeqPcl;
Definir Numero nErro;
Definir Numero nQtdDisp;
Definir Numero nTemSaldo;
Definir Numero nZonFra;
Definir Numero nNulSuf;
Definir Numero nNulPro;
Definir Numero nNulTns;
Definir Numero nNulUniMed;
Definir Numero nNulDesPro;

Definir Alfa aBuscaOrc;
Definir Alfa aProdutoOrc;
Definir Alfa aPadraoOrc;
Definir Alfa aContratoOrc;
Definir Alfa aDescricaoOrc;
Definir Alfa aTabelaItemOrc;
Definir Alfa aTipoOrc;
Definir Alfa aMsgPrecoOrc;
Definir Numero nEmpresaOrc;
Definir Numero nFilialOrc;
Definir Numero nNumeroOrc;
Definir Numero nClienteOrc;
Definir Numero nContratoOrc;
Definir Numero nQtdEntradaOrc;
Definir Numero nQtdEmb;
Definir Numero nQtdFaixaOrc;
Definir Numero nPrecoOrc;
Definir Numero nTemPrecoOrc;
Definir Cursor curItensOrc;
Definir Cursor curCliPrecoOrc;
Definir Cursor curContratoPrecoOrc;

Se (isVendaRapida <> 1)
{
  Mensagem(Erro, "Confira a inicializacao da venda rapida.");
}
aCodPro = USU_T119OCT_filCodPro;
LimpaEspacos(aCodPro);
Se (aCodPro <> "")
{
  nQtdEntradaOrc = USU_T119OCT_filQtdPed;
  InserirValoresSGI();
  nEmpresaOrc = USU_T119OCT_USU_CODEMP;
  nFilialOrc = USU_T119OCT_USU_CODFIL;
  nNumeroOrc = USU_T119OCT_USU_NUMORC;
  nClienteOrc = USU_T119OCT_USU_CODCLI;
  nContratoOrc = USU_T119OCT_USU_CLICON;
  aTipoOrc = USU_T119OCT_USU_TIPFAT;
  aProdutoOrc = aCodPro;
  LimpaEspacos(aProdutoOrc);

  @ Define a tabela padrão pelo ramo e pela filial. O tipo SC usa a tabela TRV. @
  aPadraoOrc = "G";
  aContratoOrc = "";
  curCliPrecoOrc.SQL "SELECT CODRAM, TPRCON FROM USU_VCONCLI WHERE \
    CODCLI=:nClienteOrc";
  curCliPrecoOrc.AbrirCursor();
  Se (curCliPrecoOrc.Achou)
  {
    Se (curCliPrecoOrc.CODRAM="R")
      aPadraoOrc = "R";
    aContratoOrc = curCliPrecoOrc.TPRCON;
  }
  curCliPrecoOrc.FecharCursor();
  Se (nFilialOrc=4)
    aPadraoOrc = aPadraoOrc + "SC";
  Senao
    aPadraoOrc = aPadraoOrc + "PR";
  Se (aTipoOrc="SC")
    aPadraoOrc = "TRV";

  @ Para A, O e AT, usa a tabela ativa mais recente do cliente de contrato, se estiver preenchida. @
  Se ((nContratoOrc>0) e ((aTipoOrc="A") ou (aTipoOrc="O") ou (aTipoOrc="AT")))
  {
    Definir Alfa aEspecialOrc;
    curContratoPrecoOrc.SQL "SELECT USU_CODTPR FROM USU_TNEGTPR \
      WHERE USU_CODEMP=:nEmpresaOrc AND USU_CODCLI=:nContratoOrc AND \
      USU_SITTPR='A' \
      ORDER BY USU_DATINI DESC";
    curContratoPrecoOrc.AbrirCursor();
    Se (curContratoPrecoOrc.Achou)
    {
      aEspecialOrc = curContratoPrecoOrc.USU_CODTPR;
      LimpaEspacos(aEspecialOrc);
      Se (aEspecialOrc<>"")
        aContratoOrc = aEspecialOrc;
    }
    curContratoPrecoOrc.FecharCursor();
  }

  USU_T119OCT_filTabelas = aPadraoOrc;
  Se (aContratoOrc <> "")
    USU_T119OCT_filTabelas = aPadraoOrc + " - Tab. Preço Contrato: " + aContratoOrc;

  SQL_Criar(aBuscaOrc);
  SQL_UsarAbrangencia(aBuscaOrc,0);
  SQL_UsarSQLSenior2(aBuscaOrc,0);
  SQL_DefinirComando(aBuscaOrc,"SELECT CODPRO, USU_QTDEMB FROM E075BAR WHERE \
    CODEMP=:nEmpresaOrc AND CODBAR=:aProdutoOrc \
    UNION ALL SELECT CODPRO, :nQtdEntradaOrc AS USU_QTDEMB FROM E075DER WHERE \
    CODEMP=:nEmpresaOrc AND CODBA2=:aProdutoOrc");
  SQL_DefinirInteiro(aBuscaOrc,"nEmpresaOrc",nEmpresaOrc);
  SQL_DefinirAlfa(aBuscaOrc,"aProdutoOrc",aProdutoOrc);
  SQL_DefinirFlutuante(aBuscaOrc,"nQtdEntradaOrc",nQtdEntradaOrc);
  SQL_AbrirCursor(aBuscaOrc);
  Se (SQL_EOF(aBuscaOrc)=0)
  {
    SQL_RetornarAlfa(aBuscaOrc,"CODPRO",aProdutoOrc);
    @ Usar a embalagem apenas com a quantidade padrao da tela. @
    Se ((nQtdEntradaOrc = 1) ou (nQtdEntradaOrc <= 0))
    {
      nQtdEmb = 0;
      SQL_RetornarFlutuante(aBuscaOrc,"USU_QTDEMB",nQtdEmb);
      Se (nQtdEmb > 0)
      {
        nQtdEntradaOrc = nQtdEmb;
      }
    }
  }
  SQL_FecharCursor(aBuscaOrc);
  SQL_Destruir(aBuscaOrc);

  Se (nQtdEntradaOrc <= 0)
  {
    nQtdEntradaOrc = 1;
  }
  USU_T119OCT_filUltPre = 0;

  @ A faixa de preço considera a quantidade digitada mais as unidades desse produto já incluídas no orçamento. @
  nQtdFaixaOrc = nQtdEntradaOrc;
  Se (nNumeroOrc > 0)
  {
    curItensOrc.SQL "SELECT USU_QTDORC FROM USU_T119OCI \
      WHERE USU_CODEMP=:nEmpresaOrc AND USU_CODFIL=:nFilialOrc \
      AND USU_NUMORC=:nNumeroOrc AND USU_CODPRO=:aProdutoOrc";
    curItensOrc.AbrirCursor();
    Enquanto (curItensOrc.Achou)
    {
      nQtdFaixaOrc = nQtdFaixaOrc + curItensOrc.USU_QTDORC;
      curItensOrc.Proximo();
    }
    curItensOrc.FecharCursor();
  }

  @ Prioriza o preço de contrato. Em cada tabela, usa a menor faixa que atende à quantidade total. @

  SQL_Criar(aBuscaOrc);
  SQL_UsarAbrangencia(aBuscaOrc,0);
  SQL_UsarSQLSenior2(aBuscaOrc,0);
  SQL_DefinirComando(aBuscaOrc,"SELECT DESPRO, PREBAS, CODTPR, QTDMAX FROM \
    USU_V081ITP \
    WHERE CODEMP=:nEmpresaOrc AND CODPRO=:aProdutoOrc AND CODDER=' ' AND \
    QTDMAX>=:nQtdFaixaOrc \
    AND (CODTPR=:aPadraoOrc OR CODTPR=:aContratoOrc) \
    ORDER BY CASE WHEN CODTPR=:aContratoOrc THEN 1 ELSE 9 END, QTDMAX");
  SQL_DefinirInteiro(aBuscaOrc,"nEmpresaOrc",nEmpresaOrc);
  SQL_DefinirAlfa(aBuscaOrc,"aProdutoOrc",aProdutoOrc);
  SQL_DefinirFlutuante(aBuscaOrc,"nQtdFaixaOrc",nQtdFaixaOrc);
  SQL_DefinirAlfa(aBuscaOrc,"aPadraoOrc",aPadraoOrc);
  SQL_DefinirAlfa(aBuscaOrc,"aContratoOrc",aContratoOrc);
  SQL_AbrirCursor(aBuscaOrc);
  nTemPrecoOrc = 0;
  Se (SQL_EOF(aBuscaOrc)=0)
  {
    SQL_RetornarAlfa(aBuscaOrc,"DESPRO",aDescricaoOrc);
    SQL_RetornarAlfa(aBuscaOrc,"CODTPR",aTabelaItemOrc);
    SQL_RetornarFlutuante(aBuscaOrc,"PREBAS",nPrecoOrc);
    SQL_RetornarFlutuante(aBuscaOrc,"QTDMAX",nQtdMax);
    nTemPrecoOrc = 1;
  }
  SQL_FecharCursor(aBuscaOrc);
  SQL_Destruir(aBuscaOrc);
  Se (nTemPrecoOrc=0)
  {
    nQtdMax = 0;
    USU_T119OCT_filPreUni = 0;
    USU_T119OCT_filDesPro = "";
    USU_T119OCT_filCodTpr = "";
    aMsgPrecoOrc = "Produto sem preço nas tabelas do cliente: " + aPadraoOrc + " / " + aContratoOrc;
    Mensagem(Erro,aMsgPrecoOrc);
  }
  Senao
  {
    USU_T119OCT_filDesPro = aDescricaoOrc;
    USU_T119OCT_filCodTpr = aTabelaItemOrc;
    USU_T119OCT_filPreUni = nPrecoOrc;
  }
  USU_T119OCT_filCodPro = aProdutoOrc;
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  nCodCli = USU_T119OCT_USU_CODCLI;
  aTipFatItem = USU_T119OCT_USU_TIPFAT;
  aTnsPro = USU_T119OCT_USU_TNSPRO;
  nOrcOri = USU_T119OCT_USU_ORCORI;
  nFilOri = USU_T119OCT_USU_FILORI;
  aPedCli = USU_T119OCT_USU_PEDCLI;
  aCodPro = USU_T119OCT_filCodPro;
  aCodTpr = USU_T119OCT_filCodTpr;
  nQtdOrc = nQtdEntradaOrc;
  nPreUni = USU_T119OCT_filPreUni;
  nUltPre = USU_T119OCT_filUltPre;
  LimpaEspacos(aCodPro);
  LimpaEspacos(aCodTpr);
  LimpaEspacos(aPedCli);

  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0) ou (nCodCli <= 0))
    Mensagem(Erro, "Selecione um orcamento com cliente.");
  Se (aCodPro = "")
    Mensagem(Erro, "Informe o produto.");
  Se (aCodTpr = "")
    Mensagem(Erro, "Informe a tabela de preco.");
  Se ((nQtdOrc <= 0) ou (nPreUni <= 0))
    Mensagem(Erro, "Informe quantidade e preco maiores que zero.");

  aUniMed = "";
  aCplIpc = "";
  nNulUniMed = 1;
  nNulDesPro = 1;
  curUnidadeProduto.SQL "SELECT UNIMED, DESPRO FROM E075PRO \
    WHERE CODEMP = :nCodEmp AND CODPRO = :aCodPro";
  curUnidadeProduto.AbrirCursor();
  Se (curUnidadeProduto.Achou)
  {
    EstaNulo(curUnidadeProduto.UNIMED, nNulUniMed);
    Se (nNulUniMed = 0)
      aUniMed = curUnidadeProduto.UNIMED;
    EstaNulo(curUnidadeProduto.DESPRO, nNulDesPro);
    Se (nNulDesPro = 0)
      aCplIpc = curUnidadeProduto.DESPRO;
  }
  curUnidadeProduto.FecharCursor();
  LimpaEspacos(aUniMed);
  Se (aUniMed = "")
  {
    aMsg = "Verifique a unidade de medida do produto " + aCodPro ;
    Mensagem(Erro, aMsg);
  }

  LimpaEspacos(aCplIpc);
  Se (aCplIpc = "")
  {
    aMsg = "Verifique a descricao do produto " + aCodPro ;
    Mensagem(Erro, aMsg);
  }

  sugerirTransacaoItem();
  LimpaEspacos(aCodDep);
  Se ((aCodDep = "") ou (aRetTns = ""))
    Mensagem(Erro, "Verifique a transacao e o deposito do item.");

  Se (aTipFatItem <> "D")
  {
    aDepEst = aCodDep;
    Se ((aTipFatItem = "T") e (nCodFil = 4))
      aDepEst = "104";
    curSaldo.SQL "SELECT QTDEST, QTDBLO, QTDRES, QTDRAE FROM E210EST \
      WHERE CODEMP = :nCodEmp AND CODPRO = :aCodPro AND CODDEP = :aDepEst";
    curSaldo.AbrirCursor();
    nTemSaldo = 0;
    Se (curSaldo.Achou)
    {
      nTemSaldo = 1;
      nQtdDisp = curSaldo.QTDEST - curSaldo.QTDBLO - curSaldo.QTDRES - curSaldo.QTDRAE;
    }
    curSaldo.FecharCursor();
    Se (nTemSaldo = 0)
    {
      aMsg = "Produto sem ligacao com o deposito " + aDepEst + ".";
      Mensagem(Erro, aMsg );
    }

    Se (nQtdDisp < nQtdFaixaOrc)
    {
      aMsg = "Estoque insuficiente para a quantidade informada no deposito " + aDepEst + ".";
      Mensagem(Erro, aMsg);
    }

  }

  IniciarTransacao();
  ExecSQLEx("UPDATE USU_T119OCT SET USU_VLRLIQ = 0, USU_MARABS = 0 \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODCLI = :nCodCli \
    AND USU_SITORC = '1' AND COALESCE(USU_ORCBLO, 'N') <> 'S'", nErro, aErro);
  Se (nErro <> 0)
  {
    DesfazerTransacao();
    Mensagem(Erro, aErro);
  }
  nQtdAntes = nQtdFaixaOrc - nQtdOrc;
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_NUMORC FROM USU_T119OCT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODCLI = :nCodCli \
    AND USU_SITORC = '1' AND COALESCE(USU_ORCBLO, 'N') <> 'S' \
    AND :nQtdAntes = (SELECT COALESCE(SUM(USU_QTDORC), 0) FROM USU_T119OCI \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro) \
    AND NOT EXISTS (SELECT 1 FROM USU_T119INT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc)");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodCli", nCodCli);
  SQL_DefinirFlutuante(C_USU_T119OCT, "nQtdAntes", nQtdAntes);
  SQL_DefinirAlfa(C_USU_T119OCT, "aCodPro", aCodPro);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 1)
  {
    SQL_FecharCursor(C_USU_T119OCT);
    SQL_Destruir(C_USU_T119OCT);
    DesfazerTransacao();
    Mensagem(Erro, "Orcamento indisponivel para inclusao.");
  }
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);

  @ Somar somente linhas sem negociacao e com a mesma ordem de compra. @
  SQL_Criar(C_USU_T119OCI);
  SQL_UsarAbrangencia(C_USU_T119OCI, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
  SQL_DefinirComando(C_USU_T119OCI, "SELECT USU_SEQIPD \
    FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODPRO = :aCodPro \
    AND USU_CODDER = ' ' AND USU_CODDEP = :aCodDep \
    AND USU_TNSPRO = :aRetTns AND USU_CODTPR = :aCodTpr \
    AND NVL(TRIM(USU_PEDCLI), ' ') = NVL(TRIM(:aPedCli), ' ') \
    AND USU_QTDABE = USU_QTDORC AND NVL(USU_QTDCAN, 0) = 0 \
    AND NVL(USU_QTDVEN, 0) = 0 AND NVL(USU_VLRDSC, 0) = 0 \
    AND NVL(USU_PERDSC, 0) = 0 \
    AND USU_PREUNI = (SELECT MIN(PREBAS) KEEP (DENSE_RANK FIRST \
    ORDER BY QTDMAX) FROM USU_V081ITP WHERE CODEMP = :nCodEmp \
    AND CODPRO = :aCodPro AND CODDER = ' ' AND CODTPR = :aCodTpr \
    AND QTDMAX >= :nQtdAntes) ORDER BY USU_SEQIPD");
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
  SQL_DefinirAlfa(C_USU_T119OCI, "aCodPro", aCodPro);
  SQL_DefinirAlfa(C_USU_T119OCI, "aCodDep", aCodDep);
  SQL_DefinirAlfa(C_USU_T119OCI, "aRetTns", aRetTns);
  SQL_DefinirAlfa(C_USU_T119OCI, "aCodTpr", aCodTpr);
  SQL_DefinirAlfa(C_USU_T119OCI, "aPedCli", aPedCli);
  SQL_DefinirFlutuante(C_USU_T119OCI, "nQtdAntes", nQtdAntes);
  SQL_AbrirCursor(C_USU_T119OCI);
  nSeqItem = 0;
  Se (SQL_EOF(C_USU_T119OCI) = 0)
  {
    SQL_RetornarInteiro(C_USU_T119OCI, "USU_SEQIPD", nSeqItem);
  }
  SQL_FecharCursor(C_USU_T119OCI);
  SQL_Destruir(C_USU_T119OCI);
  Se (nSeqItem > 0)
  {
    ExecSQLEx("UPDATE USU_T119OCI SET USU_QTDORC = USU_QTDORC + :nQtdOrc, \
      USU_QTDABE = USU_QTDABE + :nQtdOrc, USU_PREUNI = :nPreUni \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_SEQIPD = :nSeqItem", nErro, aErro);
  }
  Senao
  {
    @ Reservar tambem sequencias do pedido removidas da copia. @
    SQL_Criar(C_SEQ_ORC);
    SQL_UsarAbrangencia(C_SEQ_ORC, 0);
    SQL_UsarSQLSenior2(C_SEQ_ORC, 0);
    SQL_DefinirComando(C_SEQ_ORC, "SELECT SUM(X.ativo) AS nItens, MAX(X.seq) AS nSeqItem FROM ( \
        SELECT COUNT(*) AS ativo, COALESCE(MAX(USU_SEQIPD), 0) AS seq FROM USU_T119OCI \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
        UNION ALL SELECT 0, COALESCE(MAX(P.SEQIPD), 0) FROM USU_T119OCT O \
        JOIN E120IPD P ON P.CODEMP = O.USU_CODEMP AND P.CODFIL = O.USU_CODFIL AND P.NUMPED = O.USU_NUMPED \
        WHERE O.USU_CODEMP = :nCodEmp AND O.USU_CODFIL = :nCodFil \
        AND O.USU_NUMORC = :nNumOrc AND O.USU_NUMPED > 0) X");
    SQL_DefinirInteiro(C_SEQ_ORC, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_SEQ_ORC, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_SEQ_ORC, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(C_SEQ_ORC);
    SQL_RetornarInteiro(C_SEQ_ORC, "nSeqItem", nSeqItem);
    SQL_FecharCursor(C_SEQ_ORC);
    SQL_Destruir(C_SEQ_ORC);
    nSeqItem++;
    Se (nSeqItem > 9999)
    {
      DesfazerTransacao();
      Mensagem(Erro, "Limite de sequencias do pedido atingido.");
    }
    Se ((aPedCli <> "") e (aPedCli <> "0"))
    {
      IntParaAlfa(nSeqItem, aSeqPcl);
    }
    Senao
    {
      aPedCli = " ";
      aSeqPcl = " ";
    }

    ExecSQLEx("INSERT INTO USU_T119OCI \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQIPD, USU_CODPRO, USU_CODDER, \
      USU_CODDEP, USU_TNSPRO, USU_CODTPR, USU_QTDORC, USU_QTDABE, USU_PREUNI, \
      USU_ULTPRE, USU_PEDCLI, USU_SEQPCL, USU_UNIMED, USU_CPLIPC, USU_SITIPD, USU_UNIVEN) \
      VALUES (:nCodEmp, :nCodFil, :nNumOrc, :nSeqItem, :aCodPro, ' ', :aCodDep, \
      :aRetTns, :aCodTpr, :nQtdOrc, :nQtdOrc, :nPreUni, :nUltPre, \
      :aPedCli, :aSeqPcl, :aUniMed, :aCplIpc, '1', :aUniMed)", nErro, aErro);
  }
  Se (nErro <> 0)
  {
    DesfazerTransacao();
    Mensagem(Erro, aErro);
  }
  FinalizarTransacao();
  AtualizarTabela("USU_T119OCT");
  AtualizarTabela("USU_T119OCI");
  USU_T119OCT_filCodPro = "";
  USU_T119OCT_filQtdPed = 1;
  USU_T119OCT_filPreUni = 0;
  USU_T119OCT_filCodTpr = "";
  USU_T119OCT_filDesPro = "";
  AtribuirFocoComponenteSGI("USU_T119OCT.filCodPro");
}

Funcao sugerirTransacaoItem();
{
  aCodDep = "";
  aSigUfs = "";
  aCodRam = "";
  aConFin = "";
  aCliCon = "";
  nZonFra = 0;
  nNulSuf = 1;
  EstaNulo(aCodPro, nNulPro);
  LimpaEspacos(aTipFatItem);
  se (aTipFatItem="") aTipFatItem="N";
  CurE085CLI.SQL "SELECT E085CLI.SIGUFS, \
    E085CLI.CODRAM, \
    E085CLI.CLICON, \
    E085CLI.ZONFRA, \
    E085CLI.CODSUF, \
    E085CLI.DATSUF, \
    E085HCL.CONFIN  \
    FROM E085CLI, E085HCL  \
    where E085CLI.CODCLI = E085HCL.CODCLI \
    and E085HCL.CODEMP = :nCodEmp  \
    and E085HCL.CODFIL = :nCodFil  \
    and E085CLI.CodCli = :nCodCli ";
  CurE085CLI.AbrirCursor();
  se (CurE085CLI.Achou){
    aSigUfs = CurE085CLI.SigUfs;
    aCodRam = CurE085CLI.CodRam;
    aCliCon = CurE085CLI.CliCon;
    aConFin = CurE085CLI.ConFin;
    nZonFra = CurE085CLI.ZonFra;
    dDatSuf = CurE085CLI.DatSuf;
    EstaNulo(CurE085CLI.CodSuf, nNulSuf);
  }
  CurE085CLI.FecharCursor();

  Se(((nZonFra = 1) ou (nZonFra = 2) ou (nZonFra = 3)) e (nNulSuf = 0) e (dDatSuf <> 0))
    aRetTns = "90115";
  Senao
    aRetTns = "90100";

  se ((aCodPro<>"") e (nCodCli>0) e (aSigUfs<>"PR") e (aCodRam <> "R") e (aConFin="S") e (aCliCon="S") e (aTipFatItem="N")){

    CurE019SUB.SQL "SELECT E075PRO.CODPRO, E075PRO.CODTST FROM E075PRO, E019SUB \
      WHERE E075PRO.CODEMP = E019SUB.CODEMP \
      AND E075PRO.CODTST = E019SUB.CODTST \
      AND E075PRO.CODEMP = :nCodEmp \
      AND E019SUB.CODFIL = :nCodFil \
      AND E019SUB.SIGUFS = :aSigUfs      \
      AND E019SUB.APLSUB = 'S'           \
      AND E075PRO.CODPRO = :aCodPro \
      AND E075PRO.CODTST <> 'IND'";
    CurE019SUB.AbrirCursor();
    se (CurE019SUB.Achou){
      Se(((nZonFra = 1) ou (nZonFra = 2) ou (nZonFra = 3)) e (nNulSuf = 0) e (dDatSuf <> 0))
        aRetTns = "9015C";
      Senao Se(aTnsPro = "90117")
      aRetTns = "901AC";
      Senao
        aRetTns = "90110";
    }
    CurE019SUB.FecharCursor();
    }
    Senao
    {

    se ((aTipFatItem = "N") e (nNulPro = 0)){
      se ((aSigUfs<>"PR") e (aCodRam<>"R") e (aCliCon="S") e (aConFin="S")){
        CurE019SUB.SQL "SELECT E075PRO.CODPRO, E075PRO.CODTST  \
          FROM E075PRO, E019SUB                \
          WHERE E075PRO.CODEMP = E019SUB.CODEMP \
          AND E075PRO.CODTST = E019SUB.CODTST \
          AND E075PRO.CODEMP = :nCodEmp  \
          AND E019SUB.CODFIL = :nCodFil  \
          AND E019SUB.APLSUB = 'S'            \
          AND E075PRO.CODPRO = :aCodPro  \
          AND (E019SUB.CODTST = ' ' OR        \
          E019SUB.CODTST = ''  OR        \
          E019SUB.CODTST IS NULL OR      \
          (E019SUB.CODTST <> 'IND' AND   \
          E019SUB.SIGUFS <> :aSigUfs))";
        CurE019SUB.AbrirCursor();
        Se(CurE019SUB.Achou)
          aRetTns = "90100";
        Senao Se(aTnsPro = "90117")
        aRetTns = "901AC";
        Senao
          aRetTns = "90110";

        CurE019SUB.FecharCursor();
      }
    }
  }
  se (((aTipFatItem="N") ou (aTipFatItem="")) e (nOrcOri > 0)){
    Se ((aTnsPro <> "90100") e (aTnsPro<>"90110")){
      curOrigem.SQL"Select USU_TIPFAT from USU_T119OCT where USU_CODEMP = \
        :nCodEmp and USU_CODFIL = :nFilOri and USU_NUMORC = :nOrcOri ";
      curOrigem.AbrirCursor();
      se (curOrigem.Achou){
        aTipFat = curOrigem.USU_TIPFAT;
        se (aTipFat="T")
          aRetTns="9012T";
        se (aTipFat="A")
          aRetTns="9012A";
      }
      curOrigem.FecharCursor();
    }
  }

  se (aTipFatItem = "T")
    aRetTns = "9010T";

  se (aTipFatItem = "A")
    aRetTns = "9011A";

  se (aTipFatItem = "AT")
    aRetTns = "9011A";

  se (aTipFatItem = "O")
    aRetTns = "9011C";

  se (aTipFatItem = "AF")
    aRetTns = "90122";

  se (aTipFatItem = "CP")
    aRetTns = "90125";

  se (aTipFatItem = "D")
    aRetTns = "9010D";

  se (aTipFatItem = "E")
    aRetTns = "9011E";

  se (aTipFatItem = "F")
    aRetTns = "9010F";

  se (aTipFatItem = "I")
    aRetTns = "90120";

  se (aTipFatItem = "ZF")
    aRetTns = "90115";

  se (aTipFatItem = "SC") {
    aRetTns = "9011E";
    EstaNulo(aTnsPro, nNulTns);

    Se(nNulTns = 0)
    {
      CurE001TNS.SQL "SELECT CODTNS FROM e001tns WHERE CODEMP=1 AND \
        USU_DSPSAC='S' AND CODTNS=:aTnsPro";
      CurE001TNS.AbrirCursor();
      se (CurE001TNS.Achou)
        aRetTns = aTnsPro;
      senao
        aRetTns = "9010H";
      CurE001TNS.FecharCursor();
    }
  }

  se (aTipFatItem = "TA"){
    aRetTns = "9011T";
  }

  se (nCodFil=1){
    CURE075PRO.Sql "select DepPad from e075pro where codemp=:nCodEmp and \
      codpro = :aCodPro";
    CURE075PRO.AbrirCursor();
    se (CURE075PRO.Achou){
      aCodDep = CURE075PRO.DepPad;
    }
    CURE075PRO.FecharCursor();
    se ((aCodDep = "") ou (aCodDep = " "))
      aCodDep="104";
    se (aRetTns = "9012A")
      aCodDep = "199";
  }
  se (nCodFil=2)
    aCodDep = "204";
  se (nCodFil=3)
    aCodDep = "304";
  se (nCodFil=5)
    aCodDep = "504";
  se (nCodFil=4){
    aCodDep = "404";
    se ((aRetTns = "9010A") ou (aRetTns = "9010T"))
      aCodDep = "499";
  }

  se ((aRetTns="9010D") ou
  (aRetTns="9010F") ou
  (aRetTns="9011D") ou
  (aRetTns="9011F") ou
  (aRetTns="90129") ou
  (aRetTns="9012D") ou
  (aRetTns="90159") ou
  (aRetTns="PND")){
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"99";
  }

  se ((aRetTns="9010H") ou
  (aRetTns="90113") ou
  (aRetTns="90115") ou
  (aRetTns="9011E") ou
  (aRetTns="90152") ou
  (aRetTns="90125") ou
  (aRetTns="90127")){
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"04";
  }

  se ((aRetTns="9010G") ou
  (aRetTns="90114") ou
  (aRetTns="90126") ou
  (aRetTns="90128")){
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"06";
  }

  se (aTipFatItem = "TA"){
    aCodDep = "104";
  }
}
