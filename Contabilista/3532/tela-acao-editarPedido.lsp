/*
  Chamado 3532 - 29/12/2026. Acao SGI Editar na consulta de pedidos.
  Vincular a linha selecionada a USU_VDETPED. Ajustar os tres campos
  abaixo se a consulta utilizar outro identificador de tabela.
  Cada execucao bem-sucedida cria uma nova revisao, mesmo se houver NUMORC.
*/
Definir interno.com.senior.cwb.orcamento.revisarPedido wsRev;
Definir Alfa aMsgRev;
Definir Alfa aCodEmp;
Definir Alfa aCodFil;
Definir Alfa aNumOrc;
Definir Alfa aParams;

nCodEmp = USU_VDETPED_CODEMP;
nCodFil = USU_VDETPED_CODFIL;
nNumPed = USU_VDETPED_NUMPED;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumPed <= 0))
{
  Mensagem(Erro, "Selecione um pedido para editar.");
}

wsRev.CodEmp = nCodEmp;
wsRev.CodFil = nCodFil;
wsRev.NumPed = nNumPed;
wsRev.ModoExecucao = 1;
wsRev.Executar();
aMsgRev = wsRev.ErroExecucao;
LimpaEspacos(aMsgRev);
Se (aMsgRev <> "")
{
  aMsgRev = aMsgRev + " Confira se a revisao foi criada antes de repetir.";
  Mensagem(Erro, aMsgRev);
}
nNumOrc = wsRev.NumOrc;
Se ((wsRev.statusRetorno <> 1) ou (nNumOrc <= 0))
{
  aMsgRev = wsRev.mensagemRetorno;
  LimpaEspacos(aMsgRev);
  Se (aMsgRev = "")
  {
    aMsgRev = "A revisao nao foi confirmada. Confira antes de repetir.";
  }
  Mensagem(Erro, aMsgRev);
}

IntParaAlfa(nCodEmp, aCodEmp);
IntParaAlfa(nCodFil, aCodFil);
IntParaAlfa(nNumOrc, aNumOrc);
aParams = "USU_T119OCT.USU_CODEMP='" + aCodEmp + "';";
aParams = aParams + "USU_T119OCT.USU_CODFIL='" + aCodFil + "';";
aParams = aParams + "USU_T119OCT.USU_NUMORC='" + aNumOrc + "';";
AbrirTelaSGICarregandoChave("ORCAMENTO_PEDIDO_PRINCIPAL", aParams, "USU_NUMORC");
