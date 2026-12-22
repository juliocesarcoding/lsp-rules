/*
  Chamado 3532 - 17/12/2026. SGI Atualizar/Pesquisar.
  USU_FILTER controla a grade. Preservar a selecao entre pesquisas.
*/
Definir Alfa aBusca;
Definir Alfa aPrefixo;
Definir Alfa aErroCar;
Definir Alfa aHashSession;
Definir Numero nParamCodFil;
Definir Numero nParamCodEmp;
Definir Numero nParamNumOrc;
Definir Alfa aUsuarioCar;
Definir Alfa aDonoCar;
Definir Alfa C_DUAL;
Definir Alfa C_USU_T119CAR;
Definir Funcao contarMarcados();

@ Guardar criterios antes de a SGI salvar a linha em edicao. @
aBusca = filDesPro;
LimpaEspacos(aBusca);
aPrefixo = aBusca + "%";
nTexto = 0;
Se (aBusca <> "")
{
  nTexto = 1;
}
@ Como no carrinho original, somente 1 ativa cada opcao. @
nContrato = 0;
nPromocao = 0;
nEstoque = 0;
nRecentes = 0;
Se (filPreCon = 1)
{
  nContrato = 1;
}
Se (filPrePro = 1)
{
  nPromocao = 1;
}
Se (filProEst = 1)
{
  nEstoque = 1;
}
Se (nFilUltimos = 1)
{
  nRecentes = 1;
}
nPesquisar = nTexto + nContrato + nPromocao + nEstoque + nRecentes;
nEmpCar = nParamCodEmp;
nFilCar = nParamCodFil;
nOrcCar = nParamNumOrc;
Se ((CodUsu <= 0) ou (nEmpCar <= 0) ou (nFilCar <= 0) ou (nOrcCar <= 0) ou
    (nEmpCar <> USU_T119OCT_USU_CODEMP) ou (nFilCar <> USU_T119OCT_USU_CODFIL)
    ou (nOrcCar <> USU_T119OCT_USU_NUMORC))
{
  Mensagem(Erro, "Confira a chave do carrinho e o usuario.");
}
InserirValoresSGI();
Se ((nEmpCar <> USU_T119OCT_USU_CODEMP) ou (nFilCar <> USU_T119OCT_USU_CODFIL)
    ou (nOrcCar <> USU_T119OCT_USU_NUMORC))
{
  Mensagem(Erro, "O orcamento mudou ao salvar a grade.");
}
IntParaAlfa(CodUsu, aUsuarioCar);
LimpaEspacos(aUsuarioCar);
aDonoCar = "K" + aUsuarioCar + ":%";
SQL_Criar(C_DUAL);
SQL_UsarAbrangencia(C_DUAL, 0);
SQL_UsarSQLSenior2(C_DUAL, 0);
SQL_DefinirComando(C_DUAL, "SELECT SUBSTR(RAWTOHEX(SYS_GUID()), 1, 20) AS aMarca FROM DUAL");
SQL_AbrirCursor(C_DUAL);
aHashSession = "";
Se (SQL_EOF(C_DUAL) = 0)
  SQL_RetornarAlfa(C_DUAL, "aMarca", aHashSession);
SQL_FecharCursor(C_DUAL);
SQL_Destruir(C_DUAL);
Se (aHashSession = "")
  Mensagem(Erro, "Nao foi possivel identificar a pesquisa.");
IniciarTransacao();
ExecSQLEx("UPDATE USU_T119CAR SET USU_FILTER = 0 \
  WHERE USU_CODEMP = :nEmpCar AND USU_CODFIL = :nFilCar \
  AND USU_NUMORC = :nOrcCar AND USU_FILTER = 1 \
  AND (TRIM(USU_HASH) IS NULL OR USU_HASH LIKE :aDonoCar)", nErroCar, aErroCar);
Se ((nErroCar = 0) e (nPesquisar > 0))
{
  ExecSQLEx("UPDATE USU_T119CAR SET USU_FILTER = 1 \
    WHERE USU_CODEMP = :nEmpCar AND USU_CODFIL = :nFilCar \
    AND USU_NUMORC = :nOrcCar \
    AND (TRIM(USU_HASH) IS NULL OR USU_HASH LIKE :aDonoCar) \
    AND (:nTexto = 0 OR USU_CODPRO = :aBusca \
      OR UPPER(USU_PROCLI) LIKE UPPER(:aPrefixo) \
      OR UPPER(USU_DESPRO) LIKE UPPER(:aPrefixo)) \
    AND (:nContrato = 0 OR USU_PRECON = 'Sim') \
    AND (:nPromocao = 0 OR USU_PREPRO = 'Sim') \
    AND (:nEstoque = 0 OR USU_ESTMTZ > 0) \
    AND (:nRecentes = 0 OR USU_DATULT >= TRUNC(CURRENT_DATE) - 90)",
    nErroCar, aErroCar);
}
Se (nErroCar <> 0)
{
  DesfazerTransacao();
  Mensagem(Retorna, aErroCar);
}
Senao
{
  @ ExecSQLEx informa o erro, nao a quantidade de linhas. @
  contarMarcados();
  nAntesFim = nMarcados;
  FinalizarTransacao();
  contarMarcados();
  nAposFim = nMarcados;
  USU_T119OCT_Filter = 1;
  AtualizarTabela("USU_T119CAR");
  Se (nAntesFim <> nAposFim)
  {
    Mensagem(Retorna, "A quantidade filtrada mudou ao finalizar a transacao.");
  }
  Senao Se ((nPesquisar > 0) e (nAposFim = 0))
  {
    Mensagem(Retorna, "Nenhum produto marcado. Confira os filtros e o estoque.");
  }
}

Funcao contarMarcados();
{
  SQL_Criar(C_USU_T119CAR);
  SQL_UsarAbrangencia(C_USU_T119CAR, 0);
  SQL_UsarSQLSenior2(C_USU_T119CAR, 0);
  SQL_DefinirComando(C_USU_T119CAR, "SELECT COUNT(*) AS nMarcados \
    FROM USU_T119CAR WHERE USU_CODEMP = :nEmpCar AND USU_CODFIL = :nFilCar \
    AND USU_NUMORC = :nOrcCar AND USU_FILTER = 1 \
    AND (TRIM(USU_HASH) IS NULL OR USU_HASH LIKE :aDonoCar)");
  SQL_DefinirInteiro(C_USU_T119CAR, "nEmpCar", nEmpCar);
  SQL_DefinirInteiro(C_USU_T119CAR, "nFilCar", nFilCar);
  SQL_DefinirInteiro(C_USU_T119CAR, "nOrcCar", nOrcCar);
  SQL_DefinirAlfa(C_USU_T119CAR, "aDonoCar", aDonoCar);
  SQL_AbrirCursor(C_USU_T119CAR);
  SQL_RetornarInteiro(C_USU_T119CAR, "nMarcados", nMarcados);
  SQL_FecharCursor(C_USU_T119CAR);
  SQL_Destruir(C_USU_T119CAR);
}
