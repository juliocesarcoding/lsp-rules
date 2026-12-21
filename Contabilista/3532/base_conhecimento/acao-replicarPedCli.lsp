Definir alfa aPedCli;
Definir alfa aNumPed;
Definir alfa aCodFil;
Definir Cursor CurE120PED;
Definir alfa aMsg;

  aPedCli = E120PED_PedCli;
  LimpaEspacos(aPedCli);
  se (aPedCli<>""){
    nCodEmp = E120PED_CodEmp;
    nCodCli = E120PED_CodCli;
    nNumPed = E120PED_Numped;
    CurE120PED.SQl "SELECT CodFil,numPed FROM E120PED \ 
                    WHERE CODEMP=:nCodEmp \  
                      AND CODCLI=:nCodCli \
                      and NUMPED<>:nNumPed \
                      AND PEDCLI=:aPedCli ";
    CurE120PED.AbrirCursor();
    se (CurE120PED.Achou){                  
       IntparaAlfa(CurE120PEd.NUmPed,aNumPed);
       IntParaAlfa(CUrE120PED.CodFIl,aCodFil);
       aMsg = "O número da ordem de compra já existe no pedido "+aNumped+" da filial "+aCodFil+".";
       Mensagem(Retorna,aMsg);
    }
    CurE120PED.FecharCursor();  
  }
  se ((aPedCli<>"") e (aPedCli <> aPedCliOld)){
    nRetorno = Mensagem(Retorna,"Deseja replicar o número de pedido nos itens?[&Sim,Não]");
    se (nRetorno=0){
      nNumPed = E120PED_NumPed;
      nCodEmp = E120PED_CodEmp;
      nCodFil = E120PED_CodFil;
      ExecSql "Update E120IPD set PEDCLI = :aPedCli where CodEmp = :nCodEmp and CodFil = :nCodFil and NumPed = :nNumPed";
      ExecSql "Update USU_TE120IPD set USU_PEDCLI = :aPedCli where USU_CodEmp = :nCodEmp and USU_CodFil = :nCodFil and USU_NumPed = :nNumPed";
      AtualizarTabela("TE120IPD");
    }
  }