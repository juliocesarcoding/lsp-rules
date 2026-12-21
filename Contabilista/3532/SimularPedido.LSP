/*
  Chamado: 3532
  Alteracao: 16/12/2026
  Contexto: acao SGI SimularPedido.
  Salvar a edicao da tela antes de ler os dados para simulacao.
  Integracao da margem apos gravar os valores simulados.
  Barra de progresso por etapa, com fechamento nos erros tratados.
  Porta: interno.com.senior.cwb.precificacao.calculaMargemOrcamento.
  Integracao pendente de compilacao e homologacao no Senior.
*/
Definir interno.com.senior.cwb.orcamento.calculaMargemOrcamento wsMar;
Definir Funcao invalidarMargem();
Definir Funcao calcularMargemOrc();
Definir Funcao encerrarProgresso();
Definir Numero nBarra;
Definir Alfa aChvMar;
Definir Alfa aErroMar;
Definir interno.com.senior.g5.co.mcm.ven.pedidos.SimularPedidos_2 wsSim;
/* Variaveis originais por item, indexadas de 1 a 100 (somente em memoria). */
Definir Tabela itensOriginais[100] =
{
  Numero nItemSeqIpd;
  Alfa aItemCodPro[250];
  Alfa aItemCodDer[250];
  Alfa aItemTnsPro[250];
  Alfa aItemCodDep[250];
  Alfa aItemCodTpr[250];
  Numero nItemQtdPed;
  Numero nItemPreUni;
  Alfa aItemPedCli[250];
  Alfa aItemSeqPcl[250];
  Alfa aItemCplIpd[250];
  Data dItemDatEnt;
  Numero nItemPerDsc;
  Numero nItemVlrDsc;
  Numero nItemPerOfe;
  Numero nItemPerAcr;
  Alfa aItemCodStr[250];
  Alfa aItemUniMed[250];
};
Definir Funcao lerItemSim();
Definir Numero nPosItemSim;
Definir Alfa aCampoItemAlterado;
Definir Alfa aSeqItemAlterado;
Definir Numero nItemSeqIpd;
Definir Alfa aItemCodPro;
Definir Alfa aItemCodDer;
Definir Alfa aItemTnsPro;
Definir Alfa aItemCodDep;
Definir Alfa aItemCodTpr;
Definir Numero nItemQtdPed;
Definir Numero nItemPreUni;
Definir Alfa aItemPedCli;
Definir Alfa aItemSeqPcl;
Definir Alfa aItemCplIpd;
Definir Data dItemDatEnt;
Definir Numero nItemPerDsc;
Definir Numero nItemVlrDsc;
Definir Numero nItemPerOfe;
Definir Numero nItemPerAcr;
Definir Alfa aItemCodStr;
Definir Alfa aItemUniMed;
Definir Funcao registrarRetornoSim();
Definir Numero nErroSim;
Definir Numero nPedidoRet;
Definir Numero nLinhaRet;
Definir Numero nSeqRet;
Definir Numero nStatusRet;
Definir Numero nFalhaPedido;
Definir Numero nFalhaGeral;
Definir Alfa aFalhasSim;
Definir Alfa aTextoRet;
Definir Alfa aGrupoRet;
Definir Alfa aIdRet;
Definir Alfa aQuebra;
Definir Alfa aErroExec;
Definir Alfa aMsgGeral;
Definir Numero nCabCodEmp;
Definir Numero nCabCodFil;
Definir Numero nCabCodCli;
Definir Numero nCabTipPed;
Definir Alfa aCabTnsPro;
Definir Numero nCabCodRep;
Definir Alfa aCabCodCpg;
Definir Numero nCabCodFpg;
Definir Data dCabDatEmi;
Definir Numero nCabHorEmi;
Definir Data dCabDatPrv;
Definir Numero nCabSeqEnt;
Definir Numero nCabCodTra;
Definir Alfa aCabCifFob;
Definir Alfa aCabSomFre;
Definir Numero nCabVlrFre;
Definir Numero nCabVlrFrd;
Definir Numero nCabVlrSeg;
Definir Numero nCabVlrEmb;
Definir Numero nCabVlrEnc;
Definir Numero nCabVlrOut;
Definir Numero nCabVlrDar;
Definir Numero nCabVlrOud;
Definir Numero nCabPerDs1;
Definir Numero nCabPerDs2;
Definir Numero nCabPerDs3;
Definir Numero nCabPerDs4;
Definir Numero nCabPerDs5;
Definir Alfa aCabPedCli;
Definir Alfa aCabObsPed;
Definir Alfa aCabPgtAnt;
Definir Alfa aCabAcePar;
Definir Numero nCabCatCli;
Definir Alfa aCabTemPar;
Definir Alfa aCabCodMoe;
Definir Cursor curCab;
Definir Cursor curIte;
Definir Cursor curParExistente;
Definir Cursor curParSeguinte;
Definir Numero nQtdPar;
Definir Numero nIdxPar;
Definir Numero nSeqPar;
Definir Numero nTemPar;
Definir Numero nPosPar;
Definir Numero nTamConta;
Definir Alfa aSeqPar;
Definir Alfa aSeqsPar;
Definir Alfa pCodCrp;
Definir Alfa pCodFcr;
Definir Data pDatFcr;
Definir Numero pDiaPar;
Definir Data pVctPar;
Definir Numero pPerPar;
Definir Numero pVlrPar;
Definir Numero pDscPar;
Definir Alfa pObsPar;
Definir Numero pUsuGer;
Definir Data pDatGer;
Definir Numero pHorGer;
Definir Numero pCodFpg;
Definir Alfa pCodTpt;
Definir Alfa pCodPor;
Definir Data pDatNeg;
Definir Numero pDscNeg;
Definir Numero pCodSac;
Definir Alfa pCheBan;
Definir Alfa pCheAge;
Definir Alfa pCheCta;
Definir Alfa pCheNum;
Definir Alfa pCodBar;
Definir Alfa pCatTef;
Definir Alfa pNsuTef;
Definir Alfa pCatExt;
Definir Numero pVlrRps;
Definir Numero pCodOpe;
Definir Alfa pCarCov;
Definir Alfa pCarPre;
Definir Numero pCodCnv;
Definir Numero pVlrTro;
Definir Numero pFpgTro;
Definir Numero pDscAnt;
Definir Numero pDscPon;
Definir Alfa pJurVen;
Definir Data pDatPpt;
Definir Alfa pEntPar;
Definir Alfa pIndPag;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nQtd;
Definir Numero nIndice;
Definir Numero nBusca;
Definir Numero nAchou;
Definir Numero nSeqIpd;
Definir Numero nErro;
Definir Alfa aErro;
Definir Alfa aTipFat;
Definir Alfa aResEst;
Definir Numero cVlrFum;
Definir Numero cVlrFre;
Definir Numero cVlrSeg;
Definir Numero cVlrEmb;
Definir Numero cVlrEnc;
Definir Numero cVlrOut;
Definir Numero cVlrDar;
Definir Numero cVlrFrd;
Definir Numero cVlrOud;
Definir Numero cPerDs1;
Definir Numero cPerDs2;
Definir Numero cPerDs3;
Definir Numero cPerDs4;
Definir Numero cVlrBpr;
Definir Numero cVlrDpr;
Definir Numero cVlrBse;
Definir Numero cVlrDse;
Definir Numero cVlrDs1;
Definir Numero cVlrDs2;
Definir Numero cVlrDs3;
Definir Numero cVlrDs4;
Definir Numero cVlrOfe;
Definir Numero cVlrDzf;
Definir Numero cVlrBip;
Definir Numero cVlrIpi;
Definir Numero cVlrBic;
Definir Numero cVlrIcm;
Definir Numero cVlrBsi;
Definir Numero cVlrSic;
Definir Numero cVlrBsp;
Definir Numero cVlrStp;
Definir Numero cVlrBsc;
Definir Numero cVlrStc;
Definir Numero cVlrBis;
Definir Numero cVlrIss;
Definir Numero cVlrBir;
Definir Numero cVlrIrf;
Definir Numero cVlrBin;
Definir Numero cVlrIns;
Definir Numero cVlrBco;
Definir Numero cVlrCom;
Definir Numero cVlrLpr;
Definir Numero cVlrLse;
Definir Numero cVlrLou;
Definir Numero cVlrLiq;
Definir Numero cVlrPli;
Definir Numero cVlrFin;
Definir Numero cVlrAdt;
Definir Numero cQtdOri;
Definir Numero cVlrOri;
Definir Numero cPerFre;
Definir Numero cPerSeg;
Definir Numero cPerEmb;
Definir Numero cPerEnc;
Definir Numero cPerOut;
Definir Numero cPerOf1;
Definir Numero cPerOf2;
Definir Numero cVlrBcl;
Definir Numero cVlrCsl;
Definir Numero cVlrBpt;
Definir Numero cVlrPit;
Definir Numero cVlrBct;
Definir Numero cVlrCrt;
Definir Numero cVlrBor;
Definir Numero cVlrOur;
Definir Numero cVlrRis;
Definir Numero cVlrBpf;
Definir Numero cVlrPif;
Definir Numero cVlrBcf;
Definir Numero cVlrCff;
Definir Numero cQtdItp;
Definir Numero cQtdIts;
Definir Numero cPerDs5;
Definir Numero cVlrDs5;
Definir Numero cQtdBpf;
Definir Numero cQtdBcf;
Definir Numero cQtdBip;
Definir Numero cVlrEcf;
Definir Numero cPerEcf;
Definir Numero cBasIdf;
Definir Numero cVlrIdf;
Definir Numero cVlrIcd;
Definir Numero cVlrTot;
Definir Numero cVlrIor;
Definir Numero cVlrBde;
Definir Numero cVlrIde;
Definir Numero cBasFcp;
Definir Numero cVlrFcp;
Definir Numero cBstFcp;
Definir Numero cVstFcp;
Definir Numero cIcmBfc;
Definir Numero cIcmVfc;
Definir Numero cQtdVpf;
Definir Numero cQtdMfp;
Definir Alfa cCodMcp;
Definir Numero cCotMfp;
Definir Numero cCotMoe;
Definir Alfa cFecMoe;
Definir Alfa cCodMar;
Definir Numero iPreUni;
Definir Numero iPerDsc;
Definir Numero iPerOfe;
Definir Numero iPerAcr;
Definir Numero iPerIpi;
Definir Numero iPerIcm;
Definir Numero iPerCom;
Definir Numero iVlrFre;
Definir Numero iVlrSeg;
Definir Numero iVlrEmb;
Definir Numero iVlrEnc;
Definir Numero iVlrOut;
Definir Numero iVlrDar;
Definir Numero iVlrFrd;
Definir Numero iVlrOud;
Definir Numero iVlrBru;
Definir Numero iVlrDsc;
Definir Numero iVlrDs1;
Definir Numero iVlrDs2;
Definir Numero iVlrDs3;
Definir Numero iVlrDs4;
Definir Numero iVlrOfe;
Definir Numero iVlrDzf;
Definir Numero iVlrBip;
Definir Numero iVlrIpi;
Definir Numero iVlrBic;
Definir Numero iVlrIcm;
Definir Numero iVlrBsi;
Definir Numero iVlrIcs;
Definir Numero iVlrBsp;
Definir Numero iVlrStp;
Definir Numero iVlrBsc;
Definir Numero iVlrStc;
Definir Numero iVlrBco;
Definir Numero iVlrCom;
Definir Numero iVlrLpr;
Definir Numero iVlrLou;
Definir Numero iVlrLiq;
Definir Numero iVlrFin;
Definir Numero iPreVen;
Definir Numero iPreBru;
Definir Numero iPerDs1;
Definir Numero iPerDs2;
Definir Numero iPerDs3;
Definir Numero iPerDs4;
Definir Numero iVlrRis;
Definir Numero iPerPit;
Definir Numero iVlrBpt;
Definir Numero iVlrPit;
Definir Numero iPerCrt;
Definir Numero iVlrBct;
Definir Numero iVlrCrt;
Definir Numero iPerCsl;
Definir Numero iVlrBcl;
Definir Numero iVlrBor;
Definir Numero iVlrOur;
Definir Numero iPerIrf;
Definir Numero iVlrBir;
Definir Numero iVlrIrf;
Definir Numero iVlrBpf;
Definir Numero iPerPif;
Definir Numero iVlrPif;
Definir Numero iVlrBcf;
Definir Numero iPerCff;
Definir Numero iVlrCff;
Definir Numero iPerDs5;
Definir Numero iVlrDs5;
Definir Numero iQtdBpf;
Definir Numero iAliPif;
Definir Numero iQtdBcf;
Definir Numero iAliCff;
Definir Numero iQtdBip;
Definir Numero iAliIpi;
Definir Numero iPerMgc;
Definir Numero iPerJur;
Definir Numero iPerDif;
Definir Numero iBasIdf;
Definir Numero iPerIdf;
Definir Numero iVlrIdf;
Definir Numero iVlrIcd;
Definir Numero iIcmAor;
Definir Numero iIcmVor;
Definir Numero iIcmAde;
Definir Numero iIcmVde;
Definir Numero iIcmBde;
Definir Numero iIcmAfc;
Definir Numero iIcmVfc;
Definir Numero iVlrTot;
Definir Numero iDscVar;
Definir Numero iAcrVar;
Definir Numero iPdsVar;
Definir Numero iPacVar;
Definir Numero iBasFcp;
Definir Numero iAliFcp;
Definir Numero iVlrFcp;
Definir Numero iBstFcp;
Definir Numero iAstFcp;
Definir Numero iVstFcp;
Definir Alfa iCodFam;
Definir Alfa iCodTic;
Definir Alfa iCodTrd;
Definir Alfa iCodTst;
Definir Alfa iCodStp;
Definir Alfa iCodStc;
Definir Alfa iCodMcp;
Definir Numero iCotMfp;
Definir Numero iCotMoe;
Definir Alfa iFecMoe;
Definir Alfa iCodMoe;
Definir Alfa iPreFix;
Definir Alfa iUniVen;
Definir Alfa iCodMar;
Definir Alfa iCodClc;
Definir Alfa iIndPce;
Definir Alfa iIndPcr;
Definir Alfa iIndIpm;
Definir Numero iCodFin;

nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  Mensagem(Erro, "Selecione um orçamento gravado.");
}
/* Simular Alterar antes das consultas, da barra e da transacao da regra. */
InserirValoresSGI();

curCab.SQL "SELECT USU_CODEMP, USU_CODFIL, USU_CODCLI, USU_TIPPED, USU_TNSPRO, USU_CODREP, \
                USU_CODCPG, USU_CODFPG, USU_DATEMI, USU_HOREMI, USU_DATPRV, USU_SEQENT, \
                USU_CODTRA, USU_CIFFOB, USU_SOMFRE, USU_VLRFRE, USU_VLRFRD, USU_VLRSEG, \
                USU_VLREMB, USU_VLRENC, USU_VLROUT, USU_VLRDAR, USU_VLROUD, USU_PERDS1, \
                USU_PERDS2, USU_PERDS3, USU_PERDS4, USU_PERDS5, USU_PEDCLI, USU_OBSORC, \
                USU_PGTANT, USU_ACEPAR, USU_CATCLI, USU_TEMPAR, USU_CODMOE, USU_TIPFAT, \
                USU_RESEST, USU_NUMPED, USU_ORCBLO, USU_SITORC \
              FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
              AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
              AND NOT EXISTS (SELECT 1 FROM USU_T119INT \
                WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
                AND USU_NUMORC = :nNumOrc)";
curIte.SQL "SELECT USU_SEQIPD, USU_CODPRO, USU_CODDER, USU_TNSPRO, USU_CODDEP, USU_CODTPR, \
                USU_QTDORC, USU_PREUNI, USU_PEDCLI, USU_SEQPCL, USU_CPLIPC, USU_DATENT, \
                USU_PERDSC, COALESCE(USU_VLRDSC, 0) AS USU_VLRDSC, \
                USU_PEROFE, USU_PERACR, \
                USU_CODSTR, USU_UNIMED \
              FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
              ORDER BY USU_CODPRO, USU_SEQIPD";
curCab.AbrirCursor();
Se (curCab.NaoAchou)
{
  curCab.FecharCursor();
  Mensagem(Erro, "Orçamento não encontrado.");
}
Se ((curCab.USU_SITORC <> "1") ou (curCab.USU_ORCBLO = "S"))
{
  curCab.FecharCursor();
  Mensagem(Erro, "Orçamento bloqueado ou fora de edição.");
}
nPedOrc = curCab.USU_NUMPED;
nCabCodEmp = curCab.USU_CODEMP;
nCabCodFil = curCab.USU_CODFIL;
nCabCodCli = curCab.USU_CODCLI;
nCabTipPed = curCab.USU_TIPPED;
aCabTnsPro = curCab.USU_TNSPRO;
nCabCodRep = curCab.USU_CODREP;
aCabCodCpg = curCab.USU_CODCPG;
nCabCodFpg = curCab.USU_CODFPG;
dCabDatEmi = curCab.USU_DATEMI;
nCabHorEmi = curCab.USU_HOREMI;
dCabDatPrv = curCab.USU_DATPRV;
nCabSeqEnt = curCab.USU_SEQENT;
nCabCodTra = curCab.USU_CODTRA;
aCabCifFob = curCab.USU_CIFFOB;
aCabSomFre = curCab.USU_SOMFRE;
nCabVlrFre = curCab.USU_VLRFRE;
nCabVlrFrd = curCab.USU_VLRFRD;
nCabVlrSeg = curCab.USU_VLRSEG;
nCabVlrEmb = curCab.USU_VLREMB;
nCabVlrEnc = curCab.USU_VLRENC;
nCabVlrOut = curCab.USU_VLROUT;
nCabVlrDar = curCab.USU_VLRDAR;
nCabVlrOud = curCab.USU_VLROUD;
nCabPerDs1 = curCab.USU_PERDS1;
nCabPerDs2 = curCab.USU_PERDS2;
nCabPerDs3 = curCab.USU_PERDS3;
nCabPerDs4 = curCab.USU_PERDS4;
nCabPerDs5 = curCab.USU_PERDS5;
aCabPedCli = curCab.USU_PEDCLI;
aCabObsPed = curCab.USU_OBSORC;
aCabPgtAnt = curCab.USU_PGTANT;
aCabAcePar = curCab.USU_ACEPAR;
nCabCatCli = curCab.USU_CATCLI;
aCabTemPar = curCab.USU_TEMPAR;
aCabCodMoe = curCab.USU_CODMOE;
aTipFat = curCab.USU_TIPFAT;
aResEst = curCab.USU_RESEST;
curCab.FecharCursor();

IniciaBarraProgresso(3);
nBarra = 1;
AtualizaBarraProgresso("Simulacao do Orcamento", "Preparando os itens", "SIM", 3);
wsSim.pedido.CriarLinha();
wsSim.pedido.codEmp = nCabCodEmp;
wsSim.pedido.codFil = nCabCodFil;
wsSim.pedido.codCli = nCabCodCli;
wsSim.pedido.tipPed = nCabTipPed;
wsSim.pedido.tnsPro = aCabTnsPro;
wsSim.pedido.codRep = nCabCodRep;
wsSim.pedido.codCpg = aCabCodCpg;
wsSim.pedido.codFpg = nCabCodFpg;
Se (dCabDatEmi > 0)
  wsSim.pedido.datEmi = dCabDatEmi;
wsSim.pedido.horEmi = nCabHorEmi;
Se (dCabDatPrv > 0)
  wsSim.pedido.datPrv = dCabDatPrv;
wsSim.pedido.seqEnt = nCabSeqEnt;
wsSim.pedido.codTra = nCabCodTra;
wsSim.pedido.cifFob = aCabCifFob;
wsSim.pedido.somFre = aCabSomFre;
wsSim.pedido.vlrFre = nCabVlrFre;
wsSim.pedido.vlrFrd = nCabVlrFrd;
wsSim.pedido.vlrSeg = nCabVlrSeg;
wsSim.pedido.vlrEmb = nCabVlrEmb;
wsSim.pedido.vlrEnc = nCabVlrEnc;
wsSim.pedido.vlrOut = nCabVlrOut;
wsSim.pedido.vlrDar = nCabVlrDar;
wsSim.pedido.vlrOud = nCabVlrOud;
wsSim.pedido.perDs1 = nCabPerDs1;
wsSim.pedido.perDs2 = nCabPerDs2;
wsSim.pedido.perDs3 = nCabPerDs3;
wsSim.pedido.perDs4 = nCabPerDs4;
wsSim.pedido.perDs5 = nCabPerDs5;
wsSim.pedido.pedCli = aCabPedCli;
wsSim.pedido.obsPed = aCabObsPed;
wsSim.pedido.pgtAnt = aCabPgtAnt;
wsSim.pedido.acePar = aCabAcePar;
wsSim.pedido.catCli = nCabCatCli;
wsSim.pedido.temPar = aCabTemPar;
wsSim.pedido.codMoe = aCabCodMoe;
wsSim.pedido.camposUsuarioPedido.CriarLinha();
wsSim.pedido.camposUsuarioPedido.cmpUsu = "USU_TIPFAT";
wsSim.pedido.camposUsuarioPedido.vlrUsu = aTipFat;
wsSim.pedido.camposUsuarioPedido.CriarLinha();
wsSim.pedido.camposUsuarioPedido.cmpUsu = "USU_RESEST";
wsSim.pedido.camposUsuarioPedido.vlrUsu = aResEst;

nQtd = 0;
curIte.AbrirCursor();
Enquanto (curIte.Achou)
{
  Se (nQtd >= 100)
  {
    curIte.FecharCursor();
    encerrarProgresso();
    Mensagem(Erro, "A simulacao suporta ate 100 itens por orcamento.");
  }
  nPosItemSim = nQtd + 1;
  lerItemSim();
  itensOriginais[nPosItemSim].nItemSeqIpd = nItemSeqIpd;
  itensOriginais[nPosItemSim].aItemCodPro = aItemCodPro;
  itensOriginais[nPosItemSim].aItemCodDer = aItemCodDer;
  itensOriginais[nPosItemSim].aItemTnsPro = aItemTnsPro;
  itensOriginais[nPosItemSim].aItemCodDep = aItemCodDep;
  itensOriginais[nPosItemSim].aItemCodTpr = aItemCodTpr;
  itensOriginais[nPosItemSim].nItemQtdPed = nItemQtdPed;
  itensOriginais[nPosItemSim].nItemPreUni = nItemPreUni;
  itensOriginais[nPosItemSim].aItemPedCli = aItemPedCli;
  itensOriginais[nPosItemSim].aItemSeqPcl = aItemSeqPcl;
  itensOriginais[nPosItemSim].aItemCplIpd = aItemCplIpd;
  itensOriginais[nPosItemSim].dItemDatEnt = dItemDatEnt;
  itensOriginais[nPosItemSim].nItemPerDsc = nItemPerDsc;
  itensOriginais[nPosItemSim].nItemVlrDsc = nItemVlrDsc;
  itensOriginais[nPosItemSim].nItemPerOfe = nItemPerOfe;
  itensOriginais[nPosItemSim].nItemPerAcr = nItemPerAcr;
  itensOriginais[nPosItemSim].aItemCodStr = aItemCodStr;
  itensOriginais[nPosItemSim].aItemUniMed = aItemUniMed;

  wsSim.pedido.itemProduto.CriarLinha();
  wsSim.pedido.itemProduto.seqIpd = nItemSeqIpd;
  wsSim.pedido.itemProduto.codPro = aItemCodPro;
  wsSim.pedido.itemProduto.codDer = aItemCodDer;
  wsSim.pedido.itemProduto.tnsPro = aItemTnsPro;
  wsSim.pedido.itemProduto.codDep = aItemCodDep;
  wsSim.pedido.itemProduto.codTpr = aItemCodTpr;
  wsSim.pedido.itemProduto.qtdPed = nItemQtdPed;
  wsSim.pedido.itemProduto.preUni = nItemPreUni;
  wsSim.pedido.itemProduto.pedCli = aItemPedCli;
  wsSim.pedido.itemProduto.seqPcl = aItemSeqPcl;
  wsSim.pedido.itemProduto.cplIpd = aItemCplIpd;
  Se (dItemDatEnt > 0)
    wsSim.pedido.itemProduto.datEnt = dItemDatEnt;
  wsSim.pedido.itemProduto.perDsc = nItemPerDsc;
  /* 3532: desconto em valor rateado em Diversos, sem duplicar percentual. */
  Se (nItemPerDsc = 0)
  {
    wsSim.pedido.itemProduto.vlrDsc = nItemVlrDsc;
  }
  wsSim.pedido.itemProduto.perOfe = nItemPerOfe;
  wsSim.pedido.itemProduto.perAcr = nItemPerAcr;
  wsSim.pedido.itemProduto.codStr = aItemCodStr;
  wsSim.pedido.itemProduto.uniMed = aItemUniMed;
  nQtd++;
  curIte.Proximo();
}
curIte.FecharCursor();
Se (nQtd = 0)
{
  encerrarProgresso();
  Mensagem(Erro, "Inclua um produto antes de simular.");
}

AtualizaBarraProgresso("Simulacao do Orcamento", "Aguardando simulacao", "SIM", 2);
wsSim.ModoExecucao = 2;
wsSim.Executar();
AtualizaBarraProgresso("Simulacao do Orcamento", "Conferindo o retorno", "SIM", 2);
aErroExec = wsSim.erroExecucao;
aMsgGeral = wsSim.mensagemRetorno;
LimpaEspacos(aErroExec);
LimpaEspacos(aMsgGeral);
nFalhaGeral = wsSim.tipoRetorno;
nErroSim = 0;
Se ((nFalhaGeral <> 0) ou (aErroExec <> ""))
  nErroSim = 1;
aFalhasSim = "";
RetornaAscii(13, aQuebra);
nPedidoRet = 0;
Enquanto (nPedidoRet < wsSim.retornoPedido.qtdLinhas)
{
  wsSim.retornoPedido.LinhaAtual = nPedidoRet;
  nFalhaPedido = wsSim.retornoPedido.tipoRetorno;
  nStatusRet = nFalhaPedido;
  aTextoRet = wsSim.retornoPedido.retorno;
  aGrupoRet = "Pedido";
  nSeqRet = nPedidoRet + 1;
  registrarRetornoSim();

  nLinhaRet = 0;
  Enquanto (nLinhaRet < wsSim.retornoPedido.retornoItemProduto.qtdLinhas)
  {
    wsSim.retornoPedido.retornoItemProduto.LinhaAtual = nLinhaRet;
    nStatusRet = wsSim.retornoPedido.retornoItemProduto.tipoRetorno;
    aTextoRet = wsSim.retornoPedido.retornoItemProduto.retorno;
    aGrupoRet = "Produto";
    nSeqRet = wsSim.retornoPedido.retornoItemProduto.seqIpd;
    Se (nSeqRet <= 0)
    {
      nSeqRet = nLinhaRet + 1;
      aGrupoRet = "Produto, linha";
    }
    registrarRetornoSim();
    nLinhaRet++;
  }

  nLinhaRet = 0;
  Enquanto (nLinhaRet < wsSim.retornoPedido.retornoItemServico.qtdLinhas)
  {
    wsSim.retornoPedido.retornoItemServico.LinhaAtual = nLinhaRet;
    nStatusRet = wsSim.retornoPedido.retornoItemServico.tipoRetorno;
    aTextoRet = wsSim.retornoPedido.retornoItemServico.retorno;
    aGrupoRet = "Serviço";
    nSeqRet = wsSim.retornoPedido.retornoItemServico.seqIsp;
    Se (nSeqRet <= 0)
    {
      nSeqRet = nLinhaRet + 1;
      aGrupoRet = "Serviço, linha";
    }
    registrarRetornoSim();
    nLinhaRet++;
  }

  nLinhaRet = 0;
  Enquanto (nLinhaRet < wsSim.retornoPedido.retornoObservacao.qtdLinhas)
  {
    wsSim.retornoPedido.retornoObservacao.LinhaAtual = nLinhaRet;
    nStatusRet = wsSim.retornoPedido.retornoObservacao.tipoRetorno;
    aTextoRet = wsSim.retornoPedido.retornoObservacao.retorno;
    aGrupoRet = "Observação";
    nSeqRet = wsSim.retornoPedido.retornoObservacao.seqObs;
    Se (nSeqRet <= 0)
    {
      nSeqRet = nLinhaRet + 1;
      aGrupoRet = "Observação, linha";
    }
    registrarRetornoSim();
    nLinhaRet++;
  }

  nLinhaRet = 0;
  Enquanto (nLinhaRet < wsSim.retornoPedido.retornoParcela.qtdLinhas)
  {
    wsSim.retornoPedido.retornoParcela.LinhaAtual = nLinhaRet;
    nStatusRet = wsSim.retornoPedido.retornoParcela.tipoRetorno;
    aTextoRet = wsSim.retornoPedido.retornoParcela.retorno;
    aGrupoRet = "Parcela";
    nSeqRet = wsSim.retornoPedido.retornoParcela.seqPar;
    Se (nSeqRet <= 0)
    {
      nSeqRet = nLinhaRet + 1;
      aGrupoRet = "Parcela, linha";
    }
    registrarRetornoSim();
    nLinhaRet++;
  }
  nPedidoRet++;
}
Se (nErroSim <> 0)
{
  Se (aErroExec <> "")
    aFalhasSim = aFalhasSim + aQuebra + aErroExec;
  Se ((aMsgGeral <> "") e (aMsgGeral <> aErroExec))
    aFalhasSim = aFalhasSim + aQuebra + aMsgGeral;
  Se (aFalhasSim = "")
    aFalhasSim = "A simulação falhou sem mensagem de retorno.";
  encerrarProgresso();
  Mensagem(Erro, aFalhasSim);
}
Se (wsSim.retornoPedido.qtdLinhas <> 1)
{
  encerrarProgresso();
  Mensagem(Erro, "A simulação deve retornar exatamente um cabeçalho.");
}
wsSim.retornoPedido.LinhaAtual = 0;
Se ((wsSim.retornoPedido.codEmp <> nCodEmp) ou (wsSim.retornoPedido.codFil <> nCodFil) ou (wsSim.retornoPedido.retornoItemProduto.qtdLinhas <> nQtd))
{
  encerrarProgresso();
  Mensagem(Erro, "A empresa, a filial ou a quantidade de itens retornados diverge do orçamento.");
}

nQtdPar = wsSim.retornoPedido.retornoParcela.qtdLinhas;
nIdxPar = 0;
aSeqsPar = "|";
Enquanto (nIdxPar < nQtdPar)
{
  wsSim.retornoPedido.retornoParcela.LinhaAtual = nIdxPar;
  nSeqPar = wsSim.retornoPedido.retornoParcela.seqPar;
  Se ((nSeqPar <= 0) ou (nSeqPar > 999) ou (wsSim.retornoPedido.retornoParcela.codEmp <> nCodEmp) ou (wsSim.retornoPedido.retornoParcela.codFil <> nCodFil))
  {
    encerrarProgresso();
    Mensagem(Erro, "Chave inválida no retorno das parcelas.");
  }
  IntParaAlfa(nSeqPar, aSeqPar);
  LimpaEspacos(aSeqPar);
  aSeqPar = "|" + aSeqPar + "|";
  PosicaoAlfa(aSeqPar, aSeqsPar, nPosPar);
  Se (nPosPar > 0)
  {
    encerrarProgresso();
    Mensagem(Erro, "A simulação retornou uma sequência de parcela repetida.");
  }
  aSeqsPar = aSeqsPar + aSeqPar;
  nIdxPar++;
}

nErro = 0;
AtualizaBarraProgresso("Simulacao do Orcamento", "Gravando a simulacao", "SIM", 2);
IniciarTransacao();
ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
Se (nErro = 0)
  ExecSQLEx("UPDATE USU_T119OCI SET USU_PREUNI = USU_PREUNI WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
Se (nErro = 0)
{
  curCab.AbrirCursor();
  Se (curCab.NaoAchou)
    nErro = 1;
  Senao
  {
    Se ((curCab.USU_NUMPED <> nPedOrc) ou (curCab.USU_ORCBLO = "S") ou
        (curCab.USU_SITORC <> "1") ou (curCab.USU_TIPFAT <> aTipFat) ou
        (curCab.USU_RESEST <> aResEst))
    {
      nErro = 1;
    }
    Se (curCab.USU_CODEMP <> nCabCodEmp)
      nErro = 1;
    Se (curCab.USU_CODFIL <> nCabCodFil)
      nErro = 1;
    Se (curCab.USU_CODCLI <> nCabCodCli)
      nErro = 1;
    Se (curCab.USU_TIPPED <> nCabTipPed)
      nErro = 1;
    Se (curCab.USU_TNSPRO <> aCabTnsPro)
      nErro = 1;
    Se (curCab.USU_CODREP <> nCabCodRep)
      nErro = 1;
    Se (curCab.USU_CODCPG <> aCabCodCpg)
      nErro = 1;
    Se (curCab.USU_CODFPG <> nCabCodFpg)
      nErro = 1;
    Se (curCab.USU_DATEMI <> dCabDatEmi)
      nErro = 1;
    Se (curCab.USU_HOREMI <> nCabHorEmi)
      nErro = 1;
    Se (curCab.USU_DATPRV <> dCabDatPrv)
      nErro = 1;
    Se (curCab.USU_SEQENT <> nCabSeqEnt)
      nErro = 1;
    Se (curCab.USU_CODTRA <> nCabCodTra)
      nErro = 1;
    Se (curCab.USU_CIFFOB <> aCabCifFob)
      nErro = 1;
    Se (curCab.USU_SOMFRE <> aCabSomFre)
      nErro = 1;
    Se (curCab.USU_VLRFRE <> nCabVlrFre)
      nErro = 1;
    Se (curCab.USU_VLRFRD <> nCabVlrFrd)
      nErro = 1;
    Se (curCab.USU_VLRSEG <> nCabVlrSeg)
      nErro = 1;
    Se (curCab.USU_VLREMB <> nCabVlrEmb)
      nErro = 1;
    Se (curCab.USU_VLRENC <> nCabVlrEnc)
      nErro = 1;
    Se (curCab.USU_VLROUT <> nCabVlrOut)
      nErro = 1;
    Se (curCab.USU_VLRDAR <> nCabVlrDar)
      nErro = 1;
    Se (curCab.USU_VLROUD <> nCabVlrOud)
      nErro = 1;
    Se (curCab.USU_PERDS1 <> nCabPerDs1)
      nErro = 1;
    Se (curCab.USU_PERDS2 <> nCabPerDs2)
      nErro = 1;
    Se (curCab.USU_PERDS3 <> nCabPerDs3)
      nErro = 1;
    Se (curCab.USU_PERDS4 <> nCabPerDs4)
      nErro = 1;
    Se (curCab.USU_PERDS5 <> nCabPerDs5)
      nErro = 1;
    Se (curCab.USU_PEDCLI <> aCabPedCli)
      nErro = 1;
    Se (curCab.USU_OBSORC <> aCabObsPed)
      nErro = 1;
    Se (curCab.USU_PGTANT <> aCabPgtAnt)
      nErro = 1;
    Se (curCab.USU_ACEPAR <> aCabAcePar)
      nErro = 1;
    Se (curCab.USU_CATCLI <> nCabCatCli)
      nErro = 1;
    Se (curCab.USU_TEMPAR <> aCabTemPar)
      nErro = 1;
    Se (curCab.USU_CODMOE <> aCabCodMoe)
      nErro = 1;
  }
  curCab.FecharCursor();
  Se (nErro <> 0)
    aErro = "O cabeçalho mudou durante a simulação. Atualize a tela e simule novamente.";
}

Se (nErro = 0)
{
  nIndice = 0;
  aErro = "";
  curIte.AbrirCursor();
  Enquanto ((curIte.Achou) e (nErro = 0))
  {
    Se (nIndice >= nQtd)
      nErro = 1;
    Senao
    {
      nPosItemSim = nIndice + 1;
      lerItemSim();
      aCampoItemAlterado = "";
      Se ((nItemSeqIpd <> itensOriginais[nPosItemSim].nItemSeqIpd) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_SEQIPD";
      Se ((aItemCodPro <> itensOriginais[nPosItemSim].aItemCodPro) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_CODPRO";
      Se ((aItemCodDer <> itensOriginais[nPosItemSim].aItemCodDer) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_CODDER";
      Se ((aItemTnsPro <> itensOriginais[nPosItemSim].aItemTnsPro) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_TNSPRO";
      Se ((aItemCodDep <> itensOriginais[nPosItemSim].aItemCodDep) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_CODDEP";
      Se ((aItemCodTpr <> itensOriginais[nPosItemSim].aItemCodTpr) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_CODTPR";
      Se ((nItemQtdPed <> itensOriginais[nPosItemSim].nItemQtdPed) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_QTDORC";
      Se ((nItemPreUni <> itensOriginais[nPosItemSim].nItemPreUni) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_PREUNI";
      Se ((aItemPedCli <> itensOriginais[nPosItemSim].aItemPedCli) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_PEDCLI";
      Se ((aItemSeqPcl <> itensOriginais[nPosItemSim].aItemSeqPcl) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_SEQPCL";
      Se ((aItemCplIpd <> itensOriginais[nPosItemSim].aItemCplIpd) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_CPLIPC";
      Se ((dItemDatEnt <> itensOriginais[nPosItemSim].dItemDatEnt) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_DATENT";
      Se ((nItemPerDsc <> itensOriginais[nPosItemSim].nItemPerDsc) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_PERDSC";
      Se ((nItemVlrDsc <> itensOriginais[nPosItemSim].nItemVlrDsc) e
          (aCampoItemAlterado = ""))
      {
        aCampoItemAlterado = "USU_VLRDSC";
      }
      Se ((nItemPerOfe <> itensOriginais[nPosItemSim].nItemPerOfe) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_PEROFE";
      Se ((nItemPerAcr <> itensOriginais[nPosItemSim].nItemPerAcr) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_PERACR";
      Se ((aItemCodStr <> itensOriginais[nPosItemSim].aItemCodStr) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_CODSTR";
      Se ((aItemUniMed <> itensOriginais[nPosItemSim].aItemUniMed) e (aCampoItemAlterado = ""))
        aCampoItemAlterado = "USU_UNIMED";
      Se (aCampoItemAlterado <> "")
      {
        nErro = 1;
        IntParaAlfa(nItemSeqIpd, aSeqItemAlterado);
        LimpaEspacos(aSeqItemAlterado);
        aErro = "O item " + aSeqItemAlterado + " mudou no campo " + aCampoItemAlterado + ". Atualize a grid e simule novamente.";
      }
    }
    nIndice++;
    curIte.Proximo();
  }
  curIte.FecharCursor();
  Se ((nErro <> 0) ou (nIndice <> nQtd))
  {
    nErro = 1;
    Se (aErro = "" )
      aErro = "A quantidade de itens mudou durante a simulacao. Atualize a grid e simule novamente.";
  }
}
nIndice = 0;
Enquanto ((nIndice < nQtd) e (nErro = 0))
{
  nPosItemSim = nIndice + 1;
  nSeqIpd = itensOriginais[nPosItemSim].nItemSeqIpd;
  nAchou = 0;
  nBusca = 0;
  Enquanto (nBusca < nQtd)
  {
    wsSim.retornoPedido.retornoItemProduto.LinhaAtual = nBusca;
    Se (wsSim.retornoPedido.retornoItemProduto.seqIpd = nSeqIpd)
    {
      nAchou++;
      Se ((wsSim.retornoPedido.retornoItemProduto.codEmp <> nCodEmp) ou (wsSim.retornoPedido.retornoItemProduto.codFil <> nCodFil) ou (wsSim.retornoPedido.retornoItemProduto.codPro <> itensOriginais[nPosItemSim].aItemCodPro))
      {
        nErro = 1;
        aErro = "Chave ou produto divergente no retorno da simulação.";
      }
      iPreUni = wsSim.retornoPedido.retornoItemProduto.preUni;
      iPerDsc = wsSim.retornoPedido.retornoItemProduto.perDsc;
      iPerOfe = wsSim.retornoPedido.retornoItemProduto.perOfe;
      iPerAcr = wsSim.retornoPedido.retornoItemProduto.perAcr;
      iPerIpi = wsSim.retornoPedido.retornoItemProduto.perIpi;
      iPerIcm = wsSim.retornoPedido.retornoItemProduto.perIcm;
      iPerCom = wsSim.retornoPedido.retornoItemProduto.perCom;
      iVlrFre = wsSim.retornoPedido.retornoItemProduto.vlrFre;
      iVlrSeg = wsSim.retornoPedido.retornoItemProduto.vlrSeg;
      iVlrEmb = wsSim.retornoPedido.retornoItemProduto.vlrEmb;
      iVlrEnc = wsSim.retornoPedido.retornoItemProduto.vlrEnc;
      iVlrOut = wsSim.retornoPedido.retornoItemProduto.vlrOut;
      iVlrDar = wsSim.retornoPedido.retornoItemProduto.vlrDar;
      iVlrFrd = wsSim.retornoPedido.retornoItemProduto.vlrFrd;
      iVlrOud = wsSim.retornoPedido.retornoItemProduto.vlrOud;
      iVlrBru = wsSim.retornoPedido.retornoItemProduto.vlrBru;
      iVlrDsc = wsSim.retornoPedido.retornoItemProduto.vlrDsc;
      iVlrDs1 = wsSim.retornoPedido.retornoItemProduto.vlrDs1;
      iVlrDs2 = wsSim.retornoPedido.retornoItemProduto.vlrDs2;
      iVlrDs3 = wsSim.retornoPedido.retornoItemProduto.vlrDs3;
      iVlrDs4 = wsSim.retornoPedido.retornoItemProduto.vlrDs4;
      iVlrOfe = wsSim.retornoPedido.retornoItemProduto.vlrOfe;
      iVlrDzf = wsSim.retornoPedido.retornoItemProduto.vlrDzf;
      iVlrBip = wsSim.retornoPedido.retornoItemProduto.vlrBip;
      iVlrIpi = wsSim.retornoPedido.retornoItemProduto.vlrIpi;
      iVlrBic = wsSim.retornoPedido.retornoItemProduto.vlrBic;
      iVlrIcm = wsSim.retornoPedido.retornoItemProduto.vlrIcm;
      iVlrBsi = wsSim.retornoPedido.retornoItemProduto.vlrBsi;
      iVlrIcs = wsSim.retornoPedido.retornoItemProduto.vlrIcs;
      iVlrBsp = wsSim.retornoPedido.retornoItemProduto.vlrBsp;
      iVlrStp = wsSim.retornoPedido.retornoItemProduto.vlrStp;
      iVlrBsc = wsSim.retornoPedido.retornoItemProduto.vlrBsc;
      iVlrStc = wsSim.retornoPedido.retornoItemProduto.vlrStc;
      iVlrBco = wsSim.retornoPedido.retornoItemProduto.vlrBco;
      iVlrCom = wsSim.retornoPedido.retornoItemProduto.vlrCom;
      iVlrLpr = wsSim.retornoPedido.retornoItemProduto.vlrLpr;
      iVlrLou = wsSim.retornoPedido.retornoItemProduto.vlrLou;
      iVlrLiq = wsSim.retornoPedido.retornoItemProduto.vlrLiq;
      iVlrFin = wsSim.retornoPedido.retornoItemProduto.vlrFin;
      iPreVen = wsSim.retornoPedido.retornoItemProduto.preVen;
      iPreBru = wsSim.retornoPedido.retornoItemProduto.preBru;
      iPerDs1 = wsSim.retornoPedido.retornoItemProduto.perDs1;
      iPerDs2 = wsSim.retornoPedido.retornoItemProduto.perDs2;
      iPerDs3 = wsSim.retornoPedido.retornoItemProduto.perDs3;
      iPerDs4 = wsSim.retornoPedido.retornoItemProduto.perDs4;
      iVlrRis = wsSim.retornoPedido.retornoItemProduto.vlrRis;
      iPerPit = wsSim.retornoPedido.retornoItemProduto.perPit;
      iVlrBpt = wsSim.retornoPedido.retornoItemProduto.vlrBpt;
      iVlrPit = wsSim.retornoPedido.retornoItemProduto.vlrPit;
      iPerCrt = wsSim.retornoPedido.retornoItemProduto.perCrt;
      iVlrBct = wsSim.retornoPedido.retornoItemProduto.vlrBct;
      iVlrCrt = wsSim.retornoPedido.retornoItemProduto.vlrCrt;
      iPerCsl = wsSim.retornoPedido.retornoItemProduto.perCsl;
      iVlrBcl = wsSim.retornoPedido.retornoItemProduto.vlrBcl;
      iVlrBor = wsSim.retornoPedido.retornoItemProduto.vlrBor;
      iVlrOur = wsSim.retornoPedido.retornoItemProduto.vlrOur;
      iPerIrf = wsSim.retornoPedido.retornoItemProduto.perIrf;
      iVlrBir = wsSim.retornoPedido.retornoItemProduto.vlrBir;
      iVlrIrf = wsSim.retornoPedido.retornoItemProduto.vlrIrf;
      iVlrBpf = wsSim.retornoPedido.retornoItemProduto.vlrBpf;
      iPerPif = wsSim.retornoPedido.retornoItemProduto.perPif;
      iVlrPif = wsSim.retornoPedido.retornoItemProduto.vlrPif;
      iVlrBcf = wsSim.retornoPedido.retornoItemProduto.vlrBcf;
      iPerCff = wsSim.retornoPedido.retornoItemProduto.perCff;
      iVlrCff = wsSim.retornoPedido.retornoItemProduto.vlrCff;
      iPerDs5 = wsSim.retornoPedido.retornoItemProduto.perDs5;
      iVlrDs5 = wsSim.retornoPedido.retornoItemProduto.vlrDs5;
      iQtdBpf = wsSim.retornoPedido.retornoItemProduto.qtdBpf;
      iAliPif = wsSim.retornoPedido.retornoItemProduto.aliPif;
      iQtdBcf = wsSim.retornoPedido.retornoItemProduto.qtdBcf;
      iAliCff = wsSim.retornoPedido.retornoItemProduto.aliCff;
      iQtdBip = wsSim.retornoPedido.retornoItemProduto.qtdBip;
      iAliIpi = wsSim.retornoPedido.retornoItemProduto.aliIpi;
      iPerMgc = wsSim.retornoPedido.retornoItemProduto.perMgc;
      iPerJur = wsSim.retornoPedido.retornoItemProduto.perJur;
      iPerDif = wsSim.retornoPedido.retornoItemProduto.perDif;
      iBasIdf = wsSim.retornoPedido.retornoItemProduto.basIdf;
      iPerIdf = wsSim.retornoPedido.retornoItemProduto.perIdf;
      iVlrIdf = wsSim.retornoPedido.retornoItemProduto.vlrIdf;
      iVlrIcd = wsSim.retornoPedido.retornoItemProduto.vlrIcd;
      iIcmAor = wsSim.retornoPedido.retornoItemProduto.icmAor;
      iIcmVor = wsSim.retornoPedido.retornoItemProduto.icmVor;
      iIcmAde = wsSim.retornoPedido.retornoItemProduto.icmAde;
      iIcmVde = wsSim.retornoPedido.retornoItemProduto.icmVde;
      iIcmBde = wsSim.retornoPedido.retornoItemProduto.icmBde;
      iIcmAfc = wsSim.retornoPedido.retornoItemProduto.icmAfc;
      iIcmVfc = wsSim.retornoPedido.retornoItemProduto.icmVfc;
      iVlrTot = wsSim.retornoPedido.retornoItemProduto.vlrTot;
      iDscVar = wsSim.retornoPedido.retornoItemProduto.dscVar;
      iAcrVar = wsSim.retornoPedido.retornoItemProduto.acrVar;
      iPdsVar = wsSim.retornoPedido.retornoItemProduto.pdsVar;
      iPacVar = wsSim.retornoPedido.retornoItemProduto.pacVar;
      iBasFcp = wsSim.retornoPedido.retornoItemProduto.basFcp;
      iAliFcp = wsSim.retornoPedido.retornoItemProduto.aliFcp;
      iVlrFcp = wsSim.retornoPedido.retornoItemProduto.vlrFcp;
      iBstFcp = wsSim.retornoPedido.retornoItemProduto.bstFcp;
      iAstFcp = wsSim.retornoPedido.retornoItemProduto.astFcp;
      iVstFcp = wsSim.retornoPedido.retornoItemProduto.vstFcp;
      iCodFam = wsSim.retornoPedido.retornoItemProduto.codFam;
      iCodTic = wsSim.retornoPedido.retornoItemProduto.codTic;
      iCodTrd = wsSim.retornoPedido.retornoItemProduto.codTrd;
      iCodTst = wsSim.retornoPedido.retornoItemProduto.codTst;
      iCodStp = wsSim.retornoPedido.retornoItemProduto.codStp;
      iCodStc = wsSim.retornoPedido.retornoItemProduto.codStc;
      iCodMcp = wsSim.retornoPedido.retornoItemProduto.codMcp;
      iCotMfp = wsSim.retornoPedido.retornoItemProduto.cotMfp;
      iCotMoe = wsSim.retornoPedido.retornoItemProduto.cotMoe;
      iFecMoe = wsSim.retornoPedido.retornoItemProduto.fecMoe;
      iCodMoe = wsSim.retornoPedido.retornoItemProduto.codMoe;
      iPreFix = wsSim.retornoPedido.retornoItemProduto.preFix;
      iUniVen = wsSim.retornoPedido.retornoItemProduto.uniVen;
      iCodMar = wsSim.retornoPedido.retornoItemProduto.codMar;
      iCodClc = wsSim.retornoPedido.retornoItemProduto.codClc;
      iIndPce = wsSim.retornoPedido.retornoItemProduto.indPce;
      iIndPcr = wsSim.retornoPedido.retornoItemProduto.indPcr;
      iIndIpm = wsSim.retornoPedido.retornoItemProduto.indIpm;
      iCodFin = wsSim.retornoPedido.retornoItemProduto.codFin;
    }
    nBusca++;
  }
  Se (nAchou <> 1)
  {
    nErro = 1;
    aErro = "Sequência de item ausente ou repetida no retorno.";
  }
  Se (nErro = 0)
    ExecSQLEx("UPDATE USU_T119OCI SET \
        USU_PREUNI = :iPreUni, USU_PERDSC = :iPerDsc, USU_PEROFE = :iPerOfe, \
        USU_PERACR = :iPerAcr, USU_PERIPI = :iPerIpi, USU_PERICM = :iPerIcm, \
        USU_PERCOM = :iPerCom, USU_VLRFRE = :iVlrFre, USU_VLRSEG = :iVlrSeg, \
        USU_VLREMB = :iVlrEmb, USU_VLRENC = :iVlrEnc, USU_VLROUT = :iVlrOut, \
        USU_VLRDAR = :iVlrDar, USU_VLRFRD = :iVlrFrd, USU_VLROUD = :iVlrOud, \
        USU_VLRBRU = :iVlrBru, USU_VLRDSC = :iVlrDsc, USU_VLRDS1 = :iVlrDs1, \
        USU_VLRDS2 = :iVlrDs2, USU_VLRDS3 = :iVlrDs3, USU_VLRDS4 = :iVlrDs4, \
        USU_VLROFE = :iVlrOfe, USU_VLRDZF = :iVlrDzf, USU_VLRBIP = :iVlrBip, \
        USU_VLRIPI = :iVlrIpi, USU_VLRBIC = :iVlrBic, USU_VLRICM = :iVlrIcm, \
        USU_VLRBSI = :iVlrBsi, USU_VLRICS = :iVlrIcs, USU_VLRBSP = :iVlrBsp, \
        USU_VLRSTP = :iVlrStp, USU_VLRBSC = :iVlrBsc, USU_VLRSTC = :iVlrStc, \
        USU_VLRBCO = :iVlrBco, USU_VLRCOM = :iVlrCom, USU_VLRLPR = :iVlrLpr, \
        USU_VLRLOU = :iVlrLou, USU_VLRLIQ = :iVlrLiq, USU_VLRFIN = :iVlrFin, \
        USU_PREVEN = :iPreVen, USU_PREBRU = :iPreBru, USU_PERDS1 = :iPerDs1, \
        USU_PERDS2 = :iPerDs2, USU_PERDS3 = :iPerDs3, USU_PERDS4 = :iPerDs4, \
        USU_VLRRIS = :iVlrRis, USU_PERPIT = :iPerPit, USU_VLRBPT = :iVlrBpt, \
        USU_VLRPIT = :iVlrPit, USU_PERCRT = :iPerCrt, USU_VLRBCT = :iVlrBct, \
        USU_VLRCRT = :iVlrCrt, USU_PERCS1 = :iPerCsl, USU_VLRBCL = :iVlrBcl, \
        USU_VLRBOR = :iVlrBor, USU_VLROUR = :iVlrOur, USU_PERIRF = :iPerIrf, \
        USU_VLRBIR = :iVlrBir, USU_VLRIRF = :iVlrIrf, USU_VLRBPF = :iVlrBpf, \
        USU_PERPIF = :iPerPif, USU_VLRPIF = :iVlrPif, USU_VLRBCF = :iVlrBcf, \
        USU_PERCFF = :iPerCff, USU_VLRCFF = :iVlrCff, USU_PERDS5 = :iPerDs5, \
        USU_VLRDS5 = :iVlrDs5, USU_QTDBPF = :iQtdBpf, USU_ALIPIF = :iAliPif, \
        USU_QTDBCF = :iQtdBcf, USU_ALICFF = :iAliCff, USU_QTDBIP = :iQtdBip, \
        USU_ALIIPI = :iAliIpi, USU_PERMGC = :iPerMgc, USU_PERJUR = :iPerJur, \
        USU_PERDIF = :iPerDif, USU_BASIDF = :iBasIdf, USU_PERIDF = :iPerIdf, \
        USU_VLRIDF = :iVlrIdf, USU_VLRICD = :iVlrIcd, USU_ICMAOR = :iIcmAor, \
        USU_ICMVOR = :iIcmVor, USU_ICMADE = :iIcmAde, USU_ICMVDE = :iIcmVde, \
        USU_ICMBDE = :iIcmBde, USU_ICMAFC = :iIcmAfc, USU_ICMVFC = :iIcmVfc, \
        USU_VLRTOT = :iVlrTot, USU_DSCVAR = :iDscVar, USU_ACRVAR = :iAcrVar, \
        USU_PDSVAR = :iPdsVar, USU_PACVAR = :iPacVar, USU_BASFCP = :iBasFcp, \
        USU_ALIFCP = :iAliFcp, USU_VLRFCP = :iVlrFcp, USU_BSTFCP = :iBstFcp, \
        USU_ASTFCP = :iAstFcp, USU_VSTFCP = :iVstFcp, USU_CODFAM = :iCodFam, \
        USU_CODTIC = :iCodTic, USU_CODTRD = :iCodTrd, USU_CODTST = :iCodTst, \
        USU_CODSTP = :iCodStp, USU_CODSTC = :iCodStc, USU_CODMCP = :iCodMcp, \
        USU_COTMFP = :iCotMfp, USU_COTMOE = :iCotMoe, USU_FECMOE = :iFecMoe, \
        USU_CODMOE = :iCodMoe, USU_PREFIX = :iPreFix, USU_UNIVEN = :iUniVen, \
        USU_CODMAR = :iCodMar, USU_CODCLC = :iCodClc, USU_INDPCE = :iIndPce, \
        USU_INDPCR = :iIndPcr, USU_INDIPM = :iIndIpm, USU_CODFIN = :iCodFin \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQIPD = :nSeqIpd", nErro, aErro);
  nIndice++;
}
Se (nErro = 0)
{
  cVlrFum = wsSim.retornoPedido.vlrFum;
  cVlrFre = wsSim.retornoPedido.vlrFre;
  cVlrSeg = wsSim.retornoPedido.vlrSeg;
  cVlrEmb = wsSim.retornoPedido.vlrEmb;
  cVlrEnc = wsSim.retornoPedido.vlrEnc;
  cVlrOut = wsSim.retornoPedido.vlrOut;
  cVlrDar = wsSim.retornoPedido.vlrDar;
  cVlrFrd = wsSim.retornoPedido.vlrFrd;
  cVlrOud = wsSim.retornoPedido.vlrOud;
  cPerDs1 = wsSim.retornoPedido.perDs1;
  cPerDs2 = wsSim.retornoPedido.perDs2;
  cPerDs3 = wsSim.retornoPedido.perDs3;
  cPerDs4 = wsSim.retornoPedido.perDs4;
  cVlrBpr = wsSim.retornoPedido.vlrBpr;
  cVlrDpr = wsSim.retornoPedido.vlrDpr;
  cVlrBse = wsSim.retornoPedido.vlrBse;
  cVlrDse = wsSim.retornoPedido.vlrDse;
  cVlrDs1 = wsSim.retornoPedido.vlrDs1;
  cVlrDs2 = wsSim.retornoPedido.vlrDs2;
  cVlrDs3 = wsSim.retornoPedido.vlrDs3;
  cVlrDs4 = wsSim.retornoPedido.vlrDs4;
  cVlrOfe = wsSim.retornoPedido.vlrOfe;
  cVlrDzf = wsSim.retornoPedido.vlrDzf;
  cVlrBip = wsSim.retornoPedido.vlrBip;
  cVlrIpi = wsSim.retornoPedido.vlrIpi;
  cVlrBic = wsSim.retornoPedido.vlrBic;
  cVlrIcm = wsSim.retornoPedido.vlrIcm;
  cVlrBsi = wsSim.retornoPedido.vlrBsi;
  cVlrSic = wsSim.retornoPedido.vlrSic;
  cVlrBsp = wsSim.retornoPedido.vlrBsp;
  cVlrStp = wsSim.retornoPedido.vlrStp;
  cVlrBsc = wsSim.retornoPedido.vlrBsc;
  cVlrStc = wsSim.retornoPedido.vlrStc;
  cVlrBis = wsSim.retornoPedido.vlrBis;
  cVlrIss = wsSim.retornoPedido.vlrIss;
  cVlrBir = wsSim.retornoPedido.vlrBir;
  cVlrIrf = wsSim.retornoPedido.vlrIrf;
  cVlrBin = wsSim.retornoPedido.vlrBin;
  cVlrIns = wsSim.retornoPedido.vlrIns;
  cVlrBco = wsSim.retornoPedido.vlrBco;
  cVlrCom = wsSim.retornoPedido.vlrCom;
  cVlrLpr = wsSim.retornoPedido.vlrLpr;
  cVlrLse = wsSim.retornoPedido.vlrLse;
  cVlrLou = wsSim.retornoPedido.vlrLou;
  cVlrLiq = wsSim.retornoPedido.vlrLiq;
  cVlrFin = wsSim.retornoPedido.vlrFin;
  cVlrAdt = wsSim.retornoPedido.vlrAdt;
  cQtdOri = wsSim.retornoPedido.qtdOri;
  cVlrOri = wsSim.retornoPedido.vlrOri;
  cPerFre = wsSim.retornoPedido.perFre;
  cPerSeg = wsSim.retornoPedido.perSeg;
  cPerEmb = wsSim.retornoPedido.perEmb;
  cPerEnc = wsSim.retornoPedido.perEnc;
  cPerOut = wsSim.retornoPedido.perOut;
  cPerOf1 = wsSim.retornoPedido.perOf1;
  cPerOf2 = wsSim.retornoPedido.perOf2;
  cVlrBcl = wsSim.retornoPedido.vlrBcl;
  cVlrCsl = wsSim.retornoPedido.vlrCsl;
  cVlrBpt = wsSim.retornoPedido.vlrBpt;
  cVlrPit = wsSim.retornoPedido.vlrPit;
  cVlrBct = wsSim.retornoPedido.vlrBct;
  cVlrCrt = wsSim.retornoPedido.vlrCrt;
  cVlrBor = wsSim.retornoPedido.vlrBor;
  cVlrOur = wsSim.retornoPedido.vlrOur;
  cVlrRis = wsSim.retornoPedido.vlrRis;
  cVlrBpf = wsSim.retornoPedido.vlrBpf;
  cVlrPif = wsSim.retornoPedido.vlrPif;
  cVlrBcf = wsSim.retornoPedido.vlrBcf;
  cVlrCff = wsSim.retornoPedido.vlrCff;
  cQtdItp = wsSim.retornoPedido.qtdItp;
  cQtdIts = wsSim.retornoPedido.qtdIts;
  cPerDs5 = wsSim.retornoPedido.perDs5;
  cVlrDs5 = wsSim.retornoPedido.vlrDs5;
  cQtdBpf = wsSim.retornoPedido.qtdBpf;
  cQtdBcf = wsSim.retornoPedido.qtdBcf;
  cQtdBip = wsSim.retornoPedido.qtdBip;
  cVlrEcf = wsSim.retornoPedido.vlrEcf;
  cPerEcf = wsSim.retornoPedido.perEcf;
  cBasIdf = wsSim.retornoPedido.basIdf;
  cVlrIdf = wsSim.retornoPedido.vlrIdf;
  cVlrIcd = wsSim.retornoPedido.vlrIcd;
  cVlrTot = wsSim.retornoPedido.vlrTot;
  cVlrIor = wsSim.retornoPedido.vlrIor;
  cVlrBde = wsSim.retornoPedido.vlrBde;
  cVlrIde = wsSim.retornoPedido.vlrIde;
  cBasFcp = wsSim.retornoPedido.basFcp;
  cVlrFcp = wsSim.retornoPedido.vlrFcp;
  cBstFcp = wsSim.retornoPedido.bstFcp;
  cVstFcp = wsSim.retornoPedido.vstFcp;
  cIcmBfc = wsSim.retornoPedido.icmBfc;
  cIcmVfc = wsSim.retornoPedido.icmVfc;
  cQtdVpf = wsSim.retornoPedido.qtdVpf;
  cQtdMfp = wsSim.retornoPedido.qtdMfp;
  cCodMcp = wsSim.retornoPedido.codMcp;
  cCotMfp = wsSim.retornoPedido.cotMfp;
  cCotMoe = wsSim.retornoPedido.cotMoe;
  cFecMoe = wsSim.retornoPedido.fecMoe;
  cCodMar = wsSim.retornoPedido.codMar;
  ExecSQLEx("UPDATE USU_T119OCT SET \
    USU_VLRFUM = :cVlrFum, USU_VLRFRE = :cVlrFre, USU_VLRSEG = :cVlrSeg, \
    USU_VLREMB = :cVlrEmb, USU_VLRENC = :cVlrEnc, USU_VLROUT = :cVlrOut, \
    USU_VLRDAR = :cVlrDar, USU_VLRFRD = :cVlrFrd, USU_VLROUD = :cVlrOud, \
    USU_PERDS1 = :cPerDs1, USU_PERDS2 = :cPerDs2, USU_PERDS3 = :cPerDs3, \
    USU_PERDS4 = :cPerDs4, USU_VLRBPR = :cVlrBpr, USU_VLRDPR = :cVlrDpr, \
    USU_VLRBSE = :cVlrBse, USU_VLRDSE = :cVlrDse, USU_VLRDS1 = :cVlrDs1, \
    USU_VLRDS2 = :cVlrDs2, USU_VLRDS3 = :cVlrDs3, USU_VLRDS4 = :cVlrDs4, \
    USU_VLROFE = :cVlrOfe, USU_VLRDZF = :cVlrDzf, USU_VLRBIP = :cVlrBip, \
    USU_VLRIPI = :cVlrIpi, USU_VLRBIC = :cVlrBic, USU_VLRICM = :cVlrIcm, \
    USU_VLRBSI = :cVlrBsi, USU_VLRSIC = :cVlrSic, USU_VLRBSP = :cVlrBsp, \
    USU_VLRSTP = :cVlrStp, USU_VLRBSC = :cVlrBsc, USU_VLRSTC = :cVlrStc, \
    USU_VLRBIS = :cVlrBis, USU_VLRISS = :cVlrIss, USU_VLRBIR = :cVlrBir, \
    USU_VLRIRF = :cVlrIrf, USU_VLRBIN = :cVlrBin, USU_VLRINS = :cVlrIns, \
    USU_VLRBCO = :cVlrBco, USU_VLRCOM = :cVlrCom, USU_VLRLPR = :cVlrLpr, \
    USU_VLRLSE = :cVlrLse, USU_VLRLOU = :cVlrLou, USU_VLRLIQ = :cVlrLiq, \
    USU_VLRPLI = :cVlrPli, USU_VLRFIN = :cVlrFin, USU_VLRADT = :cVlrAdt, \
    USU_QTDORI = :cQtdOri, USU_VLRORI = :cVlrOri, USU_PERFRE = :cPerFre, \
    USU_PERSEG = :cPerSeg, USU_PEREMB = :cPerEmb, USU_PERENC = :cPerEnc, \
    USU_PEROUT = :cPerOut, USU_PEROF1 = :cPerOf1, USU_PEROF2 = :cPerOf2, \
    USU_VLRBCL = :cVlrBcl, USU_VLRCSL = :cVlrCsl, USU_VLRBPT = :cVlrBpt, \
    USU_VLRPIT = :cVlrPit, USU_VLRBCT = :cVlrBct, USU_VLRCRT = :cVlrCrt, \
    USU_VLRBOR = :cVlrBor, USU_VLROUR = :cVlrOur, USU_VLRRIS = :cVlrRis, \
    USU_VLRBPF = :cVlrBpf, USU_VLRPIF = :cVlrPif, USU_VLRBCF = :cVlrBcf, \
    USU_VLRCFF = :cVlrCff, USU_QTDITP = :cQtdItp, USU_QTDITS = :cQtdIts, \
    USU_PERDS5 = :cPerDs5, USU_VLRDS5 = :cVlrDs5, USU_QTDBPF = :cQtdBpf, \
    USU_QTDBCF = :cQtdBcf, USU_QTDBIP = :cQtdBip, USU_VLRECF = :cVlrEcf, \
    USU_PERECF = :cPerEcf, USU_BASIDF = :cBasIdf, USU_VLRIDF = :cVlrIdf, \
    USU_VLRICD = :cVlrIcd, USU_VLRTOT = :cVlrTot, USU_VLRIOR = :cVlrIor, \
    USU_VLRBDE = :cVlrBde, USU_VLRIDE = :cVlrIde, USU_BASFCP = :cBasFcp, \
    USU_VLRFCP = :cVlrFcp, USU_BSTFCP = :cBstFcp, USU_VSTFCP = :cVstFcp, \
    USU_ICMBFC = :cIcmBfc, USU_ICMVFC = :cIcmVfc, USU_QTDVPF = :cQtdVpf, \
    USU_QTDMFP = :cQtdMfp, USU_CODMCP = :cCodMcp, USU_COTMFP = :cCotMfp, \
    USU_COTMOE = :cCotMoe, USU_FECMOE = :cFecMoe, USU_CODMAR = :cCodMar \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
}
/* 3532: parcelas manuais pertencem a tela local. Nao substituir pelo
   retorno automatico. Se o liquido mudou, ajustar as parcelas na tela
   antes da liberacao; esta preservacao nao equivale a recalcula-las. */
Se (aCabTemPar = "S")
{
  nQtdPar = 0;
}
curParExistente.SQL "SELECT USU_SEQPAR FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQPAR = :nSeqPar";
nIdxPar = 0;
Enquanto ((nIdxPar < nQtdPar) e (nErro = 0))
{
  wsSim.retornoPedido.retornoParcela.LinhaAtual = nIdxPar;
  nSeqPar = wsSim.retornoPedido.retornoParcela.seqPar;
  pCodCrp = wsSim.retornoPedido.retornoParcela.codCrp;
  pCodFcr = wsSim.retornoPedido.retornoParcela.codFcr;
  pDatFcr = wsSim.retornoPedido.retornoParcela.datFcr;
  pDiaPar = wsSim.retornoPedido.retornoParcela.diaPar;
  pVctPar = wsSim.retornoPedido.retornoParcela.vctPar;
  pPerPar = wsSim.retornoPedido.retornoParcela.perPar;
  pVlrPar = wsSim.retornoPedido.retornoParcela.vlrPar;
  pDscPar = wsSim.retornoPedido.retornoParcela.dscPar;
  pObsPar = wsSim.retornoPedido.retornoParcela.obsPar;
  pUsuGer = wsSim.retornoPedido.retornoParcela.usuGer;
  pDatGer = wsSim.retornoPedido.retornoParcela.datGer;
  pHorGer = wsSim.retornoPedido.retornoParcela.horGer;
  pCodFpg = wsSim.retornoPedido.retornoParcela.codFpg;
  pCodTpt = wsSim.retornoPedido.retornoParcela.codTpt;
  pCodPor = wsSim.retornoPedido.retornoParcela.codPor;
  pDatNeg = wsSim.retornoPedido.retornoParcela.datNeg;
  pDscNeg = wsSim.retornoPedido.retornoParcela.dscNeg;
  pCodSac = wsSim.retornoPedido.retornoParcela.codSac;
  pCheBan = wsSim.retornoPedido.retornoParcela.cheBan;
  pCheAge = wsSim.retornoPedido.retornoParcela.cheAge;
  pCheCta = wsSim.retornoPedido.retornoParcela.cheCta;
  pCheNum = wsSim.retornoPedido.retornoParcela.cheNum;
  pCodBar = wsSim.retornoPedido.retornoParcela.codBar;
  pCatTef = wsSim.retornoPedido.retornoParcela.catTef;
  pNsuTef = wsSim.retornoPedido.retornoParcela.nsuTef;
  pCatExt = wsSim.retornoPedido.retornoParcela.catExt;
  pVlrRps = wsSim.retornoPedido.retornoParcela.vlrRps;
  pCodOpe = wsSim.retornoPedido.retornoParcela.codOpe;
  pCarCov = wsSim.retornoPedido.retornoParcela.carCov;
  pCarPre = wsSim.retornoPedido.retornoParcela.carPre;
  pCodCnv = wsSim.retornoPedido.retornoParcela.codCnv;
  pVlrTro = wsSim.retornoPedido.retornoParcela.vlrTro;
  pFpgTro = wsSim.retornoPedido.retornoParcela.fpgTro;
  pDscAnt = wsSim.retornoPedido.retornoParcela.dscAnt;
  pDscPon = wsSim.retornoPedido.retornoParcela.dscPon;
  pJurVen = wsSim.retornoPedido.retornoParcela.jurVen;
  pDatPpt = wsSim.retornoPedido.retornoParcela.datPpt;
  pEntPar = wsSim.retornoPedido.retornoParcela.entPar;
  pIndPag = wsSim.retornoPedido.retornoParcela.indPag;

  curParExistente.AbrirCursor();
  nTemPar = 0;
  Se (curParExistente.Achou)
    nTemPar = 1;
  curParExistente.FecharCursor();
  Se (nTemPar = 1)
    ExecSQLEx("UPDATE USU_T119PAR SET USU_CODCRP = :pCodCrp, USU_CODFCR = :pCodFcr, USU_DATFCR = :pDatFcr, \
                 USU_DIAPAR = :pDiaPar, USU_VCTPAR = :pVctPar, USU_PERPAR = :pPerPar, \
                 USU_VLRPAR = :pVlrPar, USU_DSCPAR = :pDscPar, USU_OBSPAR = :pObsPar, \
                 USU_USUGER = :pUsuGer, USU_DATGER = :pDatGer, USU_HORGER = :pHorGer, \
                 USU_CODFPG = :pCodFpg, USU_CODTPT = :pCodTpt, USU_CODPOR = :pCodPor, \
                 USU_DATNEG = :pDatNeg, USU_DSCNEG = :pDscNeg, USU_CHEBAN = :pCheBan, \
                 USU_CHEAGE = :pCheAge, USU_CHENUM = :pCheNum, USU_CODBAR = :pCodBar, \
                 USU_CATTEF = :pCatTef, USU_NSUTEF = :pNsuTef, USU_CATEXT = :pCatExt, \
                 USU_VLRRPS = :pVlrRps, USU_CODOPE = :pCodOpe, USU_CARCOV = :pCarCov, \
                 USU_CARPRE = :pCarPre, USU_CODCNV = :pCodCnv, USU_VLRTRO = :pVlrTro, \
                 USU_FPGTRO = :pFpgTro, USU_DSCANT = :pDscAnt, USU_DSCPON = :pDscPon, \
                 USU_JURVEN = :pJurVen, USU_DATPPT = :pDatPpt, USU_ENTPAR = :pEntPar, \
                 USU_INDPAG = :pIndPag \
               WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQPAR = :nSeqPar", nErro, aErro);
  Senao
    ExecSQLEx("INSERT INTO USU_T119PAR (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQPAR, USU_CODCRP, \
                 USU_CODFCR, USU_DATFCR, USU_DIAPAR, USU_VCTPAR, USU_PERPAR, \
                 USU_VLRPAR, USU_DSCPAR, USU_OBSPAR, USU_USUGER, USU_DATGER, \
                 USU_HORGER, USU_CODFPG, USU_CODTPT, USU_CODPOR, USU_DATNEG, \
                 USU_DSCNEG, USU_CHEBAN, USU_CHEAGE, USU_CHENUM, USU_CODBAR, \
                 USU_CATTEF, USU_NSUTEF, USU_CATEXT, USU_VLRRPS, USU_CODOPE, \
                 USU_CARCOV, USU_CARPRE, USU_CODCNV, USU_VLRTRO, USU_FPGTRO, \
                 USU_DSCANT, USU_DSCPON, USU_JURVEN, USU_DATPPT, USU_ENTPAR, \
                 USU_INDPAG) \
               VALUES (:nCodEmp, :nCodFil, :nNumOrc, :nSeqPar, :pCodCrp, \
                 :pCodFcr, :pDatFcr, :pDiaPar, :pVctPar, :pPerPar, \
                 :pVlrPar, :pDscPar, :pObsPar, :pUsuGer, :pDatGer, \
                 :pHorGer, :pCodFpg, :pCodTpt, :pCodPor, :pDatNeg, \
                 :pDscNeg, :pCheBan, :pCheAge, :pCheNum, :pCodBar, \
                 :pCatTef, :pNsuTef, :pCatExt, :pVlrRps, :pCodOpe, \
                 :pCarCov, :pCarPre, :pCodCnv, :pVlrTro, :pFpgTro, \
                 :pDscAnt, :pDscPon, :pJurVen, :pDatPpt, :pEntPar, \
                 :pIndPag)", nErro, aErro);

  TamanhoAlfa(pCheCta, nTamConta);
  Se ((nErro = 0) e (nTamConta <= 7))
    ExecSQLEx("UPDATE USU_T119PAR SET USU_CHECTA = :pCheCta WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQPAR = :nSeqPar", nErro, aErro);
  Se ((nErro = 0) e (pCodSac >= 0) e (pCodSac <= 9999))
    ExecSQLEx("UPDATE USU_T119PAR SET USU_CODSAC = :pCodSac WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQPAR = :nSeqPar", nErro, aErro);
  nIdxPar++;
}

curParSeguinte.SQL "SELECT USU_SEQPAR FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
                    AND USU_SEQPAR > :nSeqPar ORDER BY USU_SEQPAR";
nSeqPar = 0;
nTemPar = nQtdPar;
Enquanto ((nTemPar > 0) e (nErro = 0))
{
  curParSeguinte.AbrirCursor();
  Se (curParSeguinte.Achou)
    nSeqPar = curParSeguinte.USU_SEQPAR;
  Senao
    nTemPar = 0;
  curParSeguinte.FecharCursor();
  Se (nTemPar > 0)
  {
    IntParaAlfa(nSeqPar, aSeqPar);
    LimpaEspacos(aSeqPar);
    aSeqPar = "|" + aSeqPar + "|";
    PosicaoAlfa(aSeqPar, aSeqsPar, nPosPar);
    Se (nPosPar = 0)
      ExecSQLEx("DELETE FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQPAR = :nSeqPar", nErro, aErro);
  }
}
invalidarMargem();
Se (nErro <> 0)
{
  DesfazerTransacao();
  encerrarProgresso();
  Mensagem(Erro, aErro);
}
Senao
{
  FinalizarTransacao();
  /* O servico consulta os valores ja confirmados da simulacao. */
  AtualizaBarraProgresso("Simulacao do Orcamento", "Calculando a margem", "SIM", 2);
  calcularMargemOrc();
  /* Fechar a janela de progresso antes de atualizar a interface SGI. */
  encerrarProgresso();
  AtualizarTabela("USU_T119OCT");
  AtualizarTabela("USU_T119OCI");
  Se (aErroMar <> "")
  {
    aErroMar = "Simulacao gravada, mas a margem nao foi calculada. " + aErroMar;
    Mensagem(Erro, aErroMar);
  }
}

Funcao encerrarProgresso();
{
  Se (nBarra = 1)
  {
    FinalizaBarraProgresso();
    nBarra = 0;
  }
}

Funcao invalidarMargem();
{
  /* Invalidar resultados anteriores na mesma transacao da simulacao. */
  Se (nErro = 0)
  {
    ExecSQLEx("UPDATE USU_T119OCT SET USU_MARABS = 0 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc", nErro, aErro);
  }
  Se (nErro = 0)
  {
    ExecSQLEx("UPDATE USU_T119OCI SET USU_VLRMAR = 0, USU_PERMAR = 0, \
      USU_PRECUS = 0, USU_TAXFIN = 0 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc", nErro, aErro);
  }
  Se (nErro = 0)
  {
    IntParaAlfa(nNumOrc, aChvMar);
    LimpaEspacos(aChvMar);
    aChvMar = aChvMar + "|%";
    ExecSQLEx("DELETE FROM USU_TMEMCAL \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_TIPMEM = 'Orcamento' \
      AND USU_CHVORI LIKE :aChvMar", nErro, aErro);
  }
}

Funcao calcularMargemOrc();
{
  wsMar.CodEmp = nCodEmp;
  wsMar.CodFil = nCodFil;
  wsMar.NumOrc = nNumOrc;
  wsMar.ModoExecucao = 1;
  wsMar.Executar();
  aErroMar = wsMar.ErroExecucao;
  LimpaEspacos(aErroMar);
  Se ((aErroMar = "") e (wsMar.statusRetorno <> 1))
  {
    aErroMar = wsMar.mensagemRetorno;
    LimpaEspacos(aErroMar);
    Se (aErroMar = "")
    {
      aErroMar = "O servico de margem nao confirmou sucesso.";
    }
  }
}

Funcao registrarRetornoSim();
{
  LimpaEspacos(aTextoRet);
  Se (nStatusRet <> 0)
  {
    nErroSim = 1;
    Se (aTextoRet = "")
      aTextoRet = "Falha sem mensagem nesta linha.";
  }
  Se ((aTextoRet <> "") e ((nStatusRet <> 0) ou (nFalhaPedido <> 0) ou (nFalhaGeral <> 0) ou (aErroExec <> "")))
  {
    IntParaAlfa(nSeqRet, aIdRet);
    LimpaEspacos(aIdRet);
    Se (aFalhasSim <> "")
      aFalhasSim = aFalhasSim + aQuebra;
    aFalhasSim = aFalhasSim + aGrupoRet + " " + aIdRet + ": " + aTextoRet;
  }
}

/* Mesma leitura e normalizacao antes e depois da chamada ao webservice. */
Funcao lerItemSim();
{
  nItemSeqIpd = curIte.USU_SEQIPD;
  aItemCodPro = curIte.USU_CODPRO;
  aItemCodDer = curIte.USU_CODDER;
  aItemTnsPro = curIte.USU_TNSPRO;
  aItemCodDep = curIte.USU_CODDEP;
  aItemCodTpr = curIte.USU_CODTPR;
  nItemQtdPed = curIte.USU_QTDORC;
  nItemPreUni = curIte.USU_PREUNI;
  aItemPedCli = curIte.USU_PEDCLI;
  aItemSeqPcl = curIte.USU_SEQPCL;
  aItemCplIpd = curIte.USU_CPLIPC;
  dItemDatEnt = curIte.USU_DATENT;
  nItemPerDsc = curIte.USU_PERDSC;
  nItemVlrDsc = curIte.USU_VLRDSC;
  nItemPerOfe = curIte.USU_PEROFE;
  nItemPerAcr = curIte.USU_PERACR;
  aItemCodStr = curIte.USU_CODSTR;
  aItemUniMed = curIte.USU_UNIMED;
  LimpaEspacos(aItemCodPro);
  LimpaEspacos(aItemCodDer);
  LimpaEspacos(aItemTnsPro);
  LimpaEspacos(aItemCodDep);
  LimpaEspacos(aItemCodTpr);
  LimpaEspacos(aItemPedCli);
  LimpaEspacos(aItemSeqPcl);
  LimpaEspacos(aItemCplIpd);
  LimpaEspacos(aItemCodStr);
  LimpaEspacos(aItemUniMed);
}
