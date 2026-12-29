/*
  Chamado 3532 - 28/12/2026
  Porta interna com.senior.cwb.orcamento.simularPedidoOrcamento
  Entrada numerica obrigatoria: CodEmp, CodFil, NumOrc (orcamento salvo).
  Saida: statusRetorno numerico e mensagemRetorno alfa.
  Com status 1, mensagemRetorno traz o aviso VEN quando houver risco.
  A porta nao recebe a origem da venda. A aprovacao ocorre no pedido.
  0 = nao gravado, 1 = gravado com margem, 2 = gravado sem confirmar margem.
  Executar no contexto autorizado da empresa e filial do usuario da SGI.
*/
Definir interno.com.senior.cwb.orcamento.calculaMargemOrcamento wsMar;
Definir Funcao invalidarMargem();
Definir Funcao calcularMargemOrc();
Definir Funcao avisarVen();
Definir Alfa C_USU_T119OCT;
Definir Alfa C_USU_T119OCI;
Definir Alfa aAvisoVen;
Definir Alfa aTnsVen;
Definir Alfa aAutoVen;
Definir Alfa aProVen;
Definir Alfa aQtdVenMin;
Definir Data dBaseSim;
Definir Alfa aRetSim;
Definir Numero nStatusSim;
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
  Alfa aItemNctLcl[250];
  Alfa aItemNreCli[250];
  Numero nItemQtdCan;
  Numero nItemPreBru;
  Alfa aItemPreFix[250];
  Alfa aItemUniVen[250];
  Numero nItemQtdVen;
  Numero nItemPreVen;
  Numero nItemPerCom;
  Numero nItemPerIpi;
  Alfa aItemCodTic[250];
  Alfa aItemCodTrd[250];
  Alfa aItemCodTst[250];
  Alfa aItemCodStp[250];
  Alfa aItemCodStc[250];
  Alfa aItemCodLot[250];
  Alfa aItemResEst[250];
  Numero nItemNumPrj;
  Numero nItemCodFpj;
  Numero nItemCtaFin;
  Numero nItemCtaRed;
  Alfa aItemCodCcu[250];
  Numero nItemCodMot;
  Alfa aItemObsMot[250];
  Alfa aItemObsIpd[999];
  Numero nItemPerIcm;
  Data dItemDatGer;
  Alfa aItemCodMcp[250];
  Data dItemDatMfp;
  Numero nItemCotMfp;
  Data dItemDatMoe;
  Numero nItemCotMoe;
  Alfa aItemFecMoe[250];
  Alfa aItemCodMoe[250];
  Numero nItemPerPif;
  Numero nItemPerCff;
  Numero nItemCodCnv;
  Alfa aItemProMon[250];
  Alfa aItemProEnt[250];
  Numero nItemPerMgc;
  Alfa aItemVarSer[250];
  Alfa aItemRetMat[250];
  Alfa aItemSenApr[250];
  Numero nItemUsuApr;
  Data dItemDatApr;
  Numero nItemHorApr;
  Numero nItemTipCur;
  Numero nItemSeqRem;
  Numero nItemNumRec;
  Numero nItemSeqRei;
  Numero nItemIcmAor;
  Numero nItemIcmVor;
  Numero nItemIcmAde;
  Numero nItemIcmVde;
  Numero nItemIcmBde;
  Numero nItemIcmAfc;
  Numero nItemIcmVfc;
  Numero nItemVlrFre;
  Numero nItemVlrSeg;
  Numero nItemVlrEmb;
  Numero nItemVlrEnc;
  Numero nItemVlrOut;
  Numero nItemVlrDar;
  Numero nItemVlrFrd;
  Numero nItemVlrOud;
  Numero nItemFilOri;
  Alfa aItemObsEnt[250];
  Numero nItemCodFin;
  Numero nItemSeqCvp;
  Alfa aItemCmpKit[250];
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
Definir Alfa aMoedaEnvio;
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
Definir Alfa iCodStr;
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

/* Entradas adicionais de USU_T119OCT. */
Definir Alfa aCabNumInt;
Definir Numero nCabFatPed;
Definir Alfa aCabCodMar;
Definir Numero nCabHorPrv;
Definir Alfa aCabCodPor;
Definir Alfa aCabCodCrt;
Definir Numero nCabCodSac;
Definir Alfa txtCabCodSac;
Definir Numero nCabCodOpe;
Definir Numero nCabCodVen;
Definir Data dCabDatMoe;
Definir Numero nCabCotMoe;
Definir Alfa aCabFecMoe;
Definir Numero nCabCodCdi;
Definir Alfa aCabCodFcr;
Definir Data dCabDatFcr;
Definir Alfa aCabCodMcp;
Definir Data dCabDatMfp;
Definir Numero nCabCotMfp;
Definir Numero nCabSeqCto;
Definir Numero nCabSeqCob;
Definir Numero nCabCodRed;
Definir Alfa aCabCodVia;
Definir Alfa aCabPlaVei;
Definir Alfa aCabCodRoe;
Definir Alfa aCabCodSro;
Definir Numero nCabSeqRoe;
Definir Data dCabDatAge;
Definir Numero nCabCepFre;
Definir Numero nCabVlrAdt;
Definir Alfa aCabCodLip;
Definir Numero nCabCodMot;
Definir Alfa aCabObsMot;
Definir Alfa aCabPedBlo;
Definir Numero nCabCliRel;
Definir Alfa aCabTemAva;
Definir Alfa aCabCodTab;
Definir Numero nCabUsuApr;
Definir Alfa txtCabUsuApr;
Definir Data dCabDatApr;
Definir Numero nCabHorApr;
Definir Numero nCabSitPac;
Definir Numero nCabPedPal;
Definir Alfa aCabIndPre;
Definir Numero nCabPerFre;
Definir Numero nCabPerSeg;
Definir Numero nCabPerEmb;
Definir Numero nCabPerEnc;
Definir Numero nCabPerOut;
Definir Numero nCabPerOf1;
Definir Numero nCabPerOf2;
Definir Numero nCabQtdFre;
Definir Numero nCabForFre;
Definir Numero nCabVlrEcf;
Definir Numero nCabPerEcf;
Definir Numero nCabCepIni;
Definir Alfa txtCabCepIni;
Definir Numero nCabCepFim;
Definir Alfa txtCabCepFim;
Definir Alfa aCabIndItm;
Definir Numero nCabCodItm;
Definir Numero nCabCgcItm;
Definir Alfa aCabDocIdeItm;
Definir Alfa aCabCadItm;
/* Retorno de retornoPedido. Preservar chaves e controle local. */
Definir Numero rCabNumPed;
Definir Numero rCabTipPed;
Definir Numero rCabPrcPed;
Definir Alfa rCabTnsPro;
Definir Data rCabDatEmi;
Definir Numero rCabHorEmi;
Definir Data rCabDatPrv;
Definir Numero rCabHorPrv;
Definir Alfa rCabObsPed;
Definir Numero rCabCodCli;
Definir Numero rCabCatCli;
Definir Alfa rCabIndAgr;
Definir Numero rCabSeqEnt;
Definir Numero rCabSeqCob;
Definir Numero rCabSeqCto;
Definir Alfa rCabPedCli;
Definir Alfa rCabCodRoe;
Definir Numero rCabSeqRoe;
Definir Numero rCabCodRep;
Definir Alfa rCabCodMoe;
Definir Data rCabDatMfp;
Definir Data rCabDatMoe;
Definir Alfa rCabCodFcr;
Definir Data rCabDatFcr;
Definir Alfa rCabCodCpg;
Definir Alfa rCabPgtAnt;
Definir Numero rCabCodFpg;
Definir Numero rCabQtdAbe;
Definir Numero rCabQtdAen;
Definir Numero rCabCodTra;
Definir Numero rCabCodRed;
Definir Alfa rCabCodVia;
Definir Alfa rCabPlaVei;
Definir Numero rCabQtdFre;
Definir Numero rCabForFre;
Definir Alfa rCabCifFob;
Definir Alfa rCabTemPar;
Definir Alfa rCabCodPor;
Definir Alfa rCabCodCrt;
Definir Numero rCabSitPed;
Definir Numero rCabCodMot;
Definir Alfa rCabObsMot;
Definir Alfa rCabPedBlo;
Definir Numero rCabUsuBlo;
Definir Data rCabDatBlo;
Definir Numero rCabHorBlo;
Definir Alfa rCabIndSig;
Definir Numero rCabVerCal;
Definir Numero rCabHorIni;
Definir Numero rCabHorFim;
Definir Numero rCabUsuGer;
Definir Data rCabDatGer;
Definir Numero rCabHorGer;
Definir Numero rCabCodSac;
Definir Alfa rCabDocIdeSac;
Definir Numero rCabCodOpe;
Definir Numero rCabCodVen;
Definir Numero rCabPedPal;
Definir Alfa rCabAcePar;
Definir Numero rCabUsuFec;
Definir Data rCabDatFec;
Definir Numero rCabHorFec;
Definir Numero rCabCliRel;
Definir Alfa rCabCodSro;
Definir Numero rCabFilFat;
Definir Numero rCabCodCdi;
Definir Alfa rCabCodLip;
Definir Numero rCabCepFre;
Definir Alfa rCabAnaEmb;
Definir Alfa rCabNumEmp;
Definir Numero rCabQtdAne;
Definir Data rCabDatAge;
Definir Numero rCabFilNco;
Definir Alfa rCabSnfNco;
Definir Numero rCabNumNco;
Definir Numero rCabExpWms;
Definir Numero rCabCodApc;
Definir Alfa rCabSomFre;
Definir Numero rCabRotAnx;
Definir Numero rCabNumAnx;
Definir Numero rCabNumNsu;
Definir Data rCabDatNsu;
Definir Numero rCabHorNsu;
Definir Numero rCabIndExp;
Definir Numero rCabFatPed;
Definir Numero rCabNumCes;
Definir Alfa rCabVenCal;
Definir Alfa rCabDesDef;
Definir Alfa rCabAnoVei;
Definir Alfa rCabNumRen;
Definir Alfa rCabDesMod;
Definir Numero rCabTipDav;
Definir Alfa rCabTemAva;
Definir Alfa rCabCodTab;
Definir Alfa rCabSenApr;
Definir Numero rCabUsuApr;
Definir Data rCabDatApr;
Definir Numero rCabHorApr;
Definir Numero rCabSitPac;
Definir Numero rCabUsuPac;
Definir Numero rCabQtdPac;
Definir Alfa rCabCodSaf;
Definir Data rCabDatPre;
Definir Alfa rCabIndPre;
Definir Alfa rCabCurMil;
Definir Numero rCabSitMes;
Definir Numero rCabMotWms;
Definir Numero rCabTipEnt;
Definir Alfa rCabForEnt;
Definir Numero rCabSeqHas;
Definir Numero rCabEqfImp;
Definir Numero rCabCooImp;
Definir Numero rCabCroEcf;
Definir Alfa rCabNumInt;
Definir Alfa rCabIdeEvt;
Definir Alfa rCabIndItm;
Definir Numero rCabCodItm;
Definir Numero rCabCgcItm;
Definir Alfa rCabDocIdeItm;
Definir Alfa rCabCadItm;
/* Entradas adicionais de USU_T119OCI. */
Definir Alfa aItemNctLcl;
Definir Alfa aItemNreCli;
Definir Numero nItemQtdCan;
Definir Numero nItemPreBru;
Definir Alfa aItemPreFix;
Definir Alfa aItemUniVen;
Definir Numero nItemQtdVen;
Definir Numero nItemPreVen;
Definir Numero nItemPerCom;
Definir Numero nItemPerIpi;
Definir Alfa aItemCodTic;
Definir Alfa aItemCodTrd;
Definir Alfa aItemCodTst;
Definir Alfa aItemCodStp;
Definir Alfa aItemCodStc;
Definir Alfa aItemCodLot;
Definir Alfa aItemResEst;
Definir Numero nItemNumPrj;
Definir Numero nItemCodFpj;
Definir Numero nItemCtaFin;
Definir Numero nItemCtaRed;
Definir Alfa aItemCodCcu;
Definir Numero nItemCodMot;
Definir Alfa aItemObsMot;
Definir Alfa aItemObsIpd;
Definir Numero nItemPerIcm;
Definir Data dItemDatGer;
Definir Alfa aItemCodMcp;
Definir Data dItemDatMfp;
Definir Numero nItemCotMfp;
Definir Data dItemDatMoe;
Definir Numero nItemCotMoe;
Definir Alfa aItemFecMoe;
Definir Alfa aItemCodMoe;
Definir Numero nItemPerPif;
Definir Numero nItemPerCff;
Definir Numero nItemCodCnv;
Definir Alfa aItemProMon;
Definir Alfa aItemProEnt;
Definir Numero nItemPerMgc;
Definir Alfa aItemVarSer;
Definir Alfa aItemRetMat;
Definir Alfa aItemSenApr;
Definir Numero nItemUsuApr;
Definir Data dItemDatApr;
Definir Numero nItemHorApr;
Definir Numero nItemTipCur;
Definir Numero nItemSeqRem;
Definir Numero nItemNumRec;
Definir Numero nItemSeqRei;
Definir Numero nItemIcmAor;
Definir Numero nItemIcmVor;
Definir Numero nItemIcmAde;
Definir Numero nItemIcmVde;
Definir Numero nItemIcmBde;
Definir Numero nItemIcmAfc;
Definir Numero nItemIcmVfc;
Definir Numero nItemVlrFre;
Definir Numero nItemVlrSeg;
Definir Numero nItemVlrEmb;
Definir Numero nItemVlrEnc;
Definir Numero nItemVlrOut;
Definir Numero nItemVlrDar;
Definir Numero nItemVlrFrd;
Definir Numero nItemVlrOud;
Definir Numero nItemFilOri;
Definir Alfa aItemObsEnt;
Definir Numero nItemCodFin;
Definir Numero nItemSeqCvp;
Definir Alfa txtItemSeqCvp;
Definir Alfa aItemCmpKit;
/* Retorno de retornoPedido.retornoItemProduto. Preservar chaves e controle local. */
Definir Alfa rItemTnsPro;
Definir Alfa rItemPedCli;
Definir Alfa rItemSeqPcl;
Definir Alfa rItemPedPrv;
Definir Alfa rItemCodDer;
Definir Alfa rItemCplIpd;
Definir Alfa rItemCodDep;
Definir Alfa rItemCodLot;
Definir Alfa rItemResEst;
Definir Numero rItemQtdPed;
Definir Numero rItemQtdAen;
Definir Numero rItemQtdPoc;
Definir Numero rItemQtdFat;
Definir Numero rItemQtdCan;
Definir Numero rItemQtdAbe;
Definir Numero rItemQtdRae;
Definir Numero rItemQtdNlp;
Definir Numero rItemQtdRes;
Definir Alfa rItemUniMed;
Definir Data rItemDatMfp;
Definir Data rItemDatMoe;
Definir Alfa rItemCodTpr;
Definir Data rItemDatEnt;
Definir Data rItemDatAne;
Definir Data rItemDatPoc;
Definir Alfa rItemCodPvp;
Definir Numero rItemNumPrj;
Definir Numero rItemCodFpj;
Definir Numero rItemCtaFin;
Definir Numero rItemCtaRed;
Definir Alfa rItemCodCcu;
Definir Numero rItemSitIpd;
Definir Numero rItemCodMot;
Definir Alfa rItemObsMot;
Definir Numero rItemGerNec;
Definir Alfa rItemGerCga;
Definir Alfa rItemResMan;
Definir Alfa rItemIndAed;
Definir Numero rItemNumCtr;
Definir Data rItemDatCpt;
Definir Numero rItemUsuGer;
Definir Data rItemDatGer;
Definir Numero rItemHorGer;
Definir Numero rItemQtdPpf;
Definir Numero rItemSeqCvp;
Definir Alfa rItemCmpKit;
Definir Numero rItemFilOcp;
Definir Numero rItemNumOcp;
Definir Numero rItemSeqIpo;
Definir Numero rItemQtdVen;
Definir Numero rItemFilCtr;
Definir Numero rItemCtrCvs;
Definir Data rItemCptCvs;
Definir Numero rItemSeqCvs;
Definir Numero rItemCodAvc;
Definir Alfa rItemCodFxa;
Definir Alfa rItemCodPgr;
Definir Numero rItemIdxGrd;
Definir Numero rItemFilPrd;
Definir Numero rItemFilNfc;
Definir Numero rItemForNfc;
Definir Numero rItemNumNfc;
Definir Alfa rItemSnfNfc;
Definir Alfa rItemNctLcl;
Definir Alfa rItemNreCli;
Definir Numero rItemNosIcl;
Definir Numero rItemNosFcl;
Definir Alfa rItemNocCl1;
Definir Alfa rItemNocCl2;
Definir Alfa rItemNocCl3;
Definir Alfa rItemCodAgc;
Definir Numero rItemCtrCvp;
Definir Data rItemCptCvp;
Definir Numero rItemSeqCtr;
Definir Numero rItemIndApe;
Definir Alfa rItemObsIpd;
Definir Numero rItemSeqIsp;
Definir Numero rItemEmpOcp;
Definir Alfa rItemAgrNec;
Definir Alfa rItemAgrPai;
Definir Alfa rItemOriRes;
Definir Numero rItemFilRem;
Definir Alfa rItemSnfRem;
Definir Numero rItemNfvRem;
Definir Numero rItemIpvRem;
Definir Numero rItemCodCnv;
Definir Alfa rItemProMon;
Definir Alfa rItemProEnt;
Definir Alfa rItemVarSer;
Definir Alfa rItemRetMat;
Definir Alfa rItemSenApr;
Definir Numero rItemUsuApr;
Definir Data rItemDatApr;
Definir Numero rItemHorApr;
Definir Numero rItemTipCur;
Definir Alfa rItemCodBar;
Definir Alfa rItemIndBrd;
Definir Alfa rItemDscPrm;
Definir Numero rItemFilNco;
Definir Alfa rItemSnfNco;
Definir Numero rItemNumNco;
Definir Numero rItemSeqNco;
Definir Numero rItemMotDes;
Definir Numero rItemSeqRem;
Definir Numero rItemNumRec;
Definir Numero rItemSeqRei;
Definir Numero rItemSeqHas;
Definir Data rItemDatAlt;
Definir Numero rItemHorAlt;
Definir Numero rItemUsuAlt;
Definir Alfa rItemIteCan;
Definir Numero rItemFilOri;
Definir Alfa rItemObsEnt;
Definir Alfa rItemForEnt;
Definir Alfa rItemNumInt;
Definir Cursor curSimPar;
Definir Lista origSimPar;
Definir Numero nTemSimPar;
Definir Alfa aSimFpg;
Definir Cursor curSimObs;
Definir Lista origSimObs;
Definir Numero nTemSimObs;
/* A simulacao nao substitui o historico nem decide aprovacoes. */
Definir Numero rObsCodEmp;
Definir Numero rObsCodFil;
Definir Alfa rObsTipObs;
Definir Numero rObsCodMot;
Definir Alfa rObsObsPed;
Definir Numero rObsObsUsu;
Definir Data rObsObsDat;
Definir Numero rObsObsHor;
Definir Alfa rObsSolObs;
Definir Numero rObsSolUsu;
Definir Data rObsSolDat;
Definir Numero rObsSolHor;
Definir Alfa rObsSitObs;
Definir Alfa rObsAreObs;
Definir Alfa rObsAprRpr;
Definir Numero rObsSeqIpd;
Definir Numero rObsSeqIsp;
Definir Numero rObsTipInf;
Definir Funcao lerParcelaSim();

MontaData(31, 12, 1900, dBaseSim);
nCodEmp = simularPedidoOrcamento.CodEmp;
nCodFil = simularPedidoOrcamento.CodFil;
nNumOrc = simularPedidoOrcamento.NumOrc;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  aRetSim = "Selecione um orçamento gravado.";
}
Senao
{
  curCab.SQL "SELECT USU_CODEMP, USU_CODFIL, USU_CODCLI, USU_TIPPED, USU_TNSPRO, USU_CODREP, \
                  USU_CODCPG, USU_CODFPG, USU_DATEMI, USU_HOREMI, USU_DATPRV, USU_SEQENT, \
                  USU_CODTRA, USU_CIFFOB, USU_SOMFRE, USU_VLRFRE, USU_VLRFRD, USU_VLRSEG, \
                  USU_VLREMB, USU_VLRENC, USU_VLROUT, USU_VLRDAR, USU_VLROUD, USU_PERDS1, \
                  USU_PERDS2, USU_PERDS3, USU_PERDS4, USU_PERDS5, USU_PEDCLI, USU_OBSORC, \
                  USU_PGTANT, USU_ACEPAR, USU_CATCLI, USU_TEMPAR, USU_CODMOE, USU_TIPFAT, \
                  USU_NUMINT, USU_FATPED, USU_CODMAR, USU_HORPRV, USU_CODPOR, \
                  USU_CODCRT, USU_CODSAC, USU_CODOPE, USU_CODVEN, USU_DATMOE, \
                  USU_COTMOE, USU_FECMOE, USU_CODCDI, USU_CODFCR, USU_DATFCR, \
                  USU_CODMCP, USU_DATMFP, USU_COTMFP, USU_SEQCTO, USU_SEQCOB, \
                  USU_CODRED, USU_CODVIA, USU_PLAVEI, USU_CODROE, USU_CODSRO, \
                  USU_SEQROE, USU_DATAGE, USU_CEPFRE, USU_VLRADT, USU_CODLIP, \
                  USU_CODMOT, USU_OBSMOT, USU_PEDBLO, USU_CLIREL, USU_TEMAVA, \
                  USU_CODTAB, USU_USUAPR, USU_DATAPR, USU_HORAPR, USU_SITPAC, \
                  USU_PEDPAL, USU_INDPRE, USU_PERFRE, USU_PERSEG, USU_PEREMB, \
                  USU_PERENC, USU_PEROUT, USU_PEROF1, USU_PEROF2, USU_QTDFRE, \
                  USU_FORFRE, USU_VLRECF, USU_PERECF, USU_CEPINI, USU_CEPFIM, \
                  USU_INDITM, USU_CODITM, USU_CGCITM, USU_DOCIDEITM, USU_CADITM, \
                  USU_RESEST, USU_NUMPED, USU_ORCBLO, USU_SITORC \
                FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
                AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
                AND NOT EXISTS (SELECT 1 FROM USU_T119INT \
                  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
                  AND USU_NUMORC = :nNumOrc)";
  curIte.SQL "SELECT USU_SEQIPD, USU_CODPRO, USU_CODDER, USU_TNSPRO, USU_CODDEP, USU_CODTPR, \
                  USU_QTDORC, USU_PREUNI, USU_PEDCLI, USU_SEQPCL, USU_CPLIPC, USU_DATENT, \
                  USU_PERDSC, USU_VLRDSC, \
                  USU_PEROFE, USU_PERACR, \
                  USU_NCTLCL, USU_NRECLI, USU_QTDCAN, USU_PREBRU, USU_PREFIX, \
                  USU_UNIVEN, USU_QTDVEN, USU_PREVEN, USU_PERCOM, USU_PERIPI, \
                  USU_CODTIC, USU_CODTRD, USU_CODTST, USU_CODSTP, USU_CODSTC, \
                  USU_CODLOT, USU_RESEST, USU_NUMPRJ, USU_CODFPJ, USU_CTAFIN, \
                  USU_CTARED, USU_CODCCU, USU_CODMOT, USU_OBSMOT, USU_OBSIPD, \
                  USU_PERICM, USU_DATGER, USU_CODMCP, USU_DATMFP, USU_COTMFP, \
                  USU_DATMOE, USU_COTMOE, USU_FECMOE, USU_CODMOE, USU_PERPIF, \
                  USU_PERCFF, USU_CODCNV, USU_PROMON, USU_PROENT, USU_PERMGC, \
                  USU_VARSER, USU_RETMAT, USU_SENAPR, USU_USUAPR, USU_DATAPR, \
                  USU_HORAPR, USU_TIPCUR, USU_SEQREM, USU_NUMREC, USU_SEQREI, \
                  USU_ICMAOR, USU_ICMVOR, USU_ICMADE, USU_ICMVDE, USU_ICMBDE, \
                  USU_ICMAFC, USU_ICMVFC, USU_VLRFRE, USU_VLRSEG, USU_VLREMB, \
                  USU_VLRENC, USU_VLROUT, USU_VLRDAR, USU_VLRFRD, USU_VLROUD, \
                  USU_FILORI, USU_OBSENT, USU_CODFIN, USU_SEQCVP, USU_CMPKIT, \
                  USU_CODSTR, USU_UNIMED \
                FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
                ORDER BY USU_CODPRO, USU_SEQIPD";
  curCab.AbrirCursor();
  Se (curCab.NaoAchou)
  {
    curCab.FecharCursor();
    aRetSim = "Orçamento não encontrado.";
  }
  Senao
  {
    Se ((curCab.USU_SITORC <> "1") ou (curCab.USU_ORCBLO = "S"))
    {
      curCab.FecharCursor();
      aRetSim = "Orçamento bloqueado ou fora de edição.";
    }
    Senao
    {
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
      aCabNumInt = curCab.USU_NUMINT;
      nCabFatPed = curCab.USU_FATPED;
      aCabCodMar = curCab.USU_CODMAR;
      nCabHorPrv = curCab.USU_HORPRV;
      aCabCodPor = curCab.USU_CODPOR;
      aCabCodCrt = curCab.USU_CODCRT;
      nCabCodSac = curCab.USU_CODSAC;
      nCabCodOpe = curCab.USU_CODOPE;
      nCabCodVen = curCab.USU_CODVEN;
      dCabDatMoe = curCab.USU_DATMOE;
      nCabCotMoe = curCab.USU_COTMOE;
      aCabFecMoe = curCab.USU_FECMOE;
      nCabCodCdi = curCab.USU_CODCDI;
      aCabCodFcr = curCab.USU_CODFCR;
      dCabDatFcr = curCab.USU_DATFCR;
      aCabCodMcp = curCab.USU_CODMCP;
      dCabDatMfp = curCab.USU_DATMFP;
      nCabCotMfp = curCab.USU_COTMFP;
      nCabSeqCto = curCab.USU_SEQCTO;
      nCabSeqCob = curCab.USU_SEQCOB;
      nCabCodRed = curCab.USU_CODRED;
      aCabCodVia = curCab.USU_CODVIA;
      aCabPlaVei = curCab.USU_PLAVEI;
      aCabCodRoe = curCab.USU_CODROE;
      aCabCodSro = curCab.USU_CODSRO;
      nCabSeqRoe = curCab.USU_SEQROE;
      dCabDatAge = curCab.USU_DATAGE;
      nCabCepFre = curCab.USU_CEPFRE;
      nCabVlrAdt = curCab.USU_VLRADT;
      aCabCodLip = curCab.USU_CODLIP;
      nCabCodMot = curCab.USU_CODMOT;
      aCabObsMot = curCab.USU_OBSMOT;
      aCabPedBlo = curCab.USU_PEDBLO;
      nCabCliRel = curCab.USU_CLIREL;
      aCabTemAva = curCab.USU_TEMAVA;
      aCabCodTab = curCab.USU_CODTAB;
      nCabUsuApr = curCab.USU_USUAPR;
      dCabDatApr = curCab.USU_DATAPR;
      nCabHorApr = curCab.USU_HORAPR;
      nCabSitPac = curCab.USU_SITPAC;
      nCabPedPal = curCab.USU_PEDPAL;
      aCabIndPre = curCab.USU_INDPRE;
      nCabPerFre = curCab.USU_PERFRE;
      nCabPerSeg = curCab.USU_PERSEG;
      nCabPerEmb = curCab.USU_PEREMB;
      nCabPerEnc = curCab.USU_PERENC;
      nCabPerOut = curCab.USU_PEROUT;
      nCabPerOf1 = curCab.USU_PEROF1;
      nCabPerOf2 = curCab.USU_PEROF2;
      nCabQtdFre = curCab.USU_QTDFRE;
      nCabForFre = curCab.USU_FORFRE;
      nCabVlrEcf = curCab.USU_VLRECF;
      nCabPerEcf = curCab.USU_PERECF;
      nCabCepIni = curCab.USU_CEPINI;
      nCabCepFim = curCab.USU_CEPFIM;
      aCabIndItm = curCab.USU_INDITM;
      nCabCodItm = curCab.USU_CODITM;
      nCabCgcItm = curCab.USU_CGCITM;
      aCabDocIdeItm = curCab.USU_DOCIDEITM;
      aCabCadItm = curCab.USU_CADITM;
      curCab.FecharCursor();

      /* Conferir a moeda do preco sem alterar a copia usada na releitura. */
      aMoedaEnvio = aCabCodMoe;
      LimpaEspacos(aMoedaEnvio);
      Se (aMoedaEnvio = "")
      {
          aRetSim = "Orcamento sem moeda do preco (USU_CODMOE). Confira a moeda do pais da empresa.";
      }
    }
  }
}

Se (aRetSim = "")
{
  wsSim.pedido.CriarLinha();
  /* Omitir numericos opcionais sem valor. Manter zeros intencionais do orcamento. */
  wsSim.pedido.codEmp = nCabCodEmp;
  wsSim.pedido.codFil = nCabCodFil;
  wsSim.pedido.codCli = nCabCodCli;
  wsSim.pedido.tipPed = nCabTipPed;
  wsSim.pedido.tnsPro = aCabTnsPro;
  wsSim.pedido.codRep = nCabCodRep;
  wsSim.pedido.codCpg = aCabCodCpg;
  Se (nCabCodFpg > 0)
    wsSim.pedido.codFpg = nCabCodFpg;
  Se (dCabDatEmi > 0)
    wsSim.pedido.datEmi = dCabDatEmi;
  wsSim.pedido.horEmi = nCabHorEmi;
  Se (dCabDatPrv > 0)
    wsSim.pedido.datPrv = dCabDatPrv;
  Se (nCabSeqEnt > 0)
    wsSim.pedido.seqEnt = nCabSeqEnt;
  Se (nCabCodTra > 0)
    wsSim.pedido.codTra = nCabCodTra;
  wsSim.pedido.cifFob = aCabCifFob;
  wsSim.pedido.somFre = aCabSomFre;
  wsSim.pedido.vlrFre = nCabVlrFre;
  wsSim.pedido.vlrFrd = nCabVlrFrd;
  Se (nCabVlrSeg <> 0)
    wsSim.pedido.vlrSeg = nCabVlrSeg;
  Se (nCabVlrEmb <> 0)
    wsSim.pedido.vlrEmb = nCabVlrEmb;
  Se (nCabVlrEnc <> 0)
    wsSim.pedido.vlrEnc = nCabVlrEnc;
  Se (nCabVlrOut <> 0)
    wsSim.pedido.vlrOut = nCabVlrOut;
  Se (nCabVlrDar <> 0)
    wsSim.pedido.vlrDar = nCabVlrDar;
  Se (nCabVlrOud <> 0)
    wsSim.pedido.vlrOud = nCabVlrOud;
  Se (nCabPerDs1 <> 0)
    wsSim.pedido.perDs1 = nCabPerDs1;
  Se (nCabPerDs2 <> 0)
    wsSim.pedido.perDs2 = nCabPerDs2;
  Se (nCabPerDs3 <> 0)
    wsSim.pedido.perDs3 = nCabPerDs3;
  Se (nCabPerDs4 <> 0)
    wsSim.pedido.perDs4 = nCabPerDs4;
  Se (nCabPerDs5 <> 0)
    wsSim.pedido.perDs5 = nCabPerDs5;
  wsSim.pedido.pedCli = aCabPedCli;
  wsSim.pedido.obsPed = aCabObsPed;
  wsSim.pedido.pgtAnt = aCabPgtAnt;
  wsSim.pedido.acePar = aCabAcePar;
  wsSim.pedido.catCli = nCabCatCli;
  wsSim.pedido.temPar = aCabTemPar;
  wsSim.pedido.codMoe = aMoedaEnvio;
  Se (nPedOrc > 0)
    wsSim.pedido.numPed = nPedOrc;
  wsSim.pedido.numInt = aCabNumInt;
  Se (nCabFatPed > 0)
    wsSim.pedido.fatPed = nCabFatPed;
  wsSim.pedido.codMar = aCabCodMar;
  Se (nCabHorPrv > 0)
    wsSim.pedido.horPrv = nCabHorPrv;
  wsSim.pedido.codPor = aCabCodPor;
  wsSim.pedido.codCrt = aCabCodCrt;
  Se (nCabCodSac > 0)
  {
    ConverteMascara(1, nCabCodSac, txtCabCodSac, "ZZZZZZZZZZZZZ9");
    LimpaEspacos(txtCabCodSac);
    wsSim.pedido.codSac = txtCabCodSac;
  }
  Se (nCabCodOpe > 0)
    wsSim.pedido.codOpe = nCabCodOpe;
  Se (nCabCodVen > 0)
    wsSim.pedido.codVen = nCabCodVen;
  Se (dCabDatMoe > 0)
    wsSim.pedido.datMoe = dCabDatMoe;
  Se (nCabCotMoe <> 0)
    wsSim.pedido.cotMoe = nCabCotMoe;
  wsSim.pedido.fecMoe = aCabFecMoe;
  Se (nCabCodCdi > 0)
    wsSim.pedido.codCdi = nCabCodCdi;
  /* Omitir cada indice opcional e sua cotacao quando nao informado. */
  aMoedaEnvio = aCabCodFcr;
  LimpaEspacos(aMoedaEnvio);
  Se (aMoedaEnvio <> "")
  {
    wsSim.pedido.codFcr = aMoedaEnvio;
    Se (dCabDatFcr > 0)
      wsSim.pedido.datFcr = dCabDatFcr;
  }
  aMoedaEnvio = aCabCodMcp;
  LimpaEspacos(aMoedaEnvio);
  Se (aMoedaEnvio <> "")
  {
    wsSim.pedido.codMcp = aMoedaEnvio;
    Se (dCabDatMfp > 0)
      wsSim.pedido.datMfp = dCabDatMfp;
    Se (nCabCotMfp <> 0)
      wsSim.pedido.cotMfp = nCabCotMfp;
  }
  Se (nCabSeqCto > 0)
    wsSim.pedido.seqCto = nCabSeqCto;
  Se (nCabSeqCob > 0)
    wsSim.pedido.seqCob = nCabSeqCob;
  Se (nCabCodRed > 0)
    wsSim.pedido.codRed = nCabCodRed;
  wsSim.pedido.codVia = aCabCodVia;
  wsSim.pedido.plaVei = aCabPlaVei;
  wsSim.pedido.codRoe = aCabCodRoe;
  wsSim.pedido.codSro = aCabCodSro;
  Se (nCabSeqRoe > 0)
    wsSim.pedido.seqRoe = nCabSeqRoe;
  Se (dCabDatAge > 0)
    wsSim.pedido.datAge = dCabDatAge;
  Se (nCabCepFre > 0)
    wsSim.pedido.cepFre = nCabCepFre;
  Se (nCabVlrAdt <> 0)
    wsSim.pedido.vlrAdt = nCabVlrAdt;
  wsSim.pedido.codLip = aCabCodLip;
  Se (nCabCodMot > 0)
    wsSim.pedido.codMot = nCabCodMot;
  wsSim.pedido.obsMot = aCabObsMot;
  wsSim.pedido.pedBlo = aCabPedBlo;
  Se (nCabCliRel > 0)
    wsSim.pedido.cliRel = nCabCliRel;
  wsSim.pedido.temAva = aCabTemAva;
  wsSim.pedido.codTab = aCabCodTab;
  Se (nCabUsuApr > 0)
  {
    IntParaAlfa(nCabUsuApr, txtCabUsuApr);
    wsSim.pedido.usuApr = txtCabUsuApr;
  }
  Se (dCabDatApr > 0)
    wsSim.pedido.datApr = dCabDatApr;
  Se (nCabHorApr > 0)
    wsSim.pedido.horApr = nCabHorApr;
  Se (nCabSitPac > 0)
    wsSim.pedido.sitPac = nCabSitPac;
  Se (nCabPedPal > 0)
    wsSim.pedido.pedPal = nCabPedPal;
  wsSim.pedido.indPre = aCabIndPre;
  Se (nCabPerFre <> 0)
    wsSim.pedido.perFre = nCabPerFre;
  Se (nCabPerSeg <> 0)
    wsSim.pedido.perSeg = nCabPerSeg;
  Se (nCabPerEmb <> 0)
    wsSim.pedido.perEmb = nCabPerEmb;
  Se (nCabPerEnc <> 0)
    wsSim.pedido.perEnc = nCabPerEnc;
  Se (nCabPerOut <> 0)
    wsSim.pedido.perOut = nCabPerOut;
  Se (nCabPerOf1 <> 0)
    wsSim.pedido.perOf1 = nCabPerOf1;
  Se (nCabPerOf2 <> 0)
    wsSim.pedido.perOf2 = nCabPerOf2;
  Se (nCabQtdFre > 0)
    wsSim.pedido.qtdFre = nCabQtdFre;
  Se (nCabForFre > 0)
    wsSim.pedido.forFre = nCabForFre;
  Se (nCabVlrEcf <> 0)
    wsSim.pedido.vlrEcf = nCabVlrEcf;
  Se (nCabPerEcf <> 0)
    wsSim.pedido.perEcf = nCabPerEcf;
  Se (nCabCepIni > 0)
  {
    ConverteMascara(1, nCabCepIni, txtCabCepIni, "99999999");
    wsSim.pedido.cepIni = txtCabCepIni;
  }
  Se (nCabCepFim > 0)
  {
    ConverteMascara(1, nCabCepFim, txtCabCepFim, "99999999");
    wsSim.pedido.cepFim = txtCabCepFim;
  }
  wsSim.pedido.indItm = aCabIndItm;
  Se (nCabCodItm > 0)
    wsSim.pedido.codItm = nCabCodItm;
  Se (nCabCgcItm > 0)
    wsSim.pedido.cgcItm = nCabCgcItm;
  wsSim.pedido.docIdeItm = aCabDocIdeItm;
  wsSim.pedido.cadItm = aCabCadItm;
  wsSim.pedido.camposUsuarioPedido.CriarLinha();
  wsSim.pedido.camposUsuarioPedido.cmpUsu = "USU_TIPFAT";
  wsSim.pedido.camposUsuarioPedido.vlrUsu = aTipFat;
  wsSim.pedido.camposUsuarioPedido.CriarLinha();
  wsSim.pedido.camposUsuarioPedido.cmpUsu = "USU_RESEST";
  wsSim.pedido.camposUsuarioPedido.vlrUsu = aResEst;

  nQtd = 0;
  curIte.AbrirCursor();
  Enquanto ((curIte.Achou) e (nQtd < 100))
  {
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
    itensOriginais[nPosItemSim].aItemNctLcl = aItemNctLcl;
    itensOriginais[nPosItemSim].aItemNreCli = aItemNreCli;
    itensOriginais[nPosItemSim].nItemQtdCan = nItemQtdCan;
    itensOriginais[nPosItemSim].nItemPreBru = nItemPreBru;
    itensOriginais[nPosItemSim].aItemPreFix = aItemPreFix;
    itensOriginais[nPosItemSim].aItemUniVen = aItemUniVen;
    itensOriginais[nPosItemSim].nItemQtdVen = nItemQtdVen;
    itensOriginais[nPosItemSim].nItemPreVen = nItemPreVen;
    itensOriginais[nPosItemSim].nItemPerCom = nItemPerCom;
    itensOriginais[nPosItemSim].nItemPerIpi = nItemPerIpi;
    itensOriginais[nPosItemSim].aItemCodTic = aItemCodTic;
    itensOriginais[nPosItemSim].aItemCodTrd = aItemCodTrd;
    itensOriginais[nPosItemSim].aItemCodTst = aItemCodTst;
    itensOriginais[nPosItemSim].aItemCodStp = aItemCodStp;
    itensOriginais[nPosItemSim].aItemCodStc = aItemCodStc;
    itensOriginais[nPosItemSim].aItemCodLot = aItemCodLot;
    itensOriginais[nPosItemSim].aItemResEst = aItemResEst;
    itensOriginais[nPosItemSim].nItemNumPrj = nItemNumPrj;
    itensOriginais[nPosItemSim].nItemCodFpj = nItemCodFpj;
    itensOriginais[nPosItemSim].nItemCtaFin = nItemCtaFin;
    itensOriginais[nPosItemSim].nItemCtaRed = nItemCtaRed;
    itensOriginais[nPosItemSim].aItemCodCcu = aItemCodCcu;
    itensOriginais[nPosItemSim].nItemCodMot = nItemCodMot;
    itensOriginais[nPosItemSim].aItemObsMot = aItemObsMot;
    itensOriginais[nPosItemSim].aItemObsIpd = aItemObsIpd;
    itensOriginais[nPosItemSim].nItemPerIcm = nItemPerIcm;
    itensOriginais[nPosItemSim].dItemDatGer = dItemDatGer;
    itensOriginais[nPosItemSim].aItemCodMcp = aItemCodMcp;
    itensOriginais[nPosItemSim].dItemDatMfp = dItemDatMfp;
    itensOriginais[nPosItemSim].nItemCotMfp = nItemCotMfp;
    itensOriginais[nPosItemSim].dItemDatMoe = dItemDatMoe;
    itensOriginais[nPosItemSim].nItemCotMoe = nItemCotMoe;
    itensOriginais[nPosItemSim].aItemFecMoe = aItemFecMoe;
    itensOriginais[nPosItemSim].aItemCodMoe = aItemCodMoe;
    itensOriginais[nPosItemSim].nItemPerPif = nItemPerPif;
    itensOriginais[nPosItemSim].nItemPerCff = nItemPerCff;
    itensOriginais[nPosItemSim].nItemCodCnv = nItemCodCnv;
    itensOriginais[nPosItemSim].aItemProMon = aItemProMon;
    itensOriginais[nPosItemSim].aItemProEnt = aItemProEnt;
    itensOriginais[nPosItemSim].nItemPerMgc = nItemPerMgc;
    itensOriginais[nPosItemSim].aItemVarSer = aItemVarSer;
    itensOriginais[nPosItemSim].aItemRetMat = aItemRetMat;
    itensOriginais[nPosItemSim].aItemSenApr = aItemSenApr;
    itensOriginais[nPosItemSim].nItemUsuApr = nItemUsuApr;
    itensOriginais[nPosItemSim].dItemDatApr = dItemDatApr;
    itensOriginais[nPosItemSim].nItemHorApr = nItemHorApr;
    itensOriginais[nPosItemSim].nItemTipCur = nItemTipCur;
    itensOriginais[nPosItemSim].nItemSeqRem = nItemSeqRem;
    itensOriginais[nPosItemSim].nItemNumRec = nItemNumRec;
    itensOriginais[nPosItemSim].nItemSeqRei = nItemSeqRei;
    itensOriginais[nPosItemSim].nItemIcmAor = nItemIcmAor;
    itensOriginais[nPosItemSim].nItemIcmVor = nItemIcmVor;
    itensOriginais[nPosItemSim].nItemIcmAde = nItemIcmAde;
    itensOriginais[nPosItemSim].nItemIcmVde = nItemIcmVde;
    itensOriginais[nPosItemSim].nItemIcmBde = nItemIcmBde;
    itensOriginais[nPosItemSim].nItemIcmAfc = nItemIcmAfc;
    itensOriginais[nPosItemSim].nItemIcmVfc = nItemIcmVfc;
    itensOriginais[nPosItemSim].nItemVlrFre = nItemVlrFre;
    itensOriginais[nPosItemSim].nItemVlrSeg = nItemVlrSeg;
    itensOriginais[nPosItemSim].nItemVlrEmb = nItemVlrEmb;
    itensOriginais[nPosItemSim].nItemVlrEnc = nItemVlrEnc;
    itensOriginais[nPosItemSim].nItemVlrOut = nItemVlrOut;
    itensOriginais[nPosItemSim].nItemVlrDar = nItemVlrDar;
    itensOriginais[nPosItemSim].nItemVlrFrd = nItemVlrFrd;
    itensOriginais[nPosItemSim].nItemVlrOud = nItemVlrOud;
    itensOriginais[nPosItemSim].nItemFilOri = nItemFilOri;
    itensOriginais[nPosItemSim].aItemObsEnt = aItemObsEnt;
    itensOriginais[nPosItemSim].nItemCodFin = nItemCodFin;
    itensOriginais[nPosItemSim].nItemSeqCvp = nItemSeqCvp;
    itensOriginais[nPosItemSim].aItemCmpKit = aItemCmpKit;

    wsSim.pedido.itemProduto.CriarLinha();
    /* QtdPed e PreUni vem da inclusao. QtdVen e PreVen sao opcionais por linha. */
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
    Se (nItemPerOfe <> 0)
      wsSim.pedido.itemProduto.perOfe = nItemPerOfe;
    Se (nItemPerAcr <> 0)
      wsSim.pedido.itemProduto.perAcr = nItemPerAcr;
    wsSim.pedido.itemProduto.codStr = aItemCodStr;
    wsSim.pedido.itemProduto.uniMed = aItemUniMed;
    wsSim.pedido.itemProduto.nctLcl = aItemNctLcl;
    wsSim.pedido.itemProduto.nreCli = aItemNreCli;
    Se (nItemQtdCan > 0)
      wsSim.pedido.itemProduto.qtdCan = nItemQtdCan;
    Se (nItemPreBru > 0)
      wsSim.pedido.itemProduto.preBru = nItemPreBru;
    wsSim.pedido.itemProduto.preFix = aItemPreFix;
    wsSim.pedido.itemProduto.uniVen = aItemUniVen;
    Se (nItemQtdVen > 0)
      wsSim.pedido.itemProduto.qtdVen = nItemQtdVen;
    Se (nItemPreVen > 0)
      wsSim.pedido.itemProduto.preVen = nItemPreVen;
    Se (nItemPerCom <> 0)
      wsSim.pedido.itemProduto.perCom = nItemPerCom;
    Se (nItemPerIpi <> 0)
      wsSim.pedido.itemProduto.perIpi = nItemPerIpi;
    wsSim.pedido.itemProduto.codTic = aItemCodTic;
    wsSim.pedido.itemProduto.codTrd = aItemCodTrd;
    wsSim.pedido.itemProduto.codTst = aItemCodTst;
    wsSim.pedido.itemProduto.codStp = aItemCodStp;
    wsSim.pedido.itemProduto.codStc = aItemCodStc;
    wsSim.pedido.itemProduto.codLot = aItemCodLot;
    wsSim.pedido.itemProduto.resEst = aItemResEst;
    Se (nItemNumPrj > 0)
      wsSim.pedido.itemProduto.numPrj = nItemNumPrj;
    Se (nItemCodFpj > 0)
      wsSim.pedido.itemProduto.codFpj = nItemCodFpj;
    Se (nItemCtaFin > 0)
      wsSim.pedido.itemProduto.ctaFin = nItemCtaFin;
    Se (nItemCtaRed > 0)
      wsSim.pedido.itemProduto.ctaRed = nItemCtaRed;
    wsSim.pedido.itemProduto.codCcu = aItemCodCcu;
    Se (nItemCodMot > 0)
      wsSim.pedido.itemProduto.codMot = nItemCodMot;
    wsSim.pedido.itemProduto.obsMot = aItemObsMot;
    wsSim.pedido.itemProduto.obsIpd = aItemObsIpd;
    Se (nItemPerIcm <> 0)
      wsSim.pedido.itemProduto.perIcm = nItemPerIcm;
    Se (dItemDatGer > 0)
      wsSim.pedido.itemProduto.datGer = dItemDatGer;
    aMoedaEnvio = aItemCodMcp;
    LimpaEspacos(aMoedaEnvio);
    Se (aMoedaEnvio <> "")
    {
      wsSim.pedido.itemProduto.codMcp = aMoedaEnvio;
      Se (dItemDatMfp > 0)
        wsSim.pedido.itemProduto.datMfp = dItemDatMfp;
      Se (nItemCotMfp <> 0)
        wsSim.pedido.itemProduto.cotMfp = nItemCotMfp;
    }
    aMoedaEnvio = aItemCodMoe;
    LimpaEspacos(aMoedaEnvio);
    Se (aMoedaEnvio <> "")
    {
      wsSim.pedido.itemProduto.codMoe = aMoedaEnvio;
      Se (dItemDatMoe > 0)
        wsSim.pedido.itemProduto.datMoe = dItemDatMoe;
      Se (nItemCotMoe <> 0)
        wsSim.pedido.itemProduto.cotMoe = nItemCotMoe;
      wsSim.pedido.itemProduto.fecMoe = aItemFecMoe;
    }
    Se (nItemPerPif <> 0)
      wsSim.pedido.itemProduto.perPif = nItemPerPif;
    Se (nItemPerCff <> 0)
      wsSim.pedido.itemProduto.perCff = nItemPerCff;
    Se (nItemCodCnv > 0)
      wsSim.pedido.itemProduto.codCnv = nItemCodCnv;
    wsSim.pedido.itemProduto.proMon = aItemProMon;
    wsSim.pedido.itemProduto.proEnt = aItemProEnt;
    Se (nItemPerMgc <> 0)
      wsSim.pedido.itemProduto.perMgc = nItemPerMgc;
    wsSim.pedido.itemProduto.varSer = aItemVarSer;
    wsSim.pedido.itemProduto.retMat = aItemRetMat;
    wsSim.pedido.itemProduto.senApr = aItemSenApr;
    Se (nItemUsuApr > 0)
      wsSim.pedido.itemProduto.usuApr = nItemUsuApr;
    Se (dItemDatApr > 0)
      wsSim.pedido.itemProduto.datApr = dItemDatApr;
    Se (nItemHorApr > 0)
      wsSim.pedido.itemProduto.horApr = nItemHorApr;
    Se (nItemTipCur > 0)
      wsSim.pedido.itemProduto.tipCur = nItemTipCur;
    Se (nItemSeqRem > 0)
      wsSim.pedido.itemProduto.seqRem = nItemSeqRem;
    Se (nItemNumRec > 0)
      wsSim.pedido.itemProduto.numRec = nItemNumRec;
    Se (nItemSeqRei > 0)
      wsSim.pedido.itemProduto.seqRei = nItemSeqRei;
    Se (nItemIcmAor <> 0)
      wsSim.pedido.itemProduto.icmAor = nItemIcmAor;
    Se (nItemIcmVor <> 0)
      wsSim.pedido.itemProduto.icmVor = nItemIcmVor;
    Se (nItemIcmAde <> 0)
      wsSim.pedido.itemProduto.icmAde = nItemIcmAde;
    Se (nItemIcmVde <> 0)
      wsSim.pedido.itemProduto.icmVde = nItemIcmVde;
    Se (nItemIcmBde <> 0)
      wsSim.pedido.itemProduto.icmBde = nItemIcmBde;
    Se (nItemIcmAfc <> 0)
      wsSim.pedido.itemProduto.icmAfc = nItemIcmAfc;
    Se (nItemIcmVfc <> 0)
      wsSim.pedido.itemProduto.icmVfc = nItemIcmVfc;
    Se (nItemVlrFre <> 0)
      wsSim.pedido.itemProduto.vlrFre = nItemVlrFre;
    Se (nItemVlrSeg <> 0)
      wsSim.pedido.itemProduto.vlrSeg = nItemVlrSeg;
    Se (nItemVlrEmb <> 0)
      wsSim.pedido.itemProduto.vlrEmb = nItemVlrEmb;
    Se (nItemVlrEnc <> 0)
      wsSim.pedido.itemProduto.vlrEnc = nItemVlrEnc;
    Se (nItemVlrOut <> 0)
      wsSim.pedido.itemProduto.vlrOut = nItemVlrOut;
    Se (nItemVlrDar <> 0)
      wsSim.pedido.itemProduto.vlrDar = nItemVlrDar;
    Se (nItemVlrFrd <> 0)
      wsSim.pedido.itemProduto.vlrFrd = nItemVlrFrd;
    Se (nItemVlrOud <> 0)
      wsSim.pedido.itemProduto.vlrOud = nItemVlrOud;
    Se (nItemFilOri > 0)
      wsSim.pedido.itemProduto.filOri = nItemFilOri;
    wsSim.pedido.itemProduto.obsEnt = aItemObsEnt;
    Se (nItemCodFin > 0)
      wsSim.pedido.itemProduto.codFin = nItemCodFin;
    Se (nItemSeqCvp > 0)
    {
      IntParaAlfa(nItemSeqCvp, txtItemSeqCvp);
      wsSim.pedido.itemProduto.seqCvp = txtItemSeqCvp;
    }
    wsSim.pedido.itemProduto.cmpKit = aItemCmpKit;
    nQtd++;
    curIte.Proximo();
  }
  Se (curIte.Achou)
  {
        aRetSim = "A simulacao suporta ate 100 itens por orcamento.";
  }
  curIte.FecharCursor();
  Se (nQtd = 0)
  {
    aRetSim = "Inclua um produto antes de simular.";
  }
}

Se (aRetSim = "")
{
  /* Parcelas automaticas sao saidas. Somente as especiais sao entradas. */
  Se (aCabTemPar = "S")
  {
    origSimPar.DefinirCampos();
    origSimPar.AdicionarCampo("SeqPar", Numero);
    origSimPar.AdicionarCampo("DiaPar", Numero);
    origSimPar.AdicionarCampo("VctPar", Data);
    origSimPar.AdicionarCampo("PerPar", Numero);
    origSimPar.AdicionarCampo("VlrPar", Numero);
    origSimPar.AdicionarCampo("CodFpg", Numero);
    origSimPar.AdicionarCampo("IndPag", Alfa);
    origSimPar.EfetivarCampos();
    curSimPar.SQL "SELECT USU_SEQPAR, USU_DIAPAR, USU_VCTPAR, USU_PERPAR, USU_VLRPAR, USU_CODFPG, USU_INDPAG \
      FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc ORDER BY USU_SEQPAR";
    curSimPar.AbrirCursor();
    Enquanto (curSimPar.Achou)
    {
      origSimPar.Adicionar();
      origSimPar.SeqPar = curSimPar.USU_SEQPAR;
      origSimPar.DiaPar = curSimPar.USU_DIAPAR;
      origSimPar.VctPar = curSimPar.USU_VCTPAR;
      origSimPar.PerPar = curSimPar.USU_PERPAR;
      origSimPar.VlrPar = curSimPar.USU_VLRPAR;
      origSimPar.CodFpg = curSimPar.USU_CODFPG;
      origSimPar.IndPag = curSimPar.USU_INDPAG;
      origSimPar.Gravar();
      wsSim.pedido.parcela.CriarLinha();
      wsSim.pedido.parcela.seqPar = curSimPar.USU_SEQPAR;
      wsSim.pedido.parcela.diaPar = curSimPar.USU_DIAPAR;
      Se (curSimPar.USU_VCTPAR > 0)
        wsSim.pedido.parcela.vctPar = curSimPar.USU_VCTPAR;
      Se (curSimPar.USU_PERPAR <> 0)
        wsSim.pedido.parcela.perPar = curSimPar.USU_PERPAR;
      wsSim.pedido.parcela.vlrPar = curSimPar.USU_VLRPAR;
      Se (curSimPar.USU_CODFPG > 0)
      {
        IntParaAlfa(curSimPar.USU_CODFPG, aSimFpg);
        wsSim.pedido.parcela.codFpg = aSimFpg;
      }
      wsSim.pedido.parcela.indPag = curSimPar.USU_INDPAG;
      curSimPar.Proximo();
    }
    curSimPar.FecharCursor();
  }
  origSimObs.DefinirCampos();
  origSimObs.AdicionarCampo("SeqObs", Numero);
  origSimObs.AdicionarCampo("CodMot", Numero);
  origSimObs.AdicionarCampo("ObsPed", Alfa);
  origSimObs.AdicionarCampo("SolObs", Alfa);
  origSimObs.AdicionarCampo("SitObs", Alfa);
  origSimObs.AdicionarCampo("AreObs", Alfa);
  origSimObs.AdicionarCampo("SeqIpd", Numero);
  origSimObs.AdicionarCampo("SeqIsp", Numero);
  origSimObs.AdicionarCampo("TipInf", Numero);
  origSimObs.EfetivarCampos();
  curSimObs.SQL "SELECT USU_SEQOBS, USU_CODMOT, USU_OBSPED, USU_SOLOBS, USU_SITOBS, USU_AREOBS, USU_SEQIPD, USU_SEQISP, USU_TIPINF \
    FROM USU_T119OBS WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc ORDER BY USU_SEQOBS";
  curSimObs.AbrirCursor();
  Enquanto (curSimObs.Achou)
  {
    origSimObs.Adicionar();
    origSimObs.SeqObs = curSimObs.USU_SEQOBS;
    origSimObs.CodMot = curSimObs.USU_CODMOT;
    origSimObs.ObsPed = curSimObs.USU_OBSPED;
    origSimObs.SolObs = curSimObs.USU_SOLOBS;
    origSimObs.SitObs = curSimObs.USU_SITOBS;
    origSimObs.AreObs = curSimObs.USU_AREOBS;
    origSimObs.SeqIpd = curSimObs.USU_SEQIPD;
    origSimObs.SeqIsp = curSimObs.USU_SEQISP;
    origSimObs.TipInf = curSimObs.USU_TIPINF;
    origSimObs.Gravar();
    wsSim.pedido.observacao.CriarLinha();
    Se (curSimObs.USU_CODMOT > 0)
      wsSim.pedido.observacao.codMot = curSimObs.USU_CODMOT;
    wsSim.pedido.observacao.obsPed = curSimObs.USU_OBSPED;
    wsSim.pedido.observacao.solObs = curSimObs.USU_SOLOBS;
    wsSim.pedido.observacao.sitObs = curSimObs.USU_SITOBS;
    wsSim.pedido.observacao.areObs = curSimObs.USU_AREOBS;
    Se (curSimObs.USU_SEQIPD > 0)
      wsSim.pedido.observacao.seqIpd = curSimObs.USU_SEQIPD;
    Se (curSimObs.USU_SEQISP > 0)
      wsSim.pedido.observacao.seqIsp = curSimObs.USU_SEQISP;
    Se (curSimObs.USU_TIPINF > 0)
      wsSim.pedido.observacao.tipInf = curSimObs.USU_TIPINF;
    curSimObs.Proximo();
  }
  curSimObs.FecharCursor();
  wsSim.ModoExecucao = 1;
  wsSim.Executar();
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
      rObsCodEmp = wsSim.retornoPedido.retornoObservacao.codEmp;
      rObsCodFil = wsSim.retornoPedido.retornoObservacao.codFil;
      rObsTipObs = wsSim.retornoPedido.retornoObservacao.tipObs;
      rObsCodMot = wsSim.retornoPedido.retornoObservacao.codMot;
      rObsObsPed = wsSim.retornoPedido.retornoObservacao.obsPed;
      rObsObsUsu = wsSim.retornoPedido.retornoObservacao.obsUsu;
      rObsObsDat = wsSim.retornoPedido.retornoObservacao.obsDat;
      rObsObsHor = wsSim.retornoPedido.retornoObservacao.obsHor;
      rObsSolObs = wsSim.retornoPedido.retornoObservacao.solObs;
      rObsSolUsu = wsSim.retornoPedido.retornoObservacao.solUsu;
      rObsSolDat = wsSim.retornoPedido.retornoObservacao.solDat;
      rObsSolHor = wsSim.retornoPedido.retornoObservacao.solHor;
      rObsSitObs = wsSim.retornoPedido.retornoObservacao.sitObs;
      rObsAreObs = wsSim.retornoPedido.retornoObservacao.areObs;
      rObsAprRpr = wsSim.retornoPedido.retornoObservacao.aprRpr;
      rObsSeqIpd = wsSim.retornoPedido.retornoObservacao.seqIpd;
      rObsSeqIsp = wsSim.retornoPedido.retornoObservacao.seqIsp;
      rObsTipInf = wsSim.retornoPedido.retornoObservacao.tipInf;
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
      Se (aCabTemPar = "S")
        lerParcelaSim();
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
    aRetSim = aFalhasSim;
  }
  Senao
  {
    Se (wsSim.retornoPedido.qtdLinhas <> 1)
    {
      aRetSim = "A simulação deve retornar exatamente um cabeçalho.";
    }
    Senao
    {
      wsSim.retornoPedido.LinhaAtual = 0;
      Se ((wsSim.retornoPedido.codEmp <> nCodEmp) ou (wsSim.retornoPedido.codFil <> nCodFil) ou (wsSim.retornoPedido.retornoItemProduto.qtdLinhas <> nQtd))
      {
        aRetSim = "A empresa, a filial ou a quantidade de itens retornados diverge do orçamento.";
      }
    }
  }
}

Se (aRetSim = "")
{
  nQtdPar = wsSim.retornoPedido.retornoParcela.qtdLinhas;
  nIdxPar = 0;
  aSeqsPar = "|";
  Enquanto ((nIdxPar < nQtdPar) e (aRetSim = ""))
  {
    wsSim.retornoPedido.retornoParcela.LinhaAtual = nIdxPar;
    nSeqPar = wsSim.retornoPedido.retornoParcela.seqPar;
    Se ((nSeqPar <= 0) ou (nSeqPar > 999) ou (wsSim.retornoPedido.retornoParcela.codEmp <> nCodEmp) ou (wsSim.retornoPedido.retornoParcela.codFil <> nCodFil))
    {
      aRetSim = "Chave inválida no retorno das parcelas.";
    }
    Senao
    {
      IntParaAlfa(nSeqPar, aSeqPar);
      LimpaEspacos(aSeqPar);
      aSeqPar = "|" + aSeqPar + "|";
      PosicaoAlfa(aSeqPar, aSeqsPar, nPosPar);
      Se (nPosPar > 0)
      {
        aRetSim = "A simulação retornou uma sequência de parcela repetida.";
      }
      aSeqsPar = aSeqsPar + aSeqPar;
    }
    nIdxPar++;
  }
}

Se (aRetSim = "")
{
  nErro = 0;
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
      Se (curCab.USU_NUMINT <> aCabNumInt)
        nErro = 1;
      Se (curCab.USU_FATPED <> nCabFatPed)
        nErro = 1;
      Se (curCab.USU_CODMAR <> aCabCodMar)
        nErro = 1;
      Se (curCab.USU_HORPRV <> nCabHorPrv)
        nErro = 1;
      Se (curCab.USU_CODPOR <> aCabCodPor)
        nErro = 1;
      Se (curCab.USU_CODCRT <> aCabCodCrt)
        nErro = 1;
      Se (curCab.USU_CODSAC <> nCabCodSac)
        nErro = 1;
      Se (curCab.USU_CODOPE <> nCabCodOpe)
        nErro = 1;
      Se (curCab.USU_CODVEN <> nCabCodVen)
        nErro = 1;
      Se (curCab.USU_DATMOE <> dCabDatMoe)
        nErro = 1;
      Se (curCab.USU_COTMOE <> nCabCotMoe)
        nErro = 1;
      Se (curCab.USU_FECMOE <> aCabFecMoe)
        nErro = 1;
      Se (curCab.USU_CODCDI <> nCabCodCdi)
        nErro = 1;
      Se (curCab.USU_CODFCR <> aCabCodFcr)
        nErro = 1;
      Se (curCab.USU_DATFCR <> dCabDatFcr)
        nErro = 1;
      Se (curCab.USU_CODMCP <> aCabCodMcp)
        nErro = 1;
      Se (curCab.USU_DATMFP <> dCabDatMfp)
        nErro = 1;
      Se (curCab.USU_COTMFP <> nCabCotMfp)
        nErro = 1;
      Se (curCab.USU_SEQCTO <> nCabSeqCto)
        nErro = 1;
      Se (curCab.USU_SEQCOB <> nCabSeqCob)
        nErro = 1;
      Se (curCab.USU_CODRED <> nCabCodRed)
        nErro = 1;
      Se (curCab.USU_CODVIA <> aCabCodVia)
        nErro = 1;
      Se (curCab.USU_PLAVEI <> aCabPlaVei)
        nErro = 1;
      Se (curCab.USU_CODROE <> aCabCodRoe)
        nErro = 1;
      Se (curCab.USU_CODSRO <> aCabCodSro)
        nErro = 1;
      Se (curCab.USU_SEQROE <> nCabSeqRoe)
        nErro = 1;
      Se (curCab.USU_DATAGE <> dCabDatAge)
        nErro = 1;
      Se (curCab.USU_CEPFRE <> nCabCepFre)
        nErro = 1;
      Se (curCab.USU_VLRADT <> nCabVlrAdt)
        nErro = 1;
      Se (curCab.USU_CODLIP <> aCabCodLip)
        nErro = 1;
      Se (curCab.USU_CODMOT <> nCabCodMot)
        nErro = 1;
      Se (curCab.USU_OBSMOT <> aCabObsMot)
        nErro = 1;
      Se (curCab.USU_PEDBLO <> aCabPedBlo)
        nErro = 1;
      Se (curCab.USU_CLIREL <> nCabCliRel)
        nErro = 1;
      Se (curCab.USU_TEMAVA <> aCabTemAva)
        nErro = 1;
      Se (curCab.USU_CODTAB <> aCabCodTab)
        nErro = 1;
      Se (curCab.USU_USUAPR <> nCabUsuApr)
        nErro = 1;
      Se (curCab.USU_DATAPR <> dCabDatApr)
        nErro = 1;
      Se (curCab.USU_HORAPR <> nCabHorApr)
        nErro = 1;
      Se (curCab.USU_SITPAC <> nCabSitPac)
        nErro = 1;
      Se (curCab.USU_PEDPAL <> nCabPedPal)
        nErro = 1;
      Se (curCab.USU_INDPRE <> aCabIndPre)
        nErro = 1;
      Se (curCab.USU_PERFRE <> nCabPerFre)
        nErro = 1;
      Se (curCab.USU_PERSEG <> nCabPerSeg)
        nErro = 1;
      Se (curCab.USU_PEREMB <> nCabPerEmb)
        nErro = 1;
      Se (curCab.USU_PERENC <> nCabPerEnc)
        nErro = 1;
      Se (curCab.USU_PEROUT <> nCabPerOut)
        nErro = 1;
      Se (curCab.USU_PEROF1 <> nCabPerOf1)
        nErro = 1;
      Se (curCab.USU_PEROF2 <> nCabPerOf2)
        nErro = 1;
      Se (curCab.USU_QTDFRE <> nCabQtdFre)
        nErro = 1;
      Se (curCab.USU_FORFRE <> nCabForFre)
        nErro = 1;
      Se (curCab.USU_VLRECF <> nCabVlrEcf)
        nErro = 1;
      Se (curCab.USU_PERECF <> nCabPerEcf)
        nErro = 1;
      Se (curCab.USU_CEPINI <> nCabCepIni)
        nErro = 1;
      Se (curCab.USU_CEPFIM <> nCabCepFim)
        nErro = 1;
      Se (curCab.USU_INDITM <> aCabIndItm)
        nErro = 1;
      Se (curCab.USU_CODITM <> nCabCodItm)
        nErro = 1;
      Se (curCab.USU_CGCITM <> nCabCgcItm)
        nErro = 1;
      Se (curCab.USU_DOCIDEITM <> aCabDocIdeItm)
        nErro = 1;
      Se (curCab.USU_CADITM <> aCabCadItm)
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
        Se ((aItemNctLcl <> itensOriginais[nPosItemSim].aItemNctLcl) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_NCTLCL";
        Se ((aItemNreCli <> itensOriginais[nPosItemSim].aItemNreCli) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_NRECLI";
        Se ((nItemQtdCan <> itensOriginais[nPosItemSim].nItemQtdCan) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_QTDCAN";
        Se ((nItemPreBru <> itensOriginais[nPosItemSim].nItemPreBru) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PREBRU";
        Se ((aItemPreFix <> itensOriginais[nPosItemSim].aItemPreFix) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PREFIX";
        Se ((aItemUniVen <> itensOriginais[nPosItemSim].aItemUniVen) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_UNIVEN";
        Se ((nItemQtdVen <> itensOriginais[nPosItemSim].nItemQtdVen) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_QTDVEN";
        Se ((nItemPreVen <> itensOriginais[nPosItemSim].nItemPreVen) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PREVEN";
        Se ((nItemPerCom <> itensOriginais[nPosItemSim].nItemPerCom) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PERCOM";
        Se ((nItemPerIpi <> itensOriginais[nPosItemSim].nItemPerIpi) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PERIPI";
        Se ((aItemCodTic <> itensOriginais[nPosItemSim].aItemCodTic) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODTIC";
        Se ((aItemCodTrd <> itensOriginais[nPosItemSim].aItemCodTrd) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODTRD";
        Se ((aItemCodTst <> itensOriginais[nPosItemSim].aItemCodTst) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODTST";
        Se ((aItemCodStp <> itensOriginais[nPosItemSim].aItemCodStp) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODSTP";
        Se ((aItemCodStc <> itensOriginais[nPosItemSim].aItemCodStc) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODSTC";
        Se ((aItemCodLot <> itensOriginais[nPosItemSim].aItemCodLot) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODLOT";
        Se ((aItemResEst <> itensOriginais[nPosItemSim].aItemResEst) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_RESEST";
        Se ((nItemNumPrj <> itensOriginais[nPosItemSim].nItemNumPrj) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_NUMPRJ";
        Se ((nItemCodFpj <> itensOriginais[nPosItemSim].nItemCodFpj) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODFPJ";
        Se ((nItemCtaFin <> itensOriginais[nPosItemSim].nItemCtaFin) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CTAFIN";
        Se ((nItemCtaRed <> itensOriginais[nPosItemSim].nItemCtaRed) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CTARED";
        Se ((aItemCodCcu <> itensOriginais[nPosItemSim].aItemCodCcu) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODCCU";
        Se ((nItemCodMot <> itensOriginais[nPosItemSim].nItemCodMot) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODMOT";
        Se ((aItemObsMot <> itensOriginais[nPosItemSim].aItemObsMot) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_OBSMOT";
        Se ((aItemObsIpd <> itensOriginais[nPosItemSim].aItemObsIpd) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_OBSIPD";
        Se ((nItemPerIcm <> itensOriginais[nPosItemSim].nItemPerIcm) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PERICM";
        Se ((dItemDatGer <> itensOriginais[nPosItemSim].dItemDatGer) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_DATGER";
        Se ((aItemCodMcp <> itensOriginais[nPosItemSim].aItemCodMcp) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODMCP";
        Se ((dItemDatMfp <> itensOriginais[nPosItemSim].dItemDatMfp) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_DATMFP";
        Se ((nItemCotMfp <> itensOriginais[nPosItemSim].nItemCotMfp) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_COTMFP";
        Se ((dItemDatMoe <> itensOriginais[nPosItemSim].dItemDatMoe) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_DATMOE";
        Se ((nItemCotMoe <> itensOriginais[nPosItemSim].nItemCotMoe) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_COTMOE";
        Se ((aItemFecMoe <> itensOriginais[nPosItemSim].aItemFecMoe) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_FECMOE";
        Se ((aItemCodMoe <> itensOriginais[nPosItemSim].aItemCodMoe) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODMOE";
        Se ((nItemPerPif <> itensOriginais[nPosItemSim].nItemPerPif) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PERPIF";
        Se ((nItemPerCff <> itensOriginais[nPosItemSim].nItemPerCff) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PERCFF";
        Se ((nItemCodCnv <> itensOriginais[nPosItemSim].nItemCodCnv) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODCNV";
        Se ((aItemProMon <> itensOriginais[nPosItemSim].aItemProMon) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PROMON";
        Se ((aItemProEnt <> itensOriginais[nPosItemSim].aItemProEnt) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PROENT";
        Se ((nItemPerMgc <> itensOriginais[nPosItemSim].nItemPerMgc) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_PERMGC";
        Se ((aItemVarSer <> itensOriginais[nPosItemSim].aItemVarSer) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VARSER";
        Se ((aItemRetMat <> itensOriginais[nPosItemSim].aItemRetMat) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_RETMAT";
        Se ((aItemSenApr <> itensOriginais[nPosItemSim].aItemSenApr) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_SENAPR";
        Se ((nItemUsuApr <> itensOriginais[nPosItemSim].nItemUsuApr) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_USUAPR";
        Se ((dItemDatApr <> itensOriginais[nPosItemSim].dItemDatApr) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_DATAPR";
        Se ((nItemHorApr <> itensOriginais[nPosItemSim].nItemHorApr) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_HORAPR";
        Se ((nItemTipCur <> itensOriginais[nPosItemSim].nItemTipCur) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_TIPCUR";
        Se ((nItemSeqRem <> itensOriginais[nPosItemSim].nItemSeqRem) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_SEQREM";
        Se ((nItemNumRec <> itensOriginais[nPosItemSim].nItemNumRec) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_NUMREC";
        Se ((nItemSeqRei <> itensOriginais[nPosItemSim].nItemSeqRei) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_SEQREI";
        Se ((nItemIcmAor <> itensOriginais[nPosItemSim].nItemIcmAor) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_ICMAOR";
        Se ((nItemIcmVor <> itensOriginais[nPosItemSim].nItemIcmVor) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_ICMVOR";
        Se ((nItemIcmAde <> itensOriginais[nPosItemSim].nItemIcmAde) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_ICMADE";
        Se ((nItemIcmVde <> itensOriginais[nPosItemSim].nItemIcmVde) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_ICMVDE";
        Se ((nItemIcmBde <> itensOriginais[nPosItemSim].nItemIcmBde) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_ICMBDE";
        Se ((nItemIcmAfc <> itensOriginais[nPosItemSim].nItemIcmAfc) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_ICMAFC";
        Se ((nItemIcmVfc <> itensOriginais[nPosItemSim].nItemIcmVfc) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_ICMVFC";
        Se ((nItemVlrFre <> itensOriginais[nPosItemSim].nItemVlrFre) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLRFRE";
        Se ((nItemVlrSeg <> itensOriginais[nPosItemSim].nItemVlrSeg) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLRSEG";
        Se ((nItemVlrEmb <> itensOriginais[nPosItemSim].nItemVlrEmb) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLREMB";
        Se ((nItemVlrEnc <> itensOriginais[nPosItemSim].nItemVlrEnc) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLRENC";
        Se ((nItemVlrOut <> itensOriginais[nPosItemSim].nItemVlrOut) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLROUT";
        Se ((nItemVlrDar <> itensOriginais[nPosItemSim].nItemVlrDar) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLRDAR";
        Se ((nItemVlrFrd <> itensOriginais[nPosItemSim].nItemVlrFrd) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLRFRD";
        Se ((nItemVlrOud <> itensOriginais[nPosItemSim].nItemVlrOud) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_VLROUD";
        Se ((nItemFilOri <> itensOriginais[nPosItemSim].nItemFilOri) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_FILORI";
        Se ((aItemObsEnt <> itensOriginais[nPosItemSim].aItemObsEnt) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_OBSENT";
        Se ((nItemCodFin <> itensOriginais[nPosItemSim].nItemCodFin) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CODFIN";
        Se ((nItemSeqCvp <> itensOriginais[nPosItemSim].nItemSeqCvp) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_SEQCVP";
        Se ((aItemCmpKit <> itensOriginais[nPosItemSim].aItemCmpKit) e (aCampoItemAlterado = ""))
          aCampoItemAlterado = "USU_CMPKIT";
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
  Se ((nErro = 0) e (aCabTemPar = "S"))
  {
    nTemSimPar = origSimPar.Primeiro();
    curSimPar.AbrirCursor();
    Enquanto ((curSimPar.Achou) e (nTemSimPar = 1) e (nErro = 0))
    {
      Se ((curSimPar.USU_SEQPAR <> origSimPar.SeqPar) ou
          (curSimPar.USU_DIAPAR <> origSimPar.DiaPar) ou
          (curSimPar.USU_VCTPAR <> origSimPar.VctPar) ou
          (curSimPar.USU_PERPAR <> origSimPar.PerPar) ou
          (curSimPar.USU_VLRPAR <> origSimPar.VlrPar) ou
          (curSimPar.USU_CODFPG <> origSimPar.CodFpg) ou
          (curSimPar.USU_INDPAG <> origSimPar.IndPag))
        nErro = 1;
      nTemSimPar = origSimPar.Proximo();
      curSimPar.Proximo();
    }
    Se ((curSimPar.Achou) ou (nTemSimPar = 1) ou (nErro <> 0))
    {
      nErro = 1;
      aErro = "USU_T119PAR mudou durante a simulacao. Atualize a tela e simule novamente.";
    }
    curSimPar.FecharCursor();
    origSimPar.Limpar();
  }
  Se (nErro = 0)
  {
    nTemSimObs = origSimObs.Primeiro();
    curSimObs.AbrirCursor();
    Enquanto ((curSimObs.Achou) e (nTemSimObs = 1) e (nErro = 0))
    {
      Se ((curSimObs.USU_SEQOBS <> origSimObs.SeqObs) ou
          (curSimObs.USU_CODMOT <> origSimObs.CodMot) ou
          (curSimObs.USU_OBSPED <> origSimObs.ObsPed) ou
          (curSimObs.USU_SOLOBS <> origSimObs.SolObs) ou
          (curSimObs.USU_SITOBS <> origSimObs.SitObs) ou
          (curSimObs.USU_AREOBS <> origSimObs.AreObs) ou
          (curSimObs.USU_SEQIPD <> origSimObs.SeqIpd) ou
          (curSimObs.USU_SEQISP <> origSimObs.SeqIsp) ou
          (curSimObs.USU_TIPINF <> origSimObs.TipInf))
        nErro = 1;
      nTemSimObs = origSimObs.Proximo();
      curSimObs.Proximo();
    }
    Se ((curSimObs.Achou) ou (nTemSimObs = 1) ou (nErro <> 0))
    {
      nErro = 1;
      aErro = "USU_T119OBS mudou durante a simulacao. Atualize a tela e simule novamente.";
    }
    curSimObs.FecharCursor();
    origSimObs.Limpar();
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
        iCodStr = wsSim.retornoPedido.retornoItemProduto.codStr;
        LimpaEspacos(iCodStr);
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
        rItemTnsPro = wsSim.retornoPedido.retornoItemProduto.tnsPro;
        rItemPedCli = wsSim.retornoPedido.retornoItemProduto.pedCli;
        rItemSeqPcl = wsSim.retornoPedido.retornoItemProduto.seqPcl;
        rItemPedPrv = wsSim.retornoPedido.retornoItemProduto.pedPrv;
        rItemCodDer = wsSim.retornoPedido.retornoItemProduto.codDer;
        rItemCplIpd = wsSim.retornoPedido.retornoItemProduto.cplIpd;
        rItemCodDep = wsSim.retornoPedido.retornoItemProduto.codDep;
        rItemCodLot = wsSim.retornoPedido.retornoItemProduto.codLot;
        rItemResEst = wsSim.retornoPedido.retornoItemProduto.resEst;
        rItemQtdPed = wsSim.retornoPedido.retornoItemProduto.qtdPed;
        rItemQtdAen = wsSim.retornoPedido.retornoItemProduto.qtdAen;
        rItemQtdPoc = wsSim.retornoPedido.retornoItemProduto.qtdPoc;
        rItemQtdFat = wsSim.retornoPedido.retornoItemProduto.qtdFat;
        rItemQtdCan = wsSim.retornoPedido.retornoItemProduto.qtdCan;
        rItemQtdAbe = wsSim.retornoPedido.retornoItemProduto.qtdAbe;
        rItemQtdRae = wsSim.retornoPedido.retornoItemProduto.qtdRae;
        rItemQtdNlp = wsSim.retornoPedido.retornoItemProduto.qtdNlp;
        rItemQtdRes = wsSim.retornoPedido.retornoItemProduto.qtdRes;
        rItemUniMed = wsSim.retornoPedido.retornoItemProduto.uniMed;
        rItemDatMfp = wsSim.retornoPedido.retornoItemProduto.datMfp;
        rItemDatMoe = wsSim.retornoPedido.retornoItemProduto.datMoe;
        rItemCodTpr = wsSim.retornoPedido.retornoItemProduto.codTpr;
        rItemDatEnt = wsSim.retornoPedido.retornoItemProduto.datEnt;
        rItemDatAne = wsSim.retornoPedido.retornoItemProduto.datAne;
        rItemDatPoc = wsSim.retornoPedido.retornoItemProduto.datPoc;
        rItemCodPvp = wsSim.retornoPedido.retornoItemProduto.codPvp;
        rItemNumPrj = wsSim.retornoPedido.retornoItemProduto.numPrj;
        rItemCodFpj = wsSim.retornoPedido.retornoItemProduto.codFpj;
        rItemCtaFin = wsSim.retornoPedido.retornoItemProduto.ctaFin;
        rItemCtaRed = wsSim.retornoPedido.retornoItemProduto.ctaRed;
        rItemCodCcu = wsSim.retornoPedido.retornoItemProduto.codCcu;
        rItemSitIpd = wsSim.retornoPedido.retornoItemProduto.sitIpd;
        rItemCodMot = wsSim.retornoPedido.retornoItemProduto.codMot;
        rItemObsMot = wsSim.retornoPedido.retornoItemProduto.obsMot;
        rItemGerNec = wsSim.retornoPedido.retornoItemProduto.gerNec;
        rItemGerCga = wsSim.retornoPedido.retornoItemProduto.gerCga;
        rItemResMan = wsSim.retornoPedido.retornoItemProduto.resMan;
        rItemIndAed = wsSim.retornoPedido.retornoItemProduto.indAed;
        rItemNumCtr = wsSim.retornoPedido.retornoItemProduto.numCtr;
        rItemDatCpt = wsSim.retornoPedido.retornoItemProduto.datCpt;
        rItemUsuGer = wsSim.retornoPedido.retornoItemProduto.usuGer;
        rItemDatGer = wsSim.retornoPedido.retornoItemProduto.datGer;
        rItemHorGer = wsSim.retornoPedido.retornoItemProduto.horGer;
        rItemQtdPpf = wsSim.retornoPedido.retornoItemProduto.qtdPpf;
        rItemSeqCvp = wsSim.retornoPedido.retornoItemProduto.seqCvp;
        rItemCmpKit = wsSim.retornoPedido.retornoItemProduto.cmpKit;
        rItemFilOcp = wsSim.retornoPedido.retornoItemProduto.filOcp;
        rItemNumOcp = wsSim.retornoPedido.retornoItemProduto.numOcp;
        rItemSeqIpo = wsSim.retornoPedido.retornoItemProduto.seqIpo;
        rItemQtdVen = wsSim.retornoPedido.retornoItemProduto.qtdVen;
        rItemFilCtr = wsSim.retornoPedido.retornoItemProduto.filCtr;
        rItemCtrCvs = wsSim.retornoPedido.retornoItemProduto.ctrCvs;
        rItemCptCvs = wsSim.retornoPedido.retornoItemProduto.cptCvs;
        rItemSeqCvs = wsSim.retornoPedido.retornoItemProduto.seqCvs;
        rItemCodAvc = wsSim.retornoPedido.retornoItemProduto.codAvc;
        rItemCodFxa = wsSim.retornoPedido.retornoItemProduto.codFxa;
        rItemCodPgr = wsSim.retornoPedido.retornoItemProduto.codPgr;
        rItemIdxGrd = wsSim.retornoPedido.retornoItemProduto.idxGrd;
        rItemFilPrd = wsSim.retornoPedido.retornoItemProduto.filPrd;
        rItemFilNfc = wsSim.retornoPedido.retornoItemProduto.filNfc;
        rItemForNfc = wsSim.retornoPedido.retornoItemProduto.forNfc;
        rItemNumNfc = wsSim.retornoPedido.retornoItemProduto.numNfc;
        rItemSnfNfc = wsSim.retornoPedido.retornoItemProduto.snfNfc;
        rItemNctLcl = wsSim.retornoPedido.retornoItemProduto.nctLcl;
        rItemNreCli = wsSim.retornoPedido.retornoItemProduto.nreCli;
        rItemNosIcl = wsSim.retornoPedido.retornoItemProduto.nosIcl;
        rItemNosFcl = wsSim.retornoPedido.retornoItemProduto.nosFcl;
        rItemNocCl1 = wsSim.retornoPedido.retornoItemProduto.nocCl1;
        rItemNocCl2 = wsSim.retornoPedido.retornoItemProduto.nocCl2;
        rItemNocCl3 = wsSim.retornoPedido.retornoItemProduto.nocCl3;
        rItemCodAgc = wsSim.retornoPedido.retornoItemProduto.codAgc;
        rItemCtrCvp = wsSim.retornoPedido.retornoItemProduto.ctrCvp;
        rItemCptCvp = wsSim.retornoPedido.retornoItemProduto.cptCvp;
        rItemSeqCtr = wsSim.retornoPedido.retornoItemProduto.seqCtr;
        rItemIndApe = wsSim.retornoPedido.retornoItemProduto.indApe;
        rItemObsIpd = wsSim.retornoPedido.retornoItemProduto.obsIpd;
        rItemSeqIsp = wsSim.retornoPedido.retornoItemProduto.seqIsp;
        rItemEmpOcp = wsSim.retornoPedido.retornoItemProduto.empOcp;
        rItemAgrNec = wsSim.retornoPedido.retornoItemProduto.agrNec;
        rItemAgrPai = wsSim.retornoPedido.retornoItemProduto.agrPai;
        rItemOriRes = wsSim.retornoPedido.retornoItemProduto.oriRes;
        rItemFilRem = wsSim.retornoPedido.retornoItemProduto.filRem;
        rItemSnfRem = wsSim.retornoPedido.retornoItemProduto.snfRem;
        rItemNfvRem = wsSim.retornoPedido.retornoItemProduto.nfvRem;
        rItemIpvRem = wsSim.retornoPedido.retornoItemProduto.ipvRem;
        rItemCodCnv = wsSim.retornoPedido.retornoItemProduto.codCnv;
        rItemProMon = wsSim.retornoPedido.retornoItemProduto.proMon;
        rItemProEnt = wsSim.retornoPedido.retornoItemProduto.proEnt;
        rItemVarSer = wsSim.retornoPedido.retornoItemProduto.varSer;
        rItemRetMat = wsSim.retornoPedido.retornoItemProduto.retMat;
        rItemSenApr = wsSim.retornoPedido.retornoItemProduto.senApr;
        rItemUsuApr = wsSim.retornoPedido.retornoItemProduto.usuApr;
        rItemDatApr = wsSim.retornoPedido.retornoItemProduto.datApr;
        rItemHorApr = wsSim.retornoPedido.retornoItemProduto.horApr;
        rItemTipCur = wsSim.retornoPedido.retornoItemProduto.tipCur;
        rItemCodBar = wsSim.retornoPedido.retornoItemProduto.codBar;
        rItemIndBrd = wsSim.retornoPedido.retornoItemProduto.indBrd;
        rItemDscPrm = wsSim.retornoPedido.retornoItemProduto.dscPrm;
        rItemFilNco = wsSim.retornoPedido.retornoItemProduto.filNco;
        rItemSnfNco = wsSim.retornoPedido.retornoItemProduto.snfNco;
        rItemNumNco = wsSim.retornoPedido.retornoItemProduto.numNco;
        rItemSeqNco = wsSim.retornoPedido.retornoItemProduto.seqNco;
        rItemMotDes = wsSim.retornoPedido.retornoItemProduto.motDes;
        rItemSeqRem = wsSim.retornoPedido.retornoItemProduto.seqRem;
        rItemNumRec = wsSim.retornoPedido.retornoItemProduto.numRec;
        rItemSeqRei = wsSim.retornoPedido.retornoItemProduto.seqRei;
        rItemSeqHas = wsSim.retornoPedido.retornoItemProduto.seqHas;
        rItemDatAlt = wsSim.retornoPedido.retornoItemProduto.datAlt;
        rItemHorAlt = wsSim.retornoPedido.retornoItemProduto.horAlt;
        rItemUsuAlt = wsSim.retornoPedido.retornoItemProduto.usuAlt;
        rItemIteCan = wsSim.retornoPedido.retornoItemProduto.iteCan;
        rItemFilOri = wsSim.retornoPedido.retornoItemProduto.filOri;
        rItemObsEnt = wsSim.retornoPedido.retornoItemProduto.obsEnt;
        rItemForEnt = wsSim.retornoPedido.retornoItemProduto.forEnt;
        rItemNumInt = wsSim.retornoPedido.retornoItemProduto.numInt;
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
          USU_CODSTR = CASE WHEN TRIM(USU_CODSTR) IS NULL AND TRIM(:iCodStr) IS NOT NULL \
            THEN :iCodStr ELSE USU_CODSTR END, \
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
    /* Sugestoes somente para campos sem valor local. */
    Se (nErro = 0)
      ExecSQLEx("UPDATE USU_T119OCI SET \
        USU_TNSPRO = CASE WHEN TRIM(USU_TNSPRO) IS NULL AND TRIM(:rItemTnsPro) IS NOT NULL THEN :rItemTnsPro ELSE USU_TNSPRO END, \
        USU_PEDCLI = CASE WHEN TRIM(USU_PEDCLI) IS NULL AND TRIM(:rItemPedCli) IS NOT NULL THEN :rItemPedCli ELSE USU_PEDCLI END, \
        USU_SEQPCL = CASE WHEN TRIM(USU_SEQPCL) IS NULL AND TRIM(:rItemSeqPcl) IS NOT NULL THEN :rItemSeqPcl ELSE USU_SEQPCL END, \
        USU_CODDER = CASE WHEN :nPedOrc = 0 AND TRIM(USU_CODDER) IS NULL AND TRIM(:rItemCodDer) IS NOT NULL THEN :rItemCodDer ELSE USU_CODDER END, \
        USU_CPLIPC = CASE WHEN TRIM(USU_CPLIPC) IS NULL AND TRIM(:rItemCplIpd) IS NOT NULL THEN :rItemCplIpd ELSE USU_CPLIPC END, \
        USU_CODDEP = CASE WHEN TRIM(USU_CODDEP) IS NULL AND TRIM(:rItemCodDep) IS NOT NULL THEN :rItemCodDep ELSE USU_CODDEP END, \
        USU_CODLOT = CASE WHEN TRIM(USU_CODLOT) IS NULL AND TRIM(:rItemCodLot) IS NOT NULL THEN :rItemCodLot ELSE USU_CODLOT END, \
        USU_RESEST = CASE WHEN TRIM(USU_RESEST) IS NULL AND TRIM(:rItemResEst) IS NOT NULL THEN :rItemResEst ELSE USU_RESEST END, \
        USU_UNIMED = CASE WHEN TRIM(USU_UNIMED) IS NULL AND TRIM(:rItemUniMed) IS NOT NULL THEN :rItemUniMed ELSE USU_UNIMED END, \
        USU_DATMFP = CASE WHEN (USU_DATMFP IS NULL OR USU_DATMFP <= :dBaseSim) AND :rItemDatMfp > :dBaseSim THEN :rItemDatMfp ELSE USU_DATMFP END, \
        USU_DATMOE = CASE WHEN (USU_DATMOE IS NULL OR USU_DATMOE <= :dBaseSim) AND :rItemDatMoe > :dBaseSim THEN :rItemDatMoe ELSE USU_DATMOE END, \
        USU_CODTPR = CASE WHEN TRIM(USU_CODTPR) IS NULL AND TRIM(:rItemCodTpr) IS NOT NULL THEN :rItemCodTpr ELSE USU_CODTPR END, \
        USU_DATENT = CASE WHEN (USU_DATENT IS NULL OR USU_DATENT <= :dBaseSim) AND :rItemDatEnt > :dBaseSim THEN :rItemDatEnt ELSE USU_DATENT END, \
        USU_DATANE = CASE WHEN (USU_DATANE IS NULL OR USU_DATANE <= :dBaseSim) AND :rItemDatAne > :dBaseSim THEN :rItemDatAne ELSE USU_DATANE END, \
        USU_DATPOC = CASE WHEN (USU_DATPOC IS NULL OR USU_DATPOC <= :dBaseSim) AND :rItemDatPoc > :dBaseSim THEN :rItemDatPoc ELSE USU_DATPOC END, \
        USU_CODPVP = CASE WHEN TRIM(USU_CODPVP) IS NULL AND TRIM(:rItemCodPvp) IS NOT NULL THEN :rItemCodPvp ELSE USU_CODPVP END, \
        USU_NUMPRJ = CASE WHEN COALESCE(USU_NUMPRJ, 0) = 0 AND :rItemNumPrj <> 0 THEN :rItemNumPrj ELSE USU_NUMPRJ END, \
        USU_CODFPJ = CASE WHEN COALESCE(USU_CODFPJ, 0) = 0 AND :rItemCodFpj <> 0 THEN :rItemCodFpj ELSE USU_CODFPJ END, \
        USU_CTAFIN = CASE WHEN COALESCE(USU_CTAFIN, 0) = 0 AND :rItemCtaFin <> 0 THEN :rItemCtaFin ELSE USU_CTAFIN END, \
        USU_CTARED = CASE WHEN COALESCE(USU_CTARED, 0) = 0 AND :rItemCtaRed <> 0 THEN :rItemCtaRed ELSE USU_CTARED END, \
        USU_CODCCU = CASE WHEN TRIM(USU_CODCCU) IS NULL AND TRIM(:rItemCodCcu) IS NOT NULL THEN :rItemCodCcu ELSE USU_CODCCU END, \
        USU_CODMOT = CASE WHEN COALESCE(USU_CODMOT, 0) = 0 AND :rItemCodMot <> 0 THEN :rItemCodMot ELSE USU_CODMOT END, \
        USU_OBSMOT = CASE WHEN TRIM(USU_OBSMOT) IS NULL AND TRIM(:rItemObsMot) IS NOT NULL THEN :rItemObsMot ELSE USU_OBSMOT END, \
        USU_GERNEC = CASE WHEN COALESCE(USU_GERNEC, 0) = 0 AND :rItemGerNec <> 0 THEN :rItemGerNec ELSE USU_GERNEC END \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQIPD = :nSeqIpd", nErro, aErro);
    Se (nErro = 0)
      ExecSQLEx("UPDATE USU_T119OCI SET \
        USU_GERCGA = CASE WHEN TRIM(USU_GERCGA) IS NULL AND TRIM(:rItemGerCga) IS NOT NULL THEN :rItemGerCga ELSE USU_GERCGA END, \
        USU_RESMAN = CASE WHEN TRIM(USU_RESMAN) IS NULL AND TRIM(:rItemResMan) IS NOT NULL THEN :rItemResMan ELSE USU_RESMAN END, \
        USU_INDAED = CASE WHEN TRIM(USU_INDAED) IS NULL AND TRIM(:rItemIndAed) IS NOT NULL THEN :rItemIndAed ELSE USU_INDAED END, \
        USU_DATCPT = CASE WHEN (USU_DATCPT IS NULL OR USU_DATCPT <= :dBaseSim) AND :rItemDatCpt > :dBaseSim THEN :rItemDatCpt ELSE USU_DATCPT END, \
        USU_CMPKIT = CASE WHEN TRIM(USU_CMPKIT) IS NULL AND TRIM(:rItemCmpKit) IS NOT NULL THEN :rItemCmpKit ELSE USU_CMPKIT END, \
        USU_CODAVC = CASE WHEN COALESCE(USU_CODAVC, 0) = 0 AND :rItemCodAvc <> 0 THEN :rItemCodAvc ELSE USU_CODAVC END, \
        USU_CODFXA = CASE WHEN TRIM(USU_CODFXA) IS NULL AND TRIM(:rItemCodFxa) IS NOT NULL THEN :rItemCodFxa ELSE USU_CODFXA END, \
        USU_CODPGR = CASE WHEN TRIM(USU_CODPGR) IS NULL AND TRIM(:rItemCodPgr) IS NOT NULL THEN :rItemCodPgr ELSE USU_CODPGR END, \
        USU_IDXGRD = CASE WHEN COALESCE(USU_IDXGRD, 0) = 0 AND :rItemIdxGrd <> 0 THEN :rItemIdxGrd ELSE USU_IDXGRD END, \
        USU_FILPRD = CASE WHEN COALESCE(USU_FILPRD, 0) = 0 AND :rItemFilPrd <> 0 THEN :rItemFilPrd ELSE USU_FILPRD END, \
        USU_NCTLCL = CASE WHEN TRIM(USU_NCTLCL) IS NULL AND TRIM(:rItemNctLcl) IS NOT NULL THEN :rItemNctLcl ELSE USU_NCTLCL END, \
        USU_NRECLI = CASE WHEN TRIM(USU_NRECLI) IS NULL AND TRIM(:rItemNreCli) IS NOT NULL THEN :rItemNreCli ELSE USU_NRECLI END, \
        USU_NOSICL = CASE WHEN COALESCE(USU_NOSICL, 0) = 0 AND :rItemNosIcl <> 0 THEN :rItemNosIcl ELSE USU_NOSICL END, \
        USU_NOSFCL = CASE WHEN COALESCE(USU_NOSFCL, 0) = 0 AND :rItemNosFcl <> 0 THEN :rItemNosFcl ELSE USU_NOSFCL END, \
        USU_NOCCL1 = CASE WHEN TRIM(USU_NOCCL1) IS NULL AND TRIM(:rItemNocCl1) IS NOT NULL THEN :rItemNocCl1 ELSE USU_NOCCL1 END, \
        USU_NOCCL2 = CASE WHEN TRIM(USU_NOCCL2) IS NULL AND TRIM(:rItemNocCl2) IS NOT NULL THEN :rItemNocCl2 ELSE USU_NOCCL2 END, \
        USU_NOCCL3 = CASE WHEN TRIM(USU_NOCCL3) IS NULL AND TRIM(:rItemNocCl3) IS NOT NULL THEN :rItemNocCl3 ELSE USU_NOCCL3 END, \
        USU_CODAGC = CASE WHEN TRIM(USU_CODAGC) IS NULL AND TRIM(:rItemCodAgc) IS NOT NULL THEN :rItemCodAgc ELSE USU_CODAGC END, \
        USU_INDAPE = CASE WHEN COALESCE(USU_INDAPE, 0) = 0 AND :rItemIndApe <> 0 THEN :rItemIndApe ELSE USU_INDAPE END, \
        USU_OBSIPD = CASE WHEN TRIM(USU_OBSIPD) IS NULL AND TRIM(:rItemObsIpd) IS NOT NULL THEN :rItemObsIpd ELSE USU_OBSIPD END, \
        USU_AGRNEC = CASE WHEN TRIM(USU_AGRNEC) IS NULL AND TRIM(:rItemAgrNec) IS NOT NULL THEN :rItemAgrNec ELSE USU_AGRNEC END, \
        USU_AGRPAI = CASE WHEN TRIM(USU_AGRPAI) IS NULL AND TRIM(:rItemAgrPai) IS NOT NULL THEN :rItemAgrPai ELSE USU_AGRPAI END, \
        USU_ORIRES = CASE WHEN TRIM(USU_ORIRES) IS NULL AND TRIM(:rItemOriRes) IS NOT NULL THEN :rItemOriRes ELSE USU_ORIRES END, \
        USU_CODCNV = CASE WHEN COALESCE(USU_CODCNV, 0) = 0 AND :rItemCodCnv <> 0 THEN :rItemCodCnv ELSE USU_CODCNV END \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc AND USU_SEQIPD = :nSeqIpd", nErro, aErro);
    Se (nErro = 0)
      ExecSQLEx("UPDATE USU_T119OCI SET \
        USU_PROMON = CASE WHEN TRIM(USU_PROMON) IS NULL AND TRIM(:rItemProMon) IS NOT NULL THEN :rItemProMon ELSE USU_PROMON END, \
        USU_PROENT = CASE WHEN TRIM(USU_PROENT) IS NULL AND TRIM(:rItemProEnt) IS NOT NULL THEN :rItemProEnt ELSE USU_PROENT END, \
        USU_VARSER = CASE WHEN TRIM(USU_VARSER) IS NULL AND TRIM(:rItemVarSer) IS NOT NULL THEN :rItemVarSer ELSE USU_VARSER END, \
        USU_RETMAT = CASE WHEN TRIM(USU_RETMAT) IS NULL AND TRIM(:rItemRetMat) IS NOT NULL THEN :rItemRetMat ELSE USU_RETMAT END, \
        USU_TIPCUR = CASE WHEN COALESCE(USU_TIPCUR, 0) = 0 AND :rItemTipCur <> 0 THEN :rItemTipCur ELSE USU_TIPCUR END, \
        USU_CODBAR = CASE WHEN TRIM(USU_CODBAR) IS NULL AND TRIM(:rItemCodBar) IS NOT NULL THEN :rItemCodBar ELSE USU_CODBAR END, \
        USU_INDBRD = CASE WHEN TRIM(USU_INDBRD) IS NULL AND TRIM(:rItemIndBrd) IS NOT NULL THEN :rItemIndBrd ELSE USU_INDBRD END, \
        USU_DSCPRM = CASE WHEN TRIM(USU_DSCPRM) IS NULL AND TRIM(:rItemDscPrm) IS NOT NULL THEN :rItemDscPrm ELSE USU_DSCPRM END, \
        USU_MOTDES = CASE WHEN COALESCE(USU_MOTDES, 0) = 0 AND :rItemMotDes <> 0 THEN :rItemMotDes ELSE USU_MOTDES END, \
        USU_OBSENT = CASE WHEN TRIM(USU_OBSENT) IS NULL AND TRIM(:rItemObsEnt) IS NOT NULL THEN :rItemObsEnt ELSE USU_OBSENT END, \
        USU_FORENT = CASE WHEN TRIM(USU_FORENT) IS NULL AND TRIM(:rItemForEnt) IS NOT NULL THEN :rItemForEnt ELSE USU_FORENT END \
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
    rCabNumPed = wsSim.retornoPedido.numPed;
    rCabTipPed = wsSim.retornoPedido.tipPed;
    rCabPrcPed = wsSim.retornoPedido.prcPed;
    rCabTnsPro = wsSim.retornoPedido.tnsPro;
    rCabDatEmi = wsSim.retornoPedido.datEmi;
    rCabHorEmi = wsSim.retornoPedido.horEmi;
    rCabDatPrv = wsSim.retornoPedido.datPrv;
    rCabHorPrv = wsSim.retornoPedido.horPrv;
    rCabObsPed = wsSim.retornoPedido.obsPed;
    rCabCodCli = wsSim.retornoPedido.codCli;
    rCabCatCli = wsSim.retornoPedido.catCli;
    rCabIndAgr = wsSim.retornoPedido.indAgr;
    rCabSeqEnt = wsSim.retornoPedido.seqEnt;
    rCabSeqCob = wsSim.retornoPedido.seqCob;
    rCabSeqCto = wsSim.retornoPedido.seqCto;
    rCabPedCli = wsSim.retornoPedido.pedCli;
    rCabCodRoe = wsSim.retornoPedido.codRoe;
    rCabSeqRoe = wsSim.retornoPedido.seqRoe;
    rCabCodRep = wsSim.retornoPedido.codRep;
    rCabCodMoe = wsSim.retornoPedido.codMoe;
    rCabDatMfp = wsSim.retornoPedido.datMfp;
    rCabDatMoe = wsSim.retornoPedido.datMoe;
    rCabCodFcr = wsSim.retornoPedido.codFcr;
    rCabDatFcr = wsSim.retornoPedido.datFcr;
    rCabCodCpg = wsSim.retornoPedido.codCpg;
    rCabPgtAnt = wsSim.retornoPedido.pgtAnt;
    rCabCodFpg = wsSim.retornoPedido.codFpg;
    rCabQtdAbe = wsSim.retornoPedido.qtdAbe;
    rCabQtdAen = wsSim.retornoPedido.qtdAen;
    rCabCodTra = wsSim.retornoPedido.codTra;
    rCabCodRed = wsSim.retornoPedido.codRed;
    rCabCodVia = wsSim.retornoPedido.codVia;
    rCabPlaVei = wsSim.retornoPedido.plaVei;
    rCabQtdFre = wsSim.retornoPedido.qtdFre;
    rCabForFre = wsSim.retornoPedido.forFre;
    rCabCifFob = wsSim.retornoPedido.cifFob;
    rCabTemPar = wsSim.retornoPedido.temPar;
    rCabCodPor = wsSim.retornoPedido.codPor;
    rCabCodCrt = wsSim.retornoPedido.codCrt;
    rCabSitPed = wsSim.retornoPedido.sitPed;
    rCabCodMot = wsSim.retornoPedido.codMot;
    rCabObsMot = wsSim.retornoPedido.obsMot;
    rCabPedBlo = wsSim.retornoPedido.pedBlo;
    rCabUsuBlo = wsSim.retornoPedido.usuBlo;
    rCabDatBlo = wsSim.retornoPedido.datBlo;
    rCabHorBlo = wsSim.retornoPedido.horBlo;
    rCabIndSig = wsSim.retornoPedido.indSig;
    rCabVerCal = wsSim.retornoPedido.verCal;
    rCabHorIni = wsSim.retornoPedido.horIni;
    rCabHorFim = wsSim.retornoPedido.horFim;
    rCabUsuGer = wsSim.retornoPedido.usuGer;
    rCabDatGer = wsSim.retornoPedido.datGer;
    rCabHorGer = wsSim.retornoPedido.horGer;
    rCabCodSac = wsSim.retornoPedido.codSac;
    rCabDocIdeSac = wsSim.retornoPedido.docIdeSac;
    rCabCodOpe = wsSim.retornoPedido.codOpe;
    rCabCodVen = wsSim.retornoPedido.codVen;
    rCabPedPal = wsSim.retornoPedido.pedPal;
    rCabAcePar = wsSim.retornoPedido.acePar;
    rCabUsuFec = wsSim.retornoPedido.usuFec;
    rCabDatFec = wsSim.retornoPedido.datFec;
    rCabHorFec = wsSim.retornoPedido.horFec;
    rCabCliRel = wsSim.retornoPedido.cliRel;
    rCabCodSro = wsSim.retornoPedido.codSro;
    rCabFilFat = wsSim.retornoPedido.filFat;
    rCabCodCdi = wsSim.retornoPedido.codCdi;
    rCabCodLip = wsSim.retornoPedido.codLip;
    rCabCepFre = wsSim.retornoPedido.cepFre;
    rCabAnaEmb = wsSim.retornoPedido.anaEmb;
    rCabNumEmp = wsSim.retornoPedido.numEmp;
    rCabQtdAne = wsSim.retornoPedido.qtdAne;
    rCabDatAge = wsSim.retornoPedido.datAge;
    rCabFilNco = wsSim.retornoPedido.filNco;
    rCabSnfNco = wsSim.retornoPedido.snfNco;
    rCabNumNco = wsSim.retornoPedido.numNco;
    rCabExpWms = wsSim.retornoPedido.expWms;
    rCabCodApc = wsSim.retornoPedido.codApc;
    rCabSomFre = wsSim.retornoPedido.somFre;
    rCabRotAnx = wsSim.retornoPedido.rotAnx;
    rCabNumAnx = wsSim.retornoPedido.numAnx;
    rCabNumNsu = wsSim.retornoPedido.numNsu;
    rCabDatNsu = wsSim.retornoPedido.datNsu;
    rCabHorNsu = wsSim.retornoPedido.horNsu;
    rCabIndExp = wsSim.retornoPedido.indExp;
    rCabFatPed = wsSim.retornoPedido.fatPed;
    rCabNumCes = wsSim.retornoPedido.numCes;
    rCabVenCal = wsSim.retornoPedido.venCal;
    rCabDesDef = wsSim.retornoPedido.desDef;
    rCabAnoVei = wsSim.retornoPedido.anoVei;
    rCabNumRen = wsSim.retornoPedido.numRen;
    rCabDesMod = wsSim.retornoPedido.desMod;
    rCabTipDav = wsSim.retornoPedido.tipDav;
    rCabTemAva = wsSim.retornoPedido.temAva;
    rCabCodTab = wsSim.retornoPedido.codTab;
    rCabSenApr = wsSim.retornoPedido.senApr;
    rCabUsuApr = wsSim.retornoPedido.usuApr;
    rCabDatApr = wsSim.retornoPedido.datApr;
    rCabHorApr = wsSim.retornoPedido.horApr;
    rCabSitPac = wsSim.retornoPedido.sitPac;
    rCabUsuPac = wsSim.retornoPedido.usuPac;
    rCabQtdPac = wsSim.retornoPedido.qtdPac;
    rCabCodSaf = wsSim.retornoPedido.codSaf;
    rCabDatPre = wsSim.retornoPedido.datPre;
    rCabIndPre = wsSim.retornoPedido.indPre;
    rCabCurMil = wsSim.retornoPedido.curMil;
    rCabSitMes = wsSim.retornoPedido.sitMes;
    rCabMotWms = wsSim.retornoPedido.motWms;
    rCabTipEnt = wsSim.retornoPedido.tipEnt;
    rCabForEnt = wsSim.retornoPedido.forEnt;
    rCabSeqHas = wsSim.retornoPedido.seqHas;
    rCabEqfImp = wsSim.retornoPedido.eqfImp;
    rCabCooImp = wsSim.retornoPedido.cooImp;
    rCabCroEcf = wsSim.retornoPedido.croEcf;
    rCabNumInt = wsSim.retornoPedido.numInt;
    rCabIdeEvt = wsSim.retornoPedido.ideEvt;
    rCabIndItm = wsSim.retornoPedido.indItm;
    rCabCodItm = wsSim.retornoPedido.codItm;
    rCabCgcItm = wsSim.retornoPedido.cgcItm;
    rCabDocIdeItm = wsSim.retornoPedido.docIdeItm;
    rCabCadItm = wsSim.retornoPedido.cadItm;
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
      USU_VLRFIN = :cVlrFin, USU_VLRADT = :cVlrAdt, \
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
    /* Sugestoes somente para campos sem valor local. */
    Se (nErro = 0)
      ExecSQLEx("UPDATE USU_T119OCT SET \
        USU_TIPPED = CASE WHEN COALESCE(USU_TIPPED, 0) = 0 AND :rCabTipPed <> 0 THEN :rCabTipPed ELSE USU_TIPPED END, \
        USU_PRCPED = CASE WHEN COALESCE(USU_PRCPED, 0) = 0 AND :rCabPrcPed <> 0 THEN :rCabPrcPed ELSE USU_PRCPED END, \
        USU_TNSPRO = CASE WHEN TRIM(USU_TNSPRO) IS NULL AND TRIM(:rCabTnsPro) IS NOT NULL THEN :rCabTnsPro ELSE USU_TNSPRO END, \
        USU_DATEMI = CASE WHEN (USU_DATEMI IS NULL OR USU_DATEMI <= :dBaseSim) AND :rCabDatEmi > :dBaseSim THEN :rCabDatEmi ELSE USU_DATEMI END, \
        USU_HOREMI = CASE WHEN COALESCE(USU_HOREMI, 0) = 0 AND :rCabHorEmi <> 0 THEN :rCabHorEmi ELSE USU_HOREMI END, \
        USU_DATPRV = CASE WHEN (USU_DATPRV IS NULL OR USU_DATPRV <= :dBaseSim) AND :rCabDatPrv > :dBaseSim THEN :rCabDatPrv ELSE USU_DATPRV END, \
        USU_HORPRV = CASE WHEN COALESCE(USU_HORPRV, 0) = 0 AND :rCabHorPrv <> 0 THEN :rCabHorPrv ELSE USU_HORPRV END, \
        USU_OBSORC = CASE WHEN TRIM(USU_OBSORC) IS NULL AND TRIM(:rCabObsPed) IS NOT NULL THEN :rCabObsPed ELSE USU_OBSORC END, \
        USU_CATCLI = CASE WHEN COALESCE(USU_CATCLI, 0) = 0 AND :rCabCatCli <> 0 THEN :rCabCatCli ELSE USU_CATCLI END, \
        USU_INDAGR = CASE WHEN TRIM(USU_INDAGR) IS NULL AND TRIM(:rCabIndAgr) IS NOT NULL THEN :rCabIndAgr ELSE USU_INDAGR END, \
        USU_SEQENT = CASE WHEN COALESCE(USU_SEQENT, 0) = 0 AND :rCabSeqEnt <> 0 THEN :rCabSeqEnt ELSE USU_SEQENT END, \
        USU_SEQCOB = CASE WHEN COALESCE(USU_SEQCOB, 0) = 0 AND :rCabSeqCob <> 0 THEN :rCabSeqCob ELSE USU_SEQCOB END, \
        USU_SEQCTO = CASE WHEN COALESCE(USU_SEQCTO, 0) = 0 AND :rCabSeqCto <> 0 THEN :rCabSeqCto ELSE USU_SEQCTO END, \
        USU_PEDCLI = CASE WHEN TRIM(USU_PEDCLI) IS NULL AND TRIM(:rCabPedCli) IS NOT NULL THEN :rCabPedCli ELSE USU_PEDCLI END, \
        USU_CODROE = CASE WHEN TRIM(USU_CODROE) IS NULL AND TRIM(:rCabCodRoe) IS NOT NULL THEN :rCabCodRoe ELSE USU_CODROE END, \
        USU_SEQROE = CASE WHEN COALESCE(USU_SEQROE, 0) = 0 AND :rCabSeqRoe <> 0 THEN :rCabSeqRoe ELSE USU_SEQROE END, \
        USU_CODREP = CASE WHEN COALESCE(USU_CODREP, 0) = 0 AND :rCabCodRep <> 0 THEN :rCabCodRep ELSE USU_CODREP END, \
        USU_CODMOE = CASE WHEN TRIM(USU_CODMOE) IS NULL AND TRIM(:rCabCodMoe) IS NOT NULL THEN :rCabCodMoe ELSE USU_CODMOE END, \
        USU_DATMFP = CASE WHEN (USU_DATMFP IS NULL OR USU_DATMFP <= :dBaseSim) AND :rCabDatMfp > :dBaseSim THEN :rCabDatMfp ELSE USU_DATMFP END, \
        USU_DATMOE = CASE WHEN (USU_DATMOE IS NULL OR USU_DATMOE <= :dBaseSim) AND :rCabDatMoe > :dBaseSim THEN :rCabDatMoe ELSE USU_DATMOE END, \
        USU_CODFCR = CASE WHEN TRIM(USU_CODFCR) IS NULL AND TRIM(:rCabCodFcr) IS NOT NULL THEN :rCabCodFcr ELSE USU_CODFCR END, \
        USU_DATFCR = CASE WHEN (USU_DATFCR IS NULL OR USU_DATFCR <= :dBaseSim) AND :rCabDatFcr > :dBaseSim THEN :rCabDatFcr ELSE USU_DATFCR END, \
        USU_CODCPG = CASE WHEN TRIM(USU_CODCPG) IS NULL AND TRIM(:rCabCodCpg) IS NOT NULL THEN :rCabCodCpg ELSE USU_CODCPG END, \
        USU_PGTANT = CASE WHEN TRIM(USU_PGTANT) IS NULL AND TRIM(:rCabPgtAnt) IS NOT NULL THEN :rCabPgtAnt ELSE USU_PGTANT END \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
    Se (nErro = 0)
      ExecSQLEx("UPDATE USU_T119OCT SET \
        USU_CODFPG = CASE WHEN COALESCE(USU_CODFPG, 0) = 0 AND :rCabCodFpg <> 0 THEN :rCabCodFpg ELSE USU_CODFPG END, \
        USU_CODTRA = CASE WHEN COALESCE(USU_CODTRA, 0) = 0 AND :rCabCodTra <> 0 THEN :rCabCodTra ELSE USU_CODTRA END, \
        USU_CODRED = CASE WHEN COALESCE(USU_CODRED, 0) = 0 AND :rCabCodRed <> 0 THEN :rCabCodRed ELSE USU_CODRED END, \
        USU_CODVIA = CASE WHEN TRIM(USU_CODVIA) IS NULL AND TRIM(:rCabCodVia) IS NOT NULL THEN :rCabCodVia ELSE USU_CODVIA END, \
        USU_PLAVEI = CASE WHEN TRIM(USU_PLAVEI) IS NULL AND TRIM(:rCabPlaVei) IS NOT NULL THEN :rCabPlaVei ELSE USU_PLAVEI END, \
        USU_QTDFRE = CASE WHEN COALESCE(USU_QTDFRE, 0) = 0 AND :rCabQtdFre <> 0 THEN :rCabQtdFre ELSE USU_QTDFRE END, \
        USU_FORFRE = CASE WHEN COALESCE(USU_FORFRE, 0) = 0 AND :rCabForFre <> 0 THEN :rCabForFre ELSE USU_FORFRE END, \
        USU_CIFFOB = CASE WHEN TRIM(USU_CIFFOB) IS NULL AND TRIM(:rCabCifFob) IS NOT NULL THEN :rCabCifFob ELSE USU_CIFFOB END, \
        USU_CODPOR = CASE WHEN TRIM(USU_CODPOR) IS NULL AND TRIM(:rCabCodPor) IS NOT NULL THEN :rCabCodPor ELSE USU_CODPOR END, \
        USU_CODCRT = CASE WHEN TRIM(USU_CODCRT) IS NULL AND TRIM(:rCabCodCrt) IS NOT NULL THEN :rCabCodCrt ELSE USU_CODCRT END, \
        USU_CODMOT = CASE WHEN COALESCE(USU_CODMOT, 0) = 0 AND :rCabCodMot <> 0 THEN :rCabCodMot ELSE USU_CODMOT END, \
        USU_OBSMOT = CASE WHEN TRIM(USU_OBSMOT) IS NULL AND TRIM(:rCabObsMot) IS NOT NULL THEN :rCabObsMot ELSE USU_OBSMOT END, \
        USU_INDSIG = CASE WHEN TRIM(USU_INDSIG) IS NULL AND TRIM(:rCabIndSig) IS NOT NULL THEN :rCabIndSig ELSE USU_INDSIG END, \
        USU_CODSAC = CASE WHEN COALESCE(USU_CODSAC, 0) = 0 AND :rCabCodSac <> 0 THEN :rCabCodSac ELSE USU_CODSAC END, \
        USU_DOCIDESAC = CASE WHEN TRIM(USU_DOCIDESAC) IS NULL AND TRIM(:rCabDocIdeSac) IS NOT NULL THEN :rCabDocIdeSac ELSE USU_DOCIDESAC END, \
        USU_CODOPE = CASE WHEN COALESCE(USU_CODOPE, 0) = 0 AND :rCabCodOpe <> 0 THEN :rCabCodOpe ELSE USU_CODOPE END, \
        USU_CODVEN = CASE WHEN COALESCE(USU_CODVEN, 0) = 0 AND :rCabCodVen <> 0 THEN :rCabCodVen ELSE USU_CODVEN END, \
        USU_PEDPAL = CASE WHEN COALESCE(USU_PEDPAL, 0) = 0 AND :rCabPedPal <> 0 THEN :rCabPedPal ELSE USU_PEDPAL END, \
        USU_ACEPAR = CASE WHEN TRIM(USU_ACEPAR) IS NULL AND TRIM(:rCabAcePar) IS NOT NULL THEN :rCabAcePar ELSE USU_ACEPAR END, \
        USU_CLIREL = CASE WHEN COALESCE(USU_CLIREL, 0) = 0 AND :rCabCliRel <> 0 THEN :rCabCliRel ELSE USU_CLIREL END, \
        USU_CODSRO = CASE WHEN TRIM(USU_CODSRO) IS NULL AND TRIM(:rCabCodSro) IS NOT NULL THEN :rCabCodSro ELSE USU_CODSRO END, \
        USU_FILFAT = CASE WHEN COALESCE(USU_FILFAT, 0) = 0 AND :rCabFilFat <> 0 THEN :rCabFilFat ELSE USU_FILFAT END, \
        USU_CODCDI = CASE WHEN COALESCE(USU_CODCDI, 0) = 0 AND :rCabCodCdi <> 0 THEN :rCabCodCdi ELSE USU_CODCDI END, \
        USU_CODLIP = CASE WHEN TRIM(USU_CODLIP) IS NULL AND TRIM(:rCabCodLip) IS NOT NULL THEN :rCabCodLip ELSE USU_CODLIP END \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
    Se (nErro = 0)
      ExecSQLEx("UPDATE USU_T119OCT SET \
        USU_CEPFRE = CASE WHEN COALESCE(USU_CEPFRE, 0) = 0 AND :rCabCepFre <> 0 THEN :rCabCepFre ELSE USU_CEPFRE END, \
        USU_ANAEMB = CASE WHEN TRIM(USU_ANAEMB) IS NULL AND TRIM(:rCabAnaEmb) IS NOT NULL THEN :rCabAnaEmb ELSE USU_ANAEMB END, \
        USU_NUMEMP = CASE WHEN TRIM(USU_NUMEMP) IS NULL AND TRIM(:rCabNumEmp) IS NOT NULL THEN :rCabNumEmp ELSE USU_NUMEMP END, \
        USU_DATAGE = CASE WHEN (USU_DATAGE IS NULL OR USU_DATAGE <= :dBaseSim) AND :rCabDatAge > :dBaseSim THEN :rCabDatAge ELSE USU_DATAGE END, \
        USU_SOMFRE = CASE WHEN TRIM(USU_SOMFRE) IS NULL AND TRIM(:rCabSomFre) IS NOT NULL THEN :rCabSomFre ELSE USU_SOMFRE END, \
        USU_FATPED = CASE WHEN COALESCE(USU_FATPED, 0) = 0 AND :rCabFatPed <> 0 THEN :rCabFatPed ELSE USU_FATPED END, \
        USU_VENCAL = CASE WHEN TRIM(USU_VENCAL) IS NULL AND TRIM(:rCabVenCal) IS NOT NULL THEN :rCabVenCal ELSE USU_VENCAL END, \
        USU_DESDEF = CASE WHEN TRIM(USU_DESDEF) IS NULL AND TRIM(:rCabDesDef) IS NOT NULL THEN :rCabDesDef ELSE USU_DESDEF END, \
        USU_ANOVEI = CASE WHEN TRIM(USU_ANOVEI) IS NULL AND TRIM(:rCabAnoVei) IS NOT NULL THEN :rCabAnoVei ELSE USU_ANOVEI END, \
        USU_NUMREN = CASE WHEN TRIM(USU_NUMREN) IS NULL AND TRIM(:rCabNumRen) IS NOT NULL THEN :rCabNumRen ELSE USU_NUMREN END, \
        USU_DESMOD = CASE WHEN TRIM(USU_DESMOD) IS NULL AND TRIM(:rCabDesMod) IS NOT NULL THEN :rCabDesMod ELSE USU_DESMOD END, \
        USU_TIPDAV = CASE WHEN COALESCE(USU_TIPDAV, 0) = 0 AND :rCabTipDav <> 0 THEN :rCabTipDav ELSE USU_TIPDAV END, \
        USU_TEMAVA = CASE WHEN TRIM(USU_TEMAVA) IS NULL AND TRIM(:rCabTemAva) IS NOT NULL THEN :rCabTemAva ELSE USU_TEMAVA END, \
        USU_CODTAB = CASE WHEN TRIM(USU_CODTAB) IS NULL AND TRIM(:rCabCodTab) IS NOT NULL THEN :rCabCodTab ELSE USU_CODTAB END, \
        USU_QTDPAC = CASE WHEN COALESCE(USU_QTDPAC, 0) = 0 AND :rCabQtdPac <> 0 THEN :rCabQtdPac ELSE USU_QTDPAC END, \
        USU_CODSAF = CASE WHEN TRIM(USU_CODSAF) IS NULL AND TRIM(:rCabCodSaf) IS NOT NULL THEN :rCabCodSaf ELSE USU_CODSAF END, \
        USU_DATPRE = CASE WHEN (USU_DATPRE IS NULL OR USU_DATPRE <= :dBaseSim) AND :rCabDatPre > :dBaseSim THEN :rCabDatPre ELSE USU_DATPRE END, \
        USU_INDPRE = CASE WHEN TRIM(USU_INDPRE) IS NULL AND TRIM(:rCabIndPre) IS NOT NULL THEN :rCabIndPre ELSE USU_INDPRE END, \
        USU_CURMIL = CASE WHEN TRIM(USU_CURMIL) IS NULL AND TRIM(:rCabCurMil) IS NOT NULL THEN :rCabCurMil ELSE USU_CURMIL END, \
        USU_MOTWMS = CASE WHEN COALESCE(USU_MOTWMS, 0) = 0 AND :rCabMotWms <> 0 THEN :rCabMotWms ELSE USU_MOTWMS END, \
        USU_TIPENT = CASE WHEN COALESCE(USU_TIPENT, 0) = 0 AND :rCabTipEnt <> 0 THEN :rCabTipEnt ELSE USU_TIPENT END, \
        USU_FORENT = CASE WHEN TRIM(USU_FORENT) IS NULL AND TRIM(:rCabForEnt) IS NOT NULL THEN :rCabForEnt ELSE USU_FORENT END, \
        USU_INDITM = CASE WHEN TRIM(USU_INDITM) IS NULL AND TRIM(:rCabIndItm) IS NOT NULL THEN :rCabIndItm ELSE USU_INDITM END, \
        USU_CODITM = CASE WHEN COALESCE(USU_CODITM, 0) = 0 AND :rCabCodItm <> 0 THEN :rCabCodItm ELSE USU_CODITM END \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
    Se (nErro = 0)
      ExecSQLEx("UPDATE USU_T119OCT SET \
        USU_CGCITM = CASE WHEN COALESCE(USU_CGCITM, 0) = 0 AND :rCabCgcItm <> 0 THEN :rCabCgcItm ELSE USU_CGCITM END, \
        USU_DOCIDEITM = CASE WHEN TRIM(USU_DOCIDEITM) IS NULL AND TRIM(:rCabDocIdeItm) IS NOT NULL THEN :rCabDocIdeItm ELSE USU_DOCIDEITM END, \
        USU_CADITM = CASE WHEN TRIM(USU_CADITM) IS NULL AND TRIM(:rCabCadItm) IS NOT NULL THEN :rCabCadItm ELSE USU_CADITM END \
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
    lerParcelaSim();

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
    aRetSim = aErro;
    Se (aRetSim = "")
    {
      aRetSim = "Falha ao gravar a simulacao.";
    }
  }
  Senao
  {
    FinalizarTransacao();
    /* O servico consulta os valores ja confirmados da simulacao. */
    calcularMargemOrc();
    Se (aErroMar <> "")
    {
      nStatusSim = 2;
      aRetSim = "Simulacao gravada, mas a margem nao foi calculada. " + aErroMar;
    }
    Senao
    {
      nStatusSim = 1;
      aRetSim = "Simulacao e margem gravadas.";
      avisarVen();
    }
  }
}
simularPedidoOrcamento.statusRetorno = nStatusSim;
simularPedidoOrcamento.mensagemRetorno = aRetSim;

Funcao avisarVen();
{
  aAvisoVen = "";
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT OCT.USU_TNSPRO, OCT.USU_MARABS, \
    REP.USU_MARMIN, TNS.USU_LIBVEN FROM USU_T119OCT OCT \
    LEFT JOIN E090REP REP ON REP.CODREP = OCT.USU_CODREP \
    LEFT JOIN E001TNS TNS ON TNS.CODEMP = OCT.USU_CODEMP \
    AND TNS.CODTNS = OCT.USU_TNSPRO \
    WHERE OCT.USU_CODEMP = :nCodEmp AND OCT.USU_CODFIL = :nCodFil \
    AND OCT.USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 0)
  {
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TNSPRO", aTnsVen);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_LIBVEN", aAutoVen);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_MARABS", nAbsVen);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_MARMIN", nMinVen);
  }
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
  LimpaEspacos(aTnsVen);
  LimpaEspacos(aAutoVen);

  Se (nAbsVen < 0)
  {
    aAvisoVen = "A margem absoluta esta negativa. ";
  }
  Senao Se (nAbsVen < nMinVen)
  {
    aAvisoVen = "A margem esta abaixo do minimo do representante. ";
  }
  Se ((aTnsVen = "90113") ou (aTnsVen = "90114") ou (aTnsVen = "BRINDE"))
  {
    aAvisoVen = aAvisoVen + "Transacao de bonificacao, doacao ou brinde. ";
  }

  /* VEN 201 so se aplica com os dois minimos positivos. */
  Se (nMinVen > 0)
  {
    SQL_Criar(C_USU_T119OCI);
    SQL_UsarAbrangencia(C_USU_T119OCI, 0);
    SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
    SQL_DefinirComando(C_USU_T119OCI, "SELECT OCI.USU_CODPRO \
      FROM USU_T119OCI OCI INNER JOIN E075PRO PRO \
      ON PRO.CODEMP = OCI.USU_CODEMP AND PRO.CODPRO = OCI.USU_CODPRO \
      WHERE OCI.USU_CODEMP = :nCodEmp AND OCI.USU_CODFIL = :nCodFil \
      AND OCI.USU_NUMORC = :nNumOrc AND PRO.USU_MCCMIN > 0 \
      AND OCI.USU_PERMAR < PRO.USU_MCCMIN ORDER BY OCI.USU_SEQIPD");
    SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(C_USU_T119OCI);
    nQtdVenMin = 0;
    Enquanto (SQL_EOF(C_USU_T119OCI) = 0)
    {
      Se (nQtdVenMin = 0)
      {
        SQL_RetornarAlfa(C_USU_T119OCI, "USU_CODPRO", aProVen);
        LimpaEspacos(aProVen);
      }
      nQtdVenMin = nQtdVenMin + 1;
      SQL_Proximo(C_USU_T119OCI);
    }
    SQL_FecharCursor(C_USU_T119OCI);
    SQL_Destruir(C_USU_T119OCI);
    Se (nQtdVenMin > 0)
    {
      IntParaAlfa(nQtdVenMin, aQtdVenMin);
      aAvisoVen = aAvisoVen + "Itens abaixo da margem minima: " +
        aQtdVenMin + " (primeiro produto: " + aProVen + "). ";
    }
  }
  Se (aAvisoVen <> "")
  {
    Se (aAutoVen = "S")
    {
      aAvisoVen = aAvisoVen + "Ha previsao de liberacao automatica de VEN.";
    }
    Senao
    {
      aAvisoVen = aAvisoVen + "Pode exigir aprovacao de Vendas " +
        "fora da venda rapida.";
    }
    aRetSim = aAvisoVen;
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
Funcao lerParcelaSim();
{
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
}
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
  aItemNctLcl = curIte.USU_NCTLCL;
  aItemNreCli = curIte.USU_NRECLI;
  nItemQtdCan = curIte.USU_QTDCAN;
  nItemPreBru = curIte.USU_PREBRU;
  aItemPreFix = curIte.USU_PREFIX;
  aItemUniVen = curIte.USU_UNIVEN;
  nItemQtdVen = curIte.USU_QTDVEN;
  nItemPreVen = curIte.USU_PREVEN;
  nItemPerCom = curIte.USU_PERCOM;
  nItemPerIpi = curIte.USU_PERIPI;
  aItemCodTic = curIte.USU_CODTIC;
  aItemCodTrd = curIte.USU_CODTRD;
  aItemCodTst = curIte.USU_CODTST;
  aItemCodStp = curIte.USU_CODSTP;
  aItemCodStc = curIte.USU_CODSTC;
  aItemCodLot = curIte.USU_CODLOT;
  aItemResEst = curIte.USU_RESEST;
  nItemNumPrj = curIte.USU_NUMPRJ;
  nItemCodFpj = curIte.USU_CODFPJ;
  nItemCtaFin = curIte.USU_CTAFIN;
  nItemCtaRed = curIte.USU_CTARED;
  aItemCodCcu = curIte.USU_CODCCU;
  nItemCodMot = curIte.USU_CODMOT;
  aItemObsMot = curIte.USU_OBSMOT;
  aItemObsIpd = curIte.USU_OBSIPD;
  nItemPerIcm = curIte.USU_PERICM;
  dItemDatGer = curIte.USU_DATGER;
  aItemCodMcp = curIte.USU_CODMCP;
  dItemDatMfp = curIte.USU_DATMFP;
  nItemCotMfp = curIte.USU_COTMFP;
  dItemDatMoe = curIte.USU_DATMOE;
  nItemCotMoe = curIte.USU_COTMOE;
  aItemFecMoe = curIte.USU_FECMOE;
  aItemCodMoe = curIte.USU_CODMOE;
  nItemPerPif = curIte.USU_PERPIF;
  nItemPerCff = curIte.USU_PERCFF;
  nItemCodCnv = curIte.USU_CODCNV;
  aItemProMon = curIte.USU_PROMON;
  aItemProEnt = curIte.USU_PROENT;
  nItemPerMgc = curIte.USU_PERMGC;
  aItemVarSer = curIte.USU_VARSER;
  aItemRetMat = curIte.USU_RETMAT;
  aItemSenApr = curIte.USU_SENAPR;
  nItemUsuApr = curIte.USU_USUAPR;
  dItemDatApr = curIte.USU_DATAPR;
  nItemHorApr = curIte.USU_HORAPR;
  nItemTipCur = curIte.USU_TIPCUR;
  nItemSeqRem = curIte.USU_SEQREM;
  nItemNumRec = curIte.USU_NUMREC;
  nItemSeqRei = curIte.USU_SEQREI;
  nItemIcmAor = curIte.USU_ICMAOR;
  nItemIcmVor = curIte.USU_ICMVOR;
  nItemIcmAde = curIte.USU_ICMADE;
  nItemIcmVde = curIte.USU_ICMVDE;
  nItemIcmBde = curIte.USU_ICMBDE;
  nItemIcmAfc = curIte.USU_ICMAFC;
  nItemIcmVfc = curIte.USU_ICMVFC;
  nItemVlrFre = curIte.USU_VLRFRE;
  nItemVlrSeg = curIte.USU_VLRSEG;
  nItemVlrEmb = curIte.USU_VLREMB;
  nItemVlrEnc = curIte.USU_VLRENC;
  nItemVlrOut = curIte.USU_VLROUT;
  nItemVlrDar = curIte.USU_VLRDAR;
  nItemVlrFrd = curIte.USU_VLRFRD;
  nItemVlrOud = curIte.USU_VLROUD;
  nItemFilOri = curIte.USU_FILORI;
  aItemObsEnt = curIte.USU_OBSENT;
  nItemCodFin = curIte.USU_CODFIN;
  nItemSeqCvp = curIte.USU_SEQCVP;
  aItemCmpKit = curIte.USU_CMPKIT;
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
