/*
  Chamado 3532 - 17/12/2026. SGI Finalizar. A porta consome a selecao.
  Ao retornar, atualizar USU_T119OCT e USU_T119OCI na tela principal.
*/
Definir interno.com.senior.cwb.orcamento.geraCarrinho wsCar;
Definir Alfa aMsgCar;
Definir Alfa aHashSession;
Se ((nParamCodEmp <> USU_T119OCT_USU_CODEMP) ou
    (nParamCodFil <> USU_T119OCT_USU_CODFIL) ou
    (nParamNumOrc <> USU_T119OCT_USU_NUMORC) ou
    (nParamNumOrc <= 0) ou (aHashSession = "") ou (nCarPronto <> 1))
{
  Mensagem(Retorna, "Reabra o carrinho do orcamento.");
}
InserirValoresSGI();
wsCar.CodEmp = nParamCodEmp;
wsCar.CodFil = nParamCodFil;
wsCar.NumOrc = nParamNumOrc;
wsCar.HashSession = aHashSession;
wsCar.Acao = "F";
wsCar.ModoExecucao = 1;
wsCar.Executar();
aMsgCar = wsCar.ErroExecucao;
LimpaEspacos(aMsgCar);
Se (aMsgCar <> "")
{
  Mensagem(Retorna, aMsgCar);
}
Se (wsCar.statusRetorno <> 1)
{
  aMsgCar = wsCar.mensagemRetorno;
  Mensagem(Retorna, aMsgCar);
}
nCarPronto = 0;
FecharFormularioSGI();
