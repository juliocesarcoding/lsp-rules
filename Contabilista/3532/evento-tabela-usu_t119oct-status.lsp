/*
  Chamado 3532 - 21/12/2026. SGI ORCAMENTO_PEDIDO_PRINCIPAL.
  Acrescentar ao evento da USU_T119OCT, fora dos blocos existentes.
  Preservar o DepoisSelecionar do endereco e a variavel CodOpe da interface.
  fil_statusInt: campo calculado CALC_STATUSINT da USU_T119OCT.
*/
Definir Alfa C_USU_T119INT;

Se (CodOpe = "DepoisSelecionar")
{
  USU_T119OCT_CALC_STATUSINT = "";
  Se (USU_T119OCT_USU_SITORC = "4")
  {
    nEmpSit = USU_T119OCT_USU_CODEMP;
    nFilSit = USU_T119OCT_USU_CODFIL;
    nOrcSit = USU_T119OCT_USU_NUMORC;

    SQL_Criar(C_USU_T119INT);
    SQL_UsarAbrangencia(C_USU_T119INT, 0);
    SQL_UsarSQLSenior2(C_USU_T119INT, 0);
    SQL_DefinirComando(C_USU_T119INT, "SELECT USU_SITINT FROM USU_T119INT \
      WHERE USU_CODEMP = :nEmpSit AND USU_CODFIL = :nFilSit \
      AND USU_NUMORC = :nOrcSit AND USU_SITINT = 'ER' AND ROWNUM = 1");
    SQL_DefinirInteiro(C_USU_T119INT, "nEmpSit", nEmpSit);
    SQL_DefinirInteiro(C_USU_T119INT, "nFilSit", nFilSit);
    SQL_DefinirInteiro(C_USU_T119INT, "nOrcSit", nOrcSit);
    SQL_AbrirCursor(C_USU_T119INT);
    Se (SQL_EOF(C_USU_T119INT) = 0)
    {
      USU_T119OCT_CALC_STATUSINT = "Erro na integração";
    }
    SQL_FecharCursor(C_USU_T119INT);
    SQL_Destruir(C_USU_T119INT);
  }
}
