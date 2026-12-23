/*
  Chamado: 3532 - 21/12/2026
  Contexto: webservice, porta com.senior.cwb.orcamento.gerarPedidosOrcamento3.
  Sem parametros de entrada. Fila: NP pendente, PR processado, ER erro.
  Um lote por empresa/filial, sem alterar o contexto de execucao.
  IdeExt identifica o orcamento dentro do lote. Uma sequencia por copia.
  Saidas: statusRetorno (1/0), mensagemRetorno (alfa),
  qtdGerados, qtdErros, qtdIgnorados (numericas).
  Executar sincronamente no servidor/agendador, nunca em tela ativa.
  Ordenar por empresa/filial, orcamento e produto/sequencia.
  NP sem pedido inclui. NP com pedido altera o mesmo numero.
  Nao manter transacao local durante Executar de servico.
  Executar sem sobreposicao. A lista protege apenas o lote desta execucao.
  Conferir pedidos sem vinculo apos interrupcao antes de retomar a fila.
  PR confirma fechamento, mesmo com pendencias comerciais no pedido.
  Conferir USU_OBSPRC e USU_REQREC antes de retomar uma etapa comercial.
  Nao executar junto com a versao 2. Ambas consomem a mesma fila.
*/
Definir interno.com.senior.cwb.pedidoVendas.aprovaVendas wsVen;
Definir interno.com.senior.cwb.utils.liberaPedido wsCli;
Definir Funcao confirmarCliente();
Definir Alfa aOrigem;
Definir Alfa aRetRes;
Definir interno.com.senior.cwb.pedidoVendas.aprovaFinanceiro wsFin;
Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_18 wsRes;
Definir Funcao validarPagamento();
Definir Funcao tratarFechados();
Definir Funcao lerAprovacoes();
Definir Funcao liberarVendas();
Definir Funcao liberarFinanceiro();
Definir Funcao reservarItens();
Definir Funcao registrarPos();
Definir Lista lFechados;
Definir Alfa C_USU_TFPGCPGTRA;
Definir Alfa C_USU_VDETPED;
Definir Alfa aAprVen;
Definir Alfa aAprFin;
Definir Alfa aAprCpr;
Definir Alfa aAprPcp;
Definir Alfa aLibVen;
Definir Alfa aLibFin;
Definir Alfa aReserva;
Definir Alfa aFalhaPos;
Definir Alfa aErroPos;
Definir Alfa aMsgPos;
Definir Alfa aQtdPos;
Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_18 wsPed;
Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_18 wsFec;
Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_18 wsRea;
Definir Lista lLote;
Definir Alfa aSitPed;
Definir Alfa aErroRea;
Definir Alfa aMsgRea;
Definir Funcao buscarGrupos();
Definir Funcao buscarOrcamentos();
Definir Funcao criarPedido();
Definir Funcao lerOrcamento();
Definir Funcao conferirLote();
Definir Funcao prepararAlteracao();
Definir Funcao reabilitarPedido();
Definir Funcao tratarPedido();
Definir Funcao processarOrcamento();
Definir Funcao prepararFila();
Definir Funcao conferirOrcamento();
Definir Funcao conferirPedido();
Definir Funcao montarCabecalho();
Definir Funcao montarItens();
Definir Funcao montarParcelas();
Definir Funcao limparServico();
Definir Funcao gerarLote();
Definir Funcao lerResposta();
Definir Funcao conferirRetorno();
Definir Funcao contarItens();
Definir Funcao conferirItens();
Definir Funcao conferirCopia();
Definir Funcao montarExclusoes();
Definir Numero nIteExc;
Definir Funcao gravarVinculo();
Definir Funcao fecharPedido();
Definir Funcao registrarResultado();
Definir Funcao conferirSql();
/* Dois cursores simultaneos na fila, grupo e solicitacoes do grupo. */
Definir Alfa C_USU_T119INT_GRP;
Definir Alfa C_USU_T119INT;
Definir Alfa C_USU_T119OCT;
Definir Numero nSemNegociacao;
Definir Alfa C_USU_T119OCI;
Definir Alfa C_USU_T119PAR;
Definir Alfa C_E120PED;
Definir Alfa C_E120IPD;
Definir Alfa C_E120PAR;
Definir Alfa aOpeExe;
Definir Alfa aSitOk;
Definir Alfa aSitFim;
Definir Alfa aMsg;
Definir Alfa aErro;
Definir Alfa aCodRep;
Definir Alfa aCodFpg;
Definir Alfa aTipPed;
Definir Alfa aCodTra;
Definir Alfa aVlrFre;
Definir Alfa aVlrFrd;
Definir Alfa aVlrSeg;
Definir Alfa aVlrEmb;
Definir Alfa aVlrEnc;
Definir Alfa aVlrOut;
Definir Alfa aVlrDar;
Definir Alfa aVlrOud;
Definir Alfa aPerDs1;
Definir Alfa aPerDs2;
Definir Alfa aPerDs3;
Definir Alfa aPerDs4;
Definir Alfa aPerDs5;
Definir Alfa aCliCon;
Definir Alfa aNroPro;
Definir Alfa aIdMag;
Definir Alfa aQtdOrc;
Definir Alfa aPreUni;
Definir Alfa aPerDsc;
Definir Alfa aVlrDsc;
Definir Alfa aPerOfe;
Definir Alfa aPerAcr;
Definir Alfa aSeqPar;
Definir Alfa aDiaPar;
Definir Alfa aVlrPar;
Definir Alfa aPerPar;
Definir Alfa aFpgPar;
Definir Alfa aDatEmi;
Definir Alfa aDatPrv;
Definir Alfa aDatEnt;
Definir Alfa aVctPar;
Definir Alfa aErroGer;
Definir Alfa aErroFec;
Definir Alfa aMsgFec;
Definir Alfa aRetPro;
Definir Alfa aRetPar;
Definir Alfa aRetSer;
Definir Alfa aRetObs;
Definir Alfa aFecPro;
Definir Alfa aFecPar;
Definir Alfa aFecSer;
Definir Alfa aFecObs;
Definir Alfa aEmpRet;
Definir Alfa aEnvio;
Definir Alfa aVinculo;
Definir Alfa aResultado;
Definir Alfa aNumOrc;
Definir Alfa aNumPed;
Definir Alfa aSeqInt;
Definir Data dDatPrc;
Definir Alfa aCodCpg;
Definir Alfa aTnsPro;
Definir Data dDatEmi;
Definir Data dDatPrv;
Definir Alfa aCodRoe;
Definir Alfa aCifFob;
Definir Alfa aSomFre;
Definir Alfa aPedCab;
Definir Alfa aObsOrc;
Definir Alfa aTemPar;
Definir Alfa aPgtAnt;
Definir Alfa aAcePar;
Definir Alfa aCodMoe;
Definir Alfa aTipFat;
Definir Alfa aResEst;
Definir Alfa aCodPro;
Definir Alfa aCodDer;
Definir Alfa aTnsIte;
Definir Alfa aCodDep;
Definir Alfa aCodTpr;
Definir Alfa aUniMed;
Definir Alfa aCplIpc;
Definir Alfa aPedIte;
Definir Alfa aSeqPcl;
Definir Data dDatEnt;
Definir Alfa aCodStr;
Definir Data dVctPar;
Definir Alfa aMarAbs;
Definir Alfa aTipLig;
Definir Alfa aEmaReq;
Definir Alfa aFatPdv;

/* Somente chaves e dados de conferencia. Os itens ficam no proprio WS. */
lLote.DefinirCampos();
lLote.AdicionarCampo("NumOrc", Numero);
lLote.AdicionarCampo("SeqInt", Numero);
lLote.AdicionarCampo("NumPed", Numero);
lLote.AdicionarCampo("CodCli", Numero);
lLote.AdicionarCampo("QtdIte", Numero);
lLote.AdicionarCampo("Reabriu", Numero);
lLote.EfetivarCampos();
lFechados.DefinirCampos();
lFechados.AdicionarCampo("NumOrc", Numero);
lFechados.AdicionarCampo("SeqInt", Numero);
lFechados.AdicionarCampo("NumPed", Numero);
lFechados.AdicionarCampo("CodCli", Numero);
lFechados.EfetivarCampos();
aSitOk = "PR";
Se (CodUsu <= 0)
{
  nErroFila = 1;
  aMsg = "Usuario de execucao invalido para registrar a tentativa.";
}
Senao
{
  buscarGrupos();
}

gerarPedidosOrcamento3.qtdGerados = nQtdGer;
gerarPedidosOrcamento3.qtdErros = nQtdErro;
gerarPedidosOrcamento3.qtdIgnorados = nQtdIgn;
gerarPedidosOrcamento3.statusRetorno = 1;
Se ((nErroFila = 1) ou (nQtdErro > 0))
{
  gerarPedidosOrcamento3.statusRetorno = 0;
}
Se (nErroFila = 0)
{
  aMsg = "Fila percorrida. Consulte as quantidades e USU_T119INT.USU_OBSPRC.";
}
Se (nQtdPos > 0)
{
  IntParaAlfa(nQtdPos, aQtdPos);
  aMsg = aMsg + " Falhas apos fechamento: " + aQtdPos + ". " + aErroPos;
}
gerarPedidosOrcamento3.mensagemRetorno = aMsg;

Funcao buscarGrupos();
{
  SQL_Criar(C_USU_T119INT_GRP);
  SQL_UsarAbrangencia(C_USU_T119INT_GRP, 0);
  SQL_UsarSQLSenior2(C_USU_T119INT_GRP, 0);
  SQL_DefinirComando(C_USU_T119INT_GRP, "SELECT USU_CODEMP, USU_CODFIL \
    FROM USU_T119INT WHERE USU_SITINT = 'NP' \
    GROUP BY USU_CODEMP, USU_CODFIL ORDER BY USU_CODEMP, USU_CODFIL");
  SQL_AbrirCursor(C_USU_T119INT_GRP);
  Enquanto ((SQL_EOF(C_USU_T119INT_GRP) = 0) e (nErroFila = 0))
  {
    SQL_RetornarInteiro(C_USU_T119INT_GRP, "USU_CODEMP", nCodEmp);
    SQL_RetornarInteiro(C_USU_T119INT_GRP, "USU_CODFIL", nCodFil);
    limparServico();
    buscarOrcamentos();
    Se ((nErroFila = 0) e (wsPed.pedido.QtdLinhas > 0))
    {
      gerarLote();
    }
    SQL_Proximo(C_USU_T119INT_GRP);
  }
  SQL_FecharCursor(C_USU_T119INT_GRP);
  SQL_Destruir(C_USU_T119INT_GRP);
}

Funcao buscarOrcamentos();
{
  SQL_Criar(C_USU_T119INT);
  SQL_UsarAbrangencia(C_USU_T119INT, 0);
  SQL_UsarSQLSenior2(C_USU_T119INT, 0);
  SQL_DefinirComando(C_USU_T119INT, "SELECT FIL.USU_NUMORC, FIL.USU_SEQINT, \
    COALESCE(FIL.USU_ORIINT, ' ') AS USU_ORIINT, \
    COALESCE(OCT.USU_NUMPED, 0) AS nNumPed \
    FROM USU_T119INT FIL LEFT JOIN USU_T119OCT OCT \
    ON OCT.USU_CODEMP = FIL.USU_CODEMP AND OCT.USU_CODFIL = FIL.USU_CODFIL \
    AND OCT.USU_NUMORC = FIL.USU_NUMORC WHERE FIL.USU_CODEMP = :nCodEmp \
    AND FIL.USU_CODFIL = :nCodFil AND FIL.USU_SITINT = 'NP' \
    ORDER BY FIL.USU_NUMORC, FIL.USU_SEQINT");
  SQL_DefinirInteiro(C_USU_T119INT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119INT, "nCodFil", nCodFil);
  SQL_AbrirCursor(C_USU_T119INT);
  Enquanto ((SQL_EOF(C_USU_T119INT) = 0) e (nErroFila = 0))
  {
    nNumPed = 0;
    SQL_RetornarInteiro(C_USU_T119INT, "USU_NUMORC", nNumOrc);
    SQL_RetornarInteiro(C_USU_T119INT, "USU_SEQINT", nSeqInt);
    SQL_RetornarAlfa(C_USU_T119INT, "USU_ORIINT", aOrigem);
    LimpaEspacos(aOrigem);
    SQL_RetornarInteiro(C_USU_T119INT, "nNumPed", nNumPed);
    conferirLote();
    Se (nRepetido = 0)
    {
      processarOrcamento();
    }
    Senao
    {
      nQtdIgn++;
    }
    SQL_Proximo(C_USU_T119INT);
  }
  SQL_FecharCursor(C_USU_T119INT);
  SQL_Destruir(C_USU_T119INT);
}

/* Validar antes de reabilitar ou enviar. Cada restricao e independente. */
Funcao validarPagamento();
{
  SQL_Criar(C_USU_TFPGCPGTRA);
  SQL_UsarAbrangencia(C_USU_TFPGCPGTRA, 0);
  SQL_UsarSQLSenior2(C_USU_TFPGCPGTRA, 0);
  SQL_DefinirComando(C_USU_TFPGCPGTRA, "SELECT \
    COUNT(CASE WHEN USU_CODCPG > ' ' THEN 1 END) AS nTemCpg, \
    COUNT(CASE WHEN USU_CODCPG = :aCodCpg THEN 1 END) AS nOkCpg, \
    COUNT(CASE WHEN USU_CODTRA > 0 THEN 1 END) AS nTemTra, \
    COUNT(CASE WHEN USU_CODTRA = :nCodTra THEN 1 END) AS nOkTra \
    FROM USU_TFPGCPGTRA \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFPG = :nCodFpg");
  SQL_DefinirInteiro(C_USU_TFPGCPGTRA, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_TFPGCPGTRA, "nCodFpg", nCodFpg);
  SQL_DefinirAlfa(C_USU_TFPGCPGTRA, "aCodCpg", aCodCpg);
  SQL_DefinirInteiro(C_USU_TFPGCPGTRA, "nCodTra", nCodTra);
  SQL_AbrirCursor(C_USU_TFPGCPGTRA);
  SQL_RetornarInteiro(C_USU_TFPGCPGTRA, "nTemCpg", nTemCpg);
  SQL_RetornarInteiro(C_USU_TFPGCPGTRA, "nOkCpg", nOkCpg);
  SQL_RetornarInteiro(C_USU_TFPGCPGTRA, "nTemTra", nTemTra);
  SQL_RetornarInteiro(C_USU_TFPGCPGTRA, "nOkTra", nOkTra);
  SQL_FecharCursor(C_USU_TFPGCPGTRA);
  SQL_Destruir(C_USU_TFPGCPGTRA);
  Se ((nTemCpg > 0) e (nOkCpg = 0))
  {
    nValido = 0;
    aMsg = "Condicao nao permitida para a forma de pagamento.";
  }
  Senao Se ((nTemTra > 0) e (nOkTra = 0))
  {
    nValido = 0;
    aMsg = "Transportadora nao permitida para a forma de pagamento.";
  }
}

Funcao processarOrcamento();
{
  nValido = 1;
  nFechou = 0;
  nReabriu = 0;
  aMsg = "";
  criarPedido();
  montarCabecalho();
  Se (nValido = 1)
  {
    validarPagamento();
  }
  Se ((nValido = 1) e (aOpeExe = "A"))
  {
    conferirPedido();
  }
  Se (nValido = 1)
  {
    montarItens();
  }
  Se (nValido = 1)
  {
    montarParcelas();
  }
  Se ((nValido = 1) e (aOpeExe = "A"))
  {
    conferirCopia();
  }
  @ Reler NP sob trava depois de validar a proposta. @
  IniciarTransacao();
  nTrans = 1;
  prepararFila();
  Se (nTrans = 1)
  {
    Se (nLiberado = 0)
    {
      DesfazerTransacao();
      nTrans = 0;
      nQtdIgn++;
    }
    Senao Se (nValido = 0)
    {
      registrarResultado();
    }
    Senao
    {
      FinalizarTransacao();
      nTrans = 0;
      Se (aOpeExe = "A")
      {
        prepararAlteracao();
        Se (nValido = 0)
        {
          registrarResultado();
        }
      }
    }
  }
  Se ((nErroFila = 0) e (nLiberado = 1) e (nValido = 1))
  {
    lLote.Adicionar();
    lLote.NumOrc = nNumOrc;
    lLote.SeqInt = nSeqInt;
    lLote.NumPed = nNumPed;
    lLote.CodCli = nCodCli;
    lLote.QtdIte = nQtdIte;
    lLote.Reabriu = nReabriu;
    lLote.Gravar();
  }
  Senao
  {
    @ Remover apenas este pedido e suas grades, mantendo o restante do lote. @
    wsPed.pedido.LinhaAtual = wsPed.pedido.QtdLinhas - 1;
    wsPed.pedido.ExcluirLinha();
  }
}

Funcao lerOrcamento();
{
  nNumOrc = lLote.NumOrc;
  nSeqInt = lLote.SeqInt;
  nNumPed = lLote.NumPed;
  nCodCli = lLote.CodCli;
  nQtdIte = lLote.QtdIte;
  nReabriu = lLote.Reabriu;
  aOpeExe = "I";
  Se (nNumPed > 0)
  {
    aOpeExe = "A";
  }
}

Funcao conferirLote();
{
  @ A lista e reiniciada por empresa/filial. Deixar repeticoes em NP. @
  nRepetido = 0;
  nTemOrc = lLote.Primeiro();
  Enquanto ((nTemOrc = 1) e (nRepetido = 0))
  {
    Se ((lLote.NumOrc = nNumOrc) ou
        ((nNumPed > 0) e (lLote.NumPed = nNumPed)))
    {
      nRepetido = 1;
    }
    Senao
    {
      nTemOrc = lLote.Proximo();
    }
  }
}

Funcao prepararFila();
{
  nLiberado = 0;
  /* Mesmo bloqueio de cabecalho das regras de edicao/liberacao. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
  Se (nErroFila = 0)
  {
    ExecSQLEx("UPDATE USU_T119INT SET USU_SITINT = USU_SITINT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt \
      AND USU_SITINT = 'NP'",
      nErro, aErro);
    conferirSql();
  }
  Se (nErroFila = 0)
  {
    conferirOrcamento();
    Se ((nLiberado = 1) e (nValido = 1))
    {
      nUsuPrc = CodUsu;
      dDatPrc = DatSis;
      nHorPrc = HorSis;
      IntParaAlfa(nNumOrc, aNumOrc);
      IntParaAlfa(nSeqInt, aSeqInt);
      aEnvio = "Orcamento=" + aNumOrc + "; sequencia=" + aSeqInt;
      ExecSQLEx("UPDATE USU_T119INT SET \
        USU_NUMPED = :nNumPed, USU_DATPRC = :dDatPrc, USU_HORPRC = :nHorPrc, \
        USU_USUPRC = :nUsuPrc, USU_REQENV = :aEnvio, \
        USU_OBSPRC = 'Lote preparado para envio. Aguardando retorno.' \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt",
        nErro, aErro);
      conferirSql();
    }
  }
}

Funcao conferirOrcamento();
{
  nLiberado = 0;
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  @ Somente NP participa, independentemente do historico da tentativa. @
  SQL_DefinirComando(C_USU_T119OCT, "SELECT \
    COALESCE(FIL.USU_NUMPED, 0) AS nPedFila, \
    COALESCE(OCT.USU_NUMPED, 0) AS nPedOrc, \
    CASE WHEN OCT.USU_SITORC = '4' AND OCT.USU_ORCBLO = 'S' \
      THEN 1 ELSE 0 END AS nCabOk \
    FROM USU_T119INT FIL LEFT JOIN USU_T119OCT OCT \
    ON OCT.USU_CODEMP = FIL.USU_CODEMP AND OCT.USU_CODFIL = FIL.USU_CODFIL \
    AND OCT.USU_NUMORC = FIL.USU_NUMORC \
    WHERE FIL.USU_CODEMP = :nCodEmp AND FIL.USU_CODFIL = :nCodFil \
    AND FIL.USU_NUMORC = :nNumOrc AND FIL.USU_SEQINT = :nSeqInt \
    AND FIL.USU_SITINT = 'NP'");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(C_USU_T119OCT, "nSeqInt", nSeqInt);
  SQL_AbrirCursor(C_USU_T119OCT);
  Se (SQL_EOF(C_USU_T119OCT) = 0)
  {
    nLiberado = 1;
    SQL_RetornarInteiro(C_USU_T119OCT, "nPedFila", nPedFila);
    SQL_RetornarInteiro(C_USU_T119OCT, "nPedOrc", nPedOrc);
    SQL_RetornarInteiro(C_USU_T119OCT, "nCabOk", nCabOk);
    Se (nCabOk = 0)
    {
      nValido = 0;
      aMsg = "Orcamento ausente ou sem liberacao para integracao (4/S).";
    }
    Senao Se ((nPedOrc < 0) ou (nPedOrc <> nNumPed) ou
              ((nPedFila <> 0) e (nPedFila <> nPedOrc)))
    {
      nValido = 0;
      aMsg = "Vinculo alterado ou divergente. Confira o pedido.";
    }
  }
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
}

Funcao limparServico();
{
  lLote.Limpar();
  /* ExcluirLinha e LinhaAtual sao operacoes documentadas das listas.
     Limpar pais remove os filhos; nao acumular pedidos entre iteracoes. */
  Enquanto (wsPed.pedido.QtdLinhas > 0)
  {
    wsPed.pedido.LinhaAtual = 0;
    wsPed.pedido.ExcluirLinha();
  }
  Enquanto (wsPed.respostaPedido.QtdLinhas > 0)
  {
    wsPed.respostaPedido.LinhaAtual = 0;
    wsPed.respostaPedido.ExcluirLinha();
  }
  wsPed.ignorarErrosParcela = "N";
}

Funcao criarPedido();
{
  wsPed.pedido.CriarLinha();
  IntParaAlfa(nNumOrc, aNumOrc);
  wsPed.pedido.ideExt = aNumOrc;
  aOpeExe = "I";
  Se (nNumPed > 0)
  {
    aOpeExe = "A";
  }
  wsPed.pedido.opeExe = aOpeExe;
  wsPed.pedido.codEmp = nCodEmp;
  wsPed.pedido.codFil = nCodFil;
  wsPed.pedido.numPed = nNumPed;
  wsPed.pedido.fecPed = "N";
}

Funcao montarCabecalho();
{
  SQL_Criar(C_USU_T119OCT);
  SQL_UsarAbrangencia(C_USU_T119OCT, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
  SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_NUMPED, USU_CODCLI, \
    USU_CODREP, USU_CODCPG, USU_CODFPG, USU_TIPPED, USU_PRCPED, \
    USU_TNSPRO, USU_DATEMI, USU_DATPRV, USU_SEQENT, USU_CODTRA, USU_CODROE, \
    USU_CIFFOB, USU_SOMFRE, USU_VLRFRE, USU_VLRFRD, USU_VLRSEG, USU_VLREMB, \
    USU_VLRENC, USU_VLROUT, USU_VLRDAR, USU_VLROUD, USU_PERDS1, USU_PERDS2, \
    USU_PERDS3, USU_PERDS4, USU_PERDS5, USU_PEDCLI, USU_OBSORC, USU_TEMPAR, \
    USU_PGTANT, USU_ACEPAR, USU_CATCLI, USU_CODMOE, USU_TIPFAT, USU_RESEST, \
    USU_TIPLIG, USU_EMAREQ, USU_FATPDV, \
    USU_CLICON, USU_NROPRO, USU_IDMAGENTO, USU_VLRLIQ, USU_MARABS \
    , CASE WHEN USU_T119OCT.USU_CLICON > 0 AND NOT EXISTS ( \
      SELECT 1 FROM USU_TNEGCOM NEG WHERE NEG.USU_CODEMP = USU_T119OCT.USU_CODEMP \
      AND NEG.USU_CODCLI = USU_T119OCT.USU_CLICON AND NEG.USU_SITREG = 'A') \
      THEN 1 ELSE 0 END AS nSemNegociacao \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCT);

  Se (SQL_EOF(C_USU_T119OCT) = 0)
  {
    nPedOrc = 0;
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_NUMPED", nPedOrc);
    Se (nPedOrc <> nNumPed)
    {
      nValido = 0;
      aMsg = "Pedido da fila difere do orcamento. Conferir vinculo.";
    }
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CODCLI", nCodCli);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CODREP", nCodRep);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_CODCPG", aCodCpg);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CODFPG", nCodFpg);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_TIPPED", nTipPed);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_PRCPED", nPrcPed);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TNSPRO", aTnsPro);
    SQL_RetornarData(C_USU_T119OCT, "USU_DATEMI", dDatEmi);
    SQL_RetornarData(C_USU_T119OCT, "USU_DATPRV", dDatPrv);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_SEQENT", nSeqEnt);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CODTRA", nCodTra);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_CODROE", aCodRoe);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_CIFFOB", aCifFob);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_SOMFRE", aSomFre);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLRFRE", nVlrFre);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLRFRD", nVlrFrd);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLRSEG", nVlrSeg);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLREMB", nVlrEmb);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLRENC", nVlrEnc);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLROUT", nVlrOut);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLRDAR", nVlrDar);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLROUD", nVlrOud);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_PERDS1", nPerDs1);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_PERDS2", nPerDs2);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_PERDS3", nPerDs3);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_PERDS4", nPerDs4);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_PERDS5", nPerDs5);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_PEDCLI", aPedCab);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_OBSORC", aObsOrc);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TEMPAR", aTemPar);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_PGTANT", aPgtAnt);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_ACEPAR", aAcePar);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CATCLI", nCatCli);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_CODMOE", aCodMoe);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TIPFAT", aTipFat);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_RESEST", aResEst);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_TIPLIG", aTipLig);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_EMAREQ", aEmaReq);
    SQL_RetornarAlfa(C_USU_T119OCT, "USU_FATPDV", aFatPdv);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_CLICON", nCliCon);
    SQL_RetornarInteiro(C_USU_T119OCT, "nSemNegociacao", nSemNegociacao);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_NROPRO", nNroPro);
    SQL_RetornarInteiro(C_USU_T119OCT, "USU_IDMAGENTO", nIdMag);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_VLRLIQ", nVlrLiq);
    SQL_RetornarFlutuante(C_USU_T119OCT, "USU_MARABS", nMarAbs);

  }
  Senao
  {
    nValido = 0;
    aMsg = "Cabecalho do orcamento nao encontrado.";
  }
  SQL_FecharCursor(C_USU_T119OCT);
  SQL_Destruir(C_USU_T119OCT);
  Se (nValido = 1)
  {
    LimpaEspacos(aObsOrc);
    Se (nSemNegociacao = 1)
    {
      nValido = 0;
      aMsg = "Cliente de contrato nao possui negociacao comercial ativa.";
    }
    Senao Se ((nCodCli <= 0) ou (nCodRep <= 0) ou (nCodTra <= 0) ou
        (nVlrLiq <= 0))
    {
      nValido = 0;
      aMsg = "Confira cliente, representante, transporte e total simulado.";
    }
    Senao Se ((aOrigem <> "VENDA_RAPIDA") e (aObsOrc = ""))
    {
      nValido = 0;
      aMsg = "Preencha a observacao do orcamento.";
    }
    wsPed.pedido.codCli = nCodCli;
    IntParaAlfa(nCodRep, aCodRep);
    wsPed.pedido.codRep = aCodRep;
    wsPed.pedido.codCpg = aCodCpg;
    IntParaAlfa(nCodFpg, aCodFpg);
    wsPed.pedido.codFpg = aCodFpg;
    IntParaAlfa(nTipPed, aTipPed);
    wsPed.pedido.tipPed = aTipPed;
    wsPed.pedido.prcPed = nPrcPed;
    wsPed.pedido.tnsPro = aTnsPro;
    Se (dDatEmi > 0)
    {
      ConverteMascara(3, dDatEmi, aDatEmi, "DD/MM/YYYY");
      wsPed.pedido.datEmi = aDatEmi;
    }
    Se (dDatPrv > 0)
    {
      ConverteMascara(3, dDatPrv, aDatPrv, "DD/MM/YYYY");
      wsPed.pedido.datPrv = aDatPrv;
    }
    wsPed.pedido.seqEnt = nSeqEnt;
    IntParaAlfa(nCodTra, aCodTra);
    wsPed.pedido.codTra = aCodTra;
    wsPed.pedido.codRoe = aCodRoe;
    wsPed.pedido.cifFob = aCifFob;
    wsPed.pedido.somFre = aSomFre;
    DecimalParaAlfa(nVlrFre, aVlrFre);
    wsPed.pedido.vlrFre = aVlrFre;
    DecimalParaAlfa(nVlrFrd, aVlrFrd);
    wsPed.pedido.vlrFrd = aVlrFrd;
    DecimalParaAlfa(nVlrSeg, aVlrSeg);
    wsPed.pedido.vlrSeg = aVlrSeg;
    DecimalParaAlfa(nVlrEmb, aVlrEmb);
    wsPed.pedido.vlrEmb = aVlrEmb;
    DecimalParaAlfa(nVlrEnc, aVlrEnc);
    wsPed.pedido.vlrEnc = aVlrEnc;
    DecimalParaAlfa(nVlrOut, aVlrOut);
    wsPed.pedido.vlrOut = aVlrOut;
    DecimalParaAlfa(nVlrDar, aVlrDar);
    wsPed.pedido.vlrDar = aVlrDar;
    DecimalParaAlfa(nVlrOud, aVlrOud);
    wsPed.pedido.vlrOud = aVlrOud;
    DecimalParaAlfa(nPerDs1, aPerDs1);
    wsPed.pedido.perDs1 = aPerDs1;
    DecimalParaAlfa(nPerDs2, aPerDs2);
    wsPed.pedido.perDs2 = aPerDs2;
    DecimalParaAlfa(nPerDs3, aPerDs3);
    wsPed.pedido.perDs3 = aPerDs3;
    DecimalParaAlfa(nPerDs4, aPerDs4);
    wsPed.pedido.perDs4 = aPerDs4;
    DecimalParaAlfa(nPerDs5, aPerDs5);
    wsPed.pedido.perDs5 = aPerDs5;
    wsPed.pedido.pedCli = aPedCab;
    wsPed.pedido.obsPed = aObsOrc;
    wsPed.pedido.temPar = aTemPar;
    wsPed.pedido.pgtAnt = aPgtAnt;
    wsPed.pedido.acePar = aAcePar;
    wsPed.pedido.catCli = nCatCli;
    wsPed.pedido.codMoe = aCodMoe;

    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_TIPFAT";
    wsPed.pedido.usuario.vlrUsu = aTipFat;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_MARABS";
    DecimalParaAlfa(nMarAbs, aMarAbs);
    wsPed.pedido.usuario.vlrUsu = aMarAbs;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_RESEST";
    wsPed.pedido.usuario.vlrUsu = aResEst;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_CLICON";
    IntParaAlfa(nCliCon, aCliCon);
    wsPed.pedido.usuario.vlrUsu = aCliCon;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_NROPRO";
    IntParaAlfa(nNroPro, aNroPro);
    wsPed.pedido.usuario.vlrUsu = aNroPro;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_IDMAGENTO";
    IntParaAlfa(nIdMag, aIdMag);
    wsPed.pedido.usuario.vlrUsu = aIdMag;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_EMAREQ";
    wsPed.pedido.usuario.vlrUsu = aEmaReq;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_tipLig";
    wsPed.pedido.usuario.vlrUsu = aTipLig;
    wsPed.pedido.usuario.CriarLinha();
    wsPed.pedido.usuario.cmpUsu = "USU_FATPDV";
    wsPed.pedido.usuario.vlrUsu = aFatPdv;
  }
}

Funcao montarItens();
{
  nQtdIte = 0;
  nIteAlt = 0;
  SQL_Criar(C_USU_T119OCI);
  SQL_UsarAbrangencia(C_USU_T119OCI, 0);
  SQL_UsarSQLSenior2(C_USU_T119OCI, 0);
  SQL_DefinirComando(C_USU_T119OCI, "SELECT IPD.SEQIPD, OCI.USU_SEQIPD, \
    OCI.USU_CODPRO, OCI.USU_CODDER, OCI.USU_TNSPRO, OCI.USU_CODDEP, \
    OCI.USU_CODTPR, OCI.USU_QTDORC, OCI.USU_PREUNI, OCI.USU_UNIMED, \
    OCI.USU_CPLIPC, OCI.USU_PEDCLI, OCI.USU_SEQPCL, OCI.USU_DATENT, \
    OCI.USU_PERDSC, OCI.USU_VLRDSC, OCI.USU_PEROFE, OCI.USU_PERACR, \
    OCI.USU_CODSTR \
    FROM USU_T119OCI OCI LEFT JOIN E120IPD IPD \
    ON IPD.CODEMP = OCI.USU_CODEMP AND IPD.CODFIL = OCI.USU_CODFIL \
    AND IPD.NUMPED = :nNumPed AND IPD.SEQIPD = OCI.USU_SEQIPD \
    AND IPD.CODPRO = OCI.USU_CODPRO \
    AND COALESCE(IPD.CODDER, ' ') = COALESCE(OCI.USU_CODDER, ' ') \
    WHERE OCI.USU_CODEMP = :nCodEmp AND OCI.USU_CODFIL = :nCodFil \
    AND OCI.USU_NUMORC = :nNumOrc \
    ORDER BY OCI.USU_CODPRO ASC, OCI.USU_SEQIPD ASC");
  SQL_DefinirInteiro(C_USU_T119OCI, "nNumPed", nNumPed);
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_T119OCI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_T119OCI, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_USU_T119OCI);

  Enquanto ((SQL_EOF(C_USU_T119OCI) = 0) e (nValido = 1))
  {
    nItePed = 0;
    SQL_RetornarInteiro(C_USU_T119OCI, "SEQIPD", nItePed);
    SQL_RetornarInteiro(C_USU_T119OCI, "USU_SEQIPD", nSeqIpd);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_CODPRO", aCodPro);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_CODDER", aCodDer);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_TNSPRO", aTnsIte);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_CODDEP", aCodDep);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_CODTPR", aCodTpr);
    SQL_RetornarFlutuante(C_USU_T119OCI, "USU_QTDORC", nQtdOrc);
    SQL_RetornarFlutuante(C_USU_T119OCI, "USU_PREUNI", nPreUni);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_UNIMED", aUniMed);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_CPLIPC", aCplIpc);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_PEDCLI", aPedIte);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_SEQPCL", aSeqPcl);
    SQL_RetornarData(C_USU_T119OCI, "USU_DATENT", dDatEnt);
    SQL_RetornarFlutuante(C_USU_T119OCI, "USU_PERDSC", nPerDsc);
    SQL_RetornarFlutuante(C_USU_T119OCI, "USU_VLRDSC", nVlrDsc);
    SQL_RetornarFlutuante(C_USU_T119OCI, "USU_PEROFE", nPerOfe);
    SQL_RetornarFlutuante(C_USU_T119OCI, "USU_PERACR", nPerAcr);
    SQL_RetornarAlfa(C_USU_T119OCI, "USU_CODSTR", aCodStr);

    Se ((nQtdOrc <= 0) ou (nPreUni <= 0) ou (nSeqIpd <= 0))
    {
      nValido = 0;
      aMsg = "Item com sequencia, quantidade ou preco invalido.";
    }
    Senao
    {
      wsPed.pedido.produto.CriarLinha();
      wsPed.pedido.produto.opeExe = "I";
      Se ((aOpeExe = "A") e (nItePed = nSeqIpd))
      {
        wsPed.pedido.produto.opeExe = "A";
        nIteAlt++;
      }
      wsPed.pedido.produto.seqIpd = nSeqIpd;
      wsPed.pedido.produto.codPro = aCodPro;
      wsPed.pedido.produto.codDer = aCodDer;
      wsPed.pedido.produto.tnsPro = aTnsIte;
      wsPed.pedido.produto.codDep = aCodDep;
      wsPed.pedido.produto.codTpr = aCodTpr;
      DecimalParaAlfa(nQtdOrc, aQtdOrc);
      wsPed.pedido.produto.qtdPed = aQtdOrc;
      DecimalParaAlfa(nPreUni, aPreUni);
      wsPed.pedido.produto.preUni = aPreUni;
      wsPed.pedido.produto.uniMed = aUniMed;
      wsPed.pedido.produto.cplIpd = aCplIpc;
      wsPed.pedido.produto.pedCli = aPedIte;
      wsPed.pedido.produto.seqPcl = aSeqPcl;
      Se (dDatEnt > 0)
      {
        ConverteMascara(3, dDatEnt, aDatEnt, "DD/MM/YYYY");
        wsPed.pedido.produto.datEnt = aDatEnt;
      }
      DecimalParaAlfa(nPerDsc, aPerDsc);
      wsPed.pedido.produto.perDsc = aPerDsc;
      DecimalParaAlfa(nVlrDsc, aVlrDsc);
      wsPed.pedido.produto.vlrDsc = aVlrDsc;
      DecimalParaAlfa(nPerOfe, aPerOfe);
      wsPed.pedido.produto.perOfe = aPerOfe;
      DecimalParaAlfa(nPerAcr, aPerAcr);
      wsPed.pedido.produto.perAcr = aPerAcr;
      wsPed.pedido.produto.codStr = aCodStr;

      /* Percentual tem precedencia; nao duplicar desconto calculado. */
      Se (nPerDsc > 0)
      {
        wsPed.pedido.produto.vlrDsc = "0";
      }
      wsPed.pedido.produto.resEst = aResEst;
      nQtdIte++;
    }
    SQL_Proximo(C_USU_T119OCI);
  }
  SQL_FecharCursor(C_USU_T119OCI);
  SQL_Destruir(C_USU_T119OCI);
  Se ((nValido = 1) e (nQtdIte = 0))
  {
    nValido = 0;
    aMsg = "Orcamento sem produtos para gerar.";
  }
}

Funcao montarParcelas();
{
  Se (aTemPar = "S")
  {
    nQtdPar = 0;
    nParAlt = 0;
    nTotPar = 0;
    SQL_Criar(C_USU_T119PAR);
    SQL_UsarAbrangencia(C_USU_T119PAR, 0);
    SQL_UsarSQLSenior2(C_USU_T119PAR, 0);
    SQL_DefinirComando(C_USU_T119PAR, "SELECT E120PAR.SEQPAR, \
      USU_T119PAR.USU_SEQPAR, USU_T119PAR.USU_VCTPAR, \
      USU_T119PAR.USU_DIAPAR, USU_T119PAR.USU_VLRPAR, \
      USU_T119PAR.USU_PERPAR, USU_T119PAR.USU_CODFPG \
      FROM USU_T119PAR LEFT JOIN E120PAR \
      ON E120PAR.CODEMP = USU_T119PAR.USU_CODEMP \
      AND E120PAR.CODFIL = USU_T119PAR.USU_CODFIL \
      AND E120PAR.NUMPED = :nNumPed \
      AND E120PAR.SEQPAR = USU_T119PAR.USU_SEQPAR \
      WHERE USU_T119PAR.USU_CODEMP = :nCodEmp \
      AND USU_T119PAR.USU_CODFIL = :nCodFil \
      AND USU_T119PAR.USU_NUMORC = :nNumOrc \
      ORDER BY USU_T119PAR.USU_SEQPAR ASC");
    SQL_DefinirInteiro(C_USU_T119PAR, "nNumPed", nNumPed);
    SQL_DefinirInteiro(C_USU_T119PAR, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_T119PAR, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_USU_T119PAR, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(C_USU_T119PAR);

    Enquanto ((SQL_EOF(C_USU_T119PAR) = 0) e (nValido = 1))
    {
      nParPed = 0;
      SQL_RetornarInteiro(C_USU_T119PAR, "SEQPAR", nParPed);
      SQL_RetornarInteiro(C_USU_T119PAR, "USU_SEQPAR", nSeqPar);
      SQL_RetornarData(C_USU_T119PAR, "USU_VCTPAR", dVctPar);
      SQL_RetornarInteiro(C_USU_T119PAR, "USU_DIAPAR", nDiaPar);
      SQL_RetornarFlutuante(C_USU_T119PAR, "USU_VLRPAR", nVlrPar);
      SQL_RetornarFlutuante(C_USU_T119PAR, "USU_PERPAR", nPerPar);
      SQL_RetornarInteiro(C_USU_T119PAR, "USU_CODFPG", nFpgPar);

      Se ((nSeqPar <= 0) ou (nVlrPar <= 0) ou (nFpgPar <= 0) ou
          ((dVctPar <= 0) e (nDiaPar <= 0)))
      {
        nValido = 0;
        aMsg = "Parcela especial invalida.";
      }
      Senao
      {
        wsPed.pedido.parcelas.CriarLinha();
        wsPed.pedido.parcelas.opeExe = "I";
        Se ((aOpeExe = "A") e (nParPed = nSeqPar))
        {
          wsPed.pedido.parcelas.opeExe = "A";
          nParAlt++;
        }
        IntParaAlfa(nSeqPar, aSeqPar);
        wsPed.pedido.parcelas.seqPar = aSeqPar;
        Se (dVctPar > 0)
        {
          ConverteMascara(3, dVctPar, aVctPar, "DD/MM/YYYY");
          wsPed.pedido.parcelas.vctPar = aVctPar;
        }
        IntParaAlfa(nDiaPar, aDiaPar);
        wsPed.pedido.parcelas.diaPar = aDiaPar;
        DecimalParaAlfa(nVlrPar, aVlrPar);
        wsPed.pedido.parcelas.vlrPar = aVlrPar;
        DecimalParaAlfa(nPerPar, aPerPar);
        wsPed.pedido.parcelas.perPar = aPerPar;
        IntParaAlfa(nFpgPar, aFpgPar);
        wsPed.pedido.parcelas.codFpg = aFpgPar;

        nTotPar = nTotPar + nVlrPar;
        nQtdPar++;
      }
      SQL_Proximo(C_USU_T119PAR);
    }
    SQL_FecharCursor(C_USU_T119PAR);
    SQL_Destruir(C_USU_T119PAR);
    nTotPar = nTotPar - nVlrLiq;
    ArredondarValor(nTotPar, 2);
    Se ((nValido = 1) e ((nQtdPar = 0) ou (nTotPar <> 0)))
    {
      nValido = 0;
      aMsg = "Parcelas especiais nao fecham com o liquido do orcamento.";
    }
  }
}

Funcao gerarLote();
{
  lFechados.Limpar();
  /* Uma chamada de gravacao por empresa e filial, fora da transacao. */
  wsPed.ModoExecucao = 1;
  wsPed.Executar();
  aErroGer = wsPed.ErroExecucao;
  LimpaEspacos(aErroGer);

  nTemOrc = lLote.Primeiro();
  Enquanto ((nTemOrc = 1) e (nErroFila = 0))
  {
    lerOrcamento();
    tratarPedido();
    nTemOrc = lLote.Proximo();
  }
  Se (nErroFila = 0)
  {
    tratarFechados();
  }
}

Funcao tratarPedido();
{
  nValido = 1;
  nFechou = 0;
  aMsg = "";
  lerResposta();
  Se ((nReabriu = 1) e (nValido = 0))
  {
    aMsg = "Pedido reabilitado. Alteracao nao confirmada. " + aMsg;
  }
  /* Preservar o vinculo confirmado mesmo com erro nas grades. */
  Se ((aOpeExe = "I") e (nNumPed > 0))
  {
    gravarVinculo();
  }
  Se ((nValido = 1) e (nNumPed > 0) e (nErroFila = 0))
  {
    conferirItens();
    Se ((nValido = 0) e (aOpeExe = "A"))
    {
      aMsg = "Alteracao enviada. Fechamento pendente. " + aMsg;
    }
  }
  Se ((nValido = 1) e (nNumPed > 0) e (nErroFila = 0))
  {
    fecharPedido();
  }
  Se (nErroFila = 0)
  {
    registrarResultado();
    Se ((nErroFila = 0) e (nFechou = 1) e (nValido = 1) e (nNumPed > 0))
    {
      lFechados.Adicionar();
      lFechados.NumOrc = nNumOrc;
      lFechados.SeqInt = nSeqInt;
      lFechados.NumPed = nNumPed;
      lFechados.CodCli = nCodCli;
      lFechados.Gravar();
    }
  }
}

Funcao lerResposta();
{
  /* A ordem das respostas pode diferir da ordem de inclusao. */
  nQtdRet = 0;
  nIndRet = 0;
  Enquanto (nIndRet < wsPed.respostaPedido.QtdLinhas)
  {
    wsPed.respostaPedido.LinhaAtual = nIndRet;
    nOrcRet = wsPed.respostaPedido.ideExt;
    Se (nOrcRet = nNumOrc)
    {
      nPosRet = nIndRet;
      nQtdRet++;
    }
    nIndRet++;
  }
  Se (aErroGer <> "")
  {
    nValido = 0;
    aMsg = "Conferir gravacao do lote no Senior. " + aErroGer;
  }
  Se (nQtdRet <> 1)
  {
    nValido = 0;
    aMsg = "Retorno ausente ou duplicado para o orcamento. " + aErroGer;
  }
  Senao
  {
    wsPed.respostaPedido.LinhaAtual = nPosRet;
    nEmpRet = 0;
    aEmpRet = wsPed.respostaPedido.codEmp;
    AlfaParaInt(aEmpRet, nEmpRet);
    nFilRet = wsPed.respostaPedido.codFil;
    Se ((nEmpRet <> nCodEmp) ou (nFilRet <> nCodFil))
    {
      nValido = 0;
      aMsg = "Empresa/filial do retorno divergente. Reconciliar.";
    }
    Senao
    {
      nPedRet = wsPed.respostaPedido.numPed;
      nTipRet = wsPed.respostaPedido.tipRet;
      Se (nTipRet <> 1)
      {
        nValido = 0;
        aMsg = wsPed.respostaPedido.msgRet;
        LimpaEspacos(aMsg);
        Se (aMsg = "")
        {
          aMsg = wsPed.respostaPedido.retorno;
        }
      }
      conferirRetorno();
      Se (aOpeExe = "A")
      {
        Se ((nPedRet <> nNumPed) e (nTipRet = 1))
        {
          nValido = 0;
          aMsg = "Pedido retornado difere da fila. Conferir alteracao.";
        }
      }
      Senao
      {
        Se (nPedRet > 0)
        {
          /* Preservar criacao confirmada mesmo com erro nas grades. */
          nNumPed = nPedRet;
          conferirPedido();
          Se (nAchouPed = 0)
          {
            nNumPed = 0;
          }
        }
        Senao
        {
          nValido = 0;
          Se (aMsg = "")
          {
            aMsg = "Retorno sem numero real. Reconciliar antes de reenviar.";
          }
        }
      }
    }
  }
}

Funcao conferirPedido();
{
  SQL_Criar(C_E120PED);
  SQL_UsarAbrangencia(C_E120PED, 0);
  SQL_UsarSQLSenior2(C_E120PED, 0);
  nSitPed = 0;
  SQL_DefinirComando(C_E120PED, "SELECT SITPED FROM E120PED \
    WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
    AND NUMPED = :nNumPed AND CODCLI = :nCodCli");
  SQL_DefinirInteiro(C_E120PED, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E120PED, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E120PED, "nNumPed", nNumPed);
  SQL_DefinirInteiro(C_E120PED, "nCodCli", nCodCli);
  SQL_AbrirCursor(C_E120PED);
  nAchouPed = 1;
  Se (SQL_EOF(C_E120PED) = 1)
  {
    nAchouPed = 0;
    nValido = 0;
    IntParaAlfa(nNumPed, aNumPed);
    aMsg = "Pedido nao confirmado para a filial e cliente: " + aNumPed;
  }
  Senao
  {
    SQL_RetornarInteiro(C_E120PED, "SITPED", nSitPed);
  }
  SQL_FecharCursor(C_E120PED);
  SQL_Destruir(C_E120PED);
}

Funcao prepararAlteracao();
{
  @ Reconsultar o pedido real apos conferir a fila e fora da transacao local. @
  conferirPedido();
  Se (nValido = 1)
  {
    Se ((nSitPed = 1) ou (nSitPed = 2) ou (nSitPed = 9))
    {
      @ Nunca propor quantidade inferior ao que ja saiu do saldo aberto. @
      SQL_Criar(C_E120IPD);
      SQL_UsarAbrangencia(C_E120IPD, 0);
      SQL_UsarSQLSenior2(C_E120IPD, 0);
      SQL_DefinirComando(C_E120IPD, "SELECT COUNT(*) AS nRestricao \
        FROM E120IPD IPD LEFT JOIN USU_T119OCI OCI \
        ON OCI.USU_CODEMP = IPD.CODEMP AND OCI.USU_CODFIL = IPD.CODFIL \
        AND OCI.USU_NUMORC = :nNumOrc AND OCI.USU_SEQIPD = IPD.SEQIPD \
        AND OCI.USU_CODPRO = IPD.CODPRO \
        AND COALESCE(OCI.USU_CODDER, ' ') = COALESCE(IPD.CODDER, ' ') \
        WHERE IPD.CODEMP = :nCodEmp AND IPD.CODFIL = :nCodFil \
        AND IPD.NUMPED = :nNumPed AND ((OCI.USU_SEQIPD IS NULL AND NOT ( \
        IPD.QTDPED > 0 AND COALESCE(IPD.QTDABE, 0) = IPD.QTDPED AND EXISTS ( \
          SELECT 1 FROM USU_T119APV A WHERE A.USU_CODEMP = :nCodEmp AND A.USU_CODFIL = :nCodFil \
          AND A.USU_NUMORC = :nNumOrc AND A.USU_OBSAPV = 'EXCIPD|' || :nNumOrc || '|' || IPD.NUMPED || '|' || IPD.SEQIPD || '|' || \
        LENGTH(RTRIM(IPD.CODPRO)) || ':' || RTRIM(IPD.CODPRO) || '|' || COALESCE(RTRIM(IPD.CODDER), ' ') || '|'))) \
        OR OCI.USU_QTDORC < IPD.QTDPED - COALESCE(IPD.QTDABE, 0))");
      SQL_DefinirInteiro(C_E120IPD, "nCodEmp", nCodEmp);
      SQL_DefinirInteiro(C_E120IPD, "nCodFil", nCodFil);
      SQL_DefinirInteiro(C_E120IPD, "nNumOrc", nNumOrc);
      SQL_DefinirInteiro(C_E120IPD, "nNumPed", nNumPed);
      SQL_AbrirCursor(C_E120IPD);
      SQL_RetornarInteiro(C_E120IPD, "nRestricao", nRestricao);
      SQL_FecharCursor(C_E120IPD);
      SQL_Destruir(C_E120IPD);
      Se (nRestricao > 0)
      {
        nValido = 0;
        aMsg = "Item divergente ou quantidade menor que a ja baixada.";
      }
      Senao Se (nSitPed <> 9)
      {
        reabilitarPedido();
      }
    }
    Senao
    {
      nValido = 0;
      IntParaAlfa(nSitPed, aSitPed);
      aMsg = "Situacao do pedido nao permite alteracao automatica: " + aSitPed;
    }
  }
}

Funcao reabilitarPedido();
{
  Enquanto (wsRea.pedido.QtdLinhas > 0)
  {
    wsRea.pedido.LinhaAtual = 0;
    wsRea.pedido.ExcluirLinha();
  }
  Enquanto (wsRea.respostaPedido.QtdLinhas > 0)
  {
    wsRea.respostaPedido.LinhaAtual = 0;
    wsRea.respostaPedido.ExcluirLinha();
  }
  wsRea.pedido.CriarLinha();
  wsRea.pedido.opeExe = "A";
  wsRea.pedido.codEmp = nCodEmp;
  wsRea.pedido.codFil = nCodFil;
  wsRea.pedido.numPed = nNumPed;
  wsRea.pedido.fecPed = "N";
  wsRea.pedido.sitped = 9;  
  wsRea.ModoExecucao = 1;
  wsRea.Executar();
  aErroRea = wsRea.ErroExecucao;
  LimpaEspacos(aErroRea);
  nValido = 0;
  aMsg = "Reabilitacao sem confirmacao. Conferir o pedido. " + aErroRea;
  Se ((aErroRea = "") e (wsRea.respostaPedido.QtdLinhas = 1))
  {
    wsRea.respostaPedido.LinhaAtual = 0;
    nEmpRet = 0;
    aEmpRet = wsRea.respostaPedido.codEmp;
    AlfaParaInt(aEmpRet, nEmpRet);
    Se ((wsRea.respostaPedido.tipRet = 1) e (nEmpRet = nCodEmp) e
        (wsRea.respostaPedido.codFil = nCodFil) e
        (wsRea.respostaPedido.numPed = nNumPed))
    {
      conferirPedido();
      Se ((nAchouPed = 1) e (nSitPed = 9))
      {
        nValido = 1;
        nReabriu = 1;
        aMsg = "";
      }
      Senao
      {
        aMsg = "Reabilitacao retornou sucesso sem confirmar SITPED 9.";
      }
    }
    Senao
    {
      aMsgRea = wsRea.respostaPedido.msgRet;
      LimpaEspacos(aMsgRea);
      Se (aMsgRea = "")
      {
        aMsgRea = wsRea.respostaPedido.retorno;
      }
      aMsg = "Erro ou chave divergente na reabilitacao. " + aMsgRea;
    }
  }
}

Funcao conferirRetorno();
{
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridPro.QtdLinhas)
  {
    wsPed.respostaPedido.gridPro.LinhaAtual = nLinha;
    aRetPro = wsPed.respostaPedido.gridPro.retorno;
    LimpaEspacos(aRetPro);
    Se ((aRetPro <> "") e (aRetPro <> "OK"))
    {
      nValido = 0;
      aMsg = "gridPro: " + aRetPro;
    }
    nLinha++;
  }
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridPar.QtdLinhas)
  {
    wsPed.respostaPedido.gridPar.LinhaAtual = nLinha;
    aRetPar = wsPed.respostaPedido.gridPar.retorno;
    LimpaEspacos(aRetPar);
    Se ((aRetPar <> "") e (aRetPar <> "OK"))
    {
      nValido = 0;
      aMsg = "gridPar: " + aRetPar;
    }
    nLinha++;
  }
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridSer.QtdLinhas)
  {
    wsPed.respostaPedido.gridSer.LinhaAtual = nLinha;
    aRetSer = wsPed.respostaPedido.gridSer.retorno;
    LimpaEspacos(aRetSer);
    Se ((aRetSer <> "") e (aRetSer <> "OK"))
    {
      nValido = 0;
      aMsg = "gridSer: " + aRetSer;
    }
    nLinha++;
  }
  nLinha = 0;
  Enquanto (nLinha < wsPed.respostaPedido.gridObs.QtdLinhas)
  {
    wsPed.respostaPedido.gridObs.LinhaAtual = nLinha;
    aRetObs = wsPed.respostaPedido.gridObs.retorno;
    LimpaEspacos(aRetObs);
    Se ((aRetObs <> "") e (aRetObs <> "OK"))
    {
      nValido = 0;
      aMsg = "gridObs: " + aRetObs;
    }
    nLinha++;
  }
}

Funcao contarItens();
{
  SQL_Criar(C_E120IPD);
  SQL_UsarAbrangencia(C_E120IPD, 0);
  SQL_UsarSQLSenior2(C_E120IPD, 0);
  SQL_DefinirComando(C_E120IPD, "SELECT COUNT(*) AS nIteReal \
    FROM E120IPD WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
    AND NUMPED = :nNumPed");
  SQL_DefinirInteiro(C_E120IPD, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E120IPD, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E120IPD, "nNumPed", nNumPed);
  SQL_AbrirCursor(C_E120IPD);
  SQL_RetornarInteiro(C_E120IPD, "nIteReal", nIteReal);
  SQL_FecharCursor(C_E120IPD);
  SQL_Destruir(C_E120IPD);
}

Funcao montarExclusoes();
{
  @ Enviar E somente para exclusao registrada nesta copia e ainda totalmente aberta. @
  nIteExc = 0;
  SQL_Criar(C_E120IPD);
  SQL_UsarAbrangencia(C_E120IPD, 0);
  SQL_UsarSQLSenior2(C_E120IPD, 0);
  SQL_DefinirComando(C_E120IPD, "SELECT IPD.SEQIPD FROM E120IPD IPD \
    WHERE IPD.CODEMP = :nCodEmp AND IPD.CODFIL = :nCodFil AND IPD.NUMPED = :nNumPed \
    AND IPD.QTDPED > 0 AND IPD.QTDABE = IPD.QTDPED \
    AND NOT EXISTS (SELECT 1 FROM USU_T119OCI OCI WHERE OCI.USU_CODEMP = :nCodEmp \
      AND OCI.USU_CODFIL = :nCodFil AND OCI.USU_NUMORC = :nNumOrc AND OCI.USU_SEQIPD = IPD.SEQIPD) \
    AND EXISTS (SELECT 1 FROM USU_T119APV A WHERE A.USU_CODEMP = :nCodEmp \
      AND A.USU_CODFIL = :nCodFil AND A.USU_NUMORC = :nNumOrc AND A.USU_OBSAPV = \
        'EXCIPD|' || :nNumOrc || '|' || IPD.NUMPED || '|' || IPD.SEQIPD || '|' || \
        LENGTH(RTRIM(IPD.CODPRO)) || ':' || RTRIM(IPD.CODPRO) || '|' || COALESCE(RTRIM(IPD.CODDER), ' ') || '|') \
    ORDER BY IPD.SEQIPD");
  SQL_DefinirInteiro(C_E120IPD, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E120IPD, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E120IPD, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(C_E120IPD, "nNumPed", nNumPed);
  SQL_AbrirCursor(C_E120IPD);
  Enquanto (SQL_EOF(C_E120IPD) = 0)
  {
    SQL_RetornarInteiro(C_E120IPD, "SEQIPD", nSeqIpd);
    wsPed.pedido.produto.CriarLinha();
    wsPed.pedido.produto.opeExe = "E";
    wsPed.pedido.produto.seqIpd = nSeqIpd;
    nIteExc++;
    SQL_Proximo(C_E120IPD);
  }
  SQL_FecharCursor(C_E120IPD);
  SQL_Destruir(C_E120IPD);
}

Funcao conferirCopia();
{
  montarExclusoes();
  contarItens();
  Se (nIteReal <> (nIteAlt + nIteExc))
  {
    nValido = 0;
    aMsg = "Confira itens divergentes, exclusoes sem registro ou saldo ja baixado na copia.";
  }
  Se ((nValido = 1) e (aTemPar = "S"))
  {
    SQL_Criar(C_E120PAR);
    SQL_UsarAbrangencia(C_E120PAR, 0);
    SQL_UsarSQLSenior2(C_E120PAR, 0);
    SQL_DefinirComando(C_E120PAR, "SELECT COUNT(*) AS nParReal \
      FROM E120PAR WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
      AND NUMPED = :nNumPed");
    SQL_DefinirInteiro(C_E120PAR, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_E120PAR, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_E120PAR, "nNumPed", nNumPed);
    SQL_AbrirCursor(C_E120PAR);
    SQL_RetornarInteiro(C_E120PAR, "nParReal", nParReal);
    SQL_FecharCursor(C_E120PAR);
    SQL_Destruir(C_E120PAR);
    Se (nParReal <> nParAlt)
    {
      nValido = 0;
      aMsg = "Confira parcelas do pedido ausentes na copia.";
    }
  }
}

Funcao conferirItens();
{
  /* Nao presumir sequencias iguais se o ERP expandir kits/montados. */
  contarItens();
  SQL_Criar(C_E120IPD);
  SQL_UsarAbrangencia(C_E120IPD, 0);
  SQL_UsarSQLSenior2(C_E120IPD, 0);
  SQL_DefinirComando(C_E120IPD, "SELECT COUNT(*) AS nIteIgual \
    FROM USU_T119OCI OCI INNER JOIN E120IPD IPD \
    ON IPD.CODEMP = OCI.USU_CODEMP AND IPD.CODFIL = OCI.USU_CODFIL \
    AND IPD.NUMPED = :nNumPed AND IPD.SEQIPD = OCI.USU_SEQIPD \
    AND IPD.CODPRO = OCI.USU_CODPRO \
    AND COALESCE(IPD.CODDER, ' ') = COALESCE(OCI.USU_CODDER, ' ') \
    AND IPD.QTDPED = OCI.USU_QTDORC \
    WHERE OCI.USU_CODEMP = :nCodEmp AND OCI.USU_CODFIL = :nCodFil \
    AND OCI.USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(C_E120IPD, "nNumPed", nNumPed);
  SQL_DefinirInteiro(C_E120IPD, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E120IPD, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E120IPD, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(C_E120IPD);
  SQL_RetornarInteiro(C_E120IPD, "nIteIgual", nIteIgual);
  SQL_FecharCursor(C_E120IPD);
  SQL_Destruir(C_E120IPD);
  Se ((nIteReal <> nQtdIte) ou (nIteIgual <> nQtdIte))
  {
    nValido = 0;
    aMsg = "Pedido com itens/sequencias divergentes. Reconciliar.";
  }
}

Funcao gravarVinculo();
{
  IniciarTransacao();
  nTrans = 1;
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);
  conferirSql();
  Se (nErroFila = 0)
  {
    SQL_Criar(C_USU_T119OCT);
    SQL_UsarAbrangencia(C_USU_T119OCT, 0);
    SQL_UsarSQLSenior2(C_USU_T119OCT, 0);
    SQL_DefinirComando(C_USU_T119OCT, "SELECT USU_NUMPED \
      FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
      AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(C_USU_T119OCT, "nCodFil", nCodFil);
    SQL_DefinirInteiro(C_USU_T119OCT, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(C_USU_T119OCT);
    nVinculo = -1;
    Se (SQL_EOF(C_USU_T119OCT) = 0)
    {
      SQL_RetornarInteiro(C_USU_T119OCT, "USU_NUMPED", nVinculo);
    }
    SQL_FecharCursor(C_USU_T119OCT);
    SQL_Destruir(C_USU_T119OCT);
    Se ((nVinculo <> 0) e (nVinculo <> nNumPed))
    {
      DesfazerTransacao();
      nTrans = 0;
      nErroFila = 1;
      IntParaAlfa(nNumPed, aNumPed);
      aMsg = "Vinculo divergente. Pedido criado: " + aNumPed;
    }
  }
  Se (nErroFila = 0)
  {
    ExecSQLEx("UPDATE USU_T119OCT SET USU_NUMPED = :nNumPed \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc", nErro, aErro);
    conferirSql();
  }
  Se (nErroFila = 0)
  {
    IntParaAlfa(nNumPed, aNumPed);
    aVinculo = "Pedido criado=" + aNumPed +
               "; fechamento ainda nao confirmado.";
    ExecSQLEx("UPDATE USU_T119INT SET USU_NUMPED = :nNumPed, \
      USU_OBSPRC = :aVinculo, USU_REQREC = :aVinculo \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt",
      nErro, aErro);
    conferirSql();
  }
  Se (nTrans = 1)
  {
    FinalizarTransacao();
    nTrans = 0;
    nQtdGer++;
  }
}

Funcao fecharPedido();
{
  Enquanto (wsFec.pedido.QtdLinhas > 0)
  {
    wsFec.pedido.LinhaAtual = 0;
    wsFec.pedido.ExcluirLinha();
  }
  Enquanto (wsFec.respostaPedido.QtdLinhas > 0)
  {
    wsFec.respostaPedido.LinhaAtual = 0;
    wsFec.respostaPedido.ExcluirLinha();
  }
  wsFec.pedido.CriarLinha();
  wsFec.pedido.opeExe = "A";
  wsFec.pedido.codEmp = nCodEmp;
  wsFec.pedido.codFil = nCodFil;
  wsFec.pedido.numPed = nNumPed;
  wsFec.pedido.fecPed = "S";
  wsFec.ModoExecucao = 1;
  wsFec.Executar();
  aErroFec = wsFec.ErroExecucao;
  LimpaEspacos(aErroFec);
  nValido = 0;
  aMsg = "Pedido gravado. Fechamento nao confirmado; nao gerar novamente.";
  Se ((aErroFec = "") e (wsFec.respostaPedido.QtdLinhas = 1))
  {
    wsFec.respostaPedido.LinhaAtual = 0;
    nEmpRet = 0;
    aEmpRet = wsFec.respostaPedido.codEmp;
    AlfaParaInt(aEmpRet, nEmpRet);
    Se ((wsFec.respostaPedido.tipRet = 1) e
        (wsFec.respostaPedido.numPed = nNumPed) e
        (wsFec.respostaPedido.codFil = nCodFil) e (nEmpRet = nCodEmp))
    {
      SQL_Criar(C_E120PED);
      SQL_UsarAbrangencia(C_E120PED, 0);
      SQL_UsarSQLSenior2(C_E120PED, 0);
      SQL_DefinirComando(C_E120PED, "SELECT SITPED FROM E120PED \
        WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
        AND NUMPED = :nNumPed");
      SQL_DefinirInteiro(C_E120PED, "nCodEmp", nCodEmp);
      SQL_DefinirInteiro(C_E120PED, "nCodFil", nCodFil);
      SQL_DefinirInteiro(C_E120PED, "nNumPed", nNumPed);
      SQL_AbrirCursor(C_E120PED);
      nSitPed = 0;
      Se (SQL_EOF(C_E120PED) = 0)
      {
        SQL_RetornarInteiro(C_E120PED, "SITPED", nSitPed);
      }
      SQL_FecharCursor(C_E120PED);
      SQL_Destruir(C_E120PED);
      Se ((nSitPed = 1) ou (nSitPed = 2))
      {
        nValido = 1;
        nFechou = 1;
        aMsg = "Pedido gravado e fechado. Conferir aprovacoes no pedido.";
      }
    }
    Senao
    {
      aMsgFec = wsFec.respostaPedido.msgRet;
      aMsg = "Pedido gravado; erro no fechamento: " + aMsgFec;
    }
  }
  Senao
  {
    Se (aErroFec <> "")
    {
      aMsg = "Pedido gravado; falha no fechamento: " + aErroFec;
    }
  }
  /* Alguns erros sao devolvidos nas grades, mesmo com cabecalho valido. */
  Se (nValido = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridPro.QtdLinhas)
    {
      wsFec.respostaPedido.gridPro.LinhaAtual = nLinha;
      aFecPro = wsFec.respostaPedido.gridPro.retorno;
      LimpaEspacos(aFecPro);
      Se ((aFecPro <> "") e (aFecPro <> "OK"))
      {
        nValido = 0;
        nFechou = 0;
        aMsg = "Fechamento gridPro: " + aFecPro;
      }
      nLinha++;
    }
  }
  Se (nValido = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridPar.QtdLinhas)
    {
      wsFec.respostaPedido.gridPar.LinhaAtual = nLinha;
      aFecPar = wsFec.respostaPedido.gridPar.retorno;
      LimpaEspacos(aFecPar);
      Se ((aFecPar <> "") e (aFecPar <> "OK"))
      {
        nValido = 0;
        nFechou = 0;
        aMsg = "Fechamento gridPar: " + aFecPar;
      }
      nLinha++;
    }
  }
  Se (nValido = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridSer.QtdLinhas)
    {
      wsFec.respostaPedido.gridSer.LinhaAtual = nLinha;
      aFecSer = wsFec.respostaPedido.gridSer.retorno;
      LimpaEspacos(aFecSer);
      Se ((aFecSer <> "") e (aFecSer <> "OK"))
      {
        nValido = 0;
        nFechou = 0;
        aMsg = "Fechamento gridSer: " + aFecSer;
      }
      nLinha++;
    }
  }
  Se (nValido = 1)
  {
    nLinha = 0;
    Enquanto (nLinha < wsFec.respostaPedido.gridObs.QtdLinhas)
    {
      wsFec.respostaPedido.gridObs.LinhaAtual = nLinha;
      aFecObs = wsFec.respostaPedido.gridObs.retorno;
      LimpaEspacos(aFecObs);
      Se ((aFecObs <> "") e (aFecObs <> "OK"))
      {
        nValido = 0;
        nFechou = 0;
        aMsg = "Fechamento gridObs: " + aFecObs;
      }
      nLinha++;
    }
  }
}

/* Reler o pedido real a cada decisao. Nunca reutilizar o ultimo cabecalho
   montado no lote. So atuar na empresa, filial, cliente e fila confirmados. */
Funcao tratarFechados();
{
  /* Executar somente apos confirmar o PR de cada pedido no lote. */
  nTemPos = lFechados.Primeiro();
  Enquanto (nTemPos = 1)
  {
    nNumOrc = lFechados.NumOrc;
    nSeqInt = lFechados.SeqInt;
    nNumPed = lFechados.NumPed;
    nCodCli = lFechados.CodCli;
    aFalhaPos = "";
    nConfCli = 0;
    lerAprovacoes();
    Se ((aFalhaPos = "") e (aAprVen = "N") e
        ((aLibVen = "S") ou (aOrigem = "VENDA_RAPIDA")))
    {
      liberarVendas();
    }
    /* A venda normal aguarda a confirmacao manual do cliente. */
    Se ((aFalhaPos = "") e (aOrigem = "VENDA_RAPIDA") e (aAprCpr = "N"))
    {
      Se ((aAprVen = "S") e (aAprPcp = "S") e (nSitPed = 1))
      {
        confirmarCliente();
      }
      Senao
      {
        aFalhaPos = "CPR pendente. Conferir VEN, PCP e situacao do pedido.";
      }
    }
    Se ((aFalhaPos = "") e (aLibFin = "S") e (aAprFin = "N"))
    {
      liberarFinanceiro();
    }
    /* utils.liberaPedido ja solicita reserva ao confirmar o cliente. */
    Se ((aFalhaPos = "") e (aReserva = "S") e (aAprVen = "S") e
        (nConfCli = 0))
    {
      reservarItens();
    }
    registrarPos();
    nTemPos = lFechados.Proximo();
  }
}

Funcao confirmarCliente();
{
  wsCli.CodEmp = nCodEmp;
  wsCli.CodFil = nCodFil;
  wsCli.NumPed = nNumPed;
  wsCli.SeqObs = 0;
  wsCli.Status = "L";
  wsCli.ObsApr = "Liberado pelo Cliente [Televendas].";
  wsCli.Origem = "C";
  wsCli.ModoExecucao = 1;
  wsCli.Executar();
  aFalhaPos = wsCli.ErroExecucao;
  LimpaEspacos(aFalhaPos);
  Se (aFalhaPos <> "")
  {
    aFalhaPos = "CPR: " + aFalhaPos;
  }
  Senao Se (wsCli.statusProcesso <> 1)
  {
    aFalhaPos = "CPR: " + wsCli.mensagemProcesso;
  }
  Senao
  {
    nConfCli = 1;
    lerAprovacoes();
    Se ((aFalhaPos = "") e (aAprCpr <> "S"))
    {
      aFalhaPos = "CPR sem confirmacao apos liberaPedido.";
    }
  }
}

Funcao reservarItens();
{
  Enquanto (wsRes.pedido.QtdLinhas > 0)
  {
    wsRes.pedido.LinhaAtual = 0;
    wsRes.pedido.ExcluirLinha();
  }
  Enquanto (wsRes.respostaPedido.QtdLinhas > 0)
  {
    wsRes.respostaPedido.LinhaAtual = 0;
    wsRes.respostaPedido.ExcluirLinha();
  }
  wsRes.pedido.CriarLinha();
  wsRes.pedido.opeExe = "A";
  wsRes.pedido.codEmp = nCodEmp;
  wsRes.pedido.codFil = nCodFil;
  wsRes.pedido.numPed = nNumPed;
  SQL_Criar(C_E120IPD);
  SQL_UsarAbrangencia(C_E120IPD, 0);
  SQL_UsarSQLSenior2(C_E120IPD, 0);
  SQL_DefinirComando(C_E120IPD, "SELECT SEQIPD FROM E120IPD \
    WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil AND NUMPED = :nNumPed \
    AND RESEST = 'N' AND QTDABE > 0 AND SITIPD IN (1,2) ORDER BY SEQIPD");
  SQL_DefinirInteiro(C_E120IPD, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_E120IPD, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_E120IPD, "nNumPed", nNumPed);
  SQL_AbrirCursor(C_E120IPD);
  Enquanto (SQL_EOF(C_E120IPD) = 0)
  {
    SQL_RetornarInteiro(C_E120IPD, "SEQIPD", nSeqIpd);
    wsRes.pedido.produto.CriarLinha();
    wsRes.pedido.produto.opeExe = "A";
    wsRes.pedido.produto.seqIpd = nSeqIpd;
    wsRes.pedido.produto.resEst = "S";
    SQL_Proximo(C_E120IPD);
  }
  SQL_FecharCursor(C_E120IPD);
  Se (wsRes.pedido.produto.QtdLinhas > 0)
  {
    wsRes.ModoExecucao = 1;
    wsRes.Executar();
    aFalhaPos = wsRes.ErroExecucao;
    LimpaEspacos(aFalhaPos);
    Se (aFalhaPos <> "")
    {
      aFalhaPos = "Reserva: " + aFalhaPos;
    }
    Senao Se (wsRes.respostaPedido.QtdLinhas <> 1)
    {
      aFalhaPos = "Reserva sem resposta individual.";
    }
    Senao
    {
      wsRes.respostaPedido.LinhaAtual = 0;
      nEmpRet = 0;
      aEmpRet = wsRes.respostaPedido.codEmp;
      AlfaParaInt(aEmpRet, nEmpRet);
      Se ((wsRes.respostaPedido.tipRet <> 1) ou (nEmpRet <> nCodEmp) ou
          (wsRes.respostaPedido.codFil <> nCodFil) ou
          (wsRes.respostaPedido.numPed <> nNumPed))
      {
        aFalhaPos = "Reserva nao confirmada: " + wsRes.respostaPedido.msgRet;
      }
      nLinha = 0;
      Enquanto ((aFalhaPos = "") e
                (nLinha < wsRes.respostaPedido.gridPro.QtdLinhas))
      {
        wsRes.respostaPedido.gridPro.LinhaAtual = nLinha;
        aRetRes = wsRes.respostaPedido.gridPro.retorno;
        LimpaEspacos(aRetRes);
        Se ((aRetRes <> "") e (aRetRes <> "OK"))
        {
          aFalhaPos = "Reserva do item: " + aRetRes;
        }
        nLinha++;
      }
    }
    Se (aFalhaPos = "")
    {
      SQL_AbrirCursor(C_E120IPD);
      Se (SQL_EOF(C_E120IPD) = 0)
      {
        aFalhaPos = "Ainda existem itens abertos sem reserva.";
      }
      SQL_FecharCursor(C_E120IPD);
    }
  }
  SQL_Destruir(C_E120IPD);
}

Funcao registrarPos();
{
  aMsgPos = "Pedido fechado. VEN=" + aAprVen + " FIN=" + aAprFin +
            " CPR=" + aAprCpr + " PCP=" + aAprPcp;
  Se ((aOrigem <> "VENDA_RAPIDA") e (aAprCpr = "N"))
  {
    aMsgPos = aMsgPos + ". Aguardando confirmacao do cliente.";
  }
  Se (aFalhaPos <> "")
  {
    nQtdPos++;
    aMsgPos = "Pedido fechado. Conferir: " + aFalhaPos;
  }
  aResultado = aMsgPos;
  CopiarAlfa(aMsgPos, 1, 200);
  /* Nunca alterar SITINT, NUMPED ou o orcamento por falha comercial. */
  ExecSQLEx("UPDATE USU_T119INT SET USU_OBSPRC = :aMsgPos, \
    USU_REQREC = :aResultado \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt \
    AND USU_NUMPED = :nNumPed AND USU_SITINT = 'PR'", nErro, aErro);
  Se (nErro <> 0)
  {
    Se (aFalhaPos = "")
    {
      nQtdPos++;
    }
    IntParaAlfa(nNumPed, aNumPed);
    aErroPos = "Falha no registro comercial do pedido " + aNumPed +
               ". " + aErro;
  }
}

Funcao lerAprovacoes();
{
  aAprVen = "";
  aAprFin = "";
  aAprCpr = "";
  aAprPcp = "";
  aReserva = "";
  aLibVen = "";
  aLibFin = "";
  aOrigem = "";
  SQL_Criar(C_USU_VDETPED);
  SQL_UsarAbrangencia(C_USU_VDETPED, 0);
  SQL_UsarSQLSenior2(C_USU_VDETPED, 0);
  SQL_DefinirComando(C_USU_VDETPED, "SELECT USU_VDETPED.APRVEN, \
    USU_VDETPED.APRFIN, USU_VDETPED.APRCPR, USU_VDETPED.APRPCP, \
    E001TNS.USU_LIBVEN, E001TNS.USU_LIBFIN, E120PED.USU_RESEST, \
    USU_T119INT.USU_ORIINT, E120PED.SITPED \
    FROM E120PED JOIN USU_VDETPED ON USU_VDETPED.CODEMP = E120PED.CODEMP \
    AND USU_VDETPED.CODFIL = E120PED.CODFIL \
    AND USU_VDETPED.NUMPED = E120PED.NUMPED \
    JOIN E001TNS ON E001TNS.CODEMP = E120PED.CODEMP \
    AND E001TNS.CODTNS = E120PED.TNSPRO \
    JOIN USU_T119INT ON USU_T119INT.USU_CODEMP = E120PED.CODEMP \
    AND USU_T119INT.USU_CODFIL = E120PED.CODFIL \
    AND USU_T119INT.USU_NUMPED = E120PED.NUMPED \
    WHERE E120PED.CODEMP = :nCodEmp AND E120PED.CODFIL = :nCodFil \
    AND E120PED.NUMPED = :nNumPed AND E120PED.CODCLI = :nCodCli \
    AND E120PED.SITPED IN (1,2) AND USU_T119INT.USU_SITINT = 'PR' \
    AND USU_T119INT.USU_NUMORC = :nNumOrc \
    AND USU_T119INT.USU_SEQINT = :nSeqInt");
  SQL_DefinirInteiro(C_USU_VDETPED, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_USU_VDETPED, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_USU_VDETPED, "nNumPed", nNumPed);
  SQL_DefinirInteiro(C_USU_VDETPED, "nCodCli", nCodCli);
  SQL_DefinirInteiro(C_USU_VDETPED, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(C_USU_VDETPED, "nSeqInt", nSeqInt);
  SQL_AbrirCursor(C_USU_VDETPED);
  Se (SQL_EOF(C_USU_VDETPED) = 1)
  {
    aFalhaPos = "Conferir pedido, fila, transacao e USU_VDETPED.";
  }
  Senao
  {
    SQL_RetornarAlfa(C_USU_VDETPED, "APRVEN", aAprVen);
    SQL_RetornarAlfa(C_USU_VDETPED, "APRFIN", aAprFin);
    SQL_RetornarAlfa(C_USU_VDETPED, "APRCPR", aAprCpr);
    SQL_RetornarAlfa(C_USU_VDETPED, "APRPCP", aAprPcp);
    SQL_RetornarAlfa(C_USU_VDETPED, "USU_LIBVEN", aLibVen);
    SQL_RetornarAlfa(C_USU_VDETPED, "USU_LIBFIN", aLibFin);
    SQL_RetornarAlfa(C_USU_VDETPED, "USU_RESEST", aReserva);
    SQL_RetornarAlfa(C_USU_VDETPED, "USU_ORIINT", aOrigem);
    SQL_RetornarInteiro(C_USU_VDETPED, "SITPED", nSitPed);
    LimpaEspacos(aOrigem);
    Se (((aAprVen <> "S") e (aAprVen <> "N")) ou
        ((aAprFin <> "S") e (aAprFin <> "N")) ou
        ((aAprCpr <> "S") e (aAprCpr <> "N")) ou
        ((aAprPcp <> "S") e (aAprPcp <> "N")))
    {
      aFalhaPos = "Indicadores de aprovacao invalidos na USU_VDETPED.";
    }
    SQL_Proximo(C_USU_VDETPED);
    Se (SQL_EOF(C_USU_VDETPED) = 0)
    {
      aFalhaPos = "Mais de um registro para o pedido na consulta comercial.";
    }
  }
  SQL_FecharCursor(C_USU_VDETPED);
  SQL_Destruir(C_USU_VDETPED);
}

Funcao liberarVendas();
{
  wsVen.CodEmp = nCodEmp;
  wsVen.CodFil = nCodFil;
  wsVen.NumPed = nNumPed;
  wsVen.ModoExecucao = 1;
  wsVen.Executar();
  aFalhaPos = wsVen.ErroExecucao;
  LimpaEspacos(aFalhaPos);
  Se (aFalhaPos <> "")
  {
    aFalhaPos = "VEN: " + aFalhaPos;
  }
  Senao Se (wsVen.statusProcesso <> 1)
  {
    aFalhaPos = "VEN: " + wsVen.mensagemProcesso;
  }
  Senao
  {
    lerAprovacoes();
    Se ((aFalhaPos = "") e (aAprVen <> "S"))
    {
      aFalhaPos = "VEN sem confirmacao apos aprovaVendas.";
    }
  }
}

Funcao liberarFinanceiro();
{
  wsFin.CodEmp = nCodEmp;
  wsFin.CodFil = nCodFil;
  wsFin.NumPed = nNumPed;
  wsFin.ModoExecucao = 1;
  wsFin.Executar();
  aFalhaPos = wsFin.ErroExecucao;
  LimpaEspacos(aFalhaPos);
  Se (aFalhaPos <> "")
  {
    aFalhaPos = "FIN: " + aFalhaPos;
  }
  Senao Se (wsFin.statusProcesso <> 1)
  {
    aFalhaPos = "FIN: " + wsFin.mensagemProcesso;
  }
  Senao
  {
    lerAprovacoes();
    Se ((aFalhaPos = "") e (aAprFin <> "S"))
    {
      aFalhaPos = "FIN sem confirmacao apos aprovaFinanceiro.";
    }
  }
}

Funcao registrarResultado();
{
  aSitFim = "ER";
  Se ((nValido = 1) e (nFechou = 1))
  {
    aSitFim = aSitOk;
    Se (aOpeExe = "A")
    {
      aMsg = "Pedido alterado e fechado.";
    }
    Senao
    {
      aMsg = "Pedido criado e fechado.";
    }
    aMsg = aMsg + " Conferencia comercial pendente.";
  }
  aResultado = aMsg;
  CopiarAlfa(aMsg, 1, 200);
  dDatPrc = DatSis;
  nHorPrc = HorSis;
  nUsuPrc = CodUsu;
  Se (nTrans = 0)
  {
    IniciarTransacao();
    nTrans = 1;
  }
  ExecSQLEx("UPDATE USU_T119INT SET USU_SITINT = :aSitFim, \
    USU_DATPRC = :dDatPrc, USU_HORPRC = :nHorPrc, USU_USUPRC = :nUsuPrc, \
    USU_OBSPRC = :aMsg, USU_REQREC = :aResultado \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_SEQINT = :nSeqInt",
    nErro, aErro);
  conferirSql();
  Se ((nErroFila = 0) e (nValido = 1) e (nFechou = 1))
  {
    /* SITORC=5 indica pedido integrado, nao aprovacao de todas as areas. */
    ExecSQLEx("UPDATE USU_T119OCT SET USU_SITORC = '5' \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_NUMPED = :nNumPed",
      nErro, aErro);
    conferirSql();
    Se (nErroFila = 0)
    {
      ExecSQLEx("UPDATE USU_T119OCI SET USU_SITIPD = '5' \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
        AND USU_NUMORC = :nNumOrc AND EXISTS (SELECT 1 FROM USU_T119OCT \
          WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
          AND USU_NUMORC = :nNumOrc AND USU_NUMPED = :nNumPed AND USU_SITORC = '5')",
        nErro, aErro);
      conferirSql();
    }
  }
  Se (nTrans = 1)
  {
    FinalizarTransacao();
    nTrans = 0;
    Se (aSitFim <> aSitOk)
    {
      nQtdErro++;
    }
  }
}

Funcao conferirSql();
{
  Se (nErro <> 0)
  {
    Se (nTrans = 1)
    {
      DesfazerTransacao();
      nTrans = 0;
    }
    nErroFila = 1;
    nValido = 0;
    IntParaAlfa(nNumOrc, aNumOrc);
    IntParaAlfa(nNumPed, aNumPed);
    aMsg = "Falha de persistencia. Orcamento " + aNumOrc +
           "; pedido " + aNumPed + ". Reconciliar. " + aErro;
  }
}

