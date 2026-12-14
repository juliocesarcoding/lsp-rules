Definir alfa CodOpe;
Definir alfa aMsg;
Definir alfa aAux;
Definir CurSor CurE120Ped;   
Definir Cursor CurE120IPD;  

definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_13 wsPedido;  

  se (CodOpe="DepoisSelecionar"){
    se (E120PED_USU_TipFat="T"){
      nCodEmp = E120PED_CodEmp;
      nCodFil = E120PED_CodFil;
      nNumPed = E120PED_NumPed;
      CurE120Ped.SQL "Select codFil,Numped from e120ped where codemp = :nCodEmp and usu_pedOri = :nNumPed and usu_filOri = :nCodFil ";
      CurE120Ped.AbrirCursor();
      se (CurE120Ped.Achou){
        se (CurE120Ped.Numped>0){
          E120PED_USU_PedOri = CurE120Ped.Numped;
          E120PED_USU_FilOri = CurE120Ped.CodFil;
        }
      }
      CurE120Ped.FecharCursor();
    }    
  }
  se (CodOpe="AntesAlterar"){
    nTotDsc = E120PED_VlrDpr;
    nVlrLiq = E120PED_VlrLiq + E120PED_VlrDpr_old;
    
  }
  se (CodOpe="DepoisAlterar"){
    se (E120PED_VlrDpr <> E120PED_VlrDpr_old) {
      nCodEmp = E120PED_CodEmp;
      nCodFil = E120PED_CodFil;
      nNumPed = E120PED_NumPed;
      @Ficar em Loop nos Itens para Ratear o Valor do Desconto@
      CurE120IPD.SQl "Select seqipd,preuni,qtdped,vlrdsc,vlrliq from e120ipd \
                      where codemp=:nCodEmp \
                        and codfil=:nCodFil \
                        and numped=:nNumPed \
                      Order by vlrliq ";
      CurE120IPD.Abrircursor();
      @Cabeçalho do Pedido@
      wsPedido.pedido.opeExe = "A";
      wsPedido.pedido.codEmp = E120PED_CODEMP;
      wsPedido.pedido.codFil = E120PED_CODFIL;
      wsPedido.pedido.numPed = E120PED_NUMPED;
      nDscRat = 0;
      Enquanto (CurE120IPD.Achou){
        wsPedido.pedido.produto.criarLinha(); 
        wsPedido.pedido.produto.opeExe = "A";
        wsPedido.pedido.produto.seqIpd = CurE120IPD.SeqIpd;
        /*DecimalParaAlfa(CurE120IPD.QtdPed,aAux);
        wsPedido.pedido.produto.qtdPed = aAux;
        DecimalParaAlfa(CurE120IPD.PreUni,aAux);
        wsPedido.pedido.produto.preUni = aAux;*/
        nVlrIte = nTotDsc * ((CurE120IPD.Vlrliq+CurE120IPD.VlrDsc) / nVlrLiq);
        ArredondarValor(nVlrIte,2);
        DecimalParaAlfa(nVlrIte,aAux);
        wsPedido.pedido.produto.vlrDsc = aAux;
        wsPedido.pedido.produto.perDsc = "0,00";
        nDscRat = nDscRat + nVlrIte;
        
        CurE120IPD.Proximo();
      }
      se (nTotDsc <> nDscRat){
        nVlrIte = nVlrIte + (nTotDsc - nDscRat);
        ArredondarValor(nVlrIte,2);
        DecimalParaAlfa(nVlrIte,aAux);
        wsPedido.pedido.produto.vlrDsc = aAux;
      }
      CurE120IPD.FecharCursor();
      wsPedido.executar();
      Se (wsPedido.respostaPedido.tipRet = 1){
        Mensagem(Retorna,"Dados salvos com sucesso!"); 
      } Senao {    
        aMsg = wsPedido.respostaPedido.msgret;
        nLinhas = wsPedido.respostaPedido.gridPro.qtdLinhas;
        nLinAtu = 0;
        Enquanto (nLinAtu < nLinhas){
          wsPedido.respostaPedido.gridPro.LinhaAtual = nLinAtu;
          aAux = wsPedido.respostaPedido.gridPro.retorno;
          LimpaEspacos(aAux);
          se (aAux<>"OK")
            aMsg = aMsg + " "+ aAux;
          nLinAtu++;
        }
        Mensagem(Erro,aMsg);
      }
      AtualizarTabela("E120PED");
      
    }  
  }