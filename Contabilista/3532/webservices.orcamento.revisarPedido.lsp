/*
  Chamado 3532 - 29/12/2026. Porta interna com.senior.cwb.orcamento.revisarPedido
  Entrada numerica: CodEmp, CodFil, NumPed da linha autorizada na consulta.
  Saida: NumOrc e statusRetorno numericos, mensagemRetorno alfa.
  Status 1 confirma a criacao mesmo com aviso de frete pendente.
  Cada chamada cria uma revisao. Nao repetir automaticamente em caso de timeout.
  Restringir a porta a usuarios autorizados na empresa, filial e pedido.
*/
Definir interno.com.senior.cwb.frete_2.CotarFrete wsFre;
Definir interno.com.senior.cwb.orcamento.BuscaModalidadeFrete wsMod;
Definir Alfa C_USU_T119OCT;
Definir Alfa aFreFix;
Definir Alfa aAltCfr;
Definir Alfa aSomFre;
Definir Alfa aModal;
Definir Alfa aAviso;
Definir Alfa C_E120PED;
Definir Alfa C_E120IPD;
Definir Alfa aErro;
Definir Alfa aSql;
Definir Data dDatGer;
Definir Funcao lerPedido();
Definir Funcao prepararCopia();
Definir Funcao copiarDados();
Definir Funcao copiarFrete();
Definir Funcao cotarRevisao();
Definir Funcao cotarFixo();
Definir Funcao aplicarFrete();
Definir Funcao conferirSql();

nCodEmp = revisarPedido.CodEmp;
nCodFil = revisarPedido.CodFil;
nNumPed = revisarPedido.NumPed;
nUsuGer = CodUsu;
dDatGer = DatSis;
nHorGer = HorSis;
aErro = "";
nNovo = 0;
nRecotar = 0;
aAviso = "";
revisarPedido.NumOrc = 0;
revisarPedido.statusRetorno = 0;

Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumPed <= 0) ou (nUsuGer <= 0))
{
  aErro = "Informe empresa, filial e pedido em uma sessao autenticada.";
}
Senao
{
  IniciarTransacao();
  lerPedido();
  Se (aErro = "")
  {
    prepararCopia();
  }
  Se (aErro = "")
  {
    copiarDados();
  }
  Se (aErro = "")
  {
    copiarFrete();
  }
  Se (aErro <> "")
  {
    DesfazerTransacao();
  }
  Senao
  {
    FinalizarTransacao();
    revisarPedido.NumOrc = nNovo;
    revisarPedido.statusRetorno = 1;
    /* A porta de frete consulta e trava o novo orcamento. Chamar apos commit. */
    Se (nRecotar = 1)
    {
      cotarRevisao();
    }
  }
}
Se (aAviso <> "")
{
  /* A revisao ja existe. Manter sucesso para a SGI abrir o mesmo numero. */
  revisarPedido.mensagemRetorno = "Revisao criada. Frete pendente. " + aAviso;
}
Senao Se (aErro = "")
{
  revisarPedido.mensagemRetorno = "Orcamento criado para revisao do pedido.";
}
Senao
{
  revisarPedido.mensagemRetorno = aErro;
}

Funcao lerPedido();
{
  /* Mesmas situacoes de alteracao do gerador 3. Sem reabilitar o pedido. */
  SQL_Criar(C_E120PED);
  SQL_UsarAbrangencia(C_E120PED, 0);
  SQL_UsarSQLSenior2(C_E120PED, 0);
  SQL_DefinirComando(C_E120PED, "SELECT SITPED, CODTRA \
    FROM E120PED \
    WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
    AND NUMPED = :nNumPed FOR UPDATE");
  SQL_DefinirInteiro(C_E120PED, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E120PED, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E120PED, "nNumPed", nNumPed);
  SQL_AbrirCursor(C_E120PED);
  Se (SQL_EOF(C_E120PED) = 0)
  {
    SQL_RetornarInteiro(C_E120PED, "SITPED", nSitPed);
    SQL_RetornarInteiro(C_E120PED, "CODTRA", nCodTra);
    Se ((nSitPed <> 1) e (nSitPed <> 2) e (nSitPed <> 9))
    {
      aErro = "A situacao do pedido nao permite revisao pelo gerador.";
    }
  }
  Senao
  {
    aErro = "Pedido nao encontrado na empresa e filial informadas.";
  }
  SQL_FecharCursor(C_E120PED);
  SQL_Destruir(C_E120PED);
}

Funcao prepararCopia();
{
  SQL_Criar(C_E120IPD);
  SQL_UsarAbrangencia(C_E120IPD, 0);
  SQL_UsarSQLSenior2(C_E120IPD, 0);
  SQL_DefinirComando(C_E120IPD, "SELECT USU_SEQ_T119OCT.NEXTVAL AS nNovo, \
    (SELECT COUNT(*) FROM E120IPD WHERE CODEMP = :nCodEmp \
      AND CODFIL = :nCodFil AND NUMPED = :nNumPed) AS nProdutos, \
    (SELECT COUNT(*) FROM E120ISP WHERE CODEMP = :nCodEmp \
      AND CODFIL = :nCodFil AND NUMPED = :nNumPed) AS nServicos \
    FROM DUAL");
  SQL_DefinirInteiro(C_E120IPD, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E120IPD, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E120IPD, "nNumPed", nNumPed);
  SQL_AbrirCursor(C_E120IPD);
  Se (SQL_EOF(C_E120IPD) = 0)
  {
    SQL_RetornarInteiro(C_E120IPD, "nNovo", nNovo);
    SQL_RetornarInteiro(C_E120IPD, "nProdutos", nProdutos);
    SQL_RetornarInteiro(C_E120IPD, "nServicos", nServicos);
  }
  SQL_FecharCursor(C_E120IPD);
  SQL_Destruir(C_E120IPD);
  Se ((nNovo <= 0) ou (nNovo > 99999999))
  {
    aErro = "Numero de orcamento invalido na sequencia USU_SEQ_T119OCT.";
  }
  Senao Se (nServicos > 0)
  {
    aErro = "Pedido com servicos. O orcamento atual so suporta produtos.";
  }
  Senao Se (nProdutos = 0)
  {
    aErro = "Pedido sem produtos para revisar.";
  }
}

Funcao conferirSql();
{
  Se (nErro <> 0)
  {
    aErro = "Falha ao copiar o pedido para o orcamento. " + aSql;
  }
}

Funcao copiarFrete();
{
  /* 3532 - 29/12/2026. Manter as opcoes da ultima revisao integrada.
     Nao aproveitar cotacoes de rascunhos nem de outras filiais. */
  ExecSQLEx("INSERT INTO USU_TCOTFRE2 \
    (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_CODTRA, USU_NOMTRA, \
    USU_DIAENT, USU_VLRENT, USU_PREENT, USU_CIFFOB, USU_SOMFRE) \
    SELECT USU_CODEMP, USU_CODFIL, :nNovo, USU_CODTRA, USU_NOMTRA, \
    USU_DIAENT, USU_VLRENT, USU_PREENT, USU_CIFFOB, USU_SOMFRE \
    FROM USU_TCOTFRE2 WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = ( \
      SELECT MAX(USU_NUMORC) FROM USU_T119OCT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMPED = :nNumPed AND USU_SITORC = '5')", nErro, aSql);
  conferirSql();

  /* Sem cotacao da transportadora no ultimo integrado, inclusive pedidos
     antigos: liberar a chave da SGI ate a cotacao real estar disponivel. */
  Se (aErro = "")
  {
    SQL_Criar(C_USU_T119OCT);
    SQL_UsarAbrangencia(C_USU_T119OCT, 0);
    SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
    SQL_DefinirComando(C_USU_T119OCT, "SELECT TRA.USU_FREFIX, \
      OCT.USU_ALTCFR, OCT.USU_SOMFRE FROM USU_T119OCT OCT \
      LEFT JOIN E073TRA TRA ON TRA.CODTRA = OCT.USU_CODTRA \
      WHERE OCT.USU_CODEMP = :nCodEmp AND OCT.USU_CODFIL = :nCodFil \
      AND OCT.USU_NUMORC = :nNovo AND NOT EXISTS ( \
        SELECT 1 FROM USU_TCOTFRE2 COT WHERE COT.USU_CODEMP = :nCodEmp \
        AND COT.USU_CODFIL = :nCodFil AND COT.USU_NUMORC = :nNovo \
        AND COT.USU_CODTRA = OCT.USU_CODTRA)");
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_USU_T119OCT, "nNovo", nNovo);
    SQL_AbrirCursor(C_USU_T119OCT);
    Se (SQL_EOF(C_USU_T119OCT) = 0)
    {
      nRecotar = 1;
      SQL_RetornarAlfa(C_USU_T119OCT, "USU_FREFIX", aFreFix);
      SQL_RetornarAlfa(C_USU_T119OCT, "USU_ALTCFR", aAltCfr);
      SQL_RetornarAlfa(C_USU_T119OCT, "USU_SOMFRE", aSomFre);
    }
    SQL_FecharCursor(C_USU_T119OCT);
    SQL_Destruir(C_USU_T119OCT);
  }
  Se (nRecotar = 1)
  {
    /* Valores antigos nao podem autorizar a fila sem nova simulacao. */
    ExecSQLEx("UPDATE USU_T119OCT SET USU_CODTRA = 0, USU_VLRFRD = 0, \
      USU_VLRFRE = 0, USU_VLRLIQ = 0, USU_MARABS = 0 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNovo AND USU_NUMPED = :nNumPed", nErro, aSql);
    conferirSql();
  }
}

Funcao cotarRevisao();
{
  LimpaEspacos(aFreFix);
  LimpaEspacos(aAltCfr);
  LimpaEspacos(aSomFre);
  Se (aFreFix = "S")
  {
    cotarFixo();
  }
  Senao
  {
    wsFre.CodEmp = nCodEmp;
    wsFre.CodFil = nCodFil;
    wsFre.NumOrc = nNovo;
    wsFre.ModoExecucao = 1;
    wsFre.Executar();
    aAviso = wsFre.ErroExecucao;
    LimpaEspacos(aAviso);
    Se ((aAviso = "") e (wsFre.statusProcesso <> 1))
    {
      aAviso = wsFre.mensagemProcesso;
      LimpaEspacos(aAviso);
      Se (aAviso = "")
      {
        aAviso = "Execute Calcular Frete no orcamento.";
      }
    }
  }
  Se ((aAviso = "") e (nCodTra <= 0))
  {
    aAviso = "Selecione uma transportadora entre as opcoes cotadas.";
  }
  Se (aAviso = "")
  {
    aplicarFrete();
  }
}

Funcao cotarFixo();
{
  /* Mesma modalidade de cotarFrete da SGI, inclusive retirada gratuita. */
  Se (aAltCfr <> "S")
  {
    wsMod.CodEmp = nCodEmp;
    wsMod.CodFil = nCodFil;
    wsMod.NumOrc = nNovo;
    wsMod.ModoExecucao = 1;
    wsMod.Executar();
    aAviso = wsMod.ErroExecucao;
    LimpaEspacos(aAviso);
    Se (aAviso = "")
    {
      aModal = wsMod.SomFre;
      Se ((wsMod.statusProcesso <> 1) ou ((aModal <> "0") e (aModal <> "1")))
      {
        aAviso = "Confira a modalidade de frete no orcamento.";
      }
      Senao
      {
        aSomFre = "N";
        Se (aModal = "1")
        {
          aSomFre = "S";
        }
      }
    }
  }
}

Funcao aplicarFrete();
{
  IniciarTransacao();
  nErro = 0;
  Se (aFreFix = "S")
  {
    ExecSQLEx("INSERT INTO USU_TCOTFRE2 \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_CODTRA, USU_NOMTRA, \
      USU_DIAENT, USU_VLRENT, USU_PREENT, USU_CIFFOB, USU_SOMFRE) \
      SELECT :nCodEmp, :nCodFil, :nNovo, CODTRA, NOMTRA, 0, USU_VLRFRE, \
      :dDatGer, CIFFOB, :aSomFre FROM E073TRA WHERE CODTRA = :nCodTra \
      AND USU_FREFIX = 'S' AND USU_VLRFRE >= 0", nErro, aSql);
  }
  Se (nErro = 0)
  {
    /* Aplicar somente a opcao original, respeitando a modalidade manual. */
    ExecSQLEx("UPDATE USU_T119OCT OCT SET (USU_CODTRA, USU_CIFFOB, \
      USU_DATPRV, USU_VLRFRD, USU_SOMFRE, USU_VLRFRE) = ( \
      SELECT COT.USU_CODTRA, COT.USU_CIFFOB, COT.USU_PREENT, \
        COT.USU_VLRENT, CASE WHEN OCT.USU_ALTCFR = 'S' THEN OCT.USU_SOMFRE \
          ELSE COT.USU_SOMFRE END, \
        CASE WHEN (CASE WHEN OCT.USU_ALTCFR = 'S' THEN OCT.USU_SOMFRE \
          ELSE COT.USU_SOMFRE END) = 'S' THEN COT.USU_VLRENT ELSE 0 END \
      FROM USU_TCOTFRE2 COT WHERE COT.USU_CODEMP = :nCodEmp \
      AND COT.USU_CODFIL = :nCodFil AND COT.USU_NUMORC = :nNovo \
      AND COT.USU_CODTRA = :nCodTra) \
      WHERE OCT.USU_CODEMP = :nCodEmp AND OCT.USU_CODFIL = :nCodFil \
      AND OCT.USU_NUMORC = :nNovo AND OCT.USU_NUMPED = :nNumPed \
      AND OCT.USU_SITORC = '1' AND OCT.USU_ORCBLO = 'N' \
      AND OCT.USU_CODTRA = 0 AND EXISTS (SELECT 1 FROM USU_TCOTFRE2 \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNovo AND USU_CODTRA = :nCodTra)", nErro, aSql);
  }
  Se (nErro <> 0)
  {
    aAviso = "Falha ao aplicar a cotacao. " + aSql;
  }
  Senao
  {
    SQL_Criar(C_USU_T119OCT);
    SQL_UsarAbrangencia(C_USU_T119OCT, 0);
    SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
    SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_CODTRA FROM USU_T119OCT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNovo AND USU_CODTRA = :nCodTra");
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_USU_T119OCT, "nNovo", nNovo);
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodTra", nCodTra);
    SQL_AbrirCursor(C_USU_T119OCT);
    Se (SQL_EOF(C_USU_T119OCT) <> 0)
    {
      aAviso = "Frete original indisponivel. Confira as transportadoras.";
    }
    SQL_FecharCursor(C_USU_T119OCT);
    SQL_Destruir(C_USU_T119OCT);
  }
  Se (aAviso = "")
  {
    FinalizarTransacao();
  }
  Senao
  {
    DesfazerTransacao();
  }
}

Funcao copiarDados();
{
  /* Dados atuais do pedido. Sem historico de exclusoes ou fila.
     ORCINT e ORCORI nao identificam o pedido. Manter PEDINT e PEDORI.
     QTDPED e a quantidade total, inclusive quando ja houve baixa parcial. */
  /* E120PED -> USU_T119OCT (284 colunas). */
  Se (aErro = "")
  {
    ExecSQLEx("INSERT INTO USU_T119OCT \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_ALTCFR, USU_CIFFOB, USU_CLICON, \
      USU_CODCLI, USU_CODCPG, USU_CODFPG, USU_CODREP, USU_CODROE, USU_CODTRA, \
      USU_DATCAR, USU_DATEMI, USU_DATPRV, USU_EMAREQ, USU_FATPDV, USU_FILORI, \
      USU_HOREMI, USU_IDESIS, USU_IDMAGENTO, USU_MARABS, USU_NROPRO, \
      USU_OBSORC, USU_ORCCLI, USU_ORCORI, USU_ORCBLO, USU_ORCINT, USU_RESEST, \
      USU_SEQENT, USU_SITORC, USU_SOMFRE, USU_TEMPAR, USU_TIPFAT, USU_TIPLIG, \
      USU_TNSPRO, USU_VLRDPR, USU_VLRFRD, USU_VLRFRE, USU_VLRORI, USU_VLRLIQ, \
      USU_DATGER, USU_HORGER, USU_USUGER, USU_NUMPED, USU_TIPPED, USU_PRCPED, \
      USU_HORPRV, USU_OBSPED, USU_CATCLI, USU_QTDVPF, USU_QTDMFP, USU_INDAGR, \
      USU_SEQCOB, USU_SEQCTO, USU_PEDCLI, USU_SEQROE, USU_CODMOE, USU_CODMCP, \
      USU_DATMFP, USU_COTMFP, USU_DATMOE, USU_COTMOE, USU_FECMOE, USU_CODFCR, \
      USU_DATFCR, USU_PGTANT, USU_QTDABE, USU_QTDAEN, USU_CODRED, USU_CODVIA, \
      USU_PLAVEI, USU_VLRFUM, USU_QTDFRE, USU_FORFRE, USU_VLRSEG, USU_VLREMB, \
      USU_VLRENC, USU_VLROUT, USU_VLRDAR, USU_VLROUD, USU_PERDS1, USU_PERDS2, \
      USU_PERDS3, USU_PERDS4, USU_VLRBPR, USU_VLRBSE, USU_VLRDSE, USU_VLRDS1, \
      USU_VLRDS2, USU_VLRDS3, USU_VLRDS4, USU_VLROFE, USU_VLRDZF, USU_VLRBIP, \
      USU_VLRIPI, USU_VLRBIC, USU_VLRICM, USU_VLRBSI, USU_VLRSIC, USU_VLRBSP, \
      USU_VLRSTP, USU_VLRBSC, USU_VLRSTC, USU_VLRBIS, USU_VLRISS, USU_VLRBIR, \
      USU_VLRIRF, USU_VLRBIN, USU_VLRINS, USU_VLRBCO, USU_VLRCOM, USU_VLRLPR, \
      USU_VLRLSE, USU_VLRLOU, USU_VLRFIN, USU_VLRADT, USU_QTDORI, USU_CODPOR, \
      USU_CODCRT, USU_SITPED, USU_CODMOT, USU_OBSMOT, USU_PEDBLO, USU_USUBLO, \
      USU_DATBLO, USU_HORBLO, USU_INDSIG, USU_VERCAL, USU_HORINI, USU_HORFIM, \
      USU_PERFRE, USU_PERSEG, USU_PEREMB, USU_PERENC, USU_PEROUT, USU_CODSAC, \
      USU_DOCIDESAC, USU_CODOPE, USU_CODVEN, USU_PEDPAL, USU_ACEPAR, \
      USU_PEROF1, USU_PEROF2, USU_USUFEC, USU_DATFEC, USU_HORFEC, USU_CLIREL, \
      USU_VLRBCL, USU_VLRCSL, USU_VLRBPT, USU_VLRPIT, USU_VLRBCT, USU_VLRCRT, \
      USU_VLRBOR, USU_VLROUR, USU_CODMAR, USU_CODSRO, USU_FILFAT, USU_CODCDI, \
      USU_CODLIP, USU_CEPFRE, USU_VLRRIS, USU_ANAEMB, USU_NUMEMP, USU_QTDANE, \
      USU_DATAGE, USU_FILNCO, USU_SNFNCO, USU_NUMNCO, USU_EXPWMS, USU_VLRBPF, \
      USU_VLRPIF, USU_VLRBCF, USU_VLRCFF, USU_CODAPC, USU_QTDITP, USU_QTDITS, \
      USU_PERDS5, USU_VLRDS5, USU_ROTANX, USU_NUMANX, USU_NUMNSU, USU_DATNSU, \
      USU_HORNSU, USU_INDEXP, USU_FATPED, USU_QTDBPF, USU_QTDBCF, USU_QTDBIP, \
      USU_NUMCES, USU_VENCAL, USU_DESDEF, USU_ANOVEI, USU_NUMREN, USU_DESMOD, \
      USU_TIPDAV, USU_VLRECF, USU_PERECF, USU_TEMAVA, USU_CODTAB, USU_SENAPR, \
      USU_USUAPR, USU_DATAPR, USU_HORAPR, USU_SITPAC, USU_USUPAC, USU_QTDPAC, \
      USU_CODSAF, USU_DATPRE, USU_INDPRE, USU_CURMIL, USU_BASIDF, USU_VLRIDF, \
      USU_SITMES, USU_VLRICD, USU_MOTWMS, USU_TIPENT, USU_FORENT, USU_SEQHAS, \
      USU_EQFIMP, USU_COOIMP, USU_CROECF, USU_VLRTOT, USU_NUMINT, USU_IDEEVT, \
      USU_VLRIOR, USU_VLRBDE, USU_VLRIDE, USU_BASFCP, USU_VLRFCP, USU_BSTFCP, \
      USU_VSTFCP, USU_ICMBFC, USU_ICMVFC, USU_CEPINI, USU_CEPFIM, USU_INDITM, \
      USU_CODITM, USU_CGCITM, USU_DOCIDEITM, USU_CADITM, USU_IDEEXT, \
      USU_IDCEXT, USU_CTREXT, USU_CODINT, USU_INDPAC, USU_VDIFCS, USU_EFIFCS, \
      USU_VICSDT, USU_REIFCX, USU_QTMBIC, USU_VMOICM, USU_QTMBIR, USU_VMOICR, \
      USU_QTMBIF, USU_VMOICF, USU_QTMBID, USU_VMOICD, USU_TIPGUA, USU_UFGUIA, \
      USU_SERGUI, USU_NUMGUI, USU_IDESAC, USU_CODIMO, USU_CODOBR, USU_IMOCLI, \
      USU_TPOGOV, USU_INDSPF, USU_CODIOP, USU_CODDES, USU_VLRPLI, USU_PEDORI, \
      USU_PROTMS, USU_CATTEF, USU_NSUTEF, USU_PEDINT, USU_ENTITYID, \
      USU_PEDLOJ, USU_PEDCON, USU_IDSNOWLINK, USU_PEDWMW, USU_ORIWMW, \
      USU_PROFEC) \
      SELECT CODEMP, CODFIL, :nNovo, USU_ALTCFR, CIFFOB, USU_CLICON, CODCLI, \
      CODCPG, CODFPG, CODREP, CODROE, CODTRA, USU_DATCAR, DATEMI, DATPRV, \
      USU_EMAREQ, USU_FATPDV, USU_FILORI, HOREMI, USU_IDESIS, USU_IDMAGENTO, \
      USU_MARABS, USU_NROPRO, OBSPED, PEDCLI, 0, 'N', ' ', USU_RESEST, \
      SEQENT, '1', SOMFRE, TEMPAR, USU_TIPFAT, USU_TIPLIG, TNSPRO, VLRDPR, \
      VLRFRD, VLRFRE, VLRORI, VLRLIQ, :dDatGer, :nHorGer, :nUsuGer, NUMPED, \
      TIPPED, PRCPED, HORPRV, OBSPED, CATCLI, QTDVPF, QTDMFP, INDAGR, SEQCOB, \
      SEQCTO, PEDCLI, SEQROE, CODMOE, CODMCP, DATMFP, COTMFP, DATMOE, COTMOE, \
      FECMOE, CODFCR, DATFCR, PGTANT, QTDABE, QTDAEN, CODRED, CODVIA, PLAVEI, \
      VLRFUM, QTDFRE, FORFRE, VLRSEG, VLREMB, VLRENC, VLROUT, VLRDAR, VLROUD, \
      PERDS1, PERDS2, PERDS3, PERDS4, VLRBPR, VLRBSE, VLRDSE, VLRDS1, VLRDS2, \
      VLRDS3, VLRDS4, VLROFE, VLRDZF, VLRBIP, VLRIPI, VLRBIC, VLRICM, VLRBSI, \
      VLRSIC, VLRBSP, VLRSTP, VLRBSC, VLRSTC, VLRBIS, VLRISS, VLRBIR, VLRIRF, \
      VLRBIN, VLRINS, VLRBCO, VLRCOM, VLRLPR, VLRLSE, VLRLOU, VLRFIN, VLRADT, \
      QTDORI, CODPOR, CODCRT, SITPED, CODMOT, OBSMOT, PEDBLO, USUBLO, DATBLO, \
      HORBLO, INDSIG, VERCAL, HORINI, HORFIM, PERFRE, PERSEG, PEREMB, PERENC, \
      PEROUT, CODSAC, DOCIDESAC, CODOPE, CODVEN, PEDPAL, ACEPAR, PEROF1, \
      PEROF2, USUFEC, DATFEC, HORFEC, CLIREL, VLRBCL, VLRCSL, VLRBPT, VLRPIT, \
      VLRBCT, VLRCRT, VLRBOR, VLROUR, CODMAR, CODSRO, FILFAT, CODCDI, CODLIP, \
      CEPFRE, VLRRIS, ANAEMB, NUMEMP, QTDANE, DATAGE, FILNCO, SNFNCO, NUMNCO, \
      EXPWMS, VLRBPF, VLRPIF, VLRBCF, VLRCFF, CODAPC, QTDITP, QTDITS, PERDS5, \
      VLRDS5, ROTANX, NUMANX, NUMNSU, DATNSU, HORNSU, INDEXP, FATPED, QTDBPF, \
      QTDBCF, QTDBIP, NUMCES, VENCAL, DESDEF, ANOVEI, NUMREN, DESMOD, TIPDAV, \
      VLRECF, PERECF, TEMAVA, CODTAB, SENAPR, USUAPR, DATAPR, HORAPR, SITPAC, \
      USUPAC, QTDPAC, CODSAF, DATPRE, INDPRE, CURMIL, BASIDF, VLRIDF, SITMES, \
      VLRICD, MOTWMS, TIPENT, FORENT, SEQHAS, EQFIMP, COOIMP, CROECF, VLRTOT, \
      NUMINT, IDEEVT, VLRIOR, VLRBDE, VLRIDE, BASFCP, VLRFCP, BSTFCP, VSTFCP, \
      ICMBFC, ICMVFC, CEPINI, CEPFIM, INDITM, CODITM, CGCITM, DOCIDEITM, \
      CADITM, IDEEXT, IDCEXT, CTREXT, CODINT, INDPAC, VDIFCS, EFIFCS, VICSDT, \
      REIFCX, QTMBIC, VMOICM, QTMBIR, VMOICR, QTMBIF, VMOICF, QTMBID, VMOICD, \
      TIPGUA, UFGUIA, SERGUI, NUMGUI, IDESAC, CODIMO, CODOBR, IMOCLI, TPOGOV, \
      INDSPF, CODIOP, CODDES, 0, USU_PEDORI, USU_PROTMS, USU_CATTEF, \
      USU_NSUTEF, USU_PEDINT, USU_ENTITYID, USU_PEDLOJ, USU_PEDCON, \
      USU_IDSNOWLINK, USU_PEDWMW, USU_ORIWMW, 'N' \
      FROM E120PED WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
      AND NUMPED = :nNumPed", nErro, aSql);
    conferirSql();
  }

  /* E120IPD -> USU_T119OCI (249 colunas). */
  Se (aErro = "")
  {
    ExecSQLEx("INSERT INTO USU_T119OCI \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQIPD, USU_CODPRO, USU_CODDER, \
      USU_CODDEP, USU_CODTPR, USU_CPLIPC, USU_DEPORI, USU_QTDORC, USU_QTDABE, \
      USU_QTDCAN, USU_QTDVEN, USU_ICMADE, USU_ICMVDE, USU_ORCCLI, USU_PERCFF, \
      USU_PERDIF, USU_PERICM, USU_PERIDF, USU_PERMAR, USU_PERPIF, USU_PRECUS, \
      USU_PREUNI, USU_SEQPCL, USU_TAXFIN, USU_SITIPD, USU_ULTPRE, USU_VLRBIC, \
      USU_VLRCFF, USU_VLRDAR, USU_VLRDS1, USU_VLRDS2, USU_VLRDS3, USU_VLRDS4, \
      USU_VLRDS5, USU_VLRDSC, USU_VLRENC, USU_VLRFRD, USU_VLRFRE, USU_VLRICM, \
      USU_VLROUT, USU_VLRPIF, USU_VLRSEG, USU_TNSPRO, USU_PEDCLI, USU_PEDPRV, \
      USU_CODFAM, USU_CODTIC, USU_CODTRD, USU_CODTST, USU_CODSTP, USU_CODSTC, \
      USU_CODLOT, USU_RESEST, USU_QTDPED, USU_QTDAEN, USU_QTDPOC, USU_QTDFAT, \
      USU_QTDRAE, USU_QTDNLP, USU_QTDRES, USU_UNIMED, USU_CODMCP, USU_DATMFP, \
      USU_COTMFP, USU_DATMOE, USU_COTMOE, USU_FECMOE, USU_CODMOE, USU_PREFIX, \
      USU_PERDSC, USU_PEROFE, USU_PERACR, USU_PERIPI, USU_PERCOM, USU_DATENT, \
      USU_DATANE, USU_DATPOC, USU_CODPVP, USU_NUMPRJ, USU_CODFPJ, USU_CTAFIN, \
      USU_CTARED, USU_CODCCU, USU_VLREMB, USU_VLROUD, USU_VLRBRU, USU_VLROFE, \
      USU_VLRDZF, USU_VLRBIP, USU_VLRIPI, USU_VLRBSI, USU_VLRICS, USU_VLRBSP, \
      USU_VLRSTP, USU_VLRBSC, USU_VLRSTC, USU_VLRBCO, USU_VLRCOM, USU_VLRLPR, \
      USU_VLRLOU, USU_VLRLIQ, USU_VLRFIN, USU_CODMOT, USU_OBSMOT, USU_GERNEC, \
      USU_GERCGA, USU_RESMAN, USU_INDAED, USU_NUMCTR, USU_DATCPT, USU_SEQCVP, \
      USU_USUGER, USU_DATGER, USU_HORGER, USU_QTDPPF, USU_CMPKIT, USU_FILOCP, \
      USU_NUMOCP, USU_SEQIPO, USU_UNIVEN, USU_PREVEN, USU_PREBRU, USU_FILCTR, \
      USU_CTRCVS, USU_CPTCVS, USU_SEQCVS, USU_CODAVC, USU_CODFXA, USU_CODPGR, \
      USU_IDXGRD, USU_CODMAR, USU_CODCLC, USU_PERDS1, USU_PERDS2, USU_PERDS3, \
      USU_PERDS4, USU_FILPRD, USU_VLRRIS, USU_INDPCE, USU_INDPCR, USU_PERPIT, \
      USU_VLRBPT, USU_VLRPIT, USU_PERCRT, USU_VLRBCT, USU_VLRCRT, USU_PERCS1, \
      USU_VLRBCL, USU_VLRBOR, USU_VLROUR, USU_PERIRF, USU_VLRBIR, USU_VLRIRF, \
      USU_FILNFC, USU_FORNFC, USU_NUMNFC, USU_SNFNFC, USU_NCTLCL, USU_NRECLI, \
      USU_NOSICL, USU_NOSFCL, USU_NOCCL1, USU_NOCCL2, USU_NOCCL3, USU_CODAGC, \
      USU_CTRCVP, USU_CPTCVP, USU_SEQCTR, USU_INDAPE, USU_OBSIPD, USU_SEQISP, \
      USU_EMPOCP, USU_VLRBPF, USU_VLRBCF, USU_PERDS5, USU_AGRNEC, USU_AGRPAI, \
      USU_ORIRES, USU_QTDBPF, USU_ALIPIF, USU_QTDBCF, USU_ALICFF, USU_QTDBIP, \
      USU_ALIIPI, USU_INDIPM, USU_FILREM, USU_SNFREM, USU_NFVREM, USU_IPVREM, \
      USU_CODCNV, USU_PROMON, USU_PROENT, USU_PERMGC, USU_VARSER, USU_RETMAT, \
      USU_SENAPR, USU_USUAPR, USU_DATAPR, USU_HORAPR, USU_TIPCUR, USU_CODFIN, \
      USU_CODBAR, USU_INDBRD, USU_DSCPRM, USU_PERJUR, USU_BASIDF, USU_VLRIDF, \
      USU_CODSTR, USU_FILNCO, USU_SNFNCO, USU_NUMNCO, USU_SEQNCO, USU_MOTDES, \
      USU_VLRICD, USU_SEQREM, USU_NUMREC, USU_SEQREI, USU_ICMAOR, USU_ICMVOR, \
      USU_ICMBDE, USU_ICMAFC, USU_ICMVFC, USU_SEQHAS, USU_DATALT, USU_HORALT, \
      USU_USUALT, USU_VLRTOT, USU_ITECAN, USU_DSCVAR, USU_ACRVAR, USU_PDSVAR, \
      USU_PACVAR, USU_FILORI, USU_OBSENT, USU_FORENT, USU_NUMINT, USU_CMPMTG, \
      USU_BASFCP, USU_ALIFCP, USU_VLRFCP, USU_BSTFCP, USU_ASTFCP, USU_VSTFCP, \
      USU_VICSTD, USU_MTDIST, USU_VLRMAR) \
      SELECT CODEMP, CODFIL, :nNovo, SEQIPD, CODPRO, CODDER, CODDEP, CODTPR, \
      CPLIPD, CODDEP, QTDPED, QTDABE, QTDCAN, QTDVEN, ICMADE, ICMVDE, PEDCLI, \
      PERCFF, PERDIF, PERICM, PERIDF, USU_PERMAR, PERPIF, USU_PRECUS, PREUNI, \
      SEQPCL, USU_TAXFIN, '1', USU_ULTPRE, VLRBIC, VLRCFF, VLRDAR, VLRDS1, \
      VLRDS2, VLRDS3, VLRDS4, VLRDS5, VLRDSC, VLRENC, VLRFRD, VLRFRE, VLRICM, \
      VLROUT, VLRPIF, VLRSEG, TNSPRO, PEDCLI, PEDPRV, CODFAM, CODTIC, CODTRD, \
      CODTST, CODSTP, CODSTC, CODLOT, RESEST, QTDPED, QTDAEN, QTDPOC, QTDFAT, \
      QTDRAE, QTDNLP, QTDRES, UNIMED, CODMCP, DATMFP, COTMFP, DATMOE, COTMOE, \
      FECMOE, CODMOE, PREFIX, PERDSC, PEROFE, PERACR, PERIPI, PERCOM, DATENT, \
      DATANE, DATPOC, CODPVP, NUMPRJ, CODFPJ, CTAFIN, CTARED, CODCCU, VLREMB, \
      VLROUD, VLRBRU, VLROFE, VLRDZF, VLRBIP, VLRIPI, VLRBSI, VLRICS, VLRBSP, \
      VLRSTP, VLRBSC, VLRSTC, VLRBCO, VLRCOM, VLRLPR, VLRLOU, VLRLIQ, VLRFIN, \
      CODMOT, OBSMOT, GERNEC, GERCGA, RESMAN, INDAED, NUMCTR, DATCPT, SEQCVP, \
      :nUsuGer, :dDatGer, :nHorGer, QTDPPF, CMPKIT, FILOCP, NUMOCP, SEQIPO, \
      UNIVEN, PREVEN, PREBRU, FILCTR, CTRCVS, CPTCVS, SEQCVS, CODAVC, CODFXA, \
      CODPGR, IDXGRD, CODMAR, CODCLC, PERDS1, PERDS2, PERDS3, PERDS4, FILPRD, \
      VLRRIS, INDPCE, INDPCR, PERPIT, VLRBPT, VLRPIT, PERCRT, VLRBCT, VLRCRT, \
      PERCSL, VLRBCL, VLRBOR, VLROUR, PERIRF, VLRBIR, VLRIRF, FILNFC, FORNFC, \
      NUMNFC, SNFNFC, NCTLCL, NRECLI, NOSICL, NOSFCL, NOCCL1, NOCCL2, NOCCL3, \
      CODAGC, CTRCVP, CPTCVP, SEQCTR, INDAPE, OBSIPD, SEQISP, EMPOCP, VLRBPF, \
      VLRBCF, PERDS5, AGRNEC, AGRPAI, ORIRES, QTDBPF, ALIPIF, QTDBCF, ALICFF, \
      QTDBIP, ALIIPI, INDIPM, FILREM, SNFREM, NFVREM, IPVREM, CODCNV, PROMON, \
      PROENT, PERMGC, VARSER, RETMAT, SENAPR, USUAPR, DATAPR, HORAPR, TIPCUR, \
      CODFIN, CODBAR, INDBRD, DSCPRM, PERJUR, BASIDF, VLRIDF, CODSTR, FILNCO, \
      SNFNCO, NUMNCO, SEQNCO, MOTDES, VLRICD, SEQREM, NUMREC, SEQREI, ICMAOR, \
      ICMVOR, ICMBDE, ICMAFC, ICMVFC, SEQHAS, DATALT, HORALT, USUALT, VLRTOT, \
      ITECAN, DSCVAR, ACRVAR, PDSVAR, PACVAR, FILORI, OBSENT, FORENT, NUMINT, \
      CMPMTG, BASFCP, ALIFCP, VLRFCP, BSTFCP, ASTFCP, VSTFCP, VICSTD, MTDIST, \
      USU_VLRMAR \
      FROM E120IPD WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
      AND NUMPED = :nNumPed", nErro, aSql);
    conferirSql();
  }

  /* E120PAR -> USU_T119PAR (47 colunas). */
  Se (aErro = "")
  {
    ExecSQLEx("INSERT INTO USU_T119PAR \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQPAR, USU_CODCRP, USU_CODFCR, \
      USU_DATFCR, USU_DIAPAR, USU_VCTPAR, USU_PERPAR, USU_VLRPAR, USU_DSCPAR, \
      USU_OBSPAR, USU_USUGER, USU_DATGER, USU_HORGER, USU_CODFPG, USU_CODTPT, \
      USU_CODPOR, USU_DATNEG, USU_DSCNEG, USU_CODSAC, USU_DOCIDESAC, \
      USU_CHEBAN, USU_CHEAGE, USU_CHECTA, USU_CHENUM, USU_CODBAR, USU_CATTEF, \
      USU_NSUTEF, USU_CATEXT, USU_VLRRPS, USU_CODOPE, USU_CARCOV, USU_CARPRE, \
      USU_CODCNV, USU_VLRTRO, USU_FPGTRO, USU_DSCANT, USU_DSCPON, USU_JURVEN, \
      USU_DATPPT, USU_ENTPAR, USU_INDPAG, USU_TIPINT, USU_BANOPE, USU_IDESAC) \
      SELECT CODEMP, CODFIL, :nNovo, SEQPAR, CODCRP, CODFCR, DATFCR, DIAPAR, \
      VCTPAR, PERPAR, VLRPAR, DSCPAR, OBSPAR, USUGER, DATGER, HORGER, CODFPG, \
      CODTPT, CODPOR, DATNEG, DSCNEG, CODSAC, DOCIDESAC, CHEBAN, CHEAGE, \
      CHECTA, CHENUM, CODBAR, CATTEF, NSUTEF, CATEXT, VLRRPS, CODOPE, CARCOV, \
      CARPRE, CODCNV, VLRTRO, FPGTRO, DSCANT, DSCPON, JURVEN, DATPPT, ENTPAR, \
      INDPAG, TIPINT, BANOPE, IDESAC \
      FROM E120PAR WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
      AND NUMPED = :nNumPed", nErro, aSql);
    conferirSql();
  }

  /* E120OBS -> USU_T119OBS (20 colunas). */
  Se (aErro = "")
  {
    ExecSQLEx("INSERT INTO USU_T119OBS \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQOBS, USU_TIPOBS, USU_CODMOT, \
      USU_OBSPED, USU_OBSUSU, USU_OBSDAT, USU_OBSHOR, USU_SOLOBS, USU_SOLUSU, \
      USU_SOLDAT, USU_SOLHOR, USU_SITOBS, USU_AREOBS, USU_APRRPR, USU_SEQIPD, \
      USU_SEQISP, USU_TIPINF) \
      SELECT CODEMP, CODFIL, :nNovo, SEQOBS, TIPOBS, CODMOT, OBSPED, OBSUSU, \
      OBSDAT, OBSHOR, SOLOBS, SOLUSU, SOLDAT, SOLHOR, SITOBS, AREOBS, APRRPR, \
      SEQIPD, SEQISP, TIPINF \
      FROM E120OBS WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
      AND NUMPED = :nNumPed", nErro, aSql);
    conferirSql();
  }
}
