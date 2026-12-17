Definir Cursor CurTPedPro;
Definir Cursor CurE120IPD;
definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_11 wsPedido;
definir interno.com.senior.cwb.utils.sugereTransacao sugereTransacao;
Definir alfa aAux;
Definir alfa aMsg;
Definir alfa aCodPro;
Definir alfa aTipFat;
Definir alfa aPedCli;                   @-@
Definir alfa aCurPri;
Definir alfa aHash;
Definir alfa aMensagemProcesso;

  nCodEmp = adicionaCarrinhoParcial.CodEmp;
  nCodFil = adicionaCarrinhoParcial.CodFil;
  nNumPed = adicionaCarrinhoParcial.NumPed;
  aTipFat = adicionaCarrinhoParcial.Tipfat;
  aPedCli = adicionaCarrinhoParcial.PedCli;
  aHash = adicionaCarrinhoParcial.hashSession;
  
  aMensagemProcesso = "Processado com sucesso.";
  nStatusProcesso = 1;
  IniciarTransacao();
  CurTPedPro.SQL "SELECT USU_CODPRO, USU_PROQTD, USU_PROPRE, USU_CODTPR, USU_PREANT, USU_QtdMax, USU_SeqPcl FROM USU_TPedPro \
                  WHERE USU_CODEMP = :nCodEmp \
                    AND USU_CODFIL = :nCodFil \
                    AND USU_NUMPED = :nNumPed \
                    AND USU_PROSEL = 'T' \
                    and USU_Hash = :aHash \
                    and USU_AddPed <> 'S' \
                  ORder by USU_SeqPcl "
  CurTPedPro.AbrirCursor();
  CurE120IPD.SQL "Select SeqIpd From E120IPD WHERE CODEMP = :nCodEmp  AND CODFIL = :nCodFil AND NUMPED = :nNumPed and CodPro = :aCodPro ";
  Enquanto (CurTPedPro.Achou){
    aCodPro = CurTPedPro.USU_CODPRO;
    nQtdMax = CurTPedPro.USU_QTDMAX;
    wsPedido.pedido.produto.criarLinha();   
    CurE120IPD.AbrirCursor();
    se (CurE120IPD.Achou){
      wsPedido.pedido.produto.opeExe = "A";
      wsPedido.pedido.produto.seqIpd = CurE120IPD.SeqIpd;
    } senao {
      wsPedido.pedido.produto.opeExe = "I";
      wsPedido.pedido.produto.seqIpd = 0;  
      sugereTransacao.codEmp = nCodEmp;
      sugereTransacao.codFil = nCodFil;
      sugereTransacao.numPed = nNumPed;
      sugereTransacao.tipFat = aTIPFAT;
      sugereTransacao.codPro = aCodPro;
      sugereTransacao.executar();
      wspedido.pedido.produto.coddep = sugereTransacao.codDep;
      wsPedido.pedido.produto.tnspro = sugereTransacao.codtns;
    }
    CurE120IPD.FecharCursor();  
    wsPedido.pedido.produto.resEst = "N";
    wsPedido.pedido.produto.codPro = aCodPro;
    wsPedido.pedido.produto.codDer = " ";
    wsPedido.pedido.produto.codTpr = CurTPedPro.USU_CodTpr;   
    se (CurTPedPro.USU_SeqPcl > 0 ){
      IntParaAlfa(CurTPedPro.USU_SeqPcl,aAux);
      wsPedido.pedido.produto.SeqPcl = aAux;
    }
    aAux = aPedCli;
    LimpaEspacos(aAux);
    se (aAux<>"")
      wsPedido.pedido.produto.PedCli = aPedCli;        
    DecimalParaAlfa(CurTPedPro.USU_PROQTD,aaux);
    wsPedido.pedido.produto.qtdPed = aAux;
    DecimalParaAlfa(CurTPedPro.USU_PROPRE,aAux);
    wsPedido.pedido.produto.preUni = aAux;
    DecimalParaAlfa(CurTPedPro.USU_PREANT,aAux);
    wsPedido.pedido.produto.usuario.criarLinha();
    wsPedido.pedido.produto.usuario.cmpUsu = "USU_ULTPRE";
    wsPedido.pedido.produto.usuario.vlrUsu = aAux;
  
    CurTPedPro.Proximo();
  }
  CurTPedPro.FecharCursor();
  @Cabeçalho do Pedido@
  wsPedido.pedido.opeExe = "A";
  wsPedido.pedido.codEmp = nCODEMP;
  wsPedido.pedido.codFil = nCODFIL;
  wsPedido.pedido.numPed = nNUMPED;
  wsPedido.executar();
  Se (wsPedido.respostaPedido.tipRet <> 1){
    aMsg = wsPedido.respostaPedido.msgret;
    nLinhas = wsPedido.respostaPedido.gridPro.qtdLinhas;
    nLinAtu = 0;
    Enquanto (nLinAtu < nLinhas){
      wsPedido.respostaPedido.gridPro.LinhaAtual = nLinAtu;
      aAux = wsPedido.respostaPedido.gridPro.retorno;
      LimpaEspacos(aAux);
      se (aAux<>"OK"){
        aMensagemProcesso = aMsg + " "+ aAux;
        nStatusProcesso = 0;
      }  
      nLinAtu++;
    }
  } senao {
    ExecSqlEx("Update USU_TPedPro set USU_AddPed='S' \
               WHERE USU_CODEMP = :nCodEmp \
                 AND USU_CODFIL = :nCodFil \
                 AND USU_NUMPED = :nNumPed \
                 AND USU_Hash   = :aHash   \
                 AND USU_PROSEL = 'T'  ",nErro,aMsg);
    ExecSqlEx("INSERT INTO usu_TE120IPD (usu_codemp,usu_codfil,usu_numped, \
                                         usu_seqipd,usu_pedcli,usu_seqpcl, \
                                         usu_codpro,usu_codder,usu_qtdped, \
                                         usu_codtpr,usu_preuni,usu_coddep) \
              SELECT codemp,codfil,numped,seqipd,pedcli,seqpcl,codpro,codder,qtdped,codtpr,preuni,coddep FROM E120IPD \
              where codemp = :nCodEmp \
                and codfil = :nCodFil \
                and Numped = :nNumPed \
                and not exists(select 1 from usu_TE120IPD                    \
                               where usu_TE120IPD.USU_CodEmp=E120IPD.CodEmp  \
                                 and usu_TE120IPD.USU_CodFil=E120IPD.CodFil  \
                                 and usu_TE120IPD.USU_NumPed=E120IPD.Numped  \
                                 and usu_TE120IPD.USU_SeqIPd=E120IPD.SeqIpd) ",nErro,aMsg);
    se (nErro<>0){
      DesfazerTransacao();
      nStatusProcesso=0;
      aMensagemprocesso="O Pedido foi gerado com sucesso, mas houve um erro ao atualizar a tabela de itens de pedido na tela, saia do pedido e volte novamente para atualizar. Detalhes: "+aMsg;
    } senao {
      FinalizarTransacao();
    }
  }
  