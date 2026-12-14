/*
  Chamado: 3532 - 14/12/2026
  Contexto: porta com.senior.cwb.orcamento.gerarPedidosOrcamento.
  Sem parametros de entrada. Fila: NP pendente, PR processado, ER erro.
  USU_USUPRC preenchido impede nova tentativa automatica.
  Saidas: statusRetorno (1/0), mensagemRetorno (alfa),
  qtdGerados, qtdErros, qtdIgnorados (numericas).
  Executar sincronamente no servidor/agendador, nunca em tela ativa.
  Ordem obrigatoria: CGRU (empresa/filial) -> CORC (orcamento) ->
  CITE (produto ASC, sequencia ASC). Uma chamada por orcamento.
  Somente geracao inicial NP. Outros estados nao sao reenviados.
  Nao manter transacao local durante Executar de servico.
  Queda apos reivindicar exige reconciliacao; nao limpar USU_USUPRC.
  Grava vinculo antes de tentar fechar. Nao aprova areas.
  Equiparacao completa e alteracao de pedido nao fazem parte desta porta.
  Compilar e homologar contrato GravarPedidos_13 antes de agendar.
*/
Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_13 wsPed;
Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_13 wsFec;
Definir Funcao buscarGrupos();
Definir Funcao buscarOrcamentos();
Definir Funcao processarOrcamento();
Definir Funcao reivindicar();
Definir Funcao montarCabecalho();
Definir Funcao montarItens();
Definir Funcao montarParcelas();
Definir Funcao limparServico();
Definir Funcao executarCriacao();
Definir Funcao conferirRetorno();
Definir Funcao conferirItensGerados();
Definir Funcao gravarVinculo();
Definir Funcao fecharPedido();
Definir Funcao registrarResultado();
Definir Funcao conferirSql();
Definir Alfa CGRU;
Definir Alfa CORC;
Definir Alfa CINT;
Definir Alfa CCAB;
Definir Alfa CITE;
Definir Alfa CPAR;
Definir Alfa CVAL;
Definir Alfa aSitOk;
Definir Alfa aSitFim;
Definir Alfa aMsg;
Definir Alfa aErro;
Definir Alfa aCodCli;
Definir Alfa aCodRep;
Definir Alfa aCodFpg;
Definir Alfa aTipPed;
Definir Alfa aSeqEnt;
Definir Alfa aCodTra;
Definir Alfa aVlrFre;
Definir Alfa aVlrFrd;
Definir Alfa aVlrSeg;
Definir Alfa aVlrEmb;
Definir Alfa aVlrEnc;
Definir Alfa aVlrOut;
Definir Alfa aVlrDar;
Definir Alfa aVlrOud;
Definir Alfa aPerDs1;
Definir Alfa aPerDs2;
Definir Alfa aPerDs3;
Definir Alfa aPerDs4;
Definir Alfa aPerDs5;
Definir Alfa aCatCli;
Definir Alfa aCliCon;
Definir Alfa aNroPro;
Definir Alfa aIdMag;
Definir Alfa aQtdOrc;
Definir Alfa aPreUni;
Definir Alfa aPerDsc;
Definir Alfa aVlrDsc;
Definir Alfa aPerOfe;
Definir Alfa aPerAcr;
Definir Alfa aSeqPar;
Definir Alfa aDiaPar;
Definir Alfa aVlrPar;
Definir Alfa aPerPar;
Definir Alfa aFpgPar;
Definir Alfa aDatEmi;
Definir Alfa aDatPrv;
Definir Alfa aDatEnt;
Definir Alfa aVctPar;
Definir Alfa aErroGer;
Definir Alfa aErroFec;
Definir Alfa aMsgFec;
Definir Alfa aRetPro;
Definir Alfa aRetPar;
Definir Alfa aRetSer;
Definir Alfa aRetObs;
Definir Alfa aFecPro;
Definir Alfa aFecPar;
Definir Alfa aFecSer;
Definir Alfa aFecObs;
Definir Alfa aEmpRet;
Definir Alfa aEnvio;
Definir Alfa aVinculo;
Definir Alfa aResultado;
Definir Alfa aNumOrc;
Definir Alfa aNumPed;
Definir Alfa aSeqInt;
Definir Data dDatPrc;
Definir Alfa aCodCpg;
Definir Alfa aTnsPro;
Definir Data dDatEmi;
Definir Data dDatPrv;
Definir Alfa aCodRoe;
Definir Alfa aCifFob;
Definir Alfa aSomFre;
Definir Alfa aOrcCli;
Definir Alfa aObsOrc;
Definir Alfa aTemPar;
Definir Alfa aPgtAnt;
Definir Alfa aAcePar;
Definir Alfa aCodMoe;
Definir Alfa aTipFat;
Definir Alfa aResEst;
Definir Alfa aCodPro;
Definir Alfa aCodDer;
Definir Alfa aTnsIte;
Definir Alfa aCodDep;
Definir Alfa aCodTpr;
Definir Alfa aUniMed;
Definir Alfa aCplIpc;
Definir Alfa aOrcIte;
Definir Alfa aSeqPcl;
Definir Data dDatEnt;
Definir Alfa aCodStr;
Definir Data dVctPar;

nEmpOri = CodEmp;
nFilOri = CodFil;
aSitOk = "PR";
Se (CodUsu <= 0)
{
  nFatal = 1;
  aMsg = "Usuario de execucao invalido para registrar a tentativa.";
}
Senao
{
  buscarGrupos();
}
/* Restaurar contexto inclusive nas falhas tratadas. Excecoes de runtime
   exigem encerrar a instancia do servico e reconciliar a solicitacao. */
Se ((CodEmp <> nEmpOri) ou (CodFil <> nFilOri))
{
  TrocaEmpresaFilial(nEmpOri, nFilOri);
}
gerarPedidosOrcamento.qtdGerados = nQtdGer;
gerarPedidosOrcamento.qtdErros = nQtdErro;
gerarPedidosOrcamento.qtdIgnorados = nQtdIgn;
gerarPedidosOrcamento.statusRetorno = 1;
Se ((nFatal = 1) ou (nQtdErro > 0))
{
  gerarPedidosOrcamento.statusRetorno = 0;
}
Se (nFatal = 0)
{
  aMsg = "Fila percorrida. Consulte as quantidades e USU_T119INT.USU_OBSPRC.";
}
gerarPedidosOrcamento.mensagemRetorno = aMsg;

Funcao buscarGrupos();
{
  SQL_Criar(CGRU);
  SQL_UsarAbrangencia(CGRU, 0);
  SQL_UsarSQLSenior2(CGRU, 0);
  SQL_DefinirComando(CGRU, "SELECT USU_CODEMP AS nCodEmp, \
    USU_CODFIL AS nCodFil FROM USU_T119INT \
    WHERE USU_SITINT = 'NP' AND COALESCE(USU_USUPRC, 0) = 0 \
    GROUP BY USU_CODEMP, USU_CODFIL \
    ORDER BY USU_CODEMP ASC, USU_CODFIL ASC");
  SQL_AbrirCursor(CGRU);
  Enquanto ((SQL_EOF(CGRU) = 0) e (nFatal = 0))
  {
    SQL_RetornarInteiro(CGRU, "nCodEmp", nCodEmp);
    SQL_RetornarInteiro(CGRU, "nCodFil", nCodFil);
    TrocaEmpresaFilial(nCodEmp, nCodFil);
    Se ((CodEmp <> nCodEmp) ou (CodFil <> nCodFil))
    {
      nFatal = 1;
      aMsg = "Nao foi possivel assumir a empresa/filial do grupo.";
    }
    Senao
    {
      buscarOrcamentos();
    }
    SQL_Proximo(CGRU);
  }
  SQL_FecharCursor(CGRU);
  SQL_Destruir(CGRU);
}

Funcao buscarOrcamentos();
{
  SQL_Criar(CORC);
  SQL_UsarAbrangencia(CORC, 0);
  SQL_UsarSQLSenior2(CORC, 0);
  SQL_DefinirComando(CORC, "SELECT I.USU_NUMORC AS nNumOrc, \
    I.USU_SEQINT AS nSeqInt FROM USU_T119INT I \
    INNER JOIN USU_T119OCT O ON O.USU_CODEMP = I.USU_CODEMP \
    AND O.USU_CODFIL = I.USU_CODFIL AND O.USU_NUMORC = I.USU_NUMORC \
    WHERE I.USU_CODEMP = :nCodEmp AND I.USU_CODFIL = :nCodFil \
    AND I.USU_SITINT = 'NP' AND COALESCE(I.USU_USUPRC, 0) = 0 \
    ORDER BY I.USU_NUMORC ASC, I.USU_SEQINT ASC");
  SQL_DefinirInteiro(CORC, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CORC, "nCodFil", nCodFil);
  SQL_AbrirCursor(CORC);
  Enquanto ((SQL_EOF(CORC) = 0) e (nFatal = 0))
  {
    SQL_RetornarInteiro(CORC, "nNumOrc", nNumOrc);
    SQL_RetornarInteiro(CORC, "nSeqInt", nSeqInt);
    processarOrcamento();
    SQL_Proximo(CORC);
  }
  SQL_FecharCursor(CORC);
  SQL_Destruir(CORC);
}

Funcao processarOrcamento();
{
  nOk = 1;
  nDono = 0;
  nNumPed = 0;
  nFechou = 0;
  aMsg = "Preparando geracao.";
  reivindicar();
  Se ((nDono = 1) e (nFatal = 0))
  {
    limparServico();
    montarCabecalho();
    Se (nOk = 1)
    {
      montarItens();
    }
    Se (nOk = 1)
    {
      montarParcelas();
    }
    Se (nOk = 1)
    {
      executarCriacao();
    }
    /* Vinculo real vem antes do fechamento, inclusive retorno parcial. */
    Se ((nNumPed > 0) e (nFatal = 0))
    {
      gravarVinculo();
    }
    Se ((nOk = 1) e (nNumPed > 0) e (nFatal = 0))
    {
      conferirItensGerados();
    }
    Se ((nOk = 1) e (nNumPed > 0) e (nFatal = 0))
    {
      fecharPedido();
    }
    Se (nFatal = 0)
    {
      registrarResultado();
    }
  }
  Senao
  {
    nQtdIgn++;
  }
}

Funcao reivindicar();
{
  IniciarTransacao();
  nTrans = 1;
  /* Mesmo bloqueio de cabecalho das regras de edicao/liberacao. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
  Se (nFatal = 0)
  {
    ExecSQLEx("UPDATE USU_T119INT SET USU_SITINT = USU_SITINT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt",
      nErro, aErro);
    conferirSql();
  }
  Se (nFatal = 0)
  {
    SQL_Criar(CINT);
    SQL_UsarAbrangencia(CINT, 0);
    SQL_UsarSQLSenior2(CINT, 0);
    SQL_DefinirComando(CINT, "SELECT COUNT(*) AS nPode \
      FROM USU_T119INT I INNER JOIN USU_T119OCT O \
      ON O.USU_CODEMP = I.USU_CODEMP AND O.USU_CODFIL = I.USU_CODFIL \
      AND O.USU_NUMORC = I.USU_NUMORC \
      WHERE I.USU_CODEMP = :nCodEmp AND I.USU_CODFIL = :nCodFil \
      AND I.USU_NUMORC = :nNumOrc AND I.USU_SEQINT = :nSeqInt \
      AND I.USU_SITINT = 'NP' AND COALESCE(I.USU_USUPRC, 0) = 0 \
      AND COALESCE(I.USU_NUMPED, 0) = 0 \
      AND COALESCE(O.USU_NUMPED, 0) = 0 AND O.USU_SITORC = '4' \
      AND O.USU_ORCBLO = 'S' AND NOT EXISTS \
      (SELECT 1 FROM USU_T119INT X WHERE X.USU_CODEMP = I.USU_CODEMP \
      AND X.USU_CODFIL = I.USU_CODFIL AND X.USU_NUMORC = I.USU_NUMORC \
      AND X.USU_SEQINT <> I.USU_SEQINT AND \
      (X.USU_SITINT <> 'NP' OR COALESCE(X.USU_NUMPED, 0) > 0 \
      OR COALESCE(X.USU_USUPRC, 0) > 0))");
    SQL_DefinirInteiro(CINT, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CINT, "nCodFil", nCodFil);
    SQL_DefinirInteiro(CINT, "nNumOrc", nNumOrc);
    SQL_DefinirInteiro(CINT, "nSeqInt", nSeqInt);
    SQL_AbrirCursor(CINT);
    SQL_RetornarInteiro(CINT, "nPode", nPode);
    SQL_FecharCursor(CINT);
    SQL_Destruir(CINT);
    Se (nPode = 1)
    {
      dDatPrc = DatSis;
      nHorPrc = HorSis;
      nUsuPrc = CodUsu;
      IntParaAlfa(nNumOrc, aNumOrc);
      IntParaAlfa(nSeqInt, aSeqInt);
      aEnvio = "Orcamento=" + aNumOrc + "; sequencia=" + aSeqInt;
      ExecSQLEx("UPDATE USU_T119INT SET \
        USU_DATPRC = :dDatPrc, USU_HORPRC = :nHorPrc, \
        USU_USUPRC = :nUsuPrc, USU_REQENV = :aEnvio, \
        USU_OBSPRC = 'Solicitacao reivindicada. Nao reenviar sem conferir.' \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt",
        nErro, aErro);
      conferirSql();
      Se (nFatal = 0)
      {
        nDono = 1;
      }
    }
  }
  Se (nTrans = 1)
  {
    FinalizarTransacao();
    nTrans = 0;
  }
}

Funcao limparServico();
{
  /* ExcluirLinha e LinhaAtual sao operacoes documentadas das listas.
     Limpar pais remove os filhos; nao acumular pedidos entre iteracoes. */
  Enquanto (wsPed.pedido.QtdLinhas > 0)
  {
    wsPed.pedido.LinhaAtual = 0;
    wsPed.pedido.ExcluirLinha();
  }
  Enquanto (wsPed.respostaPedido.QtdLinhas > 0)
  {
    wsPed.respostaPedido.LinhaAtual = 0;
    wsPed.respostaPedido.ExcluirLinha();
  }
  wsPed.pedido.CriarLinha();
  wsPed.pedido.opeExe = "I";
  wsPed.pedido.codEmp = nCodEmp;
  wsPed.pedido.codFil = nCodFil;
  wsPed.pedido.numPed = 0;
  wsPed.pedido.fecPed = "N";
  wsPed.ignorarErrosParcela = "N";
}

Funcao montarCabecalho();
{
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT COALESCE(USU_CODCLI, 0) AS nCodCli, \
    COALESCE(USU_CODREP, 0) AS nCodRep, \
    COALESCE(USU_CODCPG, ' ') AS aCodCpg, \
    COALESCE(USU_CODFPG, 0) AS nCodFpg, \
    COALESCE(USU_TIPPED, 0) AS nTipPed, \
    COALESCE(USU_PRCPED, 0) AS nPrcPed, \
    COALESCE(USU_TNSPRO, ' ') AS aTnsPro, \
    USU_DATEMI AS dDatEmi, \
    USU_DATPRV AS dDatPrv, \
    COALESCE(USU_SEQENT, 0) AS nSeqEnt, \
    COALESCE(USU_CODTRA, 0) AS nCodTra, \
    COALESCE(USU_CODROE, ' ') AS aCodRoe, \
    COALESCE(USU_CIFFOB, ' ') AS aCifFob, \
    COALESCE(USU_SOMFRE, ' ') AS aSomFre, \
    COALESCE(USU_VLRFRE, 0) AS nVlrFre, \
    COALESCE(USU_VLRFRD, 0) AS nVlrFrd, \
    COALESCE(USU_VLRSEG, 0) AS nVlrSeg, \
    COALESCE(USU_VLREMB, 0) AS nVlrEmb, \
    COALESCE(USU_VLRENC, 0) AS nVlrEnc, \
    COALESCE(USU_VLROUT, 0) AS nVlrOut, \
    COALESCE(USU_VLRDAR, 0) AS nVlrDar, \
    COALESCE(USU_VLROUD, 0) AS nVlrOud, \
    COALESCE(USU_PERDS1, 0) AS nPerDs1, \
    COALESCE(USU_PERDS2, 0) AS nPerDs2, \
    COALESCE(USU_PERDS3, 0) AS nPerDs3, \
    COALESCE(USU_PERDS4, 0) AS nPerDs4, \
    COALESCE(USU_PERDS5, 0) AS nPerDs5, \
    COALESCE(USU_ORCCLI, ' ') AS aOrcCli, \
    COALESCE(USU_OBSORC, ' ') AS aObsOrc, \
    COALESCE(USU_TEMPAR, ' ') AS aTemPar, \
    COALESCE(USU_PGTANT, ' ') AS aPgtAnt, \
    COALESCE(USU_ACEPAR, ' ') AS aAcePar, \
    COALESCE(USU_CATCLI, 0) AS nCatCli, \
    COALESCE(USU_CODMOE, ' ') AS aCodMoe, \
    COALESCE(USU_TIPFAT, ' ') AS aTipFat, \
    COALESCE(USU_RESEST, ' ') AS aResEst, \
    COALESCE(USU_CLICON, 0) AS nCliCon, \
    COALESCE(USU_NROPRO, 0) AS nNroPro, \
    COALESCE(USU_IDMAGENTO, 0) AS nIdMag, \
    COALESCE(USU_VLRLIQ, 0) AS nVlrLiq \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);

  Se (SQL_EOF(CCAB) = 0)
  {
    SQL_RetornarInteiro(CCAB, "nCodCli", nCodCli);
    SQL_RetornarInteiro(CCAB, "nCodRep", nCodRep);
    SQL_RetornarAlfa(CCAB, "aCodCpg", aCodCpg);
    SQL_RetornarInteiro(CCAB, "nCodFpg", nCodFpg);
    SQL_RetornarInteiro(CCAB, "nTipPed", nTipPed);
    SQL_RetornarInteiro(CCAB, "nPrcPed", nPrcPed);
    SQL_RetornarAlfa(CCAB, "aTnsPro", aTnsPro);
    SQL_RetornarData(CCAB, "dDatEmi", dDatEmi);
    SQL_RetornarData(CCAB, "dDatPrv", dDatPrv);
    SQL_RetornarInteiro(CCAB, "nSeqEnt", nSeqEnt);
    SQL_RetornarInteiro(CCAB, "nCodTra", nCodTra);
    SQL_RetornarAlfa(CCAB, "aCodRoe", aCodRoe);
    SQL_RetornarAlfa(CCAB, "aCifFob", aCifFob);
    SQL_RetornarAlfa(CCAB, "aSomFre", aSomFre);
    SQL_RetornarFlutuante(CCAB, "nVlrFre", nVlrFre);
    SQL_RetornarFlutuante(CCAB, "nVlrFrd", nVlrFrd);
    SQL_RetornarFlutuante(CCAB, "nVlrSeg", nVlrSeg);
    SQL_RetornarFlutuante(CCAB, "nVlrEmb", nVlrEmb);
    SQL_RetornarFlutuante(CCAB, "nVlrEnc", nVlrEnc);
    SQL_RetornarFlutuante(CCAB, "nVlrOut", nVlrOut);
    SQL_RetornarFlutuante(CCAB, "nVlrDar", nVlrDar);
    SQL_RetornarFlutuante(CCAB, "nVlrOud", nVlrOud);
    SQL_RetornarFlutuante(CCAB, "nPerDs1", nPerDs1);
    SQL_RetornarFlutuante(CCAB, "nPerDs2", nPerDs2);
    SQL_RetornarFlutuante(CCAB, "nPerDs3", nPerDs3);
    SQL_RetornarFlutuante(CCAB, "nPerDs4", nPerDs4);
    SQL_RetornarFlutuante(CCAB, "nPerDs5", nPerDs5);
    SQL_RetornarAlfa(CCAB, "aOrcCli", aOrcCli);
    SQL_RetornarAlfa(CCAB, "aObsOrc", aObsOrc);
    SQL_RetornarAlfa(CCAB, "aTemPar", aTemPar);
    SQL_RetornarAlfa(CCAB, "aPgtAnt", aPgtAnt);
    SQL_RetornarAlfa(CCAB, "aAcePar", aAcePar);
    SQL_RetornarInteiro(CCAB, "nCatCli", nCatCli);
    SQL_RetornarAlfa(CCAB, "aCodMoe", aCodMoe);
    SQL_RetornarAlfa(CCAB, "aTipFat", aTipFat);
    SQL_RetornarAlfa(CCAB, "aResEst", aResEst);
    SQL_RetornarInteiro(CCAB, "nCliCon", nCliCon);
    SQL_RetornarInteiro(CCAB, "nNroPro", nNroPro);
    SQL_RetornarInteiro(CCAB, "nIdMag", nIdMag);
    SQL_RetornarFlutuante(CCAB, "nVlrLiq", nVlrLiq);

  }
  Senao
  {
    nOk = 0;
    aMsg = "Cabecalho do orcamento nao encontrado.";
  }
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
  Se (nOk = 1)
  {
    LimpaEspacos(aObsOrc);
    Se ((nCodCli <= 0) ou (nCodRep <= 0) ou (nCodTra <= 0) ou
        (nVlrLiq <= 0) ou (aObsOrc = ""))
    {
      nOk = 0;
      aMsg = "Confira cliente, representante, transporte, total e observacao.";
    }
    IntParaAlfa(nCodCli, aCodCli);
    wsPed.pedido.codCli = aCodCli;
    IntParaAlfa(nCodRep, aCodRep);
    wsPed.pedido.codRep = aCodRep;
    wsPed.pedido.codCpg = aCodCpg;
    IntParaAlfa(nCodFpg, aCodFpg);
    wsPed.pedido.codFpg = aCodFpg;
    IntParaAlfa(nTipPed, aTipPed);
    wsPed.pedido.tipPed = aTipPed;
    wsPed.pedido.prcPed = nPrcPed;
    wsPed.pedido.tnsPro = aTnsPro;
    Se (dDatEmi > 0)
    {
      ConverteMascara(3, dDatEmi, aDatEmi, "DD/MM/YYYY");
      wsPed.pedido.datEmi = aDatEmi;
    }
    Se (dDatPrv > 0)
    {
      ConverteMascara(3, dDatPrv, aDatPrv, "DD/MM/YYYY");
      wsPed.pedido.datPrv = aDatPrv;
    }
    IntParaAlfa(nSeqEnt, aSeqEnt);
    wsPed.pedido.seqEnt = aSeqEnt;
    IntParaAlfa(nCodTra, aCodTra);
    wsPed.pedido.codTra = aCodTra;
    wsPed.pedido.codRoe = aCodRoe;
    wsPed.pedido.cifFob = aCifFob;
    wsPed.pedido.somFre = aSomFre;
    DecimalParaAlfa(nVlrFre, aVlrFre);
    wsPed.pedido.vlrFre = aVlrFre;
    DecimalParaAlfa(nVlrFrd, aVlrFrd);
    wsPed.pedido.vlrFrd = aVlrFrd;
    DecimalParaAlfa(nVlrSeg, aVlrSeg);
    wsPed.pedido.vlrSeg = aVlrSeg;
    DecimalParaAlfa(nVlrEmb, aVlrEmb);
    wsPed.pedido.vlrEmb = aVlrEmb;
    DecimalParaAlfa(nVlrEnc, aVlrEnc);
    wsPed.pedido.vlrEnc = aVlrEnc;
    DecimalParaAlfa(nVlrOut, aVlrOut);
    wsPed.pedido.vlrOut = aVlrOut;
    DecimalParaAlfa(nVlrDar, aVlrDar);
    wsPed.pedido.vlrDar = aVlrDar;
    DecimalParaAlfa(nVlrOud, aVlrOud);
    wsPed.pedido.vlrOud = aVlrOud;
    DecimalParaAlfa(nPerDs1, aPerDs1);
    wsPed.pedido.perDs1 = aPerDs1;
    DecimalParaAlfa(nPerDs2, aPerDs2);
    wsPed.pedido.perDs2 = aPerDs2;
    DecimalParaAlfa(nPerDs3, aPerDs3);
    wsPed.pedido.perDs3 = aPerDs3;
    DecimalParaAlfa(nPerDs4, aPerDs4);
    wsPed.pedido.perDs4 = aPerDs4;
    DecimalParaAlfa(nPerDs5, aPerDs5);
    wsPed.pedido.perDs5 = aPerDs5;
    wsPed.pedido.pedCli = aOrcCli;
    wsPed.pedido.obsPed = aObsOrc;
    wsPed.pedido.temPar = aTemPar;
    wsPed.pedido.pgtAnt = aPgtAnt;
    wsPed.pedido.acePar = aAcePar;
    IntParaAlfa(nCatCli, aCatCli);
    wsPed.pedido.catCli = aCatCli;
    wsPed.pedido.codMoe = aCodMoe;

    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_TIPFAT";
    wsPed.pedido.usuario.vlrUsu = aTipFat;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_RESEST";
    wsPed.pedido.usuario.vlrUsu = aResEst;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_CLICON";
    IntParaAlfa(nCliCon, aCliCon);
    wsPed.pedido.usuario.vlrUsu = aCliCon;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_NROPRO";
    IntParaAlfa(nNroPro, aNroPro);
    wsPed.pedido.usuario.vlrUsu = aNroPro;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_IDMAGENTO";
    IntParaAlfa(nIdMag, aIdMag);
    wsPed.pedido.usuario.vlrUsu = aIdMag;
  }
}

Funcao montarItens();
{
  nQtdIte = 0;
  SQL_Criar(CITE);
  SQL_UsarAbrangencia(CITE, 0);
  SQL_UsarSQLSenior2(CITE, 0);
  SQL_DefinirComando(CITE, "SELECT COALESCE(USU_SEQIPD, 0) AS nSeqIpd, \
    COALESCE(USU_CODPRO, ' ') AS aCodPro, \
    COALESCE(USU_CODDER, ' ') AS aCodDer, \
    COALESCE(USU_TNSPRO, ' ') AS aTnsIte, \
    COALESCE(USU_CODDEP, ' ') AS aCodDep, \
    COALESCE(USU_CODTPR, ' ') AS aCodTpr, \
    COALESCE(USU_QTDORC, 0) AS nQtdOrc, \
    COALESCE(USU_PREUNI, 0) AS nPreUni, \
    COALESCE(USU_UNIMED, ' ') AS aUniMed, \
    COALESCE(USU_CPLIPC, ' ') AS aCplIpc, \
    COALESCE(USU_ORCCLI, ' ') AS aOrcIte, \
    COALESCE(USU_SEQPCL, ' ') AS aSeqPcl, \
    USU_DATENT AS dDatEnt, \
    COALESCE(USU_PERDSC, 0) AS nPerDsc, \
    COALESCE(USU_VLRDSC, 0) AS nVlrDsc, \
    COALESCE(USU_PEROFE, 0) AS nPerOfe, \
    COALESCE(USU_PERACR, 0) AS nPerAcr, \
    COALESCE(USU_CODSTR, ' ') AS aCodStr \
    FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    ORDER BY USU_CODPRO ASC, USU_SEQIPD ASC");
  SQL_DefinirInteiro(CITE, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CITE, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CITE, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CITE);

  Enquanto ((SQL_EOF(CITE) = 0) e (nOk = 1))
  {
    SQL_RetornarInteiro(CITE, "nSeqIpd", nSeqIpd);
    SQL_RetornarAlfa(CITE, "aCodPro", aCodPro);
    SQL_RetornarAlfa(CITE, "aCodDer", aCodDer);
    SQL_RetornarAlfa(CITE, "aTnsIte", aTnsIte);
    SQL_RetornarAlfa(CITE, "aCodDep", aCodDep);
    SQL_RetornarAlfa(CITE, "aCodTpr", aCodTpr);
    SQL_RetornarFlutuante(CITE, "nQtdOrc", nQtdOrc);
    SQL_RetornarFlutuante(CITE, "nPreUni", nPreUni);
    SQL_RetornarAlfa(CITE, "aUniMed", aUniMed);
    SQL_RetornarAlfa(CITE, "aCplIpc", aCplIpc);
    SQL_RetornarAlfa(CITE, "aOrcIte", aOrcIte);
    SQL_RetornarAlfa(CITE, "aSeqPcl", aSeqPcl);
    SQL_RetornarData(CITE, "dDatEnt", dDatEnt);
    SQL_RetornarFlutuante(CITE, "nPerDsc", nPerDsc);
    SQL_RetornarFlutuante(CITE, "nVlrDsc", nVlrDsc);
    SQL_RetornarFlutuante(CITE, "nPerOfe", nPerOfe);
    SQL_RetornarFlutuante(CITE, "nPerAcr", nPerAcr);
    SQL_RetornarAlfa(CITE, "aCodStr", aCodStr);

    Se ((nQtdOrc <= 0) ou (nPreUni <= 0) ou (nSeqIpd <= 0))
    {
      nOk = 0;
      aMsg = "Item com sequencia, quantidade ou preco invalido.";
    }
    Senao
    {
      wsPed.pedido.produto.CriarLinha();
      wsPed.pedido.produto.opeExe = "I";
      wsPed.pedido.produto.seqIpd = nSeqIpd;
      wsPed.pedido.produto.codPro = aCodPro;
      wsPed.pedido.produto.codDer = aCodDer;
      wsPed.pedido.produto.tnsPro = aTnsIte;
      wsPed.pedido.produto.codDep = aCodDep;
      wsPed.pedido.produto.codTpr = aCodTpr;
      DecimalParaAlfa(nQtdOrc, aQtdOrc);
      wsPed.pedido.produto.qtdPed = aQtdOrc;
      DecimalParaAlfa(nPreUni, aPreUni);
      wsPed.pedido.produto.preUni = aPreUni;
      wsPed.pedido.produto.uniMed = aUniMed;
      wsPed.pedido.produto.cplIpd = aCplIpc;
      wsPed.pedido.produto.pedCli = aOrcIte;
      wsPed.pedido.produto.seqPcl = aSeqPcl;
      Se (dDatEnt > 0)
      {
        ConverteMascara(3, dDatEnt, aDatEnt, "DD/MM/YYYY");
        wsPed.pedido.produto.datEnt = aDatEnt;
      }
      DecimalParaAlfa(nPerDsc, aPerDsc);
      wsPed.pedido.produto.perDsc = aPerDsc;
      DecimalParaAlfa(nVlrDsc, aVlrDsc);
      wsPed.pedido.produto.vlrDsc = aVlrDsc;
      DecimalParaAlfa(nPerOfe, aPerOfe);
      wsPed.pedido.produto.perOfe = aPerOfe;
      DecimalParaAlfa(nPerAcr, aPerAcr);
      wsPed.pedido.produto.perAcr = aPerAcr;
      wsPed.pedido.produto.codStr = aCodStr;

      /* Percentual tem precedencia; nao duplicar desconto calculado. */
      Se (nPerDsc > 0)
      {
        wsPed.pedido.produto.vlrDsc = "0";
      }
      wsPed.pedido.produto.resEst = aResEst;
      nQtdIte++;
    }
    SQL_Proximo(CITE);
  }
  SQL_FecharCursor(CITE);
  SQL_Destruir(CITE);
  Se (nQtdIte = 0)
  {
    nOk = 0;
    aMsg = "Orcamento sem produtos para gerar.";
  }
}

Funcao montarParcelas();
{
  Se (aTemPar = "S")
  {
    nQtdPar = 0;
    nTotPar = 0;
    SQL_Criar(CPAR);
    SQL_UsarAbrangencia(CPAR, 0);
    SQL_UsarSQLSenior2(CPAR, 0);
    SQL_DefinirComando(CPAR, "SELECT COALESCE(USU_SEQPAR, 0) AS nSeqPar, \
      USU_VCTPAR AS dVctPar, \
      COALESCE(USU_DIAPAR, 0) AS nDiaPar, \
      COALESCE(USU_VLRPAR, 0) AS nVlrPar, \
      COALESCE(USU_PERPAR, 0) AS nPerPar, \
      COALESCE(USU_CODFPG, 0) AS nFpgPar \
      FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    ORDER BY USU_SEQPAR ASC");
    SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
    SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(CPAR);

    Enquanto ((SQL_EOF(CPAR) = 0) e (nOk = 1))
    {
      SQL_RetornarInteiro(CPAR, "nSeqPar", nSeqPar);
      SQL_RetornarData(CPAR, "dVctPar", dVctPar);
      SQL_RetornarInteiro(CPAR, "nDiaPar", nDiaPar);
      SQL_RetornarFlutuante(CPAR, "nVlrPar", nVlrPar);
      SQL_RetornarFlutuante(CPAR, "nPerPar", nPerPar);
      SQL_RetornarInteiro(CPAR, "nFpgPar", nFpgPar);

      Se ((nSeqPar <= 0) ou (nVlrPar <= 0) ou (nFpgPar <= 0) ou
          ((dVctPar <= 0) e (nDiaPar <= 0)))
      {
        nOk = 0;
        aMsg = "Parcela especial invalida.";
      }
      Senao
      {
        wsPed.pedido.parcelas.CriarLinha();
        wsPed.pedido.parcelas.opeExe = "I";
        IntParaAlfa(nSeqPar, aSeqPar);
        wsPed.pedido.parcelas.seqPar = aSeqPar;
        Se (dVctPar > 0)
        {
          ConverteMascara(3, dVctPar, aVctPar, "DD/MM/YYYY");
          wsPed.pedido.parcelas.vctPar = aVctPar;
        }
        IntParaAlfa(nDiaPar, aDiaPar);
        wsPed.pedido.parcelas.diaPar = aDiaPar;
        DecimalParaAlfa(nVlrPar, aVlrPar);
        wsPed.pedido.parcelas.vlrPar = aVlrPar;
        DecimalParaAlfa(nPerPar, aPerPar);
        wsPed.pedido.parcelas.perPar = aPerPar;
        IntParaAlfa(nFpgPar, aFpgPar);
        wsPed.pedido.parcelas.codFpg = aFpgPar;

        nTotPar = nTotPar + nVlrPar;
        nQtdPar++;
      }
      SQL_Proximo(CPAR);
    }
    SQL_FecharCursor(CPAR);
    SQL_Destruir(CPAR);
    nTotPar = nTotPar - nVlrLiq;
    ArredondarValor(nTotPar, 2);
    Se ((nQtdPar = 0) ou (nTotPar <> 0))
    {
      nOk = 0;
      aMsg = "Parcelas especiais nao fecham com o liquido do orcamento.";
    }
  }
}

Funcao executarCriacao();
{
  /* Reivindicacao ja confirmada. Nenhuma transacao local aberta. */
  wsPed.ModoExecucao = 1;
  wsPed.Executar();
  aErroGer = wsPed.ErroExecucao;
  LimpaEspacos(aErroGer);
  Se (aErroGer <> "")
  {
    nOk = 0;
    aMsg = "Falha de execucao; conferir eventual pedido criado: " + aErroGer;
  }
  Se (wsPed.respostaPedido.QtdLinhas <> 1)
  {
    nOk = 0;
    aMsg = "Resposta sem pedido unico. Reconciliar antes de qualquer reenvio.";
  }
  Senao
  {
    wsPed.respostaPedido.LinhaAtual = 0;
    aEmpRet = wsPed.respostaPedido.codEmp;
    AlfaParaInt(aEmpRet, nNumRet);
    nFilRet = wsPed.respostaPedido.codFil;
    Se ((nNumRet <> nCodEmp) ou (nFilRet <> nCodFil))
    {
      nOk = 0;
      aMsg = "Empresa/filial do retorno divergente. Reconciliar.";
    }
    Senao
    {
      nNumPed = wsPed.respostaPedido.numPed;
      nTipRet = wsPed.respostaPedido.tipRet;
      Se (nTipRet <> 1)
      {
        nOk = 0;
        aMsg = wsPed.respostaPedido.msgRet;
        LimpaEspacos(aMsg);
        Se (aMsg = "")
        {
          aMsg = wsPed.respostaPedido.retorno;
        }
      }
      conferirRetorno();
      /* Nao perder numero real mesmo com erro em item/parcela. */
      Se (nNumPed > 0)
      {
        SQL_Criar(CVAL);
        SQL_UsarAbrangencia(CVAL, 0);
        SQL_UsarSQLSenior2(CVAL, 0);
        SQL_DefinirComando(CVAL, "SELECT COUNT(*) AS nValPed FROM E120PED \
          WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
          AND NUMPED = :nNumPed AND CODCLI = :nCodCli");
        SQL_DefinirInteiro(CVAL, "nCodEmp", nCodEmp);
        SQL_DefinirInteiro(CVAL, "nCodFil", nCodFil);
        SQL_DefinirInteiro(CVAL, "nNumPed", nNumPed);
        SQL_DefinirInteiro(CVAL, "nCodCli", nCodCli);
        SQL_AbrirCursor(CVAL);
        SQL_RetornarInteiro(CVAL, "nValPed", nValPed);
        SQL_FecharCursor(CVAL);
        SQL_Destruir(CVAL);
        Se (nValPed <> 1)
        {
          IntParaAlfa(nNumPed, aNumPed);
          nNumPed = 0;
          nOk = 0;
          aMsg = "Pedido retornado nao confirmado no banco: " + aNumPed;
        }
      }
      Senao
      {
        nOk = 0;
        aMsg = "Retorno sem numero real. Reconciliar; nao reenviar.";
      }
    }
  }
}

Funcao conferirRetorno();
{
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridPro.QtdLinhas)
  {
    wsPed.respostaPedido.gridPro.LinhaAtual = nLinha;
    aRetPro = wsPed.respostaPedido.gridPro.retorno;
    LimpaEspacos(aRetPro);
    Se ((aRetPro <> "") e (aRetPro <> "OK"))
    {
      nOk = 0;
      aMsg = "gridPro: " + aRetPro;
    }
    nLinha++;
  }
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridPar.QtdLinhas)
  {
    wsPed.respostaPedido.gridPar.LinhaAtual = nLinha;
    aRetPar = wsPed.respostaPedido.gridPar.retorno;
    LimpaEspacos(aRetPar);
    Se ((aRetPar <> "") e (aRetPar <> "OK"))
    {
      nOk = 0;
      aMsg = "gridPar: " + aRetPar;
    }
    nLinha++;
  }
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridSer.QtdLinhas)
  {
    wsPed.respostaPedido.gridSer.LinhaAtual = nLinha;
    aRetSer = wsPed.respostaPedido.gridSer.retorno;
    LimpaEspacos(aRetSer);
    Se ((aRetSer <> "") e (aRetSer <> "OK"))
    {
      nOk = 0;
      aMsg = "gridSer: " + aRetSer;
    }
    nLinha++;
  }
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridObs.QtdLinhas)
  {
    wsPed.respostaPedido.gridObs.LinhaAtual = nLinha;
    aRetObs = wsPed.respostaPedido.gridObs.retorno;
    LimpaEspacos(aRetObs);
    Se ((aRetObs <> "") e (aRetObs <> "OK"))
    {
      nOk = 0;
      aMsg = "gridObs: " + aRetObs;
    }
    nLinha++;
  }
}

Funcao conferirItensGerados();
{
  /* Nao presumir sequencias iguais se o ERP expandir kits/montados. */
  SQL_Criar(CVAL);
  SQL_UsarAbrangencia(CVAL, 0);
  SQL_UsarSQLSenior2(CVAL, 0);
  SQL_DefinirComando(CVAL, "SELECT COUNT(*) AS nIteReal \
    FROM E120IPD WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
    AND NUMPED = :nNumPed");
  SQL_DefinirInteiro(CVAL, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CVAL, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CVAL, "nNumPed", nNumPed);
  SQL_AbrirCursor(CVAL);
  SQL_RetornarInteiro(CVAL, "nIteReal", nIteReal);
  SQL_FecharCursor(CVAL);
  SQL_Destruir(CVAL);
  SQL_Criar(CVAL);
  SQL_UsarAbrangencia(CVAL, 0);
  SQL_UsarSQLSenior2(CVAL, 0);
  SQL_DefinirComando(CVAL, "SELECT COUNT(*) AS nIteIgual \
    FROM USU_T119OCI O INNER JOIN E120IPD P \
    ON P.CODEMP = O.USU_CODEMP AND P.CODFIL = O.USU_CODFIL \
    AND P.NUMPED = :nNumPed AND P.SEQIPD = O.USU_SEQIPD \
    AND P.CODPRO = O.USU_CODPRO \
    AND COALESCE(P.CODDER, ' ') = COALESCE(O.USU_CODDER, ' ') \
    AND P.QTDPED = O.USU_QTDORC \
    WHERE O.USU_CODEMP = :nCodEmp AND O.USU_CODFIL = :nCodFil \
    AND O.USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CVAL, "nNumPed", nNumPed);
  SQL_DefinirInteiro(CVAL, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CVAL, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CVAL, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CVAL);
  SQL_RetornarInteiro(CVAL, "nIteIgual", nIteIgual);
  SQL_FecharCursor(CVAL);
  SQL_Destruir(CVAL);
  Se ((nIteReal <> nQtdIte) ou (nIteIgual <> nQtdIte))
  {
    nOk = 0;
    aMsg = "Pedido criado com itens/sequencias divergentes. Reconciliar.";
  }
}

Funcao gravarVinculo();
{
  IniciarTransacao();
  nTrans = 1;
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
  Se (nFatal = 0)
  {
    SQL_Criar(CVAL);
    SQL_UsarAbrangencia(CVAL, 0);
    SQL_UsarSQLSenior2(CVAL, 0);
    SQL_DefinirComando(CVAL, "SELECT COALESCE(USU_NUMPED, 0) AS nVinculo \
      FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
      AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
    SQL_DefinirInteiro(CVAL, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CVAL, "nCodFil", nCodFil);
    SQL_DefinirInteiro(CVAL, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(CVAL);
    nVinculo = -1;
    Se (SQL_EOF(CVAL) = 0)
    {
      SQL_RetornarInteiro(CVAL, "nVinculo", nVinculo);
    }
    SQL_FecharCursor(CVAL);
    SQL_Destruir(CVAL);
    Se ((nVinculo <> 0) e (nVinculo <> nNumPed))
    {
      DesfazerTransacao();
      nTrans = 0;
      nFatal = 1;
      IntParaAlfa(nNumPed, aNumPed);
      aMsg = "Vinculo divergente. Pedido criado: " + aNumPed;
    }
  }
  Se (nFatal = 0)
  {
    ExecSQLEx("UPDATE USU_T119OCT SET USU_NUMPED = :nNumPed \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc", nErro, aErro);
    conferirSql();
  }
  Se (nFatal = 0)
  {
    IntParaAlfa(nNumPed, aNumPed);
    aVinculo = "Pedido criado=" + aNumPed + "; fechamento ainda nao confirmado.";
    ExecSQLEx("UPDATE USU_T119INT SET USU_NUMPED = :nNumPed, \
      USU_OBSPRC = :aVinculo, USU_REQREC = :aVinculo \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt",
      nErro, aErro);
    conferirSql();
  }
  Se (nTrans = 1)
  {
    FinalizarTransacao();
    nTrans = 0;
    nQtdGer++;
  }
}

Funcao fecharPedido();
{
  Enquanto (wsFec.pedido.QtdLinhas > 0)
  {
    wsFec.pedido.LinhaAtual = 0;
    wsFec.pedido.ExcluirLinha();
  }
  Enquanto (wsFec.respostaPedido.QtdLinhas > 0)
  {
    wsFec.respostaPedido.LinhaAtual = 0;
    wsFec.respostaPedido.ExcluirLinha();
  }
  wsFec.pedido.CriarLinha();
  wsFec.pedido.opeExe = "A";
  wsFec.pedido.codEmp = nCodEmp;
  wsFec.pedido.codFil = nCodFil;
  wsFec.pedido.numPed = nNumPed;
  wsFec.pedido.fecPed = "S";
  wsFec.ModoExecucao = 1;
  wsFec.Executar();
  aErroFec = wsFec.ErroExecucao;
  LimpaEspacos(aErroFec);
  nOk = 0;
  aMsg = "Pedido criado. Fechamento nao confirmado; nao gerar novamente.";
  Se ((aErroFec = "") e (wsFec.respostaPedido.QtdLinhas = 1))
  {
    wsFec.respostaPedido.LinhaAtual = 0;
    aEmpRet = wsFec.respostaPedido.codEmp;
    AlfaParaInt(aEmpRet, nNumRet);
    Se ((wsFec.respostaPedido.tipRet = 1) e
        (wsFec.respostaPedido.numPed = nNumPed) e
        (wsFec.respostaPedido.codFil = nCodFil) e (nNumRet = nCodEmp))
    {
      SQL_Criar(CVAL);
      SQL_UsarAbrangencia(CVAL, 0);
      SQL_UsarSQLSenior2(CVAL, 0);
      SQL_DefinirComando(CVAL, "SELECT SITPED AS nSitPed FROM E120PED \
        WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
        AND NUMPED = :nNumPed");
      SQL_DefinirInteiro(CVAL, "nCodEmp", nCodEmp);
      SQL_DefinirInteiro(CVAL, "nCodFil", nCodFil);
      SQL_DefinirInteiro(CVAL, "nNumPed", nNumPed);
      SQL_AbrirCursor(CVAL);
      nSitPed = 0;
      Se (SQL_EOF(CVAL) = 0)
      {
        SQL_RetornarInteiro(CVAL, "nSitPed", nSitPed);
      }
      SQL_FecharCursor(CVAL);
      SQL_Destruir(CVAL);
      Se ((nSitPed = 1) ou (nSitPed = 2))
      {
        nOk = 1;
        nFechou = 1;
        aMsg = "Pedido gerado e fechado. Conferir aprovacoes no pedido.";
      }
    }
    Senao
    {
      aMsgFec = wsFec.respostaPedido.msgRet;
      aMsg = "Pedido criado; erro no fechamento: " + aMsgFec;
    }
  }
  Senao
  {
    Se (aErroFec <> "")
    {
      aMsg = "Pedido criado; falha no fechamento: " + aErroFec;
    }
  }
  /* Alguns erros sao devolvidos nas grades, mesmo com cabecalho valido. */
  Se (nOk = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridPro.QtdLinhas)
    {
      wsFec.respostaPedido.gridPro.LinhaAtual = nLinha;
      aFecPro = wsFec.respostaPedido.gridPro.retorno;
      LimpaEspacos(aFecPro);
      Se ((aFecPro <> "") e (aFecPro <> "OK"))
      {
        nOk = 0;
        nFechou = 0;
        aMsg = "Fechamento gridPro: " + aFecPro;
      }
      nLinha++;
    }
  }
  Se (nOk = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridPar.QtdLinhas)
    {
      wsFec.respostaPedido.gridPar.LinhaAtual = nLinha;
      aFecPar = wsFec.respostaPedido.gridPar.retorno;
      LimpaEspacos(aFecPar);
      Se ((aFecPar <> "") e (aFecPar <> "OK"))
      {
        nOk = 0;
        nFechou = 0;
        aMsg = "Fechamento gridPar: " + aFecPar;
      }
      nLinha++;
    }
  }
  Se (nOk = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridSer.QtdLinhas)
    {
      wsFec.respostaPedido.gridSer.LinhaAtual = nLinha;
      aFecSer = wsFec.respostaPedido.gridSer.retorno;
      LimpaEspacos(aFecSer);
      Se ((aFecSer <> "") e (aFecSer <> "OK"))
      {
        nOk = 0;
        nFechou = 0;
        aMsg = "Fechamento gridSer: " + aFecSer;
      }
      nLinha++;
    }
  }
  Se (nOk = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridObs.QtdLinhas)
    {
      wsFec.respostaPedido.gridObs.LinhaAtual = nLinha;
      aFecObs = wsFec.respostaPedido.gridObs.retorno;
      LimpaEspacos(aFecObs);
      Se ((aFecObs <> "") e (aFecObs <> "OK"))
      {
        nOk = 0;
        nFechou = 0;
        aMsg = "Fechamento gridObs: " + aFecObs;
      }
      nLinha++;
    }
  }}

Funcao registrarResultado();
{
  aSitFim = "ER";
  Se ((nOk = 1) e (nFechou = 1))
  {
    aSitFim = aSitOk;
  }
  aResultado = aMsg;
  CopiarAlfa(aMsg, 1, 200);
  IniciarTransacao();
  nTrans = 1;
  ExecSQLEx("UPDATE USU_T119INT SET USU_SITINT = :aSitFim, \
    USU_NUMPED = :nNumPed, USU_OBSPRC = :aMsg, USU_REQREC = :aResultado \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt",
    nErro, aErro);
  conferirSql();
  Se ((nFatal = 0) e (nOk = 1) e (nFechou = 1))
  {
    /* SITORC=5 indica pedido integrado, nao aprovacao de todas as areas.
       Nao substituir valores locais por estimativas: equiparacao separada. */
    ExecSQLEx("UPDATE USU_T119OCT SET USU_SITORC = '5' \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_NUMPED = :nNumPed",
      nErro, aErro);
    conferirSql();
  }
  Se (nTrans = 1)
  {
    FinalizarTransacao();
    nTrans = 0;
    Se (aSitFim <> aSitOk)
    {
      nQtdErro++;
    }
  }
}

Funcao conferirSql();
{
  Se (nErro <> 0)
  {
    Se (nTrans = 1)
    {
      DesfazerTransacao();
      nTrans = 0;
    }
    nFatal = 1;
    nOk = 0;
    IntParaAlfa(nNumOrc, aNumOrc);
    IntParaAlfa(nNumPed, aNumPed);
    aMsg = "Falha de persistencia. Orcamento " + aNumOrc +
           "; pedido " + aNumPed + ". Reconciliar. " + aErro;
  }
}

