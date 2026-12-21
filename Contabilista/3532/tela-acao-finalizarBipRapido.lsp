/*
  Chamado 3532 - 21/12/2026. SGI acFinalizar BipRapido. A porta consome a selecao.
  Ao retornar, atualizar USU_T119OCT e USU_T119OCI na tela principal.
*/
Definir interno.com.senior.cwb.orcamento.geraCarrinho wsCar;
Definir Alfa aMsgCar;
Definir Alfa aHashSession;
Se (USU_T119OCT_USU_CODEMP <= 0)
{
  Mensagem(Retorna, "Finalizar - Empresa ausente na chave do Bipe.");
}
Se (USU_T119OCT_USU_CODFIL <= 0)
{
  Mensagem(Retorna, "Finalizar - Filial ausente na chave do Bipe.");
}
Se (USU_T119OCT_USU_NUMORC <= 0)
{
  Mensagem(Retorna, "Finalizar - Orcamento ausente na chave do Bipe.");
}
Se (aHashSession = "")
{
  Mensagem(Retorna, "Finalizar - Sessao do Bipe nao inicializada.");
}
Definir Alfa aCodBar;
aCodBar = USU_T119OCT_filCodBar;
LimpaEspacos(aCodBar);
Se (aCodBar <> "")
{
  Mensagem(Retorna, "Conclua ou limpe a leitura pendente antes de finalizar.");
}
wsCar.CodEmp = USU_T119OCT_USU_CODEMP;
wsCar.CodFil = USU_T119OCT_USU_CODFIL;
wsCar.NumOrc = USU_T119OCT_USU_NUMORC;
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
aHashSession = "";
FecharFormularioSGI();
