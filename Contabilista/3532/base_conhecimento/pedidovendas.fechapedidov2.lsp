Definir Funcao fGeraLog();
Definir Alfa aMsgCar;
Definir Data dDatAtu;
Definir Alfa aDatSis;
Definir Alfa aHorSis;
Definir alfa aMensagemProcesso;                                  
Definir alfa aCodCpg;
Definir alfa aMsg;                       
definir alfa aAux;                                        
Definir alfa aEnter;       
Definir alfa aResEst;                    
Definir alfa aTipFat;   
Definir alfa aAltCFr;                       
Definir alfa aTnsPro;            
Definir alfa aCodProEst;
Definir alfa aCodDepEst;
Definir data dDatPrv;
Definir alfa aCifFob;
Definir alfa aSomFre;
Definir alfa aCodRoe;
Definir alfa aAprVen;
Definir alfa aAprFin;
Definir alfa aCplipd;
Definir alfa aQtdPed;
Definir alfa aSldEst;
Definir alfa aNumped;
Definir alfa aCodEmp;
Definir alfa aCodFil;
Definir alfa aSeqObs;
Definir alfa aCurPri;
Definir alfa aCodPro;
Definir alfa aCplIpd;
Definir alfa aCodDep;
Definir alfa aSldEst;
Definir Alfa aTnsLibVen;
Definir alfa aTnsLibFin;
Definir data dDatPrv;
Definir alfa aPedCli;

Definir Cursor CurE120PED;
Definir Cursor CurE066FPG;
Definir Cursor CurE120IPD;
Definir Alfa aCurE120IPD;
Definir Cursor CurE008CEP;
Definir Cursor CurE073Tra;
Definir Cursor CurE001TNS;
Definir Cursor CurFpgCpgTra;
Definir Cursor CurValEst;
Definir Cursor CurE085Cli;
Definir Cursor CurE120OBS;

definir Funcao ValidaFpgCpgTra();
Definir Funcao validaEstoque();
Definir Funcao validaMedidasBike();
Definir Funcao AjustaRotaEntrega();
Definir Funcao aprovarFinanceiro();
Definir Funcao aprovarVendas();
Definir Funcao aprovaPedido();
@Definir Funcao alteraSalvaPedido();@


Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_11 wsPedido;
Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidosEmGrade wsPedido2;

Definir interno.com.senior.cwb.utils.reservaEstoque wsReservaEstoque;
Definir interno.com.senior.cwb.pedidoVendas.equiparaItensPedido wsEquiparaItens;
Definir interno.com.senior.cwb.pedidoVendas.cotarFrete wsCotaFrete;
Definir interno.com.senior.G5.co.ger.sid.Executar wsAcaoSid;
Definir interno.com.senior.cwb.utils.liberaPedido wsLiberaPedido;
Definir interno.com.senior.cwb.pedidoVendas.aprovaFinanceiro wsAprovaFIN;  
Definir interno.com.senior.cwb.pedidoVendas.aprovaVendas wsAprovaVEN;
definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_11 wsPedido;

Definir Alfa aCodEmp;
Definir Alfa aCodFil;
Definir Alfa aNumPed;
Definir Alfa aSeqIpd;

nStatusProcesso = 1;
aMensagemProcesso = "Pedido fechado com sucesso!";
CaracterParaAlfa(13,aEnter);

nCodUsu = Codusu;
nCodEmp = fechaPedido_v2.CodEmp;
nCodFil = fechaPedido_v2.CodFil;
nNumPed = fechaPedido_v2.NumPed;
isVendaRapida = fechaPedido_v2.isVendaRapida;

IntParaAlfa(nNumPed,aNumped);
IntparaAlfa(nCodEmp,aCodEmp);
IntParaAlfA(nCodFil,aCodFil);
  
CurE120PED.SQL "Select CodFpg,CodTra,CodCpg,Tnspro,  \
                       SitPed,VlrFre,SomFre,VlrFrd,  \
                       CifFob,DatPrv,USU_Resest,     \
                       USU_TipFat,USU_AltCfr,CodRoe, \
                       CodCli,Codrep,PedCli, VlrBpr  \
                  from E120PED                       \
                 where numPed=:nNumPed               \
                   and CodFil=:nCodFil               \
                   and CodEmp=:nCodEmp ";
CurE120PED.AbrirCursor();
Se (CurE120PED.AChou) {
  nCodRep = CurE120PED.CodRep;
  nCodFpg = CurE120PED.CodFpg;
  nCodtra = CurE120PED.CodTra;
  aCodCpg = CurE120PED.CodCpg;
  aPedCli = CurE120PED.PedCli;
  aResEst = CurE120PED.USU_ResEst;
  aTipFat = CurE120PED.USU_TipFat;
  aTnsPro = CurE120PED.TnsPro;
  nSitPed = CurE120PED.SitPed;
  nVlrFre = CurE120PED.VlrFre;
  aSomFre = CurE120PED.SomFre;
  nVlrFrd = CurE120PED.VlrFrd;
  aCifFob = CurE120PED.CifFob;
  dDatPrv = CurE120PED.DatPrv;
  aCodRoe = CurE120PED.CodRoe;
  nCodCli = CurE120PED.CodCli;
  aAltCFr = CurE120PED.USU_AltCfr;
  nVlrBpr = CurE120PED.VlrBpr;
}
CurE120PED.FecharCursor();

/*  
CurE066FPG.SQL "Select CodFpg            \
                  from USU_VE066FPG      \
                 where codemp=:nCodEmp   \
                   and codfpg=:nCodFpg   \
                   and codUsu=:nCodUsu   \
                   AND ((USALOJ='S' AND :isVendaRapida=1) OR :isVendaRapida=0)";
CurE066FPG.AbrirCursor();
Se (CurE066FPG.NaoAchou){
  IntParaAlfa(nCodFpg,aMsg);
  aMensagemProcesso = "Seu usuário não tem acesso a forma de pagamento código "+aMsg+" verifique com seu supervisor antes de continuar!";
  nStatusProcesso=0;
}
CurE066FPG.FecharCursor();
*/
  
Se (nStatusProcesso=1){
  @Validar Cruzamento Forma, Condição e Transportadora@
  ValidaFpgCpgTra();
}

Se (nCodFil = 1)
{
  AjustaRotaEntrega();
}

/*  
Se (nStatusProcesso=1){
  
  @Validar Saldo de Estoque@
  aMsg="";
  CurE120IPD.SQL "select E120IPD.codpro,E120IPD.coddep,E120IPD.qtdped,E120IPD.seqIpd   \
                    from E120IPD, E001TNS \ 
                   where E120IPD.codEmp = :nCodEmp \
                     and E120IPD.CodFil = :nCodFil \
                     and E120IPD.NumPed = :nNumped \
                     and e001tns.codemp = E120IPD.codemp  \
                     and e001tns.codtns = E120IPD.tnspro  \
                     and Coalesce(e001tns.USU_VALEST,'S') <> 'N'\
                Order by E120IPD.SeqIpd";
  CurE120IPD.AbrirCursor();
  Enquanto (CurE120IPD.Achou)
  {
    aCodProEst = CurE120IPD.CodPro;
    nQtdPedEst = CurE120IPD.QtdPed;
    aCodDepEst = CurE120IPD.CodDep;

    validaEstoque();
    
    CurE120IPD.Proximo();
  }
  CurE120IPD.FecharCursor();
  
  Se (aMsg <> ""){ @ Encontrou algum erro de estoque para algum item @
    Se (aResEst <> "S") { @ Se não estiver marcado para reserva estoque @
      Mensagem(Retorna,aMsg); @ Retorna os itens com erro em tela, mas segue o processo @
    } Senao {
      nStatusProcesso = 0;
      aMensagemProcesso = aMsg;
    }
  }
}
*/
  
Se (nStatusProcesso=1){   
  wsEquiparaItens.CodEmp = nCodEmp;
  wsEquiparaItens.CodFil = nCodFil;
  wsEquiparaItens.NumPed = nNumPed;
  wsEquiparaItens.sitped = nSitPed;
  wsEquiparaItens.CodTns = aTnsPro;
  wsEquiparaItens.Executar();
  aMsg = wsEquiparaItens.ErroExecucao;
  LimpaEspacos(aMsg);
  se (aMsg<>""){
    nStatusProcesso = 0;
    aMensagemProcesso="Houve um erro ao equiparar os itens do pedido. Detalhes: "+aMsg;
  } senao {
    nStatus = wsEquiparaItens.statusProcesso;
    se (nStatus=0){
      aMensagemProcesso = wsEquiparaItens.MensagemProcesso;
      nStatusProcesso = wsEquiparaItens.statusProcesso;
    }  
  }
}
  
Se (nStatusProcesso=1){   
  validaMedidasBike(); 
}
  
Se (nStatusProcesso=1){

  Se (isVendaRapida <> 1){
    nVlrFreOld = nVlrFre;
    nVlrFrdOld = nVlrFrd;
    wsCotaFrete.CodEmp = nCodEmp;
    wsCotaFrete.CodFil = nCodFil;
    wsCotaFrete.NumPed = nNumPed;
    wsCotaFrete.CodTra = nCodTra;
    wsCotaFrete.SomFre = aSomFre;
    wsCotaFrete.VlrFre = nVlrFre;
    wsCotaFrete.VlrFrd = nVlrFrd;
    wsCotaFrete.CifFob = aCifFob;
    wsCotaFrete.DatPrv = dDatPrv;
    wsCotaFrete.Executar();
    
    aMsg = wsCotaFrete.erroExecucao;
    LimpaEspacos(aMsg);
    
    Se (aMsg<>""){
      aMensagemProcesso = "Houve um erro ao cotar o frete para o pedido. Detalhes do erro: "+aMsg;
      nStatusProcesso=0;
    } Senao {
      nStatus = wsCotaFrete.statusProcesso;
      Se (nStatus<>1){
        nStatusProcesso = 0;
        aMensagemProcesso = wsCotaFrete.MensagemProcesso;
      } Senao {
        Se (aAltCFr<>"S"){
          aSomFre = wsCotaFrete.SomFre;
          aCifFob = wsCotaFrete.CifFob;
        }
        
        nVlrFreCalc = wsCotaFrete.VlrFre;
        nVlrFre = wsCotaFrete.VlrFre;
        nVlrFrd = wsCotaFrete.VlrFrd;
        dDatPrv = wsCotaFrete.DatPrv;
        
        Se (aSomFre="N")
          nVlrFre = 0;
      }
    }
    
    Se ((nStatusProcesso=1) e ((nVlrFreOld <> nVlrFre) ou (nVlrFrdOld <> nVlrFrd))){
      nRetorna = Mensagem(Retorna,"Houve alteração no valor do frete. Você deseja gerar aprovação mesmo assim? [&Sim,Não]");
      
      Se (nRetorna=1){
        nStatusProcesso=0;
        aMensagemProcesso="Processo abortado.";
      } Senao {
        nVlrLiq = nVlrBpr + nVlrFre;
        ExecSQlEx("Update E120PED            \
                      set VlrFre = :nVlrFre, \
                          VlrFrd = :nVlrFrd, \
                          SomFre = :aSomFre, \
                          CifFob = :aCifFob, \
                          DatPrv = :dDatPrv, \
                          VlrLiq = :nVlrLiq  \
                    where CodEmp = :nCodEmp  \
                      and codFil = :nCodFil  \
                      and numPed = :nNumPed ",nErro,aAux);
        Se (nErro<>0){
          nStatusProcesso=0;
          aMensagemprocesso = "Houve um erro ao tentar atualizar os valores de frete. Detalhes: "+aAux;
        }
      }
    }
  }
} 
   
Se (nStatusProcesso=1)
{
  Se (aResest="N")
  {
    ExecSql"UPDATE E120IPD set RESEST='N' WHERE CODEMP = :nCodEmp and CODFIL = :nCodFil and NUMPED=:nNumPed ";
  }
  
  /*  
  Se (nCodFil = 1)
  {
    AjustaRotaEntrega();
  }
  */
}

@ Inicia o Processo de Fechamento do Pedido @  
Se (nStatusProcesso = 1)
{
  Se (nCodFil <> CodFil){
    TrocaEmpresaFilial(nCodEmp,nCodFil);
  }
    
  @-- consistir frete --@
  Se ((aSomFre = "N") e (aCifFob = "C") e (nVlrFre > 0) e (nVlrFrd <>0))
  {
    ExecsqlEx ("Update E120PED \
                   set VlrFre = 0 \
                 where CodEmp = :nCodEmp \
                   and CodFil = :nCodFil \
                   and NumPed = :nNumPed", nErro, aAux);
    Se (nErro <> 0)
    {
      nStatusProcesso = 27;
      aMensagemProcesso = "Houve um erro ao tentar atualizar os valores de frete. Detalhes: " + aAux; 
    }
  } 

   
  @ Fechar pedido @    
  wsPedido.pedido.opeExe = "A";
  wsPedido.pedido.codEmp = nCodEmp;
  wsPedido.pedido.codFil = nCodFil;
  wsPedido.pedido.numPed = nNumPed;
  wsPedido.pedido.fecPed = "S";
  
  wsPedido.ModoExecucao = 1;
  wsPedido.Executar();
  
  nRetPed = wsPedido.respostaPedido.tipRet;
  aMsg = wsPedido.RespostaPedido.msgRet;
      
  Se (aMsg<>"OK"){
    nStatusProcesso=0;
    aMensagemProcesso = "Houve um erro ao Fechar o Pedido. Detalhes: "+aMsg; 
  } Senao { 
    CurE120PED.Sql "Select AprVen,AprFin from USU_VDETPED Where Numped = :nNumped and CodEmp = :nCodEmp and CodFil = :nCodFil ";
    CurE120PED.AbrirCursor();
    Se (CurE120PED.Achou){
      aAprVen=CurE120PED.AprVen;
      aAprFin=CurE120PED.AprFin;
    }
    CurE120PED.FecharCursor();
  
    @ Reservar Estoque @      
    Se ((aResEst="S") e (aAprVen="S"))
    {      
      /*
      wsReservaEstoque.codEmp = nCodEmp;
      wsReservaEstoque.CodFil = nCodFil;
      wsReservaEstoque.NumPed = nNumPed;
      
      wsReservaEstoque.ModoExecucao = 3;
      wsReservaEstoque.Executar();
      */
      
      IntparaAlfa(nCodEmp,aCodEmp);  
      IntparaAlfa(nCodFil,aCodFil);  
      IntparaAlfa(nNumPed,aNumped);
        
      Se ((nCodEmp<>CodEmp) ou (nCodFil<>CodFil))
      {
        TrocaEmpresaFilial(nCodEmp,nCodFil);
      } 
      
      nVarRes = 0;
      CurE120IPD.Sql "select SeqIpd               \
                        from e120ipd              \
                       where ResEst = 'N'         \
                         and codemp =:nCodEmp     \
                         and codfil =:nCodFil     \
                         and numped =:nNumPed     \
                    ORDER BY SeqIpd";
      CurE120IPD.AbrirCursor(); 
      Enquanto (CurE120IPD.Achou)
      {
        nSeqIpd = CurE120IPD.SeqIpd;
        nVarRes++;

        wsPedido.pedido.opeExe = "A";
        wsPedido.pedido.codEmp = nCodEmp;
        wsPedido.pedido.codFil = nCodFil;
        wsPedido.pedido.numPed = nNumPed;
        
        wsPedido.pedido.produto.CriarLinha();
        wsPedido.pedido.produto.seqIpd = nSeqIpd;
        wsPedido.pedido.produto.resEst = "S"; 

        /*
        wsPedido.pedido.opeExe = "A";
        wsPedido.pedido.codEmp = nCodEmp;
        wsPedido.pedido.codFil = nCodFil;
        wsPedido.pedido.numPed = nNumPed;
        
        wsPedido.pedido.produto.seqIpd = nSeqIpd;
        wsPedido.pedido.produto.resEst = "S"; 
        
        wsPedido.ModoExecucao = 1;
        wsPedido.Executar(); 
        */       
        
        @nRetPed = wsPedido.respostaPedido.tipRet;@
        @aMsg = wsPedido.RespostaPedido.msgRet;@
        
        CurE120IPD.Proximo();
      } 
      CurE120IPD.FecharCursor();           
    }
    
    Se (nVarRes > 0)
    {
      wsPedido.ModoExecucao = 3;
      wsPedido.Executar();
    }
        
    Se (isVendaRapida=1)
    {
      Se (aAprVen<>"S")
      {
        aprovarVendas();
      }
      aprovaPedido();
      
      Se (aAprFin<>"S")
      {
        aMensagemProcesso="Pedido fechado, porém aguardando análise financeira!";
      } Senao 
      {
        aMensagemProcesso="Pedido fechado com sucesso!";
      }
    }  
  }
}
  
Se (nStatusProcesso=1){  
  aTnsLibVen="N";
  aTnsLibFin="N";
  CurE001TNS.SQL "Select USU_LIBFIN, USU_LIBVEN from E001TNS \
                  where CodEmp = :nCodEmp and CodTns = :aTnsPro ";
  CurE001TNS.AbrirCursor();
  se (CurE001TNS.Achou){
    aTnsLibFin = CurE001TNS.USU_LIBFIN;
    aTnsLibVen = CurE001TNS.USU_LIBVEN;
  }
  CurE001TNS.FecharCursor();
  
  se ((aTnsLibVen="S") e (aAprVen="N")){
    aprovarVendas();
  }
  
  se ((aTnsLibFin="S") e (aAprFin="N")){
    aprovarFinanceiro();
  }
  
} 
   
fechaPedido_v2.StatusProcesso = nStatusProcesso;
fechaPedido_v2.MensagemProcesso=aMensagemProcesso;

Funcao ValidaFpgCpgTra();{
  CurFpgCpgTra.SQl "SELECT USU_CODEMP FROM USU_TFPGCPGTRA \
                    WHERE USU_CODEMP = :nCodEmp \
                      AND USU_CODFPG = :nCodFpg ";
  CurFpgCpgTra.AbrirCursor();
  se (CurFpgCpgTra.Achou){
    CurFpgCpgTra.FecharCursor();
    @Verificar se tem alguma config para Condição - se tiver vamos validar para ter a Condição do pedido@
    CurFpgCpgTra.SQL "SELECT USU_CODEMP FROM USU_TFPGCPGTRA \
                      WHERE USU_CODEMP = :nCodEmp \
                        AND USU_CODFPG = :nCodFpg \
                        AND usu_codcpg > ' ' ";
    CurFpgCpgTra.AbrirCursor();
    se (CurFpgCpgTra.Achou){
      CurFpgCpgTra.FecharCursor();
      CurFpgCpgTra.SQL "SELECT USU_CODEMP FROM USU_TFPGCPGTRA \
                        WHERE USU_CODEMP = :nCodEmp \
                          AND USU_CODFPG = :nCodFpg \
                          AND usu_codcpg = :aCodCpg ";
      CurFpgCpgTra.AbrirCursor();
      se (CurFpgCpgTra.NaoAchou){
        aMensagemProcesso = "Para esta forma de pagamento não é possível utilizar a Condição de Pagamento informada neste pedido." + aEnter +
                            "Confirme as informações e tente novamente!" + aEnter +
                            "Dúvidas podem ser vistas com o setor Financeiro.";
        nStatusProcesso = 0;
      }
      CurFpgCpgTra.FecharCursor();  
    } senao {
      CurFpgCpgTra.FecharCursor();
    }  
    se (nStatusProcesso = 1){   
      @Verificar se tem alguma config para Transport - se tiver vamos validar para ter a transportadora do pedido@
      CurFpgCpgTra.SQL "SELECT USU_CODEMP FROM USU_TFPGCPGTRA \
                        WHERE USU_CODEMP = :nCodEmp \
                          AND USU_CODFPG = :nCodFpg \
                          AND usu_codtra > 0 ";
      CurFpgCpgTra.AbrirCursor();
      se (CurFpgCpgTra.Achou){
        CurFpgCpgTra.FecharCursor();
        CurFpgCpgTra.SQL "SELECT USU_CODEMP FROM USU_TFPGCPGTRA \
                          WHERE USU_CODEMP = :nCodEmp \
                            AND USU_CODFPG = :nCodFpg \
                            AND usu_codtra = :nCodTra ";
        CurFpgCpgTra.AbrirCursor();
        se (CurFpgCpgTra.NaoAchou){
          aMensagemProcesso = "Para esta forma de pagamento não é possível utilizar a Transportadora informada neste pedido." + aEnter +
                              "Confirme as informações e tente novamente!" + aEnter +
                              "Dúvidas podem ser vistas com o setor Financeiro.";
          nStatusProcesso = 0;
        }
        CurFpgCpgTra.FecharCursor();  
      } senao {
        CurFpgCpgTra.FecharCursor();
      } 
    }                      
  } senao {
    CurFpgCpgTra.FecharCursor();
  }                     
}

Funcao validaEstoque();{
  se ((aTipFat="T") e (nCodFil=4)){
    aCoddepEst = "104";
  }
  se (aTipFat <> "D") {
    @Validar Estoque@
    se ((aCodProEst<>"") e (nQtdPedEst > 0)){
      CurValEst.SQL"SELECT QTDEST, QTDBLO, QTDRES, QTDRAE  \
                      FROM E210EST \
                     WHERE CODEMP = :nCodEmp \
                       AND CODPRO = :aCodProEst    \
                       AND CODDEP = :aCoddepEst ";
      CurValEst.AbrirCursor();
      se (CurValEst.NaoAchou){
        aMsg = "Produto "+aCodProEst+" sem ligação com o depósito "+aCoddepEst+".";
      } senao {
        nQtdEst = CurValEst.QTDEST - CurValEst.QTDBLO - CurValEst.QTDRES - CurValEst.QTDRAE;
        nQtdSal = nQtdEst - nQtdPedEst;
        se (nQtdSal < 0){
          DecimalParaAlfa(nQtdPedEst,aAux);
          se (aMsg="")
            aMsg="Atenção!!!"+aEnter+
                 "O(s) produto(s) abaixo não possuem estoque suficiente:"+aEnter;
          aMsg = aMsg + aCodProEst+" Qtde Sol.: " + aAux;
          DecimalparaAlfa(nQtdEst,aAux);
          aMsg = aMsg + " Qtde Disp.: "+aAux+". Depósito "+aCoddepEst+aEnter;
        }
      }
      CurValEst.FecharCursor();
    }
  }  
}

Funcao validaMedidasBike();{
  se (nCodTra = 386){
    aMsg="";
    nTemLim=0;
    nTemHig=0;
    CurE120IPD.SQl "SELECT \ 
                    	e120ipd.QTDPED, \
                    	e075pro.VOLPRO, \
                    	e075pro.ALTPRO, \
                    	e075pro.COMPRO, \
                    	e075pro.LARPRO, \
                    	e075pro.PESBRU, \
                    	e075pro.CODORI, \
                    	E075pro.despro  \
                    FROM E120IPD, e075pro \
                    Where e075pro.CODEMP=e120ipd.codemp \
                      AND e075pro.CODPRO=e120ipd.CODPRO \
                      and e120ipd.CODEMP=:nCodEmp \
                      AND e120ipd.CODFIL=:nCodFil \
                      AND e120ipd.numped=:nNumPed ";
    CurE120IPD.AbrirCursor();
    nVolPed=0;
    nPesPed=0;
    Enquanto (CurE120IPD.Achou){
      se ((CurE120IPD.CodOri = "LIM") ou (CurE120IPD.CodOri="LIL"))
        nTemLim=1;
      se ((CurE120IPD.CodOri = "MER") ou (CurE120IPD.CodOri="MEL"))
        nTemHig=1;
      nVolPed = nVolPed + (CurE120IPD.QtdPed * CurE120IPD.VolPro);
      nPesPed = nPesPed + (CurE120IPD.QtdPed * CurE120IPD.Pesbru);
      se ((CurE120IPD.AltPro > 0.6) ou (CurE120IPD.LarPro > 0.6) ou (CurE120IPD.ComPro > 0.6))
        aMsg = aMsg + aEnter + " - Produto "+CurE120IPD.DesPro + " com alguma das medidas (LxAxC) maior que 60cm.";   
      CurE120IPD.Proximo();
    }
    CurE120IPD.FecharCursor();
    ArredondarValor(nVolPed,4);
    Arredondarvalor(nPesPed,2);
    se (nPesPed > 50)
      aMsg = aMsg + aEnter+" - Peso total dos itens do pedido acima de 50kg.";
    se (nVolPed > 0.6)
      aMsg = aMsg + aEnter+" - Volume total dos itens do pedido acima de 60cm³.";
    se ((nTemHig = 1) e (nTemLim=1)){
      aMsg = aMsg + aEnter+" - Produtos de Higiene e Limpeza não podem ser entregues junto por Bicicleta.";
    }
    se (aMsg <> "" ){
      aMensagemProcesso = "Entrega por Bicicleta não permitida para este pedido. "+aEnter+aEnter+"Motivos:"+aEnter+aMsg;
      nStatusProcesso = 0;
    }
  }
}

Funcao AjustaRotaEntrega();{
  nValidaRota=1;                
  CurE085Cli.SQL "SELECT codroe FROM e085cli WHERE codroe <> ' ' and codcli = :nCodCli ";
  CurE085Cli.AbrirCursor();
  se (CurE085Cli.Achou){
    se (aCodRoe = CurE085Cli.CodRoe)
      nValidaRota=0;
  }
  CurE085Cli.FecharCursor();
  LimpaEspacos(aCodRoe);
  se ((nValidaRota=1) e (nCodTra>0)){
    @Alterado em 17/04/2025 devido a tarefa 331623@
    aAux="Código da Rota não localizado";
    @--Incluido transportadora 235 conforme chamado 331623 - 25/04/25 --@
    se ((nCodTra=1) ou (nCodTra=274) ou (nCodTra=235)){
      @Validar a rota no CEP de Entrega@
      aAux = "Não existe rota informada para o CEP de entrega deste pedido! Verifique com o setor de cadastro!";
      SQL_Criar(aCurE120IPD);
      SQL_UsarAbrangencia(aCurE120IPD, 0);
      SQL_UsarSQLSenior2(aCurE120IPD, 0);
      SQL_DefinirComando(aCurE120IPD,"SELECT \ 
                                          CASE WHEN E073RED.CODTRA > 0 THEN E073RED.CEPTRA \
                                               WHEN E120PED.SEQENT > 0 THEN E085ENT.CEPENT \
                                               WHEN E085CLI.CEPENT > 0 THEN E085CLI.CEPENT \
                                               ELSE E085CLI.CEPCLI  \         
                                          END AS E085CLI_CEPENT \
                                      FROM e120ped            \
                                      INNER JOIN E085CLI ON E085CLI.CODCLI = E120PED.CODCLI \
                                      INNER JOIN E085HCL ON E085HCL.CODEMP = e120ped.CODEMP AND E085HCL.CODFIL = e120ped.CODFIL AND E085HCL.CODCLI = E120PED.CODCLI \
                                      LEFT  JOIN E085ENT ON E085ENT.CODCLI = E120PED.CODCLI AND E085ENT.SEQENT = E120PED.SEQENT \
                                      LEFT  JOIN E073TRA ON E073TRA.CODTRA = E085HCL.CODTRA          \
                                      LEFT  JOIN E073TRA E073RED ON E073RED.CODTRA = E085HCL.CODRED  \
                                      WHERE E120PED.CODEMP = :nCodEmp \
                                        AND E120PED.CODFIL = :nCodFil \
                                        AND E120PED.NUMPED = :nNumPed "); 
      SQL_DefinirInteiro(aCurE120IPD,"nCodEmp", nCodEmp);
      SQL_DefinirInteiro(aCurE120IPD,"nCodFil", nCodFil);
      SQL_DefinirInteiro(aCurE120IPD,"nNumPed", nNumPed);
      SQL_AbrirCursor(aCurE120IPD);
      se (SQL_EOF(aCurE120IPD) = 0) {
        SQL_RetornarInteiro(aCurE120IPD,"E085CLI_CEPENT", nCEPENT);
        CurE008CEP.SQL "Select USU_CODROE FROM E008CEP \
                        where :nCEPENT bEtween CEPINI and CEPFIM \
                          and USU_CODROE <> ' ' \
                        Order by USU_CodRoe desc ";
        CurE008CEP.AbrirCursor();
        Se (CurE008CEP.Achou){
          aCodRoe = CurE008CEP.USU_CODROE;
        }                
        CurE008CEP.FecharCursor();                
      }
      Sql_fecharcursor(aCurE120IPD);
      Sql_Destruir (aCurE120IPD);
    } senao {
      @Validar a rota na transportadora @
      CurE073Tra.SQL "Select USU_CODROE from E073TRA where CODTRA = :nCodTra and USU_CODROE <> ' ' ";
      CurE073Tra.AbrirCursor();
      Se (CurE073Tra.Achou){
        aCodRoe = CurE073Tra.USU_CODROE; 
      }
      CurE073Tra.FecharCursor();
      aMsg = "Não existe rota informada para a Transportadora deste pedido! Verifique com o setor de cadastro!";
    } 
  }
  se (nValidaRota=1){ 
    se ((aCodRoe<>" ") e (aCodRoe <> "")){
      @iniciartransacao();@
      se (nNumPed<>1114209) 
      ExecSql "Update E120PED            \
                  set CODROE = :aCodRoe, \
                                seqRoe=1 \ 
                Where CODEMP = :nCodEmp  \
                  AND CODFIL = :nCodFil  \
                  and NUMPED = :nNumPed";
      @finalizartransacao();@
    } senao {
      aMensagemProcesso = aAux;
      nStatusProcesso = 0;
    }  
  }
}

Funcao aprovarVendas();{
  wsAprovaVEN.codemp = nCodEmp;
  wsAprovaVEN.codFil = nCodfil;
  wsAprovaVEN.NumPed = nNumPed;
  wsAprovaVEN.Executar();
  aMsg = wsAprovaVEN.ErroExecucao;
  LimpaEspacos(aMsg);
  se (aMsg<>""){
    nStatusProcesso = 0;
    aMensagemProcesso = aMsg;
  } senao {
    nStatus = wsAprovaVEN.statusProcesso;
    se (nStatus <> 1){
      nStatusProcesso = 0;
      aMensagemProcesso = wsAprovaVEN.mensagemProcesso;
    }
  }
}

Funcao aprovarFinanceiro();{
  wsAprovaFIN.codEmp = nCodEmp;
  wsAprovaFIN.codFil = nCodFil;
  wsAprovaFIN.numped = nNumPed;
  wsAprovaFIN.Executar();
  aMsg = wsAprovaFIN.ErroExecucao;
  LimpaEspacos(aMsg);
  se (aMsg<>""){
    nStatusProcesso = 0;
    aMensagemProcesso = aMsg;
  } senao {
    nStatus = wsAprovaFIN.statusProcesso;
    se (nStatus <> 1){
      nStatusProcesso = 0;
      aMensagemProcesso = wsAprovaFin.mensagemProcesso;
    }
  }
}

Funcao aprovaPedido();{
  se (isVendaRapida<>1){
    SQL_Criar(aCurPri);
    SQL_UsarAbrangencia(aCurPri,0);
    SQL_UsarSQLSenior2(aCurPri,0);
    SQL_DefinirComando(aCurPri,"SELECT numped, \
                                  	   codpro, \
                                  	   cplipd, \
                                  	   coddep, \
                                  	   qtdped, \
                                  	   (SELECT sum(e210est.qtdest -  \
                                                   (e210est.qtdblo + \ 
                                                    e210est.qtdres + \ 
                                                    e210est.qtdrae)) sldest  \  
                                         FROM e210est                        \
                                         WHERE e210est.CODEMP=:nCodEmp \   
                                           AND e210est.CODPRO=ori.CODPRO \ 
                                           AND e210est.CODDER=ori.CODDER \ 
                                           AND e210est.CODDEP=ori.CODDEP) AS sldest \
                               FROM ( \
                                 SELECT E120IPD.NUMPED, \
                                	     E120IPD.CODPRO, \
                                       E120IPD.CODDER, \
                                       E120IPD.CPLIPD, \
                                       sum(E120IPD.QTDPED) as qtdped, \
                                       E120IPD.CODDEP, \
                                       (SELECT sum(e210est.qtdest- \
                                                 (e210est.qtdblo +  \
                                                  e210est.qtdres +  \
                                                  e210est.qtdrae)) sldest    \
                                       FROM e210est                         \
                                       WHERE e210est.CODEMP=e120ipd.CODEMP  \
                                         AND e210est.CODPRO=e120ipd.CODPRO  \
                                         AND e210est.CODDER=e120ipd.CODDER  \
                                         AND e210est.CODDEP=e120ipd.CODDEP) AS sldest \
                                FROM e120ped \
                                INNER JOIN E120IPD  \
                                   ON E120IPD.CODEMP = E120PED.CODEMP  \
                                  AND E120IPD.CODFIL = E120PED.CODFIL  \
                                  AND E120IPD.NUMPED = E120PED.NUMPED  \
                                  AND e120ipd.SITIPD = 1 \
                                WHERE E120PED.CODEMP=:nCodEmp \
                                  AND E120PED.CODFIL=:nCodFil \
                                  and e120ped.numped=:nNumPed \ 
                                  and e120ipd.coddep = '104'  \
                                GROUP BY E120IPD.NUMPED,            \
                                	     E120IPD.CODPRO,              \
                                	      e120ipd.CODDER,             \
                                       E120IPD.CPLIPD,              \
                                       E120IPD.CODDEP               \
                              ) ori  \
                              WHERE (SELECT sum(e210est.qtdest -   \
                                                   (e210est.qtdblo +        \
                                                    e210est.qtdres +        \
                                                    e210est.qtdrae)) sldest \   
                                         FROM e210est                     \   
                                         WHERE e210est.CODEMP=1           \
                                           AND e210est.CODPRO=ori.CODPRO  \
                                           AND e210est.CODDER=ori.CODDER  \
                                           AND e210est.CODDEP=ori.CODDEP) < 0");
    SQL_DefinirInteiro(aCurPri,"nCodEmp",nCodEmp);
    SQL_DefinirInteiro(aCurPri,"nCodFil",nCodFil);
    SQL_DefinirInteiro(aCurPri,"nNumPed",nNumPed);
    SQL_AbrirCursor   (aCurPri);
    aMsg="";
    Enquanto(SQL_EOF(aCurPri)=0){
      SQL_RetornarAlfa (aCurPri,"CODPRO",aCodPro);
      SQL_RetornarAlfa (aCurPri,"CPLIPD",aCplipd);
      SQL_RetornarAlfa (aCurPri,"CODDEP",aCodDep);
      SQL_RetornarFlutuante(aCurPri,"QTDPED",nQtdPed);
      SQL_RetornarFlutuante(aCurPri,"sldest",nSldEst);
      ConverteMascara(1,nQtdPed,aQtdPed,"ZZZ.ZZZ.ZZ9");
      LimpaEspacos(aQtdPed);
      ConverteMascara(1,nSldEst,aSldEst,"#-#ZZZ.ZZZ.ZZ9");
      LimpaEspacos(aSldEst);
      LimpaEspacos(aCplipd);
      aMsg = aMsg+aEnter+" Produto "+aCodPro+"-"+aCplipd+" sem saldo em estoque no depósito "+aCodDep+", saldo atual "+aSldEst+" qtde pedida "+aQtdPed+".";
      
      SQL_Proximo(aCurPri);  
    }
    SQL_FecharCursor(aCurPri);
    SQL_Destruir(aCurPri);
    se (aMsg<>""){
      aMsg = "Atenção, o(s) produto(s) abaixo estão com saldo negativo:" + aEnter + 
             aMsg + aEnter + aEnter +
             "Reabilite o pedido para poder editar as quantidades solicitadas!";
      nStatusProcesso=0;
      aMensagemProcesso = aMsg;
    }
    se (nStatusProcesso=1){
      @Validar Saldo de Estoque@
      CurE120IPD.SQL "select codpro,coddep,qtdped,seqIpd from E120IPD , E001TNS \ 
                      where E120IPD.codEmp = :nCodEmp \
                        and E120IPD.CodFil = :nCodFil \
                        and E120IPD.NumPed = :nNumped \
                        and E120IPD.RESEST = 'N' \
                        and e001tns.codemp = E120IPD.codemp \
                        and e001tns.codtns = E120IPD.tnspro \
                        and Coalesce(e001tns.USU_VALEST,'S') != 'N' \
                      Order by E120IPD.SeqIpd ";
      CurE120IPD.AbrirCursor();
      aMsg="";
      Enquanto (CurE120IPD.Achou){
        aCodProEst = CurE120IPD.CodPro;
        nQtdPedEst = CurE120IPD.QtdPed;
        aCodDepEst = CurE120IPD.CodDep;
        
        validaEstoque();
        
        CurE120IPD.Proximo();
      }
      CurE120IPD.FecharCursor();
      se (aMsg<>""){
        nStatusProcesso = 0;
        aMensagemProcesso = aMsg;
      } 
    }                  
  }
  
  se (nStatusProcesso=1){
    wsLiberaPedido.CodEmp = nCodEmp;
    wsLiberaPedido.CodFil = nCodFil;
    wsLiberaPedido.NumPed = nNumPed;
    wsLiberaPedido.SeqObs = 0;
    wsLiberaPedido.Status = "L";
    wsLiberaPedido.ObsApr = "Liberado pelo Cliente [Televendas].";
    wsLiberaPedido.Origem = "C";
    wsLiberaPedido.Executar();
    nStatusRetorno = wsLiberaPedido.StatusProcesso;
    aMsg = wsLiberaPedido.MensagemProcesso;
    se (nStatusRetorno <> 1){
      nStatusProcesso = 0;
      aMensagemProcesso = aMsg;
    }
  }  
}


/*
Funcao fGeraLog();
{
  Definir Cursor cE000LOG;
  Definir Numero nUsuGer;
  cE000LOG.SQL"SELECT SeqLog                 \
                 FROM E000LOG                \
                WHERE NomTab = 'FECHA_PED'   \
                  AND TipLog = 'I'           \
             ORDER BY SeqLog DESC";
  cE000LOG.AbrirCursor();
  Se (cE000LOG.Achou)
  {
    nSeqLog = cE000LOG.SeqLog;
  }
  cE000LOG.FecharCursor();
  nSeqLog++;
  
  ExecSQL"INSERT INTO E000LOG (NOMTAB, SEQLOG, TIPLOG, CHATAB, NOMFRM, DESLOG,  \
                               USUGER, DATGER, HORGER)                          \
                       VALUES ('FECHA_PED', :nSeqLog, 'I', '', '', :aMsgCar,    \
                               :nUsuGer, :dDatGer, :nHorGer)";
}  
*/
