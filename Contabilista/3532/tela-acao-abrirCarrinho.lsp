/*
  Chamado 3532 - 17/12/2026. SGI botao Carrinho do orcamento.
  Salvar antes de consultar. A geracao G ocorre antes de abrir a outra tela.
*/
Definir interno.com.senior.cwb.orcamento.geraCarrinho wsCar;
Definir Alfa C_USU_T119OCT;
Definir Alfa aCodEmp;
Definir Alfa aCodFil;
Definir Alfa aNumOrc;
Definir Alfa aParams;
Definir Alfa aMsgCar;
Definir Data dDatCar;

InserirValoresSGI();
nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  Mensagem(Retorna, "Salve o orcamento antes de abrir o carrinho.");
}

@ Conferir a disponibilidade mesmo quando o catalogo ja existe. @
SQL_Criar(C_USU_T119OCT);
SQL_UsarAbrangencia(C_USU_T119OCT, 0);
SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
SQL_DefinirComando(C_USU_T119OCT, "SELECT \
  COALESCE(USU_DATCAR, DATE '1900-12-31') AS dDatCar, \
  CASE WHEN EXISTS (SELECT 1 FROM USU_T119CAR \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc) THEN 1 ELSE 0 END AS nTemCar \
  FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
  AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
  AND USU_CODCLI > 0 AND USU_SITORC = '1' \
  AND COALESCE(USU_ORCBLO, 'N') <> 'S' \
  AND NOT EXISTS (SELECT 1 FROM USU_T119INT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc)");
SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
SQL_AbrirCursor(C_USU_T119OCT);
nIndisp = SQL_EOF(C_USU_T119OCT);
Se (nIndisp = 0)
{
  SQL_RetornarData(C_USU_T119OCT, "dDatCar", dDatCar);
  SQL_RetornarInteiro(C_USU_T119OCT, "nTemCar", nTemCar);
}
SQL_FecharCursor(C_USU_T119OCT);
SQL_Destruir(C_USU_T119OCT);
Se (nIndisp <> 0)
{
  Mensagem(Retorna, "Confira cliente, situacao, bloqueio e fila do orcamento.");
}

Se ((nTemCar = 0) ou (dDatCar <> DatSis))
{
  wsCar.CodEmp = nCodEmp;
  wsCar.CodFil = nCodFil;
  wsCar.NumOrc = nNumOrc;
  wsCar.Acao = "G";
  wsCar.HashSession = "";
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
}

IntParaAlfa(nCodEmp, aCodEmp);
IntParaAlfa(nCodFil, aCodFil);
IntParaAlfa(nNumOrc, aNumOrc);
aParams = "USU_T119OCT.USU_CODEMP='" + aCodEmp + "';";
aParams = aParams + "USU_T119OCT.USU_CODFIL='" + aCodFil + "';";
aParams = aParams + "USU_T119OCT.USU_NUMORC='" + aNumOrc + "';";
AbrirTelaSGICarregandoChave("ORCAMENTO_PEDIDO_CARRINHO", aParams, "filDesPro");
AtualizarTabela("USU_T119OCT");
AtualizarTabela("USU_T119OCI");
