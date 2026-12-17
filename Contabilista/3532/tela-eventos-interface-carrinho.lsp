/*
  Chamado 3532 - 17/12/2026. Inicializacao da interface de carrinho.
  Manter o identificador durante toda a vida do formulario.
*/
Definir Alfa aHashSession;
Definir Alfa C_DUAL;
nCodEmpLogado = CodEmp;
nCarPronto = 0;
SQL_Criar(C_DUAL);
SQL_UsarAbrangencia(C_DUAL, 0);
SQL_UsarSQLSenior2(C_DUAL, 0);
SQL_DefinirComando(C_DUAL, "SELECT RAWTOHEX(SYS_GUID()) AS aHashSession \
  FROM DUAL");
SQL_AbrirCursor(C_DUAL);
Se (SQL_EOF(C_DUAL) = 0)
{
  SQL_RetornarAlfa(C_DUAL, "aHashSession", aHashSession);
}
SQL_FecharCursor(C_DUAL);
SQL_Destruir(C_DUAL);
Se (aHashSession = "")
{
  Mensagem(Erro, "Nao foi possivel iniciar a sessao do carrinho.");
}
Senao
{
  nCarPronto = 1;
}
