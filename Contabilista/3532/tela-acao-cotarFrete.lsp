/*
  Chamado: 3532
  Alteracao: 09/12/2026
  Contexto: funcao cotarFrete da tela SGI de orcamento.
  Permite cotar sem transportadora; aplicar valores exige selecao.
  Manter a chamada cotarFrete() no evento correspondente da interface.
  Portas: frete_2.CotarFrete, orcamento.BuscaModalidadeFrete e
  orcamento.validaTransBike (cadastro desta ultima ainda a confirmar).
  Compilacao e homologacao pendentes no Senior. Sem gravacao em pedidos.
*/
Definir Alfa C_E073TRA;
Definir Alfa C_TCOTFRE2;
Definir Alfa aMsg;
Definir Alfa aFreFix;
Definir Alfa aCifFob;
Definir Alfa aSomFre;
Definir Alfa aAltCfr;
Definir Alfa aModal;
Definir Data dPreEnt;
Definir interno.com.senior.cwb.frete_2.CotarFrete wsCotaFrete;
Definir interno.com.senior.cwb.orcamento.BuscaModalidadeFrete wsGetModalidade;
Definir interno.com.senior.cwb.frete_2.validaTransBike wsTransBike;
Definir Funcao cotarFrete();
Definir Funcao buscarTransportadora();
Definir Funcao cotarVariavel();
Definir Funcao validarBicicleta();
Definir Funcao buscarCotacao();
Definir Funcao aplicarFixo();

cotarFrete();

Funcao cotarFrete();
{
  nExigeCalcFrete = 1;
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  nCodTra = USU_T119OCT_USU_CODTRA;

  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
  {
    Mensagem(Erro, "Selecione um orcamento gravado antes de cotar o frete.");
  }

  EstaNulo(USU_T119OCT_USU_ALTCFR, nNulo);
  Se (nNulo = 1)
  {
    USU_T119OCT_USU_ALTCFR = "N";
  }
  /* Os servicos consultam o banco: persistir a edicao antes da chamada. */
  InserirValoresSGI();
  aAltCfr = USU_T119OCT_USU_ALTCFR;
  aSomFre = USU_T119OCT_USU_SOMFRE;
  /* Sem selecao, cotar todas as opcoes sem aplicar frete ao cabecalho. */
  aFreFix = "";
  Se (nCodTra > 0)
  {
    buscarTransportadora();
  }
  Se (aFreFix = "S")
  {
    aplicarFixo();
  }
  Senao
  {
    cotarVariavel();
    Se (nCodTra > 0)
    {
      validarBicicleta();
      buscarCotacao();
      Se (nAchou = 0)
      {
        Mensagem(Erro, "A transportadora selecionada nao possui cotacao para este orcamento.");
      }
      USU_T119OCT_USU_DATPRV = dPreEnt;
    }
  }
  Se (nCodTra > 0)
  {
    /* Alterar campos somente depois de validar o resultado escolhido. */
    USU_T119OCT_USU_CODTRA = nCodTra;
    USU_T119OCT_USU_CIFFOB = aCifFob;
    Se (aAltCfr <> "S")
    {
      USU_T119OCT_USU_SOMFRE = aSomFre;
    }
    Se (USU_T119OCT_USU_SOMFRE = "S")
    {
      USU_T119OCT_USU_VLRFRE = nVlrEnt;
    }
    Senao
    {
      USU_T119OCT_USU_VLRFRE = 0;
    }
    USU_T119OCT_USU_VLRFRD = nVlrEnt;
    InserirValoresSGI();
  }
  AtualizarTabela("USU_T119OCT");
  nExigeCalcFrete = 0;
}

Funcao buscarTransportadora();
{
  /* Funcao de tela reutilizavel: limpar valores da execucao anterior. */
  aFreFix = "";
  aCifFob = "";
  nVlrEnt = 0;
  nAchou = 0;
  SQL_Criar(C_E073TRA);
  SQL_UsarAbrangencia(C_E073TRA, 0);
  SQL_UsarSQLSenior2(C_E073TRA, 0);
  SQL_DefinirComando(C_E073TRA, "SELECT USU_FREFIX AS aFreFix, \
    USU_VLRFRE AS nVlrEnt, CIFFOB AS aCifFob FROM E073TRA WHERE CODTRA = :nCodTra");
  SQL_DefinirInteiro(C_E073TRA, "nCodTra", nCodTra);
  SQL_AbrirCursor(C_E073TRA);
  Se (SQL_EOF(C_E073TRA) = 0)
  {
    nAchou = 1;
    SQL_RetornarAlfa(C_E073TRA, "aFreFix", aFreFix);
    SQL_RetornarFlutuante(C_E073TRA, "nVlrEnt", nVlrEnt);
    SQL_RetornarAlfa(C_E073TRA, "aCifFob", aCifFob);
  }
  SQL_FecharCursor(C_E073TRA);
  SQL_Destruir(C_E073TRA);
  Se (nAchou = 0)
  {
    Mensagem(Erro, "Transportadora nao encontrada no cadastro.");
  }
}

Funcao cotarVariavel();
{
  wsCotaFrete.CodEmp = nCodEmp;
  wsCotaFrete.CodFil = nCodFil;
  wsCotaFrete.NumOrc = nNumOrc;
  wsCotaFrete.ModoExecucao = 1;
  wsCotaFrete.Executar();
  aMsg = wsCotaFrete.ErroExecucao;
  LimpaEspacos(aMsg);
  Se (aMsg <> "")
  {
    aMsg = "Falha ao executar a cotacao do orcamento: " + aMsg;
    Mensagem(Erro, aMsg);
  }
  Se (wsCotaFrete.statusProcesso <> 1)
  {
    aMsg = wsCotaFrete.mensagemProcesso;
    LimpaEspacos(aMsg);
    Se (aMsg = "")
    {
      aMsg = "A cotacao do orcamento nao foi concluida.";
    }
    Mensagem(Erro, aMsg);
  }
}

Funcao validarBicicleta();
{
  Se (nCodTra = 1)
  {
    /* A troca so ocorre com opcao 386 na cotacao atual e validacao positiva. */
    nCodTra = 386;
    buscarCotacao();
    nCodTra = 1;
    Se (nAchou = 1)
    {
      wsTransBike.CodEmp = nCodEmp;
      wsTransBike.CodFil = nCodFil;
      wsTransBike.NumOrc = nNumOrc;
      wsTransBike.ModoExecucao = 1;
      wsTransBike.Executar();
      aMsg = wsTransBike.ErroExecucao;
      LimpaEspacos(aMsg);
      Se (aMsg <> "")
      {
        aMsg = "Falha ao validar entrega por bicicleta: " + aMsg;
        Mensagem(Erro, aMsg);
      }
      Se (wsTransBike.statusBike = 1)
      {
        nCodTra = 386;
      }
    }
  }
}

Funcao buscarCotacao();
{
  nAchou = 0;
  SQL_Criar(C_TCOTFRE2);
  SQL_UsarAbrangencia(C_TCOTFRE2, 0);
  SQL_UsarSQLSenior2(C_TCOTFRE2, 0);
  SQL_DefinirComando(C_TCOTFRE2, "SELECT USU_VLRENT AS nVlrEnt, USU_PREENT AS dPreEnt, \
    USU_CIFFOB AS aCifFob, USU_SOMFRE AS aSomFre FROM USU_TCOTFRE2 \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODTRA = :nCodTra");
  SQL_DefinirInteiro(C_TCOTFRE2, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(C_TCOTFRE2, "nCodFil", nCodFil);
  SQL_DefinirInteiro(C_TCOTFRE2, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(C_TCOTFRE2, "nCodTra", nCodTra);
  SQL_AbrirCursor(C_TCOTFRE2);
  Se (SQL_EOF(C_TCOTFRE2) = 0)
  {
    nAchou = 1;
    SQL_RetornarFlutuante(C_TCOTFRE2, "nVlrEnt", nVlrEnt);
    SQL_RetornarData(C_TCOTFRE2, "dPreEnt", dPreEnt);
    SQL_RetornarAlfa(C_TCOTFRE2, "aCifFob", aCifFob);
    SQL_RetornarAlfa(C_TCOTFRE2, "aSomFre", aSomFre);
  }
  SQL_FecharCursor(C_TCOTFRE2);
  SQL_Destruir(C_TCOTFRE2);
}

Funcao aplicarFixo();
{
  Se (nVlrEnt < 0)
  {
    Mensagem(Erro, "Confira o valor de frete fixo no cadastro da transportadora.");
  }
  Se (aAltCfr <> "S")
  {
    wsGetModalidade.CodEmp = nCodEmp;
    wsGetModalidade.CodFil = nCodFil;
    wsGetModalidade.NumOrc = nNumOrc;
    wsGetModalidade.ModoExecucao = 1;
    wsGetModalidade.Executar();
    aMsg = wsGetModalidade.ErroExecucao;
    LimpaEspacos(aMsg);
    Se (aMsg <> "")
    {
      aMsg = "Falha ao consultar modalidade do frete: " + aMsg;
      Mensagem(Erro, aMsg);
    }
    Se (wsGetModalidade.statusProcesso <> 1)
    {
      aMsg = wsGetModalidade.mensagemProcesso;
      LimpaEspacos(aMsg);
      Se (aMsg = "")
      {
        aMsg = "Nao foi possivel determinar a modalidade do frete.";
      }
      Mensagem(Erro, aMsg);
    }
    aModal = wsGetModalidade.SomFre;
    Se ((aModal <> "0") e (aModal <> "1"))
    {
      Mensagem(Erro, "Modalidade do frete invalida. Esperado 0 ou 1.");
    }
    aSomFre = "S";
    Se (aModal = "0")
    {
      aSomFre = "N";
    }
  }
}
