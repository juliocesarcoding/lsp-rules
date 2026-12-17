Definir interno.com.senior.cwb.pedidoVendas.finalizaCarrinho wsFinaliza;
Definir alfa aAux;
Definir alfa aMsg;

InserirValoresSgi();

nCodEmp = E120PED_CodEmp;
nCodFil = E120PED_CodFil;
nNumPed = E120PED_NumPed;

wsFinaliza.CodEmp = E120PED_CodEmp;
wsFinaliza.CodFil = E120PED_CodFil;
wsFinaliza.NumPed = E120PED_NumPed;
wsFinaliza.TipFat = E120PED_USU_TipFat;
wsFinaliza.PedCli = E120PED_PedCli;

wsFinaliza.ModoExecucao = 1;
wsFinaliza.executar();

aAux = wsFinaliza.ErroExecucao;
LimpaEspacos(aAux);

se (aAux<>"")
  GeraLog(aAux);
  
nStatus = wsFinaliza.StatusProcesso;
aAux = wsFinaliza.MensagemProcesso;

se (nStatus<>1)
  GeralOg(aAux);
  
ExecSql "Update USU_TPedPro           \
            set USU_ADDPED='N',       \
                USU_PROSEL = 'F'      \
          Where USU_CODEMP = :nCodEmp \
            AND USU_CODFIL = :nCodFil \
            AND USU_NUMPED = :nNumPed \
            AND USU_PROSEL = 'T'";
            
FecharFormularioSGI();