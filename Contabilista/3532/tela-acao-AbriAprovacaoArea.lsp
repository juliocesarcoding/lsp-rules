/*
  Chamado 3532 - 18/12/2026
  Contexto: acao SGI AbriAprovacaoArea, botao Aprovacao por area.
*/
AbrirTelaSistema("F120LIM", "", nRet);
Se (nRet = -1)
{
  Mensagem(Retorna, "Nao foi possivel abrir a tela F120LIM.");
}
