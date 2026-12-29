/*
  Chamado: 3532
  Alteracao: 28/12/2026
  Contexto: acao SGI LiberarOrcamento, inclusao ou alteracao pela copia.
  Vincular ao cabecalho USU_T119OCT, fora de inclusao/alteracao pendente.
  Salvar e simular antes de executar. Esta acao libera dados persistidos;
  nao chama InserirValoresSGI nem salva valores antigos da interface.
  Total positivo nao comprova atualidade da simulacao/margem.
  Versao 3. Usar isVendaRapida da interface, como em iniciaOrcamento.
  Apenas a origem VENDA_RAPIDA permite confirmar o cliente automaticamente.
  Bloquear edicao e demais acoes na SGI quando SITORC <> '1' ou ORCBLO='S'.
  Todos os escritores devem respeitar a trava e o estado do cabecalho.
  Compilacao, vinculo na tela e homologacao pendentes no Senior.
*/
/* 3532 - 28/12/2026. Aviso comercial SGI, sem decidir aprovacao. */
Definir Funcao avisarVen();
Definir Alfa C_USU_T119OCT;
Definir Alfa C_USU_T119OCI;
Definir Alfa aAvisoVen;
Definir Alfa aTnsVen;
Definir Alfa aAutoVen;
Definir Alfa aProVen;
Definir Alfa aQtdVenMin;
Definir Funcao enviarFila();
Definir Funcao buscarCabecalho();
Definir Funcao validarCabecalho();
Definir Funcao validarCliente();
Definir Funcao validarItens();
Definir Funcao validarParcelas();
Definir Funcao validarRota();
Definir Funcao conferirFila();
Definir Funcao gravarLiberacao();
Definir Funcao conferirSql();
Definir Funcao interromper();

Definir Alfa CCAB;
Definir Numero nSemNegociacao;
Definir Alfa CCLI;
Definir Alfa CITE;
Definir Alfa CROTA;
Definir Alfa CFILA;
Definir Alfa CHIST;
Definir Alfa CPAR;
Definir Alfa aTemPar;
Definir Numero nQtdPar;
Definir Numero nTotPar;
Definir Numero nInvPar;
Definir Alfa aSitOrc;
Definir Alfa aOrcBlo;
Definir Alfa aObsOrc;
Definir Alfa aCodRoe;
Definir Alfa aCodCpg;
Definir Alfa aTnsPro;
Definir Alfa aCodMoe;
Definir Alfa aIntNet;
Definir Alfa aEmaNfe;
Definir Alfa aUsuNfe;
Definir Alfa aUsuCon;
Definir Alfa aOrigem;
Definir Alfa aIdeExt;
Definir Alfa aErro;
Definir Alfa aMsg;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nCodCli;
Definir Numero nCodTra;
Definir Numero nCodFpg;
Definir Numero nNumPed;
Definir Numero nIdMag;
Definir Numero nCepEnt;
Definir Numero nSeqEnt;
Definir Numero nQtdIte;
Definir Numero nInvalidos;
Definir Numero nMovidos;
Definir Numero nTemFila;
Definir Numero nSeqInt;
Definir Numero nSeqApv;
Definir Numero nVlrLiq;
Definir Numero nAchou;
Definir Numero nErro;
Definir Numero nTrans;
Definir Numero nUsuGer;
Definir Numero nHorGer;
Definir Data dDatGer;

nTrans = 0;
nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
{
  aMsg = "Selecione um orcamento gravado para liberar.";
  interromper();
}

/* Prevalidacao sem gravar dados da tela nem abrir transacao. */
buscarCabecalho();
validarCabecalho();
conferirFila();

/* Sem alerta, segue normalmente. So Sim confirma um alerta. */
nRespVen = 0;
avisarVen();
Se (nRespVen = 0)
{
  enviarFila();
}

Funcao avisarVen();
{
  aAvisoVen = "";
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT OCT.USU_TNSPRO, OCT.USU_MARABS, \
    REP.USU_MARMIN, TNS.USU_LIBVEN FROM USU_T119OCT OCT \
    LEFT JOIN E090REP REP ON REP.CODREP = OCT.USU_CODREP \
    LEFT JOIN E001TNS TNS ON TNS.CODEMP = OCT.USU_CODEMP \
    AND TNS.CODTNS = OCT.USU_TNSPRO \
    WHERE OCT.USU_CODEMP = :nCodEmp AND OCT.USU_CODFIL = :nCodFil \
    AND OCT.USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 0)
  {
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TNSPRO", aTnsVen);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_LIBVEN", aAutoVen);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_MARABS", nAbsVen);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_MARMIN", nMinVen);
  }
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
  LimpaEspacos(aTnsVen);
  LimpaEspacos(aAutoVen);

  Se (nAbsVen < 0)
  {
    aAvisoVen = "A margem absoluta esta negativa. ";
  }
  Senao Se (nAbsVen < nMinVen)
  {
    aAvisoVen = "A margem esta abaixo do minimo do representante. ";
  }
  Se ((aTnsVen = "90113") ou (aTnsVen = "90114") ou (aTnsVen = "BRINDE"))
  {
    aAvisoVen = aAvisoVen + "Transacao de bonificacao, doacao ou brinde. ";
  }

  /* VEN 201 so se aplica com os dois minimos positivos. */
  Se (nMinVen > 0)
  {
    SQL_Criar(C_USU_T119OCI);
    SQL_UsarAbrangencia(C_USU_T119OCI, 0);
    SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
    SQL_DefinirComando(C_USU_T119OCI, "SELECT OCI.USU_CODPRO \
      FROM USU_T119OCI OCI INNER JOIN E075PRO PRO \
      ON PRO.CODEMP = OCI.USU_CODEMP AND PRO.CODPRO = OCI.USU_CODPRO \
      WHERE OCI.USU_CODEMP = :nCodEmp AND OCI.USU_CODFIL = :nCodFil \
      AND OCI.USU_NUMORC = :nNumOrc AND PRO.USU_MCCMIN > 0 \
      AND OCI.USU_PERMAR < PRO.USU_MCCMIN ORDER BY OCI.USU_SEQIPD");
    SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(C_USU_T119OCI);
    nQtdVenMin = 0;
    Enquanto (SQL_EOF(C_USU_T119OCI) = 0)
    {
      Se (nQtdVenMin = 0)
      {
        SQL_RetornarAlfa(C_USU_T119OCI, "USU_CODPRO", aProVen);
        LimpaEspacos(aProVen);
      }
      nQtdVenMin = nQtdVenMin + 1;
      SQL_Proximo(C_USU_T119OCI);
    }
    SQL_FecharCursor(C_USU_T119OCI);
    SQL_Destruir(C_USU_T119OCI);
    Se (nQtdVenMin > 0)
    {
      IntParaAlfa(nQtdVenMin, aQtdVenMin);
      aAvisoVen = aAvisoVen + "Itens abaixo da margem minima: " +
        aQtdVenMin + " (primeiro produto: " + aProVen + "). ";
    }
  }
  Se (aAvisoVen <> "")
  {
    Se ((isVendaRapida = 1) ou (aAutoVen = "S"))
    {
      aAvisoVen = aAvisoVen + "Ha previsao de liberacao automatica de VEN. ";
    }
    Senao
    {
      aAvisoVen = aAvisoVen + "O pedido pode exigir aprovacao de Vendas. ";
    }
    aAvisoVen = aAvisoVen + "Deseja enviar para a fila? [&Sim,&Nao]";
    nRespVen = Mensagem(Retorna, aAvisoVen);
  }
}

Funcao enviarFila();
{
  IniciarTransacao();
  nTrans = 1;
  /* Serializa duas liberacoes pela chave completa do cabecalho. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
  buscarCabecalho();
  validarCabecalho();
  conferirFila();

  /* Aguarda gravacoes nos itens existentes antes da conferencia. Novas
     inclusoes tambem devem obter a trava do cabecalho antes de gravar. */
  ExecSQLEx("UPDATE USU_T119OCI SET USU_SITIPD = '4' \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
  validarCliente();
  validarItens();
  validarParcelas();
  validarRota();
  gravarLiberacao();
  FinalizarTransacao();
  nTrans = 0;

  /* Nao salvar novamente a interface depois do commit. */
  AtualizarTabela("USU_T119OCT");
  AtualizarTabela("USU_T119OCI");
  aMsg = "Orcamento liberado para integracao do pedido. Solicitacao na fila.";
  Mensagem(Retorna, aMsg);
}

Funcao buscarCabecalho();
{
  nAchou = 0;
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT USU_CODCLI AS nCodCli, \
    CASE WHEN USU_T119OCT.USU_CLICON > 0 AND NOT EXISTS ( \
      SELECT 1 FROM USU_TNEGCOM NEG WHERE NEG.USU_CODEMP = USU_T119OCT.USU_CODEMP \
      AND NEG.USU_CODCLI = USU_T119OCT.USU_CLICON AND NEG.USU_SITREG = 'A') \
      THEN 1 ELSE 0 END AS nSemNegociacao, \
    COALESCE(USU_NUMPED, 0) AS nNumPed, \
    COALESCE(USU_SITORC, ' ') AS aSitOrc, \
    COALESCE(USU_ORCBLO, 'N') AS aOrcBlo, \
    COALESCE(USU_OBSORC, ' ') AS aObsOrc, \
    COALESCE(USU_CODTRA, 0) AS nCodTra, \
    COALESCE(USU_CODROE, ' ') AS aCodRoe, \
    COALESCE(USU_CODCPG, ' ') AS aCodCpg, \
    COALESCE(USU_CODFPG, 0) AS nCodFpg, \
    COALESCE(USU_TNSPRO, ' ') AS aTnsPro, \
    COALESCE(USU_CODMOE, ' ') AS aCodMoe, \
    COALESCE(USU_SEQENT, 0) AS nSeqEnt, \
    COALESCE(USU_IDMAGENTO, 0) AS nIdMag, \
    COALESCE(USU_VLRLIQ, 0) AS nVlrLiq FROM USU_T119OCT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  Se (SQL_EOF(CCAB) = 0)
  {
    nAchou = 1;
    SQL_RetornarInteiro(CCAB, "nCodCli", nCodCli);
    SQL_RetornarInteiro(CCAB, "nSemNegociacao", nSemNegociacao);
    SQL_RetornarInteiro(CCAB, "nNumPed", nNumPed);
    SQL_RetornarInteiro(CCAB, "nCodTra", nCodTra);
    SQL_RetornarInteiro(CCAB, "nCodFpg", nCodFpg);
    SQL_RetornarInteiro(CCAB, "nSeqEnt", nSeqEnt);
    SQL_RetornarInteiro(CCAB, "nIdMag", nIdMag);
    SQL_RetornarAlfa(CCAB, "aSitOrc", aSitOrc);
    SQL_RetornarAlfa(CCAB, "aOrcBlo", aOrcBlo);
    SQL_RetornarAlfa(CCAB, "aObsOrc", aObsOrc);
    SQL_RetornarAlfa(CCAB, "aCodRoe", aCodRoe);
    SQL_RetornarAlfa(CCAB, "aCodCpg", aCodCpg);
    SQL_RetornarAlfa(CCAB, "aTnsPro", aTnsPro);
    SQL_RetornarAlfa(CCAB, "aCodMoe", aCodMoe);
    SQL_RetornarFlutuante(CCAB, "nVlrLiq", nVlrLiq);
  }
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
  Se (nAchou = 0)
  {
    aMsg = "Orcamento nao encontrado.";
    interromper();
  }
}

Funcao validarCabecalho();
{
  LimpaEspacos(aSitOrc);
  LimpaEspacos(aOrcBlo);
  LimpaEspacos(aObsOrc);
  LimpaEspacos(aCodRoe);
  LimpaEspacos(aCodCpg);
  LimpaEspacos(aTnsPro);
  LimpaEspacos(aCodMoe);
  Se (nNumPed < 0)
  {
    aMsg = "Numero de pedido invalido no orcamento.";
    interromper();
  }
  Se ((aSitOrc <> "1") ou (aOrcBlo = "S"))
  {
    aMsg = "Somente orcamento em edicao e desbloqueado pode ser liberado.";
    interromper();
  }
  Se (nCodCli <= 0)
  {
    aMsg = "Informe o cliente do orcamento.";
    interromper();
  }
  Se (nSemNegociacao = 1)
  {
    aMsg = "Cliente de contrato nao possui negociacao comercial ativa.";
    interromper();
  }
  Se (nCodTra <= 0)
  {
    aMsg = "Informe a transportadora antes de liberar o orcamento.";
    interromper();
  }
  Se ((isVendaRapida <> 1) e (aObsOrc = ""))
  {
    aMsg = "Preencha a observacao do orcamento antes de liberar.";
    interromper();
  }
  Se ((aCodCpg = "") ou (nCodFpg <= 0))
  {
    aMsg = "Informe a condicao e a forma de pagamento.";
    interromper();
  }
  Se ((aTnsPro = "") ou (aCodMoe = ""))
  {
    aMsg = "Confira a transacao e a moeda do orcamento.";
    interromper();
  }
  Se (nVlrLiq <= 0)
  {
    aMsg = "Salve e simule o orcamento. O valor liquido deve ser positivo.";
    interromper();
  }
}

Funcao conferirFila();
{
  SQL_Criar(CFILA);
  SQL_UsarAbrangencia(CFILA, 0);
  SQL_UsarSQLSenior2(CFILA, 0);
  SQL_DefinirComando(CFILA, "SELECT COUNT(*) AS nTemFila \
    FROM USU_T119INT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CFILA, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CFILA, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CFILA, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CFILA);
  SQL_RetornarInteiro(CFILA, "nTemFila", nTemFila);
  SQL_FecharCursor(CFILA);
  SQL_Destruir(CFILA);
  Se (nTemFila > 0)
  {
    aMsg = "Orcamento ja possui solicitacao de integracao. Confira a fila; " +
           "esta acao nao reenvia solicitacoes, inclusive em erro.";
    interromper();
  }
}

Funcao validarCliente();
{
  nAchou = 0;
  SQL_Criar(CCLI);
  SQL_UsarAbrangencia(CCLI, 0);
  SQL_UsarSQLSenior2(CCLI, 0);
  SQL_DefinirComando(CCLI, "SELECT COALESCE(INTNET, ' ') AS aIntNet, \
    COALESCE(EMANFE, ' ') AS aEmaNfe, \
    COALESCE(USU_EMANFE, ' ') AS aUsuNfe, \
    COALESCE(USU_EMACON, ' ') AS aUsuCon FROM E085CLI \
    WHERE CODCLI = :nCodCli");
  SQL_DefinirInteiro(CCLI, "nCodCli", nCodCli);
  SQL_AbrirCursor(CCLI);
  Se (SQL_EOF(CCLI) = 0)
  {
    nAchou = 1;
    SQL_RetornarAlfa(CCLI, "aIntNet", aIntNet);
    SQL_RetornarAlfa(CCLI, "aEmaNfe", aEmaNfe);
    SQL_RetornarAlfa(CCLI, "aUsuNfe", aUsuNfe);
    SQL_RetornarAlfa(CCLI, "aUsuCon", aUsuCon);
  }
  SQL_FecharCursor(CCLI);
  SQL_Destruir(CCLI);
  Se (nAchou = 0)
  {
    aMsg = "Cliente do orcamento nao encontrado em E085CLI.";
    interromper();
  }
  LimpaEspacos(aIntNet);
  LimpaEspacos(aEmaNfe);
  LimpaEspacos(aUsuNfe);
  LimpaEspacos(aUsuCon);
  Se ((isVendaRapida <> 1) e (aIntNet = ""))
  {
    aMsg = "Preencha E085CLI.INTNET no cadastro do cliente.";
    interromper();
  }
  Se ((isVendaRapida <> 1) e (aEmaNfe = ""))
  {
    aMsg = "Preencha E085CLI.EMANFE no cadastro do cliente.";
    interromper();
  }
  Se ((isVendaRapida <> 1) e (aUsuNfe = ""))
  {
    aMsg = "Preencha E085CLI.USU_EMANFE no cadastro do cliente.";
    interromper();
  }
  Se ((isVendaRapida <> 1) e (aUsuCon = ""))
  {
    aMsg = "Preencha E085CLI.USU_EMACON no cadastro do cliente.";
    interromper();
  }
}

Funcao validarItens();
{
  SQL_Criar(CITE);
  SQL_UsarAbrangencia(CITE, 0);
  SQL_UsarSQLSenior2(CITE, 0);
  SQL_DefinirComando(CITE, "SELECT COUNT(*) AS nQtdIte, \
    COUNT(CASE WHEN COALESCE(USU_VLRBRU, 0) <= 0 THEN 1 END) AS nSemSim, \
    COALESCE(SUM(CASE WHEN COALESCE(USU_QTDORC, 0) <= 0 \
    OR COALESCE(USU_PREUNI, 0) <= 0 OR TRIM(USU_CODPRO) IS NULL \
    OR TRIM(USU_CODTPR) IS NULL OR TRIM(USU_CODDEP) IS NULL \
    OR TRIM(USU_TNSPRO) IS NULL OR TRIM(USU_UNIMED) IS NULL \
    OR TRIM(USU_CPLIPC) IS NULL THEN 1 ELSE 0 END), 0) AS nInvalidos, \
    COALESCE(SUM(CASE WHEN COALESCE(USU_QTDVEN, 0) <> 0 \
    OR COALESCE(USU_QTDCAN, 0) <> 0 THEN 1 ELSE 0 END), 0) AS nMovidos \
    FROM USU_T119OCI WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CITE, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CITE, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CITE, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CITE);
  SQL_RetornarInteiro(CITE, "nQtdIte", nQtdIte);
  SQL_RetornarInteiro(CITE, "nSemSim", nSemSim);
  SQL_RetornarInteiro(CITE, "nInvalidos", nInvalidos);
  SQL_RetornarInteiro(CITE, "nMovidos", nMovidos);
  SQL_FecharCursor(CITE);
  SQL_Destruir(CITE);
  Se (nQtdIte = 0)
  {
    aMsg = "Inclua pelo menos um item antes de liberar o orcamento.";
    interromper();
  }
  Se (nQtdIte > 100)
  {
    aMsg = "O orcamento excede a capacidade atual de simulacao: 100 itens.";
    interromper();
  }
  Se (nInvalidos > 0)
  {
    aMsg = "Confira quantidade, preco, produto, tabela, deposito, " +
           "transacao, unidade e descricao de todos os itens.";
    interromper();
  }
  Se (nSemSim > 0)
  {
    aMsg = "Ha itens sem valor bruto. Simule o orcamento antes de liberar.";
    interromper();
  }
  Se (nMovidos > 0)
  {
    aMsg = "Ha itens com quantidade vendida ou cancelada. " +
           "Esta acao permite somente envio integral.";
    interromper();
  }
}

Funcao validarParcelas();
{
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COALESCE(USU_TEMPAR, 'N') AS aTemPar \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarAlfa(CPAR, "aTemPar", aTemPar);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
  Se (aTemPar = "S")
  {
    SQL_Criar(CPAR);
    SQL_UsarAbrangencia(CPAR, 0);
    SQL_UsarSQLSenior2(CPAR, 0);
    SQL_DefinirComando(CPAR, "SELECT COUNT(*) AS nQtdPar, \
      COALESCE(SUM(USU_VLRPAR), 0) AS nTotPar, \
      COALESCE(SUM(CASE WHEN COALESCE(USU_VLRPAR, 0) <= 0 \
      OR USU_VCTPAR IS NULL OR COALESCE(USU_CODFPG, 0) <= 0 \
      THEN 1 ELSE 0 END), 0) AS nInvPar \
      FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp \
      AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
    SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
    SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(CPAR);
    SQL_RetornarInteiro(CPAR, "nQtdPar", nQtdPar);
    SQL_RetornarFlutuante(CPAR, "nTotPar", nTotPar);
    SQL_RetornarInteiro(CPAR, "nInvPar", nInvPar);
    SQL_FecharCursor(CPAR);
    SQL_Destruir(CPAR);
    nTotPar = nTotPar - nVlrLiq;
    ArredondarValor(nTotPar, 2);
    Se ((nQtdPar = 0) ou (nInvPar > 0) ou (nTotPar <> 0))
    {
      aMsg = "Confira e confirme as parcelas especiais antes de liberar.";
      interromper();
    }
  }
}

Funcao validarRota();
{
  /* Criterio da regra 190: rota ja informada e preservada. */
  Se (aCodRoe = "")
  {
    nAchou = 0;
    SQL_Criar(CROTA);
    SQL_UsarAbrangencia(CROTA, 0);
    SQL_UsarSQLSenior2(CROTA, 0);
    Se ((nCodTra = 1) ou (nCodTra = 274))
    {
      SQL_DefinirComando(CROTA, "SELECT COALESCE(CASE \
        WHEN RED.CODTRA > 0 THEN RED.CEPTRA \
        WHEN :nSeqEnt > 0 THEN ENT.CEPENT \
        WHEN CLI.CEPENT > 0 THEN CLI.CEPENT ELSE CLI.CEPCLI END, 0) \
        AS nCepEnt FROM E085CLI CLI INNER JOIN E085HCL HCL \
        ON HCL.CODCLI = CLI.CODCLI AND HCL.CODEMP = :nCodEmp \
        AND HCL.CODFIL = :nCodFil LEFT JOIN E085ENT ENT \
        ON ENT.CODCLI = CLI.CODCLI AND ENT.SEQENT = :nSeqEnt \
        LEFT JOIN E073TRA RED ON RED.CODTRA = HCL.CODRED \
        WHERE CLI.CODCLI = :nCodCli");
      SQL_DefinirInteiro(CROTA, "nSeqEnt", nSeqEnt);
      SQL_DefinirInteiro(CROTA, "nCodEmp", nCodEmp);
      SQL_DefinirInteiro(CROTA, "nCodFil", nCodFil);
      SQL_DefinirInteiro(CROTA, "nCodCli", nCodCli);
      SQL_AbrirCursor(CROTA);
      nCepEnt = 0;
      Se (SQL_EOF(CROTA) = 0)
      {
        SQL_RetornarInteiro(CROTA, "nCepEnt", nCepEnt);
      }
      SQL_FecharCursor(CROTA);
      SQL_Destruir(CROTA);
      Se (nCepEnt <= 0)
      {
        aMsg = "Confira o CEP de entrega para validar a rota do orcamento.";
        interromper();
      }
      SQL_Criar(CROTA);
      SQL_UsarAbrangencia(CROTA, 0);
      SQL_UsarSQLSenior2(CROTA, 0);
      SQL_DefinirComando(CROTA, "SELECT USU_CODROE AS aCodRoe \
        FROM E008CEP WHERE :nCepEnt BETWEEN CEPINI AND CEPFIM \
        AND TRIM(USU_CODROE) IS NOT NULL ORDER BY USU_CODROE DESC");
      SQL_DefinirInteiro(CROTA, "nCepEnt", nCepEnt);
    }
    Senao
    {
      SQL_DefinirComando(CROTA, "SELECT USU_CODROE AS aCodRoe \
        FROM E073TRA WHERE CODTRA = :nCodTra \
        AND TRIM(USU_CODROE) IS NOT NULL");
      SQL_DefinirInteiro(CROTA, "nCodTra", nCodTra);
    }
    SQL_AbrirCursor(CROTA);
    Se (SQL_EOF(CROTA) = 0)
    {
      nAchou = 1;
      SQL_RetornarAlfa(CROTA, "aCodRoe", aCodRoe);
    }
    SQL_FecharCursor(CROTA);
    SQL_Destruir(CROTA);
    Se (nAchou = 0)
    {
      aMsg = "Nao ha rota cadastrada para a entrega. " +
             "Confira o CEP ou USU_CODROE da transportadora.";
      interromper();
    }
  }
}

Funcao gravarLiberacao();
{
  /* Fila vazia conferida sob a trava: primeira solicitacao da chave. */
  nSeqInt = 1;
  aOrigem = "SGI";
  Se (isVendaRapida = 1)
  {
    aOrigem = "VENDA_RAPIDA";
  }
  aIdeExt = " ";
  Se (nIdMag > 0)
  {
    IntParaAlfa(nIdMag, aIdeExt);
  }
  dDatGer = DatSis;
  nHorGer = HorSis;
  nUsuGer = CodUsu;
  SQL_Criar(CHIST);
  SQL_UsarAbrangencia(CHIST, 0);
  SQL_UsarSQLSenior2(CHIST, 0);
  SQL_DefinirComando(CHIST, "SELECT COALESCE(MAX(USU_SEQAPV), 0) + 1 \
    AS nSeqApv FROM USU_T119APV WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CHIST, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CHIST, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CHIST, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CHIST);
  SQL_RetornarInteiro(CHIST, "nSeqApv", nSeqApv);
  SQL_FecharCursor(CHIST);
  SQL_Destruir(CHIST);

  ExecSQLEx("INSERT INTO USU_T119INT \
    (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQINT, USU_ORIINT, \
    USU_IDEEXT, USU_NUMPED, USU_SITINT, USU_DATGER, USU_HORGER, \
    USU_USUGER, USU_OBSPRC) VALUES \
    (:nCodEmp, :nCodFil, :nNumOrc, :nSeqInt, :aOrigem, :aIdeExt, \
    :nNumPed, 'NP', :dDatGer, :nHorGer, :nUsuGer, \
    'Liberado para integracao do pedido.')", nErro, aErro);
  conferirSql();
  ExecSQLEx("INSERT INTO USU_T119APV \
    (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQAPV, USU_DATGER, \
    USU_HORGER, USU_USUGER, USU_OBSAPV) VALUES \
    (:nCodEmp, :nCodFil, :nNumOrc, :nSeqApv, :dDatGer, :nHorGer, \
    :nUsuGer, 'Liberado para integracao de pedido. Sem decisao por area.')",
    nErro, aErro);
  conferirSql();
  ExecSQLEx("UPDATE USU_T119OCT SET USU_SITORC = '4', USU_ORCBLO = 'S', \
    USU_CODROE = :aCodRoe WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
}

Funcao conferirSql();
{
  Se (nErro <> 0)
  {
    aMsg = "Nao foi possivel liberar o orcamento. Detalhes: " + aErro;
    interromper();
  }
}

Funcao interromper();
{
  Se (nTrans = 1)
  {
    DesfazerTransacao();
    nTrans = 0;
  }
  Mensagem(Erro, aMsg);
}
