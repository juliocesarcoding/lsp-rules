Definir numero nParamCodEmp;
Definir numero nParamCodFil;
Definir numero nParamNumPed;
Definir numero nParamSeqIpd;
Definir alfa   aParamCodSnf;
Definir numero nParamSalvaLog;
                             @ @ 
Definir numero nStatusProcesso;
Definir alfa   aMensagemProcesso;
Definir alfa   aErroSql;
Definir alfa   aAux;

Definir alfa   aCodTpr;
Definir alfa   aCodPro;
Definir alfa   aCodCpg;
Definir numero nCodFpg;
Definir data   dDatFil;
Definir alfa   aSigUfs;

Definir Cursor CurE120IPD;
Definir Cursor CurV081ITP; 
Definir Cursor CurE140IDE;
Definir Cursor CurE028CPG;
Definir Cursor CurE066Fpg;
Definir cUrsor CurE066Ope;
Definir Cursor CurTMemCal;
Definir Cursor CurTCotFre;

Definir alfa   aIns_tipmem;
Definir numero nIns_codemp;
Definir numero nIns_codfil;
Definir alfa   aIns_chvori;
Definir numero nIns_seqmem;
Definir alfa   aIns_nomfat;
Definir numero nIns_bascal;
Definir numero nIns_alqfat;
Definir numero nIns_vlrfat;

Definir funcao calculaMargemPedido();
Definir FUncao CalculaMargemItem();
Definir funcao calculo();
Definir funcao apuraMargemFinanceira();

Definir funcao calculaMargemNF();
Definir FUncao CalculaMargemItemNF();
Definir funcao gravaMemoriaCalc();
Definir Funcao LimpaMemoriaCalc();

  
  nParamCodEmp = calculaMargem.CodEmp;
  nParamCodFil = calculaMargem.CodFil;
  nParamNumPed = calculaMargem.NumPed;
  nParamSeqIpd = calculaMargem.SeqIpd;
  aParamCodSnf = calculaMargem.CodSnf;
  nParamSalvaLog=calculaMargem.salvaLog;
  
  nStatusProcesso = 1;
  aMensagemProcesso = "Processado com sucesso";
  LimpaEspacos(aParamCodSnf);
  se (aParamCodSnf <> ""){
    se (nParamNumPed = 0){
      dDatFil = DatSis - 3;
      se ((aParamCodSnf<>"") e (aParamCodSnf<>"NFE")){
        MontaData(1,1,2024,dDatFil);
        CurE140IDe.Sql "SELECT CODFIL,NUMNFV,CODSNF,DatAut \
                        FROM E140IDE                       \
                        WHERE CODEMP = :nParamCodEmp       \
                          AND DatAut >= :dDatFil           \
                        ORDER BY DatAut ";
      } senao {
        CurE140IDe.Sql "SELECT CODFIL,NUMNFV,CODSNF,DatAut \
                        FROM E140IDE                       \
                        WHERE CODEMP = :nParamCodEmp       \
                          AND DatAut >= :dDatFil \
                        ORDER BY DatAut ";
      } 
      CurE140IDe.AbrirCursor();
      Enquanto (CurE140IDe.Achou){
        nParamCodFil = CurE140IDe.CodFil;
        nParamNumPed = CurE140IDe.NumNfv;
        aParamCodSnf = CurE140IDe.CodSnf;
        
        CalculaMargemItemNF();
        
        calculaMargemNF();
        
        CurE140IDe.Proximo();
      }
      CurE140IDe.FecharCursor();
      
    } senao {
    
      CalculaMargemItemNF();
      
      calculaMargemNF();
    }
  } senao {
      
    CalculaMargemItem();
      
    calculaMargemPedido();
  }
  
  calculaMargem.statusRetorno = nStatusProcesso;
  calculaMargem.MensagemRetorno=aMensagemProcesso; 

Funcao calculaMargemPedido();{
  ExecSqlEx(" update e120ped      \
                 set USU_MARABS =  \
                       Case when exists(select 1 from E120ipd \
                              	        where E120IPD.CODEMP = e120ped.CODEMP \
                              	          AND E120IPD.CODFIL = e120ped.CODFIL \
                              	          AND E120IPD.NUMPED = e120ped.NUMPED)  then \
                          (SELECT sum(CAST(E120IPD.USU_permar *   \
                  	   	  		            ((CASE WHEN E120ipd.sitipd=4 THEN (E120ipd.preuni * E120ipd.qtdped) ELSE e120ipd.VLRLIQ END) / \
                                            CASE WHEN a.SITPED=4 THEN a.VLRORI ELSE a.VlrLiq END) \
                  		               AS NUMERIC(7,2))) AS marped          \
                           FROM e120ped a         \
                      	   INNER JOIN E120ipd       \
                      	      ON E120IPD.CODEMP = a.CODEMP \
                      	     AND E120IPD.CODFIL = a.CODFIL \
                      	     AND E120IPD.NUMPED = a.NUMPED \
                      	     and e120ipd.sitipd <> 5 \
                           WHERE a.CODEMP=E120PED.CODEMP \
                             AND a.CODFIL=E120PED.CODFIL \
                             AND a.numped=E120PED.NUMPED \
                             AND (CASE WHEN a.SITPED=4 THEN a.VLRORI ELSE a.VlrLiq END) > 0.0) \
                       else 0.0             \
                       end                  \   
               WHERE CODEMP = :nParamCodEmp \
                 AND CODFIL = :nParamCodFil \
                 and Sitped <> 14            \
                 AND NUMPED = :nParamNumPed ",nErro,aErroSql);
  se (nErro <> 0){
    aMensagemProcesso = "Houve um erro ao atualizar a margem do pedido. Detalhes: "+aErroSql;
    nStatusProcesso=0;
  }
}

Funcao CalculaMargemItem();{
  aIns_tipmem = "Pedido";
  nIns_codemp = nParamCodEmp;
  nIns_codfil = nParamCodFil;
  IntParaAlfa(nParamNumPed,aIns_chvori);
  se (nParamSeqIpd>0){
    IntparaAlfa(nParamSeqIpd,aAux);
    aIns_chvori=aIns_chvori+"|"+aAux;
  } senao {
    aIns_chvori = aIns_chvori+"|%";
  }
  limpaMemoriaCalc();
  
  CurE120IPD.SQL "select e120ped.SomFre, \
                         e120ped.datemi, \
                         e120ipd.SeqIpd, \
                         e120ipd.codtpr, \
                         e120ipd.codpro, \
                         e120ipd.preuni, \
                         e120ipd.qtdped, \
                         e120ipd.vlrfrd, \
                         e120ipd.vlrenc, \
                         e120ipd.VlrOut, \
                         e120ipd.VlrDsc, \
                         e120ipd.VlrDs1, \
                         e120ipd.VlrDs2, \
                         e120ipd.VlrDs3, \
                         e120ipd.VlrDs4, \
                         e120ipd.VlrDs5, \
                         e120ipd.VlrIcm, \
                         e120ipd.IcmVde, \
                         e120ipd.VlrPif, \
                         e120ipd.VlrCff, \
                         e120ped.codFpg, \
                         e120ped.codCpg, \
                         e085cli.SigUfs, \
                         e120ped.codtra, \
                         e120ipd.vlrliq, \
                         e120ped.vlrlpr, \
                         e120ped.usu_idesis \
                    from e120ipd, e120PED, e085cli  \
                   where e120PED.codemp = e120ipd.codemp \
                     and e120ped.codfil = e120ipd.codfil \
                     and e120PED.Sitped <> 14             \
                     and e120ped.numped = e120ipd.numped \
                     and e085cli.codcli = e120ped.codcli \
                     and e120ipd.codemp = :nParamCodEmp  \
                     and e120ipd.codfil = :nParamCodFil  \
                     and e120ipd.numped = :nParamNumPed  \
                     and (e120ipd.seqipd = :nParamSeqIpd or \
                         :nParamSeqipd = 0) "; 
  CurE120IPD.AbrirCursor();
  nPriVez=0;
  Enquanto (CurE120IPD.Achou){ 
    nPriVez++;
    nSomFre=1;
    se (CurE120IPD.SomFre="S"){
      nSomFre = 0;
    } 
    aSigUfs = CurE120IPD.SigUfs;
    dDatEmi = CurE120IPD.datemi;
    aCodCpg = CurE120IPD.CodCpg;
    nCodFpg = CurE120IPD.CodFpg;
    aCodTpr = CurE120IPD.CODTPR;
    aCodPro = CurE120IPD.CODPRO;
    nPreUni = CurE120IPD.PREUNI;
    ArredondarValor(nPreUni,4);
    nQtdPed = CurE120IPD.QTDPED;
    nVlrFre = CurE120IPD.VlrFrd;
    nVlrEnc = CurE120IPD.VlrEnc;
    nVlrOut = CurE120IPD.VlrOut;
    nVlrDsc = CurE120IPD.VlrDsc;
    nVlrDs1 = CurE120IPD.VlrDs1;
    nVlrDs2 = CurE120IPD.VlrDs2;
    nVlrDs3 = CurE120IPD.VlrDs3;
    nVlrDs4 = CurE120IPD.VlrDs4; 
    nVlrDs5 = CurE120IPD.VlrDs5;
    nVlrIcm = CurE120IPD.VlrIcm;
    nIcmVde = CurE120IPD.IcmVde;
    nVlrPIf = CurE120IPD.VlrPIf;
    nVlrCff = CurE120IPD.VlrCff;
    nSeqIpd = CurE120IPD.SeqIpd;
    
    IntParaAlfa(nParamNumPed,aIns_chvori);
    INtparaAlfa(nSeqIpd,aAux);
    aIns_chvori=aIns_chvori+"|"+aAux;
    
    @Para Pedidos do Magento - Usar o Frete da Cotação @
    se (((CurE120IPD.usu_idesis = "B2B") ou (CurE120IPD.usu_idesis = "B2C"))){
      nFreReal = 0;
      nCodTra = CurE120IPD.CodTra;
      CurTCotFre.SQL "SELECT USU_VlrEnt FROM USU_TCOTFRE \
                      WHERE USU_CODEMP=:nParamCodEmp \
                        AND USU_CODFIL=:nParamCodFil \
                        AND USU_NUMPED=:nParamNumPed \
                        AND USU_CODTRA=:nCodTra ";
      CurTCotFre.AbrirCursor();
      se (CurTCotFre.AChou){
        nFreReal = CurTCotFre.USU_VlrEnt;
      }
      CurTCotFre.FecharCursor();
          
      se (nFreReal>0){
        se (nSomFre=0){ 
          @Cliente Pagou o Frete - Deve Somar no Frete a Diferença Positiva, ou seja, se o frete cotado for maior que o frete pago pelo cliente@
          se (nFreReal>nVlrFre){
            nVlrFre = nFreReal - nVlrFre;
            nSomFre=1;
          }
        } senao {
          @Cliente não pagou o Frete - Considerar sempre o valor do frete cotado@
          nVlrFre = nFreReal;    
        }
        
        @Ratear o valor do frete Proporcional@
        nVlrLiq = CurE120IPD.VlrLiq;
        nVlrLpr = CurE120IPD.VlrLpr;
        se (nVlrLpr > 0){
          nVlrFre = nVlrFre * (nVlrLiq / nVlrLpr);
          ArredondarValor(nVlrFre,2);
        }
      }              
    }
    
    nMargemIndiv=0;
    nPerMar=0;
    nPreCus = 0;
    nTaxFin = 0; 
    calculo();

    ExecSqlEx("update E120IPD                     \
                  set USU_VlrMar = :nMargemIndiv, \
                      USU_PerMar = :nPerMar,      \
                      USU_PreCus = :nPreCus,      \
                      USU_TaxFin = :nTaxFin,      \
                      USU_PreUni = PreUni         \
                where codemp = :nParamCodEmp      \
                  and codfil = :nParamCodFil      \
                  and numped = :nParamNumPed      \
                  and seqipd = :nSeqIpd ",nErro,aErroSql);
    se (nErro <> 0){
      aMensagemProcesso = "Houve um erro ao atualizar a margem do item do pedido. Detalhes: "+aErroSql;
      nStatusProcesso = 0;
    }
    
    CurE120IPD.Proximo();
  }
  CurE120IPD.FecharCursor();
}

funcao calculaMargemNF();{
  ExecSqlEx(" update E140NFV        \
                 set USU_MARABS =   \
                    (SELECT sum(    \
                             CAST(E140IPV.USU_permar *   \
              	   	  		   (E140IPV.VLRLIQ / a.VLRLIQ) \
              		       AS NUMERIC(15,2))         \
              		     ) AS marped                 \
                     FROM e140nfv a                \
              	   INNER JOIN E140IPV              \
              	      ON E140IPV.CODEMP = a.CODEMP \
              	     AND E140IPV.CODFIL = a.CODFIL \
              	     AND E140IPV.NUMNFV = a.NUMNFV \
              	     AND E140IPV.CODSNF = a.CODSNF \
                     WHERE a.CODEMP=E140NFV.CODEMP \
                       AND a.CODFIL=E140NFV.CODFIL \
                       AND a.NUMNFV=E140NFV.NUMNFV \
                       AND a.codsnf=E140NFV.CODSNF \
                       AND a.VLRLIQ > 0.0)  \
               WHERE CODEMP = :nParamCodEmp \
                 AND CODFIL = :nParamCodFil \
                 AND NUMNFV = :nParamNumPed \
                 AND CODSNF = :aParamCodSnf ",nErro,aErroSql);
  se (nErro <> 0){
    aMensagemProcesso = "Houve um erro ao atualizar a margem da nota. Detalhes: "+aErroSql;
    nStatusProcesso=0;
  }
}

Funcao CalculaMargemItemNF();{
  aIns_tipmem = "Nota Fiscal";
  nIns_codemp = nParamCodEmp;
  nIns_codfil = nParamCodFil;
  IntParaAlfa(nParamNumPed,aIns_chvori);
  aIns_chvori=aIns_chvori+"|"+aParamCodSnf+"|%";
  limpaMemoriaCalc();
  
  CurE120IPD.SQL "select e140nfv.SomFre, \
                         e140ipv.SeqIpv, \
                         e140ipv.codtpr, \
                         e140ipv.codpro, \
                         e140ipv.preuni, \
                         e140ipv.qtdfat, \
                         e140ipv.vlrfrd, \
                         e140ipv.vlrenc, \
                         e140ipv.VlrOut, \
                         e140ipv.VlrDsc, \
                         e140ipv.VlrDs1, \
                         e140ipv.VlrDs2, \
                         e140ipv.VlrDs3, \
                         e140ipv.VlrDs4, \
                         e140ipv.VlrDs5, \
                         e140ipv.VlrIcm, \
                         e140ipv.IcmVde, \
                         e140ipv.VlrPif, \
                         e140ipv.VlrCff, \
                         e140nfv.codcpg, \
                         e140nfv.codfpg, \
                         e085cli.SigUfs  \ 
                  from e140ipv, e140nfv, e085cli  \
                  where e140nfv.codemp = e140ipv.codemp \
                    and e140nfv.codfil = e140ipv.codfil \
                    and e140nfv.numnfv = e140ipv.numnfv \
                    AND e140nfv.CODSNF = e140ipv.codsnf \
                    and E085CLI.CodCli = E140NFV.CodCli \
                    and e140ipv.codemp = :nParamCodEmp \
                    and e140ipv.codfil = :nParamCodFil \
                    and e140ipv.numnfv = :nParamNumPed \
                    AND e140ipv.CODSNF = :aParamCodSnf ";
  CurE120IPD.AbrirCursor();
  Enquanto (CurE120IPD.Achou){ 
    nSomFre=1;
    se (CurE120IPD.SomFre="S"){
      nSomFre = 0;
    }
    aSigUfs = CurE120IPD.Sigufs;
    aCodCpg = CurE120IPD.CodCpg;
    nCodFpg = CurE120IPD.CodFpg;
    aCodTpr = CurE120IPD.CODTPR;
    aCodPro = CurE120IPD.CODPRO;
    nPreUni = CurE120IPD.PREUNI;
    ArredondarValor(nPreUni,4);
    nQtdPed = CurE120IPD.QTDFAT;
    nVlrFre = CurE120IPD.VlrFrd;
    nVlrEnc = CurE120IPD.VlrEnc;
    nVlrOut = CurE120IPD.VlrOut;
    nVlrDsc = CurE120IPD.VlrDsc;
    nVlrDs1 = CurE120IPD.VlrDs1;
    nVlrDs2 = CurE120IPD.VlrDs2;
    nVlrDs3 = CurE120IPD.VlrDs3;
    nVlrDs4 = CurE120IPD.VlrDs4; 
    nVlrDs5 = CurE120IPD.VlrDs5;
    nVlrIcm = CurE120IPD.VlrIcm;
    nIcmVde = CurE120IPD.IcmVde;
    nVlrPIf = CurE120IPD.VlrPIf;
    nVlrCff = CurE120IPD.VlrCff;
    nSeqIpv = CurE120IPD.SeqIpv;
    
    IntParaAlfa(nParamNumPed,aIns_chvori);
    IntParaAlfa(nSeqIpv,aAux);
    aIns_chvori=aIns_chvori+"|"+aParamCodSnf+"|"+aAux;
    
    calculo();

    ExecSqlEx("update e140ipv \
                  set USU_VlrMar = :nMargemIndiv, \
                      USU_PerMar = :nPerMar       \
               where codemp = :nParamCodEmp  \
                 and codfil = :nParamCodFil  \
                 and numnfv = :nParamNumPed  \
                 and codsnf = :aParamCodSnf \
                 and seqipv = :nSeqIpv ",nErro,aErroSql);
    se (nErro <> 0){
      aMensagemProcesso = "Houve um erro ao atualizar a margem do item da nota fiscal. Detalhes: "+aErroSql;
      nStatusProcesso = 0;
    }
    
    CurE120IPD.Proximo();
  }
  CurE120IPD.FecharCursor();
}


funcao calculo();{
  nTaxFin = 0;
  nQtdPar = 1;
  CurE028CPG.SQL "Select USU_JrsMrg,qtdPar,usu_przmar,diaME1 from E028CPG Where codEmp = :nParamCodEmp and CodCpg = :aCodCpg ";
  CurE028CPG.AbrirCursor();
  se (CurE028CPG.Achou){
    nTaxFin = CurE028CPG.USU_JrsMrg;
    nQtdPar = CurE028CPG.QtdPar;
    nPrzMed = CurE028CPG.usu_przmar;
  }
  CurE028CPG.FecharCursor();
  nGravouTx=0;
  se (nTaxFin=0){
    CurE066FPG.SQL "Select codope,tipFpg from E066fpg where codemp = :nParamCodEmp and CodFpg = :nCodFpg ";
    CurE066FPG.AbrirCursor();
    nCodOpe=0;
    se (CurE066FPG.Achou){
      nCodOpe = CurE066FPG.codope;
      nTipFpg = CurE066FPG.TipFpg;
    }
    CurE066FPG.FecharCursor();
    se (((nTipFpg=6) ou (nTipFpg=7) ou (nTipFpg=8)) e (nCodOpe>0)) {
      CurE066Ope.SQL "SELECT PerRep FROM e066toc WHERE CODOPE=:nCodOpe AND NUMPAR=:nQtdPar ";
      CurE066Ope.AbrirCursor();
      se (CurE066Ope.Achou){
        nTaxFin = CurE066Ope.PerRep;
      }
      CurE066Ope.FecharCursor();
    }
  } senao {  
    @Grava Memória@
    aIns_nomfat = "Prazo Médio";
    nIns_bascal = 0;
    nIns_alqfat = 0;
    nIns_vlrfat = nPrzMed;
    gravaMemoriaCalc();
    
    @Grava Memória@
    aIns_nomfat = "Taxa Financeira por Dia";
    nIns_bascal = nTaxFin;
    nIns_alqfat = 30;
    nIns_vlrfat = (nTaxFin/30);
    ArredondarValor(nIns_vlrfat,3);
    gravaMemoriaCalc();
    
    nTaxFin = (nTaxFin/30) * nPrzMed;
    ArredondarValor(nTaxFin,3);
    
    @Grava Memória@
    aIns_nomfat = "Tx. Financ. * Prazo Médio";
    nIns_bascal = nIns_vlrfat;
    nIns_alqfat = nPrzMed;
    nIns_vlrfat = nTaxFin;
    gravaMemoriaCalc();
    nGravouTx = 1;
  }
  se ((aCodTpr=" ") ou (aCodTpr="")){
    nMargemTotal = 0.00;
    nMargemIndiv = 0.00;
  } senao {
    CurV081ITP.SQL "select USU_V081ITP.precus,USU_V081ITP.qtdmax,e081itp.USU_perRed from USU_V081ITP \
                    INNER JOIN e081itp                       \
                       ON e081itp.codemp=USU_V081ITP.codemp  \
                      AND e081itp.CODTPR=USU_V081ITP.codtpr  \
                      AND e081itp.DATINI=USU_V081ITP.datini  \
                      AND e081itp.CODPRO=USU_V081ITP.codpro  \
                      AND e081itp.CODDER=USU_V081ITP.codder  \
                      AND e081itp.QTDMAX=USU_V081ITP.qtdmax  \
                    where USU_V081ITP.codemp = :nParamCodEmp \
                      and USU_V081ITP.codtpr = :aCodTpr \
                      and USU_V081ITP.codpro = :aCodPro \
                      and USU_V081ITP.qtdmax >= :nQtdPed\
                    order by USU_V081ITP.QtdMax ";
    CurV081ITP.AbrirCursor();
    nPreCus=0;
    nPerRed=0;
    se (CurV081ITP.Achou){
      nPreCus = CurV081ITP.precus;
      nPerRed = CurV081ITP.USU_perRed;
    }
    CurV081ITP.FecharCursor();
    
    CurV081ITP.SQL "SELECT preuen,usu_preuen FROM E075DER WHERE CODPRO=:aCodPro and codemp = :nParamCodEmp and codder = ' '";
    CurV081ITP.AbrirCursor();
    se (CurV081ITP.Achou){
      @se (nPreCus=0) @
      nPreCus = CurV081ITP.preuen;
      se ((aSigUfs<>"PR") ou (nParamCodFil = 4)){
         se (CurV081ITP.usu_preuen > 0)
           nPreCus = CurV081ITP.usu_preuen;
      }
    }
    CurV081ITP.FecharCursor();
    
    @Grava Memória@
    aIns_nomfat = "Preço de Custo";
    nIns_bascal = 0;
    nIns_alqfat = 0;
    nIns_vlrfat = nPreCus;
    gravaMemoriaCalc();
    
    se (nPerRed > 0){
      nIns_bascal = nPreCus;
      nPreCus = nPreCus - (nPreCus * (nPerRed/100));
      @Grava Memória@
      aIns_nomfat = "Redutor no Preço";
      nIns_alqfat = nPerRed;
      nIns_vlrfat = nPreCus;
      gravaMemoriaCalc();
    }
    nTotalCustos   = nPreCus * nQtdPed;
    @Grava Memória@
    aIns_nomfat = "Total Custos";
    nIns_bascal = nPreCus;
    nIns_alqfat = nQtdPed;
    nIns_vlrfat = nTotalCustos;
    gravaMemoriaCalc();
    
    nTotalProduto  = nPreUni * nQtdPed;
    @Grava Memória@
    aIns_nomfat = "Valor Venda";
    nIns_bascal = nPreUni;
    nIns_alqfat = nQtdPed;
    nIns_vlrfat = nTotalProduto;
    gravaMemoriaCalc();
    
    se (nSomFre=1){
      nIns_bascal = ((nTotalProduto + nVlrFre) - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5)); 
      nVlrTaxa = ((nTotalProduto + nVlrFre) - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5)) * (nTaxFin/100);
    } senao {
      nIns_bascal = (nTotalProduto  - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5));
      nVlrTaxa = (nTotalProduto  - (nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5)) * (nTaxFin/100);
    }  
    ArredondarValor(nVlrTaxa,2);
    se (nVlrTaxa > 0){
      @Grava Memória@
      aIns_nomfat = "Valor Taxa Financeira";
      nIns_alqfat = nTaxFin;
      nIns_vlrfat = nVlrTaxa;
      gravaMemoriaCalc();
    }
    nTotalImpostos = nVlrIcm + nVlrPIf + nVlrCff + nIcmVde;
    ArredondarValor(nTotalImpostos,2);
    se (nVlrIcm > 0){
      @Grava Memória@
      aIns_nomfat = "ICMS";
      nIns_bascal = 0;
      nIns_alqfat = 0;
      nIns_vlrfat = nVlrIcm;
      gravaMemoriaCalc();
    }
    se (nVlrPIf > 0){
      @Grava Memória@
      aIns_nomfat = "PIS";
      nIns_bascal = 0;
      nIns_alqfat = 0;
      nIns_vlrfat = nVlrPIf;
      gravaMemoriaCalc();
    }
    se (nVlrCff > 0){
      @Grava Memória@
      aIns_nomfat = "COFINS";
      nIns_bascal = 0;
      nIns_alqfat = 0;
      nIns_vlrfat = nVlrCff;
      gravaMemoriaCalc();
    }
    se (nIcmVde > 0){
      @Grava Memória@
      aIns_nomfat = "ICMS ST";
      nIns_bascal = 0;
      nIns_alqfat = 0;
      nIns_vlrfat = nIcmVde;
      gravaMemoriaCalc();
    }
    @Grava Memória@
    aIns_nomfat = "Total Impostos";
    nIns_bascal = 0;
    nIns_alqfat = 0;
    nIns_vlrfat = nTotalImpostos;
    gravaMemoriaCalc();
    
    nTotalDesconto = nVlrDsc + nVlrDs1 + nVlrDs2 + nVlrDs3 + nVlrDs4 + nVlrDs5;
    ArredondarValor(nTotalDesconto,2);
    se (nTotalDesconto > 0){
      @Grava Memória@
      aIns_nomfat = "Total Descontos";
      nIns_bascal = 0;
      nIns_alqfat = 0;
      nIns_vlrfat = nTotalDesconto;
      gravaMemoriaCalc();
    }
    nTotalOutros   = nVlrOut + nVlrEnc + nVlrTaxa;
    ArredondarValor(nTotalOutros,2);
    se ((nVlrOut + nVlrEnc)>0){
      @Grava Memória@
      aIns_nomfat = "Total Outros Acrésc.";
      nIns_bascal = 0;
      nIns_alqfat = 0;
      nIns_vlrfat = nVlrOut + nVlrEnc;
      gravaMemoriaCalc();
    }
    se (nSomFre=1){
      nTotalOutros = nTotalOutros + nVlrFre;
      @se (nVlrFre > 0){@
        @Grava Memória@
        aIns_nomfat = "Valor Frete";
        nIns_bascal = 0;
        nIns_alqfat = 0;
        nIns_vlrfat = nVlrFre;
        gravaMemoriaCalc();
      @}@
    }
    @Grava Memória@
    aIns_nomfat = "Total Custo";
    nIns_bascal = 0;
    nIns_alqfat = 0;
    nIns_vlrfat = nTotalImpostos + nTotalOutros + nTotalCustos;
    ArredondarValor(nIns_vlrfat,2);
    gravaMemoriaCalc();
    
    nMargemTotal = nTotalProduto - nTotalCustos - nTotalOutros - nTotalDesconto - nTotalImpostos;
    ArredondarValor(nMargemTotal,2);
    @Grava Memória@
    aIns_nomfat = "Margem Líquida";
    nIns_bascal = 0;
    nIns_alqfat = 0;
    nIns_vlrfat = nMargemTotal;
    gravaMemoriaCalc();
    
    nMargemIndiv = nMargemTotal / nQtdPed;
    ArreDondarValor(nMargemIndiv,2);
    @Grava Memória@
    aIns_nomfat = "Margem Por item";
    nIns_bascal = nMargemTotal;
    nIns_alqfat = nQtdPed;
    nIns_vlrfat = nMargemIndiv;
    gravaMemoriaCalc();
    @ Conforme Carlos, a margem deverá ser calculada sobre o total e não o individual - rubens @
    @nPerMar = (nMargemIndiv / nPreUni) * 100;@       
    nPerMar = ((nMargemTotal / nTotalProduto) *100);
    ArreDondarValor(nPerMar,2);
    @Grava Memória@
    aIns_nomfat = "Resultado Margem -----------------------";
    nIns_bascal = nMargemTotal;
    nIns_alqfat = nTotalProduto;
    nIns_vlrfat = nPerMar;
    gravaMemoriaCalc();
  }
  
  se (nMargemIndiv>99999999.99)
     nMargemIndiv=99999999.99;
  se (nMargemIndiv<-99999999.99)
     nMargemIndiv=-99999999.99;
     
  se (nPerMar > 999.99)
    nPerMar = 999.99;
  se (nPerMar < -999.99)
    nPerMar = -999.99;   
}

funcao gravaMemoriaCalc();{
  se (nParamSalvaLog=1){
    CurTMemCal.SQL "select USU_SEQMEM from USU_TMEMCAL \
                    where USU_TIPMEM = :aIns_tipmem \
                      and USU_CODEMP = :nIns_codemp \
                      and USU_CODFIL = :nIns_codfil \
                      and USU_CHVORI = :aIns_chvori \ 
                    Order by USU_SEQMEM desc ";
    CurTMemCal.AbrirCursor();
    nIns_seqmem = 0;
    se (CurTMemCal.Achou)
      nIns_seqmem = CurTMemCal.USU_SEQMEM;
    CurTMemCal.FecharCursor();
    nIns_seqmem++;
                      
    ExecSql "INSERT INTO USU_TMEMCAL ( \
                     USU_TIPMEM,   USU_CODEMP, \
                     USU_CODFIL,   USU_CHVORI, \
                     USU_SEQMEM,   USU_NOMFAT, \
                     USU_BASCAL,   USU_ALQFAT, \
                     USU_VLRFAT) \
                VALUES ( \
                  :aIns_tipmem, :nIns_codemp, \
                  :nIns_codfil, :aIns_chvori, \
                  :nIns_seqmem, :aIns_nomfat, \
                  :nIns_bascal, :nIns_alqfat, \
                  :nIns_vlrfat) ";
  }
}

funcao limpaMemoriaCalc();{                   
  se (nParamSalvaLog=1)
    ExecSql "Delete from USU_TMEMCAL \
             where USU_CodEmp = :nIns_codemp \
               and USU_CodFil = :nIns_codfil \
               and USU_TipMem = :aIns_TipMem \
               and USU_ChvOri like :aIns_chvori";
}