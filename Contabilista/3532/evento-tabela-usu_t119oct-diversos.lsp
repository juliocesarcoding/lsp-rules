/*
  Chamado: 3532 - 21/12/2026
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
Definir Alfa C_USU_T119OCT;
Definir Alfa C_USU_T119OCI;
Definir Alfa aErroDiv;
Definir Alfa aMsgDiv;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Alfa aSitDiv;
Definir Alfa aBloDiv;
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
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_SITORC, \
    COALESCE(USU_ORCBLO, 'N') AS USU_ORCBLO, \
    COALESCE(USU_VLRLIQ, 0) AS nVlrLiq, COALESCE(USU_VLRDPR, 0) AS nDscAnt, \
    CASE WHEN EXISTS (SELECT 1 FROM USU_T119INT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc) THEN 1 ELSE 0 END AS nTemFila \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 1)
  {
    SQL_FecharCursor(C_USU_T119OCT);
    SQL_Destruir(C_USU_T119OCT);
    aMsgDiv = "Desconto: orcamento nao encontrado na empresa e filial.";
    falharDiv();
  }
  SQL_RetornarAlfa(C_USU_T119OCT, "USU_SITORC", aSitDiv);
  SQL_RetornarAlfa(C_USU_T119OCT, "USU_ORCBLO", aBloDiv);
  SQL_RetornarInteiro(C_USU_T119OCT, "nTemFila", nTemFila);
  SQL_RetornarFlutuante(C_USU_T119OCT, "nVlrLiq", nVlrLiq);
  SQL_RetornarFlutuante(C_USU_T119OCT, "nDscAnt", nDscAnt);
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
  Se (aSitDiv <> "1")
  {
    aMsgDiv = "Desconto: orcamento fora de edicao. Situacao: " + aSitDiv;
    falharDiv();
  }
  Se (aBloDiv = "S")
  {
    aMsgDiv = "Desconto: orcamento bloqueado (USU_ORCBLO = S).";
    falharDiv();
  }
  Se (nTemFila = 1)
  {
    aMsgDiv = "Desconto: este orcamento ja possui registro na fila.";
    falharDiv();
  }
  Se (nVlrLiq <= 0)
  {
    aMsgDiv = "Simule este orcamento antes de alterar o desconto.";
    falharDiv();
  }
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
  Se ((nBaseDsc <= 0) ou (nTotalDsc < 0) ou
      (nTotalDsc > nBaseDsc))
  {
    aMsgDiv = "Confira o desconto e simule o orcamento antes do rateio.";
    falharDiv();
  }
  SQL_Criar(C_USU_T119OCI);
  SQL_UsarAbrangencia(C_USU_T119OCI, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
  SQL_DefinirComando(C_USU_T119OCI, "SELECT COUNT(*) AS nQtdIte \
    FROM USU_T119OCI \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCI);
  SQL_RetornarInteiro(C_USU_T119OCI, "nQtdIte", nQtdIte);
  SQL_FecharCursor(C_USU_T119OCI);
  SQL_Destruir(C_USU_T119OCI);
  Se (nQtdIte = 0)
  {
    aMsgDiv = "Inclua itens antes de ratear desconto.";
    falharDiv();
  }
  SQL_Criar(C_USU_T119OCI);
  SQL_UsarAbrangencia(C_USU_T119OCI, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
  SQL_DefinirComando(C_USU_T119OCI, "SELECT USU_SEQIPD AS nSeqIte, \
    USU_VLRLIQ + COALESCE(USU_VLRDSC, 0) AS nVlrIte \
    FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    ORDER BY USU_VLRLIQ, USU_SEQIPD");
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCI);
  nSomaDsc = 0;
  Enquanto (SQL_EOF(C_USU_T119OCI) = 0)
  {
    SQL_RetornarInteiro(C_USU_T119OCI, "nSeqIte", nSeqIte);
    SQL_RetornarFlutuante(C_USU_T119OCI, "nVlrIte", nVlrIte);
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
      SQL_FecharCursor(C_USU_T119OCI);
      SQL_Destruir(C_USU_T119OCI);
      conferirSqlDiv();
    }
    SQL_Proximo(C_USU_T119OCI);
  }
  SQL_FecharCursor(C_USU_T119OCI);
  SQL_Destruir(C_USU_T119OCI);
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
