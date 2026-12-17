Definir alfa aAux;
Definir alfa aSql;
Definir alfa aHash;
Definir alfa aNumPed;
Definir alfa aCodEmp;
Definir alfa aCodFil;
Definir alfa aCurSql;
Definir Alfa aHashSession;
Definir Alfa aValidouItens;
Definir Cursor CurTPedPro;
Definir alfa aCurPri;
Definir data dDatSis;
Definir interno.com.senior.cwb.pedidoVendas.geraCarinho wsGeraCarrinho;
Definir interno.com.senior.cwb.pedidoVendas.adicionaCarrinhoParcial wsAddParcial;

aAux = filDesPro;

@GerarHash@
SQL_Criar(aCurPri);
SQL_UsarAbrangencia(aCurPri,0);
SQL_UsarSQLSenior2(aCurPri,0);
SQL_DefinirComando(aCurPri,"SELECT To_Char(SYSDATE,'DD/MM/YYYY hh:mm:ss') AS data FROM dual  ");
SQL_AbrirCursor   (aCurPri);
se(SQL_EOF(aCurPri)=0){
  SQL_RetornarAlfa(aCurPri,"data",aHash);
}
SQL_FecharCursor(aCurPri);
SQL_Destruir(aCurPri);

GeraHash(aHash, "MD5", aHashSession);
InserirValoresSgi();
  
nCodEmp = E120PED_CodEmp;
nCodFil = E120PED_CodFil;
nNumPed = E120PED_NumPed;

se ((CodUsu=46) ou (CodUsu=28)){
  wsAddParcial.CodEmp = nCodEmp;
  wsAddParcial.CodFil = nCodFil;
  wsAddParcial.NumPed = nNumPed;
  wsAddParcial.HashSession = aHashSession;
  wsAddParcial.TipFat = E120PED_USU_TipFat;
  wsAddParcial.PedCli = E120PED_PedCli;
  wsAddParcial.modoExecucao = 3;
  wsAddParcial.executar();
}

se (aValidouItens<>"S"){  
  dDatSis = DatSis;  
  dDatCar = E120PED_USU_DatCar;
  CurTPedPro.Sql "Select USU_CODEMP from USU_TPedPro \
                  where USU_CodEmp = :nCodEmp \
                    and USU_CODFIL = :nCodFil \
                    and USU_NumPed = :nNumPed \
                    and rownum = 1 ";
  CurTPedPro.AbrirCursor();                   
  se ((CurTPedPro.NaoAchou) ou (dDatCar < dDatSis)){
    CurTPedPro.FecharCursor();
    IniciaBarraProgresso(1);
    AtualizaBarraProgresso("Atualizando Carrinho de Compras", "Aguarde . . .","SIM", 1);
    wsGeraCarrinho.CodEmp = nCodEmp;
    wsGeraCarrinho.CodFil = nCodFil;
    wsGeraCarrinho.NumPed = nNumPed;
    wsGeraCarrinho.Executar(); 
    FinalizaBarraProgresso();
  } senao {
    CurTPedPro.FecharCursor();
  }
  aValidouItens="S";
}
/*
Nesse trecho ele sempre carrega todos os produtos da tabela USU_TPedPro.
Após o usuário preencher no filtro o que deseja é feito apenas um update
no campo USU_FILTER para 1 nos produtos que entrarem na condição do LIKE.
Depois disso é atualizado a grid para listar somente os produtos atualizados.
(USU_TPedPro.USU_Filter = 1)

Comentário feito por Senior\Marcio no dia 20/01/2026 em analisa da rotina
Ajustado identação para melhor entendimento
*/

se (((aAux<>"") e (aAux<>" ")) ou (nFilUltimos=1)){
  Execsql "UPDATE USU_TPedPro         \
              SET USU_FILTER=0        \
            WHERE USU_CODEMP=:nCodEmp \
              AND USU_CODFIL=:nCodFil \
              AND USU_NUMPED=:nNumped \
              AND USU_FILTER=1";  
                    
  IntParaAlfa(nCodEmp,aCodEmp);
  IntparaAlfa(nCodFil,aCodFil);
  IntParaAlfa(nNumPed,aNumPed);
  
  aSql = "UPDATE USU_TPedPro  \
             SET USU_FILTER=1 \
           WHERE USU_CODEMP="+aCodEmp + "\
             AND USU_CODFIL="+aCodFil + "\
             AND USU_NUMPED="+aNumped + "\
             AND (USU_CODPRO = '"+aAux+"' OR \
                  upper(USU_PROCLI) LIKE upper('"+aAux+"%') OR \
                  upper(USU_DesPro) LIKE upper('"+aAux+"%')) ";
  se (filPreCon=1)
    aSql = aSql + "  AND USU_TPedPro.USU_PreCon = 'Sim' ";    
  se (filPrePro=1)
    aSql = aSql + "  AND USU_TPedPro.USU_PrePro = 'Sim' ";    
  se (filProEst=1)
    aSql = aSql + "  AND USU_TPedPro.USU_EstMtz > 0 ";
  se (nFilUltimos=1)
    aSql = aSql + "  AND USU_DATULT >= (TRUNC(CURRENT_DATE) - 90) ";         
  ExecSql aSql;  
}  senao {
  Execsql "UPDATE USU_TPedPro         \
              SET USU_FILTER=0        \
            WHERE USU_CODEMP=:nCodEmp \
              AND USU_CODFIL=:nCodFil \
              AND USU_NUMPED=:nNumped \
              AND USU_FILTER=1";
}

AtualizarTabela("E120PED");
E120PED_Filter = 1;
AtualizarTabela("USU_TPedPro");