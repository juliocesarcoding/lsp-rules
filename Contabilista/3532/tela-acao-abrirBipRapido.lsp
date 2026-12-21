/*
  Chamado 3532 - 21/12/2026. SGI Bipe Rapido em ORCAMENTO_PEDIDO_RAPIDA.
  Abrir uma sessao vazia sem gerar o catalogo.
*/
Definir Alfa C_USU_T119OCT;
Definir Alfa aCodEmp;
Definir Alfa aCodFil;
Definir Alfa aNumOrc;
Definir Alfa aParams;


Se (isVendaRapida <> 1)
{
  Mensagem(Retorna, "Abra o bipe rapido pela tela de orcamento rapido.");
}
nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  Mensagem(Retorna, "Salve o orcamento antes de abrir o bipe rapido.");
}

InserirValoresSGI();
Se ((nCodEmp <> USU_T119OCT_USU_CODEMP) ou
    (nCodFil <> USU_T119OCT_USU_CODFIL) ou
    (nNumOrc <> USU_T119OCT_USU_NUMORC))
{
  Mensagem(Retorna, "A chave mudou ao salvar. Selecione o orcamento novamente.");
}

SQL_Criar(C_USU_T119OCT);
SQL_UsarAbrangencia(C_USU_T119OCT, 0);
SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_NUMORC \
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
Se (SQL_EOF(C_USU_T119OCT) = 1)
{
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
  Mensagem(Retorna, "Confira cliente, situacao, bloqueio e fila do orcamento.");
}
SQL_FecharCursor(C_USU_T119OCT);
SQL_Destruir(C_USU_T119OCT);

IntParaAlfa(nCodEmp, aCodEmp);
IntParaAlfa(nCodFil, aCodFil);
IntParaAlfa(nNumOrc, aNumOrc);
aParams = "USU_T119OCT.USU_CODEMP='" + aCodEmp + "';";
aParams = aParams + "USU_T119OCT.USU_CODFIL='" + aCodFil + "';";
aParams = aParams + "USU_T119OCT.USU_NUMORC='" + aNumOrc + "';";
AbrirTelaSGICarregandoChave("ORCAMENTO_PEDIDO_BIP", aParams, "filCodBar");
AtualizarTabela("USU_T119OCT");
AtualizarTabela("USU_T119OCI");
