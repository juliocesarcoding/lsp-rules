/*
  Chamado 3532 - 29/12/2026. Acao SGI duplicarOrcamentoComPedido.
  Executar em consulta com a origem salva. Cada chamada cria uma revisao
  dos dados atuais do pedido, sem copiar alteracoes locais do orcamento.
*/
Definir interno.com.senior.cwb.orcamento.revisarPedido wsRev;
Definir Alfa C_USU_T119OCT;
Definir Alfa aMsgRev;
Definir Alfa aNovo;

nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nOrig = USU_T119OCT_USU_NUMORC;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nOrig <= 0))
{
  Mensagem(Erro, "Selecione um orcamento gravado.");
}

/* Confirmar o vinculo persistido antes de chamar a porta. */
nNumPed = 0;
SQL_Criar(C_USU_T119OCT);
SQL_UsarAbrangencia(C_USU_T119OCT, 0);
SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_NUMPED FROM USU_T119OCT \
  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
  AND USU_NUMORC = :nOrig AND USU_NUMPED > 0");
SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
SQL_DefinirInteiro(C_USU_T119OCT, "nOrig", nOrig);
SQL_AbrirCursor(C_USU_T119OCT);
Se (SQL_EOF(C_USU_T119OCT) = 0)
{
  SQL_RetornarInteiro(C_USU_T119OCT, "USU_NUMPED", nNumPed);
}
SQL_FecharCursor(C_USU_T119OCT);
SQL_Destruir(C_USU_T119OCT);
Se (nNumPed <= 0)
{
  Mensagem(Erro, "Orcamento inexistente ou sem pedido vinculado.");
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
Se (wsRev.statusRetorno <> 1)
{
  aMsgRev = wsRev.mensagemRetorno;
  LimpaEspacos(aMsgRev);
  Se (aMsgRev = "")
  {
    aMsgRev = "A revisao nao foi confirmada. Confira antes de repetir.";
  }
  Mensagem(Erro, aMsgRev);
}
nNovo = wsRev.NumOrc;
Se ((nNovo <= 0) ou (nNovo > 99999999) ou (nNovo = nOrig))
{
  Mensagem(Erro, "Numero de revisao invalido. Confira antes de repetir.");
}

USU_T119OCT_USU_NUMORC = nNovo;
AtualizarTabela("USU_T119OCT");
AtualizarTabela("USU_T119OCI");
IntParaAlfa(nNovo, aNovo);
LimpaEspacos(aNovo);
aMsgRev = "Revisao do pedido criada. Novo orcamento: " + aNovo;
Mensagem(Retorna, aMsgRev);
