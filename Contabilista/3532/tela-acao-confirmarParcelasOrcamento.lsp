/*
  Chamado: 3532 - 11/12/2026
  Contexto: botao ConfirmarParcelas na interface de parcelas do orcamento.
  Regra independente: todas as funcoes chamadas estao neste arquivo.
  Executar apos salvar as linhas, fora de inclusao/alteracao da SGI.
  Ajusta a diferenca na ultima sequencia somente ao terminar a digitacao.
*/
Definir Alfa CCAB;
Definir Alfa CPAR;
Definir Alfa CSAL;
Definir Alfa aErroPar;
Definir Alfa aMsgPar;
Definir Alfa aTemPar;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nCodCli;
Definir Numero nPodePar;
Definir Numero nErroPar;
Definir Numero nQtdPar;
Definir Numero nUltPar;
Definir Numero nVlrLiq;
Definir Numero nTotalPar;
Definir Numero nVlrPar;
Definir Numero nNovoPar;
Definir Numero nSaldoNovo;
Definir Numero nCredPar;
Definir Numero nUsoPed;
Definir Numero nAlterou;
Definir Numero nTransPar;
Definir Numero nInvalidPar;
Definir Data dEmiPar;
Definir Funcao conferirOrcamentoConf();
Definir Funcao validarSaldoParConf();
Definir Funcao gravarParcelasOrcConf();
Definir Funcao conferirSqlParConf();
Definir Funcao falharParConf();
IniciarTransacao();
nTransPar = 1;
gravarParcelasOrcConf();
FinalizarTransacao();
nTransPar = 0;
AtualizarTabela("USU_T119OCT");
AtualizarTabela("USU_T119PAR");
Mensagem(Retorna, "Parcelas do orcamento confirmadas.");


Funcao conferirOrcamentoConf();
{
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
  {
    aMsgPar = "Selecione um orcamento gravado.";
    falharParConf();
  }
  /* Trava mantida ate a SGI confirmar ou desfazer a gravacao. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErroPar, aErroPar);
  conferirSqlParConf();
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT COUNT(*) AS nPodePar \
    FROM USU_T119OCT O WHERE O.USU_CODEMP = :nCodEmp \
    AND O.USU_CODFIL = :nCodFil AND O.USU_NUMORC = :nNumOrc \
    AND O.USU_SITORC = '1' AND COALESCE(O.USU_ORCBLO, 'N') <> 'S' \
    AND COALESCE(O.USU_NUMPED, 0) = 0 AND NOT EXISTS \
    (SELECT 1 FROM USU_T119INT I WHERE I.USU_CODEMP = O.USU_CODEMP \
    AND I.USU_CODFIL = O.USU_CODFIL AND I.USU_NUMORC = O.USU_NUMORC)");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  SQL_RetornarInteiro(CCAB, "nPodePar", nPodePar);
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
  Se (nPodePar = 0)
  {
    aMsgPar = "Orcamento indisponivel para edicao.";
    falharParConf();
  }
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT USU_CODCLI AS nCodCli, \
    USU_DATEMI AS dEmiPar, COALESCE(USU_VLRLIQ, 0) AS nVlrLiq \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  SQL_RetornarInteiro(CCAB, "nCodCli", nCodCli);
  SQL_RetornarData(CCAB, "dEmiPar", dEmiPar);
  SQL_RetornarFlutuante(CCAB, "nVlrLiq", nVlrLiq);
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
}

Funcao validarSaldoParConf();
{
  /* nSaldoNovo inclui todas as parcelas forma 11 do orcamento.
     Leitura do pedido e somente consumo real, nunca NumOrc como NumPed.
     Nao implementa reserva de credito entre orcamentos concorrentes. */
  SQL_Criar(CSAL);
  SQL_UsarAbrangencia(CSAL, 0);
  SQL_UsarSQLSenior2(CSAL, 0);
  SQL_DefinirComando(CSAL, "SELECT COALESCE(SUM(VLRABE), 0) AS nCredPar \
    FROM E301TCR WHERE CODEMP = :nCodEmp AND CODCLI = :nCodCli \
    AND CODTPT = 'DEV' AND SITTIT = 'AB' AND VLRABE > 0 \
    AND CODTNS <> '90330'");
  SQL_DefinirInteiro(CSAL, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CSAL, "nCodCli", nCodCli);
  SQL_AbrirCursor(CSAL);
  SQL_RetornarFlutuante(CSAL, "nCredPar", nCredPar);
  SQL_FecharCursor(CSAL);
  SQL_Destruir(CSAL);
  SQL_Criar(CSAL);
  SQL_UsarAbrangencia(CSAL, 0);
  SQL_UsarSQLSenior2(CSAL, 0);
  SQL_DefinirComando(CSAL, "SELECT COALESCE(SUM(P.VLRPAR), 0) AS nUsoPed \
    FROM E120PAR P INNER JOIN E120PED C ON C.CODEMP = P.CODEMP \
    AND C.CODFIL = P.CODFIL AND C.NUMPED = P.NUMPED \
    WHERE P.CODEMP = :nCodEmp AND C.CODCLI = :nCodCli \
    AND C.SITPED = 1 AND P.CODFPG = 11");
  SQL_DefinirInteiro(CSAL, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CSAL, "nCodCli", nCodCli);
  SQL_AbrirCursor(CSAL);
  SQL_RetornarFlutuante(CSAL, "nUsoPed", nUsoPed);
  SQL_FecharCursor(CSAL);
  SQL_Destruir(CSAL);
  nCredPar = nCredPar - nUsoPed - nSaldoNovo;
  ArredondarValor(nCredPar, 2);
  Se (nCredPar < 0)
  {
    aMsgPar = "Parcelas de saldo em conta excedem o credito disponivel.";
    falharParConf();
  }
}

Funcao gravarParcelasOrcConf();
{
  conferirOrcamentoConf();
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COUNT(*) AS nPodePar \
    FROM USU_T119OCT O INNER JOIN USU_TSACPRO S \
    ON S.USU_CODEMP = O.USU_CODEMP AND S.USU_NROPRO = O.USU_NROPRO \
    WHERE O.USU_CODEMP = :nCodEmp AND O.USU_CODFIL = :nCodFil \
    AND O.USU_NUMORC = :nNumOrc AND O.USU_NROPRO > 0");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarInteiro(CPAR, "nPodePar", nPodePar);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
  Se (nPodePar = 0)
  {
    aMsgPar = "Informe um SAC valido em Diversos.";
    falharParConf();
  }
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COUNT(*) AS nInvalidPar \
    FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    AND (COALESCE(USU_VLRPAR, 0) <= 0 OR USU_VCTPAR IS NULL \
    OR COALESCE(USU_CODFPG, 0) <= 0)");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarInteiro(CPAR, "nInvalidPar", nInvalidPar);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
  Se (nInvalidPar > 0)
  {
    aMsgPar = "Confira valor, vencimento e forma das parcelas.";
    falharParConf();
  }
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COUNT(*) AS nQtdPar, \
    COALESCE(MAX(USU_SEQPAR), 0) AS nUltPar, \
    COALESCE(SUM(ROUND(USU_VLRPAR, 2)), 0) AS nTotalPar \
    FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarInteiro(CPAR, "nQtdPar", nQtdPar);
  SQL_RetornarInteiro(CPAR, "nUltPar", nUltPar);
  SQL_RetornarFlutuante(CPAR, "nTotalPar", nTotalPar);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
  aTemPar = "N";
  Se (nQtdPar > 0)
  {
    aTemPar = "S";
    Se (nVlrLiq <= 0)
    {
      aMsgPar = "Simule o orcamento antes de ajustar as parcelas.";
      falharParConf();
    }
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT USU_VLRPAR AS nVlrPar FROM USU_T119PAR \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SEQPAR = :nUltPar");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(CPAR, "nUltPar", nUltPar);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarFlutuante(CPAR, "nVlrPar", nVlrPar);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
    /* Mesmo ajuste do legado, agora na maior sequencia deterministica.
       Pode ser saldo integral, nao apenas um centavo. */
    nNovoPar = nVlrPar + nVlrLiq - nTotalPar;
    ArredondarValor(nNovoPar, 2);
    Se (nNovoPar <= 0)
    {
      aMsgPar = "O ajuste do total deixaria a ultima parcela sem valor.";
      falharParConf();
    }
    ExecSQLEx("UPDATE USU_T119PAR SET USU_VLRPAR = :nNovoPar \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_SEQPAR = :nUltPar",
      nErroPar, aErroPar);
    conferirSqlParConf();
    ExecSQLEx("UPDATE USU_T119PAR SET USU_VLRPAR = ROUND(USU_VLRPAR, 2), \
      USU_PERPAR = ROUND(ROUND(USU_VLRPAR, 2) * 100 / :nVlrLiq, 4) \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc", nErroPar, aErroPar);
    conferirSqlParConf();
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COALESCE(SUM(USU_VLRPAR), 0) AS nSaldoNovo \
    FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    AND USU_CODFPG = 11");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarFlutuante(CPAR, "nSaldoNovo", nSaldoNovo);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
    Se (nSaldoNovo > 0)
    {
      validarSaldoParConf();
    }
  }
  ExecSQLEx("UPDATE USU_T119OCT SET USU_TEMPAR = :aTemPar \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErroPar, aErroPar);
  conferirSqlParConf();
  nAlterou = 1;
  /* Atualizacao visual somente apos terminar a gravacao da SGI. */
}

Funcao conferirSqlParConf();
{
  Se (nErroPar <> 0)
  {
    Se (nTransPar = 1)
    {
      DesfazerTransacao();
      nTransPar = 0;
    }
    aMsgPar = "Falha ao gravar dados do orcamento: " + aErroPar;
    falharParConf();
  }
}

Funcao falharParConf();
{
  Se (nTransPar = 1)
  {
    DesfazerTransacao();
    nTransPar = 0;
  }
  Mensagem(Erro, aMsgPar);
}
