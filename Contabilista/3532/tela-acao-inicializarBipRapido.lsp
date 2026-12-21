/*
  Chamado 3532 - 21/12/2026. Inicializacao de ORCAMENTO_PEDIDO_BIP.
  Evento inicial completo. Executar uma vez por abertura.
*/
Definir Alfa aCodBar;
Definir Alfa aCodTprCon;
Definir Alfa aHashSession;
Definir Alfa C_DUAL;
nCodEmpLogado = CodEmp;
nCodFilLogado = CodFil;
aCodBar = "";
aCodTprCon = " ";
nItensLido = 0;
nInd = 0;
aHashSession = "";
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
  Mensagem(Erro, "Nao foi possivel iniciar a sessao da bipagem.");
}
