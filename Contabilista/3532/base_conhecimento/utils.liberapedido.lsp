Definir numero nCodEmp;
Definir numero nCodFil;
Definir numero nNumPed;
Definir numero nCodTra;
Definir numero nCEPENT;
Definir alfa   aStatus;
Definir alfa   aObsApr;
Definir alfa   aOrigem;      @ @
Definir alfa   aAux;
Definir numero nStatusProcesso;
Definir alfa   aMensagemProcesso;
Definir alfa   aMsg;
Definir alfa   aNumPed;  
Definir alfa   aCodEmp;
Definir alfa   aCodFil;
Definir alfa   aSeqObs;
Definir alfa   aSeqIpd;
Definir alfa   aCodTns;
Definir alfa   aCurPri;
Definir alfa   aTipFat;
Definir Alfa   aCodRoe;
Definir Alfa   aCurE120IPD;

Definir cursor CurE120OBS;
Definir cursor CurE120IPD;
Definir Cursor CurE066FPG;
Definir Cursor CurE008CEP;
Definir Cursor CurE120PED;
Definir Cursor CurE073Tra;
Definir Cursor cE120PED;

Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_11 wsPedido;
Definir interno.Com.senior.g5.co.mcm.ven.pedidos.CancelarPedidosBloqueados wsCancela;
Definir interno.com.senior.g5.co.ger.sid.Executar wsAcaoSid;
Definir interno.com.senior.cwb.frete.registraOcorrencia wsRegOcor;
Definir interno.com.senior.cwb.utils.reservaEstoque wsReservaEstoque;

  nStatusProcesso=1;
  aMensagemProcesso="Processado com Sucesso.";
  
  nCodEmp = liberaPedido.CodEmp;
  nCodFil = liberaPedido.CodFil;
  nNumped = liberaPedido.Numped;
  nSeqObs = liberaPedido.SeqObs;
  aStatus = liberaPedido.Status;
  aObsApr = liberaPedido.ObsApr;
  aOrigem = LiberaPedido.Origem;
  LimpaEspacos(aObsApr);
  se ((aStatus<>"L") e (aStatus<>"C")){
    nStatusProcesso=0;
    aMensagemProcesso="Valor inválido enviado no campo status, envia 'L' para liberar e 'C' para cancelar.";
  }       
  se (aObsApr = ""){
    se (aOrigem="W")
      aObsApr = "Liberado no WebConta";
    se (aOrigem="C")
      aObsApr = "Liberado pelo Cliente";
  }
   
  se ((nCodEmp<>CodEmp) ou (nCodFil<>CodFil)){
    TrocaEmpresaFilial(nCodEmp,nCodFil);
  }
  se (aStatus = "L"){
    @Se origem Diferente de W - WebConta validar status das aprovações interna@
    se (aOrigem<>"W"){
      CurE120OBS.SQL " select OBSPED,AREOBS from e120obs where SITOBS='G' and AREOBS='VEN' and APRRPR IN('N') and codemp = :nCodEmp and codfil =:nCodFil and numped = :nNumped ";
      CurE120OBS.AbrirCursor();
      se (CurE120OBS.Achou){
        aMsg = CurE120OBS.OBSPED;
        aMensagemProcesso= "Pedido não pode ser aprovado pelo cliente. Motivo: "+aMsg;
        nStatusProcesso=0;
      }
      CurE120OBS.FecharCursor();
    }
    IntParaAlfa(nNumped,aNumPed);
    IntParaAlfa(nCodEmp,aCodEmp);
    IntParaAlfa(nCodFil,aCodFil);
    se (nStatusProcesso=1){
      se ((aOrigem="W") e (nSeqObs>0))
        aAux = "PCP";
      se ((nSeqObs = 0) e (aOrigem<>"W")){
        CurE120OBS.SQL " SELECT SEQOBS FROM E120OBS WHERE SITOBS='G' AND aprrpr='N' AND CODMOT=212 AND AREOBS='CPR' AND CODEMP=:nCodEmp AND CODFIL=:nCodFil AND NUMPED=:nNumPed order by SEQOBS desc ";
        CurE120OBS.AbrirCursor();
        se (CurE120OBS.Achou){
          nSeqObs = CurE120OBS.SEQOBS;
          aAux = "CPR";
        }
        CurE120OBS.FecharCursor();
      }
      se (nSeqObs > 0) {
        IntParaAlfa(nSeqObs,aSeqObs);
        wsAcaoSid.Sid.CriarLinha();
        wsAcaoSid.Sid.Param = "ACAO=SID.PED.AnalisarObsBloArea";
        wsAcaoSid.Sid.CriarLinha();
        wsAcaoSid.Sid.Param = "CODEMP="+aCodEmp;
        wsAcaoSid.Sid.CriarLinha();
        wsAcaoSid.Sid.Param = "CODFIL="+aCodFil;
        wsAcaoSid.Sid.CriarLinha();
        wsAcaoSid.Sid.Param = "NUMPED="+aNumPed;
        wsAcaoSid.Sid.CriarLinha();
        wsAcaoSid.Sid.Param = "SEQOBS="+aSeqObs;
        wsAcaoSid.Sid.CriarLinha();
        wsAcaoSid.Sid.Param = "AREEMP="+aAux;
        wsAcaoSid.Sid.CriarLinha();
        wsAcaoSid.Sid.Param = "AprRpr=S";
        wsAcaoSid.Sid.CriarLinha();
        aObsApr = "ObsSol="+aObsApr;
        wsAcaoSid.Sid.Param = aObsApr;
        wsAcaoSid.Executar();
    
        aMensagemProcesso = wsAcaoSid.Resultado;
        LimpaEspacos(aMensagemProcesso);
        se (aMensagemProcesso<>"OK"){
          nStatusProcesso=0;
        }
      }
    }     
    se ((aOrigem<>"W") e (nStatusProcesso=1)){
      aMensagemProcesso="Processado com sucesso.";
      ExecSql "update E120OBS SET CODMOT = 222 \
               WHERE SITOBS='G'      \
                 AND AREOBS='FIN'    \
                 and CODMOT > 0      \
                 AND CODEMP=:nCodEmp \
                 AND CODFIL=:nCodFil \
                 AND NUMPED=:nNumped \
                 AND aprrpr='N' ";
                 
      @Pegar o Tipo da Forma de pagamento@
      CurE066FPG.SQL "SELECT E066FPG.TipFpg,E066FPG.CodFpg,TnsPro,USU_TipFat FROM E120PED, E066FPG \
                      WHERE E120PEd.CODEMP=:nCodEmp       \
                        AND E120PED.CODFIL=:nCodFil       \
                        AND E120PED.NUMPED=:nNumPed       \
                        AND E120PED.CODEMP=E066FPG.CODEMP \
                        AND e120pED.CODFPG=E066FPG.CODFPG ";
      CurE066FPG.AbrirCursor();
      nTipFpg=0;
      nCodFpg=0;
      se (CurE066FPG.achou){
        nTipFpg = CurE066FPG.TipFpg;
        nCodFpg = CurE066FPG.CodFpg;
        aCodTns = CurE066FPG.TnsPro;
        aTipFat = CurE066FPG.USU_TipFat;
      }
      CurE066FPG.FecharCursor();
      @Quando Forma de pagto 6 - Boleto WEB ou Tipo da Forma de Pagamento A vista ou Cartão - Aprovar Bloqueios Padrão financeiro que o Sistema Bloqueia.@
      se ((nCodFpg=6) ou (nTipFpg=1) ou (nTipFpg=6) ou (nTipFpg=7) ou (nTipFpg=8) ou (nTipFpg=30) ou (nTipFpg=31) ou (aCodTns="90122") ou (aTipFat="O")){
        CurE120OBS.SQL "Select SeqObs from E120OBS \
                        Where CodMot = 0      \
                          AND CODEMP=:nCodEmp \
                          AND CODFIL=:nCodFil \
                          AND NUMPED=:nNumped \
                          AND SitObs = 'G'    \
                          AND AreObs = 'FIN'  ";
        CurE120OBS.AbrirCursor();
        Enquanto (CurE120OBS.Achou){
          nSeqObs = CurE120OBS.SeqObs;
          IntParaAlfa(nSeqObs,aSeqObs);
          wsAcaoSid.Sid.CriarLinha();
          wsAcaoSid.Sid.Param = "ACAO=SID.PED.AnalisarObsBloArea";
          wsAcaoSid.Sid.CriarLinha();
          wsAcaoSid.Sid.Param = "CODEMP="+aCodEmp;
          wsAcaoSid.Sid.CriarLinha();
          wsAcaoSid.Sid.Param = "CODFIL="+aCodFil;
          wsAcaoSid.Sid.CriarLinha();
          wsAcaoSid.Sid.Param = "NUMPED="+aNumPed;
          wsAcaoSid.Sid.CriarLinha();
          wsAcaoSid.Sid.Param = "SEQOBS="+aSeqObs;
          wsAcaoSid.Sid.CriarLinha();
          wsAcaoSid.Sid.Param = "AREEMP=FIN";
          wsAcaoSid.Sid.CriarLinha();
          wsAcaoSid.Sid.Param = "AprRpr=S";
          wsAcaoSid.Sid.CriarLinha();
          aObsApr = "ObsSol=Aprovado automatico";
          wsAcaoSid.Sid.Param = aObsApr;
          wsAcaoSid.Executar(); 
           
          aMensagemProcesso = wsAcaoSid.Resultado;
          LimpaEspacos(aMensagemProcesso);
          se (aMensagemProcesso<>"OK"){
            nStatusProcesso=0;
          }
           
          CurE120OBS.Proximo();
        }                
        CurE120OBS.FecharCursor();
      } senao {
        ExecSql "update E120OBS SET CODMOT = 222 \
               WHERE SITOBS='G'      \
                 AND AREOBS='FIN'    \
                 and CODMOT = 0      \
                 AND CODEMP=:nCodEmp \
                 AND CODFIL=:nCodFil \
                 AND NUMPED=:nNumped \
                 AND aprrpr='N' ";
      }
    }  
    se ((aOrigem<>"W") e (nStatusProcesso=1)){
    
      @Reservar Pedido Após Aprovar o Pedido @
      
      /*
      wsReservaEstoque.codEmp = nCodEmp;
      wsReservaEstoque.CodFil = nCodFil;
      wsReservaEstoque.NumPed = nNumped;
      wsReservaEstoque.ModoExecucao = 3;
      wsReservaEstoque.Executar();
      */
      
      aCodRoe = "";
      cE120PED.SQL"SELECT CodRoe           \
                     FROM E120PED          \
                    WHERE CodEmp =:nCodEmp \
                      AND CodFil =:nCodFil \
                      AND NumPed =:nNumPed";
      cE120PED.AbrirCursor();
      Se (cE120PED.Achou)
      {
        aCodRoe = cE120PED.CodRoe;
      }
      cE120PED.FecharCursor();
                               
      nVarRes = 0;
      CurE120IPD.Sql "select seqipd            \
                        from e120ipd           \
                       where ResEst = 'N'      \
                         and codemp =:nCodEmp  \
                         and codfil =:nCodFil  \
                         and numped =:nNumPed";
      CurE120IPD.AbrirCursor(); 
      Enquanto (CurE120IPD.Achou)
      {
        nSeqIpd = CurE120IPD.SeqIpd;
        nVarRes++;

        wsPedido.pedido.opeExe = "A";
        wsPedido.pedido.codEmp = nCodEmp;
        wsPedido.pedido.codFil = nCodFil;
        wsPedido.pedido.numPed = nNumPed;
        wsPedido.pedido.codRoe = aCodRoe;
        
        wsPedido.pedido.produto.CriarLinha();
        wsPedido.pedido.produto.seqIpd = nSeqIpd;
        wsPedido.pedido.produto.resEst = "S"; 
        
        CurE120IPD.Proximo();
      } 
      CurE120IPD.FecharCursor();           
        
      Se (nVarRes > 0)
      {
        wsPedido.ModoExecucao = 3;
        wsPedido.Executar();       
      }
            
      @Se o pedido não estiver bloqueado, gerar Ocorrencia@
      CurE120IPD.SQL"select numped from E120PED where codemp=:nCodEmp and codfil=:nCodFil and numped =:nNumPed and PedBLO='N' and SitPed=1 ";
      CurE120IPD.AbrirCursor();
      se (CurE120IPD.Achou){
        wsRegOcor.CodEmp = nCodEmp;
        wsRegOcor.CodFil = nCodFil;
        wsRegOcor.numPed = nNumPed;
        wsRegOcor.codOco = 106;
        wsRegOcor.detOco = "Pedido confirmado"; 
        wsRegOcor.Executar();
      }
      CurE120IPD.FecharCursor();
    }  
  }
  se (aStatus = "C"){
    se (aOrigem<>"W"){
      IntParaAlfa(nNumped,aNumPed);
      IntParaAlfa(nCodEmp,aCodEmp);
      IntParaAlfa(nCodFil,aCodFil);
      
      wsAcaoSid.Sid.CriarLinha();
      wsAcaoSid.Sid.Param = "ACAO=SID.PED.Gravar";
      wsAcaoSid.Sid.CriarLinha();
      wsAcaoSid.Sid.Param = "CODEMP="+aCodEmp;
      wsAcaoSid.Sid.CriarLinha();
      wsAcaoSid.Sid.Param = "CODFIL="+aCodFil;
      wsAcaoSid.Sid.CriarLinha();
      wsAcaoSid.Sid.Param = "NUMPED="+aNumPed;
      wsAcaoSid.Sid.CriarLinha();
      wsAcaoSid.Sid.Param = "SITPED=9";
      wsAcaoSid.Executar();
  
      aMensagemProcesso = wsAcaoSid.Resultado;
      LimpaEspacos(aMensagemProcesso);
      se (aMensagemProcesso<>aNumPed){
        nStatusProcesso=0;
        aMensagemProcesso="Houve um erro ao reabilitar o pedido. "+aMensagemProcesso;
      } senao {
        nStatusProcesso=1;
        aMensagemProcesso="Processado com sucesso.";
      }  
    } senao {
      wsCancela.pedido.CriarLinha();
      wsCancela.pedido.sequencia=1;
      wsCancela.pedido.codigoEmpresa = nCodEmp;
      wsCancela.pedido.codigoFilial = nCodFil;
      wsCancela.pedido.numeroPedido = nNumped;
      
      wsCancela.Executar();
      aMsg = wsCancela.ErroExecucao;
      LimpaEspacos(aMsg);
      se (aMsg<>""){
        nStatusProcesso = 0;
        aMensagemProcesso=aMsg;
      } senao {
        se (wsCancela.codigoResultado<>"1"){
          nStatusProcesso = 0;
          wsCancela.retorno.LinhaAtual = 0;
          aMsg = wsCancela.retorno.mensagemErro;
          aMensagemProcesso = "Houve um erro ao cancelar o pedido. Detalhes: "+aMsg;
        }
      }
    }  
  }
  
  se ((nStatusProcesso=1) e (aStatus = "L") e (aOrigem<>"W")){
    @Validar se o pedido não está bloqueado e gravar ocorrência de Pedido Confirmado@
    Definir interno.com.senior.cwb.frete.registraOcorrencia wsRegOcor;  
    wsRegOcor.CodEmp = nCodEmp;
    wsRegOcor.CodFil = nCodFil;
    wsRegOcor.numPed = nNumped;
    wsRegOcor.codOco = 106;
    wsRegOcor.detOco = "Pedido confirmado";
    wsRegOcor.Executar();
    
  }
  liberaPedido.statusProcesso = nStatusProcesso;
  liberaPedido.mensagemProcesso=aMensagemProcesso;