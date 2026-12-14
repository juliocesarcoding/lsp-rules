definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_13 wsPedido;

Definir alfa aTemPar;
Definir alfa aMsg;
Definir alfa aAux;
Definir numero nAltExc;
Definir numero nTotal;
Definir Cursor CurE120PAR;
Definir alfa aVctPar;

Definir Funcao gravarPedido();

  nAltExc = 0;
  nTotal  = 0;                                                                              
  nCodUsuLogado = CODUSU;
  nCodFilLogado = CODFIL;
  nCodEmpLogado = CODEMP;
  
Funcao gravarPedido();{
  ncodEmp = E120PED_CODEMP;
  ncodFil = E120PED_CODFIL;
  nnumPed = E120PED_NUMPED;
  CurE120PAR.SQL "Select SeqPar,DiaPar,VlrPar,PerPar,CodFpg, VCTPAR from e120Par \
                  where codEmp = :nCodEmp \
                    and CodFil = :nCodFil \ 
                    and NumPed = :nNumPed ";
  CurE120PAR.AbrirCursor();
  aTemPar="N";
  nTotal=0;
  Enquanto (CurE120PAR.Achou) {
    aTemPar="S";
    wsPedido.pedido.parcelas.CriarLinha();
    wsPedido.pedido.parcelas.opeExe = "I";
    IntParaAlfa(CurE120PAR.SeqPar,aAux);
    wsPedido.pedido.parcelas.seqPar = aAux;

    Se(CurE120PAR.DiaPar = 0)
    {
      ConverteMascara(3,CurE120PAR.VctPar, aVctPar, "DD/MM/YYYY"); 
      wsPedido.pedido.parcelas.vctPar = aVctPar;
      wsPedido.pedido.parcelas.diaPar = "0";
    }
    Senao
    {
      IntParaAlfa(CurE120PAR.DiaPar,aAux);
      wsPedido.pedido.parcelas.diaPar = aAux;
    }  
    nVlrPar = CurE120PAR.VlrPar;
    ArredondarValor(nVlrPar,2);
    DecimalparaAlfa(nVlrPar,aAux);
    wsPedido.pedido.parcelas.vlrPar = aAux;
    IntParaAlfa(CurE120PAR.CodFpg,aAux);
    wsPedido.pedido.parcelas.codFpg = aAux;
    nTotal = nTotal + nVlrPar;
     
    CurE120PAR.Proximo();
  } 
  nDif = E120PED_VlrLiq - nTotal;
  nVlrPar = nVlrPar + nDif;
  DecimalparaAlfa(nVlrPar,aAux);
  wsPedido.pedido.parcelas.vlrPar = aAux;
     
  CurE120PAR.FecharCursor();
  ExecSql "Update E120PED set TEMPAR=:aTempar \
           where codEmp = :nCodEmp \
             and CodFil = :nCodFil \ 
             and NumPed = :nNumPed ";
  ExecSql "Delete From e120Par \
           where codEmp = :nCodEmp \
             and CodFil = :nCodFil \ 
             and NumPed = :nNumPed ";
  
  wsPedido.pedido.opeExe = "C";
  wsPedido.pedido.codEmp = E120PED_CODEMP;
  wsPedido.pedido.codFil = E120PED_CODFIL;
  wsPedido.pedido.numPed = E120PED_NUMPED;
  
  wsPedido.ignorarErrosParcela = "N";                  
  wsPedido.executar();
  nAlterou=1;
  nTotal  =0;
  Se (wsPedido.respostaPedido.tipRet = 1){
    AtualizarTabela("E120PED"); 
  } Senao {    
    aMsg = wsPedido.respostaPedido.msgret;
    nLinhas = wsPedido.respostaPedido.gridPar.qtdLinhas;
    nLinAtu = 0;
    Enquanto (nLinAtu < nLinhas){
      wsPedido.respostaPedido.gridPar.LinhaAtual = nLinAtu;
      aAux = wsPedido.respostaPedido.gridPar.retorno;
      LimpaEspacos(aAux);
      se (aAux<>"OK")
        aMsg = aMsg + " "+ aAux;
      nLinAtu++;
    }
    Mensagem(Erro,aMsg);
  }
}