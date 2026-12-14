/*
  Chamado: 3532 - 11/12/2026
  Contexto: USU_T119OCT da tela Diversos (nao a tela principal).
  Regra autonoma: declaracoes e funcoes locais abaixo.
  Nao depende da interface de parcelas.
  Rateio em AntesAlterar participa da gravacao da SGI.
  DepoisSelecionar do legado buscava pedido de transferencia:
  nao traduzir essa consulta para NumOrc; equiparacao trata pedido real.
*/
Definir Alfa CodOpe;
Definir Funcao conferirOrcamentoDiv();
Definir Funcao ratearDescontoOrc();
Definir Funcao conferirSqlDiv();
Definir Funcao falharDiv();
Definir Alfa CCAB;
Definir Alfa CITE;
Definir Alfa aErroDiv;
Definir Alfa aMsgDiv;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nPodeDiv;
Definir Numero nErroDiv;
Definir Numero nVlrLiq;
Definir Numero nDscAnt;
Definir Numero nTotalDsc;
Definir Numero nBaseDsc;
Definir Numero nSeqIte;
Definir Numero nUltIte;
Definir Numero nVlrIte;
Definir Numero nRatDsc;
Definir Numero nSomaDsc;
Definir Numero nQtdIte;
Definir Numero nAlterou;

Se (CodOpe = "AntesAlterar")
{
  Se (USU_T119OCT_USU_VLRDPR <> USU_T119OCT_USU_VLRDPR_old)
  {
    ratearDescontoOrc();
  }
}
Se (CodOpe = "DepoisAlterar")
{
  Se (USU_T119OCT_USU_VLRDPR <> USU_T119OCT_USU_VLRDPR_old)
  {
    nAlterou = 1;
    /* Recarregar apos sair de Diversos e executar SimularPedido.
       Nao chamar servico ou AtualizarTabela dentro da gravacao. */
  }
}

Funcao conferirOrcamentoDiv();
{
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
  {
    aMsgDiv = "Selecione um orcamento gravado.";
    falharDiv();
  }
  /* Trava mantida ate a SGI confirmar ou desfazer a gravacao. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErroDiv, aErroDiv);
  conferirSqlDiv();
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT COUNT(*) AS nPodeDiv \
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
  SQL_RetornarInteiro(CCAB, "nPodeDiv", nPodeDiv);
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
  Se (nPodeDiv = 0)
  {
    aMsgDiv = "Orcamento indisponivel para edicao.";
    falharDiv();
  }
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT COALESCE(USU_VLRLIQ, 0) AS nVlrLiq, \
    COALESCE(USU_VLRDPR, 0) AS nDscAnt \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  SQL_RetornarFlutuante(CCAB, "nVlrLiq", nVlrLiq);
  SQL_RetornarFlutuante(CCAB, "nDscAnt", nDscAnt);
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
}

Funcao ratearDescontoOrc();
{
  /* Chamada em AntesAlterar do cabecalho, na transacao da SGI. */
  conferirOrcamentoDiv();
  ExecSQLEx("UPDATE USU_T119OCI SET USU_VLRDSC = USU_VLRDSC \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErroDiv, aErroDiv);
  conferirSqlDiv();
  Se (nDscAnt <> USU_T119OCT_USU_VLRDPR_old)
  {
    aMsgDiv = "Desconto alterado por outra sessao. Recarregue Diversos.";
    falharDiv();
  }
  nBaseDsc = nVlrLiq + nDscAnt;
  nTotalDsc = USU_T119OCT_USU_VLRDPR;
  ArredondarValor(nTotalDsc, 2);
  Se ((nBaseDsc <= 0) ou (nTotalDsc < 0) ou (nTotalDsc > nBaseDsc))
  {
    aMsgDiv = "Confira o desconto e simule o orcamento antes do rateio.";
    falharDiv();
  }
  SQL_Criar(CITE);
  SQL_UsarAbrangencia(CITE, 0);
  SQL_UsarSQLSenior2(CITE, 0);
  SQL_DefinirComando(CITE, "SELECT COUNT(*) AS nQtdIte FROM USU_T119OCI \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CITE, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CITE, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CITE, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CITE);
  SQL_RetornarInteiro(CITE, "nQtdIte", nQtdIte);
  SQL_FecharCursor(CITE);
  SQL_Destruir(CITE);
  Se (nQtdIte = 0)
  {
    aMsgDiv = "Inclua itens antes de ratear desconto.";
    falharDiv();
  }
  SQL_Criar(CITE);
  SQL_UsarAbrangencia(CITE, 0);
  SQL_UsarSQLSenior2(CITE, 0);
  SQL_DefinirComando(CITE, "SELECT USU_SEQIPD AS nSeqIte, \
    USU_VLRLIQ + COALESCE(USU_VLRDSC, 0) AS nVlrIte \
    FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    ORDER BY USU_VLRLIQ, USU_SEQIPD");
  SQL_DefinirInteiro(CITE, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CITE, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CITE, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CITE);
  nSomaDsc = 0;
  Enquanto (SQL_EOF(CITE) = 0)
  {
    SQL_RetornarInteiro(CITE, "nSeqIte", nSeqIte);
    SQL_RetornarFlutuante(CITE, "nVlrIte", nVlrIte);
    nRatDsc = nTotalDsc * nVlrIte / nBaseDsc;
    ArredondarValor(nRatDsc, 2);
    nSomaDsc = nSomaDsc + nRatDsc;
    nUltIte = nSeqIte;
    ExecSQLEx("UPDATE USU_T119OCI SET USU_VLRDSC = :nRatDsc, \
      USU_PERDSC = 0 WHERE USU_CODEMP = :nCodEmp \
      AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
      AND USU_SEQIPD = :nSeqIte", nErroDiv, aErroDiv);
    Se (nErroDiv <> 0)
    {
      SQL_FecharCursor(CITE);
      SQL_Destruir(CITE);
      conferirSqlDiv();
    }
    SQL_Proximo(CITE);
  }
  SQL_FecharCursor(CITE);
  SQL_Destruir(CITE);
  nRatDsc = nRatDsc + nTotalDsc - nSomaDsc;
  ArredondarValor(nRatDsc, 2);
  Se (nRatDsc < 0)
  {
    aMsgDiv = "A diferenca do rateio gerou desconto negativo.";
    falharDiv();
  }
  ExecSQLEx("UPDATE USU_T119OCI SET USU_VLRDSC = :nRatDsc \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SEQIPD = :nUltIte",
    nErroDiv, aErroDiv);
  conferirSqlDiv();
  /* SQL nao recalcula tributos. Impedir liberacao com total desatualizado.
     SimularPedido precisa enviar VLRDSC para preservar este rateio. */
  USU_T119OCT_USU_VLRDPR = nTotalDsc;
  USU_T119OCT_USU_VLRLIQ = 0;
}

Funcao conferirSqlDiv();
{
  Se (nErroDiv <> 0)
  {
    aMsgDiv = "Falha ao ratear desconto do orcamento: " + aErroDiv;
    falharDiv();
  }
}

Funcao falharDiv();
{
  /* A gravacao e o rollback pertencem a SGI desta interface. */
  Mensagem(Erro, aMsgDiv);
}
