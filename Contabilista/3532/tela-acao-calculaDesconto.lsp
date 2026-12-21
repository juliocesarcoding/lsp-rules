/*
  Chamado 3532 - 21/12/2026. SGI Diversos, CalculaDesconto.
  Saida de nVlrDesc. O rateio ocorre no AntesAlterar da USU_T119OCT.
*/
Se ((USU_T119OCT_USU_SITORC = "1") e (nCheckDesc = 1))
{
  Se ((nVlrDesc < 0) ou (nVlrDesc > 100))
  {
    Mensagem(Erro, "Informe um percentual entre 0 e 100.");
  }
  Se (nVlrDesc > 0)
  {
    Se (USU_T119OCT_USU_VLRLIQ <= 0)
    {
      Mensagem(Erro, "Simule o orcamento antes de aplicar o percentual.");
    }
    nVlrDpr = USU_T119OCT_USU_VLRLIQ * (nVlrDesc / 100);
    ArredondarValor(nVlrDpr, 2);
    USU_T119OCT_USU_VLRDPR = nVlrDpr;
  }
}
