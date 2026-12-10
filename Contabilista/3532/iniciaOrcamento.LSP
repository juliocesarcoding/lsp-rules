/*
  Chamado: 3532
  Alteracao: 09/12/2026
  Contexto: acao SGI InserirNovoOrcamento e funcoes locais de cabecalho/endereco.
  Refatoracao de padrao. Compilacao e homologacao pendentes no Senior.
*/
Definir Funcao sugerirCabecalho();
Definir Funcao definirFrete();
Definir Funcao buscarMoeda();
Definir Numero nCodUsu;
Definir Numero nCodFpg;
Definir Numero nCodCli;
Definir Numero nCodFil;
Definir Numero nCodEmp;
/* Ação InserirNovoOrcamento. */
Definir Funcao iniciaOrcamento();
Definir Numero nOrcTela;
Definir Numero nOrcNovo;
Definir Alfa aCodCpg;
Definir Alfa CMOE;
Definir Alfa aCodMoe;
Definir Data dDatSis;
Definir Numero nHorSis;
Definir interno.com.senior.cwb.utils.sugereTransacao wsTns;
Definir Alfa CAGR;
Definir Alfa CTRA;
Definir Alfa CFRE;
Definir Alfa aFreFixo;
Definir Alfa aTipFat;
Definir Alfa aTnsPro;
Definir Alfa aErroWs;
Definir Alfa aCifFob;
Definir Alfa aSomFre;
Definir Numero nCliCon;
Definir Numero nCodTra;
Definir Numero nCodRep;
Definir Numero nVlrFre;
Definir Numero nVlrFrd;
Definir Funcao montarEndereco();
nOrcTela = USU_T119OCT_USU_NUMORC;
Se (nOrcTela = 0)
{
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nCodCli = USU_T119OCT_USU_CODCLI;
  Se ((nCodEmp <= 0) ou (nCodFil <= 0))
  {
    Mensagem(Erro, "Informe a empresa e a filial.");
  }
  Se (nCodCli <= 0)
  {
    Mensagem(Erro, "Informe o cliente antes de iniciar o orçamento.");
  }
  aCodCpg = "001";
  nCodFpg = 1;
  dDatSis = DatSis;
  nHorSis = HorSis;
  nCodUsu = CodUsu;
  aTipFat = "N";
  nCodRep = 1;
  Se (nCodRepLogado > 0)
  {
    nCodRep = nCodRepLogado;
  }
  buscarMoeda();
  definirFrete();
  sugerirCabecalho();
  iniciaOrcamento();
  Se (nOrcNovo > 0)
  {
    USU_T119OCT_USU_NUMORC = nOrcNovo;
    montarEndereco();
    AtribuirFocoComponenteSGI("USU_T119OCT.USU_TIPFAT");
  }
}

Funcao iniciaOrcamento();
{
  Definir Alfa CORC;
  Definir Alfa aErroOrc;
  Definir Numero nErroOrc;
  Definir Numero nProxOrc;
  Definir Numero nUltOrc;
  Definir Numero nTentativa;
  SQL_Criar(CORC);
  SQL_UsarAbrangencia(CORC, 0);
  SQL_UsarSQLSenior2(CORC, 1);
  SQL_DefinirComando(CORC, "SELECT USU_NUMORC AS nProxOrc \
    FROM USU_T119OCT \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    ORDER BY USU_NUMORC DESC");
  SQL_DefinirInteiro(CORC, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CORC, "nCodFil", nCodFil);
  Enquanto ((nOrcNovo = 0) e (nTentativa < 3))
  {
    SQL_AbrirCursor(CORC);
    nProxOrc = 0;
    Se (SQL_EOF(CORC) = 0)
    {
      SQL_RetornarInteiro(CORC, "nProxOrc", nProxOrc);
    }
    nProxOrc++;
    SQL_FecharCursor(CORC);
    Se (nProxOrc <= nUltOrc)
    {
      Pare;
    }
    nUltOrc = nProxOrc;
    nTentativa++;
    IniciarTransacao();
    ExecSQLEx("INSERT INTO USU_T119OCT \
      (USU_CODEMP,USU_CODFIL,USU_NUMORC,USU_CODCLI,USU_CODCPG,USU_CODFPG,USU_CODREP,USU_CODMOE, \
      USU_DATEMI,USU_HOREMI,USU_DATGER,USU_HORGER,USU_USUGER, \
      USU_TIPPED,USU_PRCPED,USU_CATCLI,USU_PGTANT,USU_TEMPAR,USU_ACEPAR, \
      USU_TIPFAT,USU_CLICON,USU_TIPLIG,USU_RESEST,USU_ALTCFR,USU_TNSPRO, \
      USU_CODTRA,USU_SOMFRE,USU_CIFFOB,USU_VLRFRE,USU_VLRFRD) \
      VALUES (:nCodEmp,:nCodFil,:nProxOrc,:nCodCli,:aCodCpg,:nCodFpg,:nCodRep,:aCodMoe, \
      :dDatSis,:nHorSis,:dDatSis,:nHorSis,:nCodUsu, \
      1,1,0,'N','N','S', \
      :aTipFat,:nCliCon,'A','N','N',:aTnsPro, \
      :nCodTra,:aSomFre,:aCifFob,:nVlrFre,:nVlrFrd)", nErroOrc, aErroOrc);
    Se (nErroOrc = 0)
    {
      FinalizarTransacao();
      nOrcNovo = nProxOrc;
      InserirValoresSGI();
    }
    Senao
    {
      DesfazerTransacao();
    }
  }
  SQL_Destruir(CORC);
  Se (nOrcNovo = 0)
  {
    Mensagem(Erro, aErroOrc);
  }
}

Funcao montarEndereco();
{
  Definir Alfa CEND;
  Definir Numero nCliEnd;
  Definir Numero nSeqEnd;
  Definir Numero nCepEnt;
  Definir Alfa aEndEnt;
  Definir Alfa aCplEnt;
  Definir Alfa aBaiEnt;
  Definir Alfa aCidEnt;
  Definir Alfa aEstEnt;
  Definir Alfa aNenEnt;
  Definir Alfa aCepTexto;
  Definir Alfa aEndereco;
  nCliEnd = USU_T119OCT_USU_CODCLI;
  nSeqEnd = USU_T119OCT_USU_SEQENT;
  USU_T119OCT_aEnderecoEntrega = "";
  Se (nCliEnd > 0)
  {
    SQL_Criar(CEND);
    SQL_UsarSQLSenior2(CEND, 1);
    Se (nSeqEnd > 0)
    {
      SQL_DefinirComando(CEND, "SELECT CEPENT AS nCepEnt, ENDENT AS aEndEnt, CPLENT AS aCplEnt, BAIENT AS aBaiEnt, CIDENT AS aCidEnt, \
    ESTENT AS aEstEnt, NENENT AS aNenEnt \
    FROM E085ENT WHERE CODCLI = :nCliEnd AND SEQENT = :nSeqEnd");
      SQL_DefinirInteiro(CEND, "nSeqEnd", nSeqEnd);
    }
    Senao
    {
      SQL_DefinirComando(CEND, "SELECT CASE WHEN CEPENT > 0 THEN CEPENT ELSE CEPCLI END AS nCepEnt, \
    CASE WHEN CEPENT > 0 THEN ENDENT ELSE ENDCLI END AS aEndEnt, \
    CASE WHEN CEPENT > 0 THEN CPLENT ELSE CPLEND END AS aCplEnt, \
    CASE WHEN CEPENT > 0 THEN BAIENT ELSE BAICLI END AS aBaiEnt, \
    CASE WHEN CEPENT > 0 THEN CIDENT ELSE CIDCLI END AS aCidEnt, \
    CASE WHEN CEPENT > 0 THEN ESTENT ELSE SIGUFS END AS aEstEnt, \
    CASE WHEN CEPENT > 0 THEN NENENT ELSE NENCLI END AS aNenEnt \
    FROM E085CLI WHERE CODCLI = :nCliEnd");
    }
    SQL_DefinirInteiro(CEND, "nCliEnd", nCliEnd);
    SQL_AbrirCursor(CEND);
    Se (SQL_EOF(CEND) = 0)
    {
      SQL_RetornarInteiro(CEND, "nCepEnt", nCepEnt);
      SQL_RetornarAlfa(CEND, "aEndEnt", aEndEnt);
      SQL_RetornarAlfa(CEND, "aCplEnt", aCplEnt);
      SQL_RetornarAlfa(CEND, "aBaiEnt", aBaiEnt);
      SQL_RetornarAlfa(CEND, "aCidEnt", aCidEnt);
      SQL_RetornarAlfa(CEND, "aEstEnt", aEstEnt);
      SQL_RetornarAlfa(CEND, "aNenEnt", aNenEnt);
      LimpaEspacos(aEndEnt);
      LimpaEspacos(aCplEnt);
      LimpaEspacos(aBaiEnt);
      LimpaEspacos(aCidEnt);
      LimpaEspacos(aEstEnt);
      LimpaEspacos(aNenEnt);
      aEndereco = aEndEnt;
      Se (aNenEnt <> "")
      {
        aEndereco = aEndereco + ", " + aNenEnt;
      }
      Se (aCplEnt <> "")
      {
        aEndereco = aEndereco + " - " + aCplEnt;
      }
      Se (aBaiEnt <> "")
      {
        aEndereco = aEndereco + ", " + aBaiEnt;
      }
      Se (aCidEnt <> "")
      {
        aEndereco = aEndereco + ", " + aCidEnt;
      }
      Se (aEstEnt <> "")
      {
        aEndereco = aEndereco + "-" + aEstEnt;
      }
      Se (nCepEnt > 0)
      {
        ConverteMascara(1, nCepEnt, aCepTexto, "99.999-999");
        LimpaEspacos(aCepTexto);
        aEndereco = aEndereco + " - " + aCepTexto;
      }
      USU_T119OCT_aEnderecoEntrega = aEndereco;
    }
    SQL_FecharCursor(CEND);
    SQL_Destruir(CEND);
  }
}

Funcao buscarMoeda();
{
  SQL_Criar(CMOE);
  SQL_UsarSQLSenior2(CMOE, 1);
  SQL_DefinirComando(CMOE, "SELECT E006PAI.CODMOE AS aCodMoe \
    FROM E070EMP, E006PAI \
    WHERE E070EMP.CODEMP = :nCodEmp \
    AND E006PAI.CODPAI = E070EMP.CODPAI");
  SQL_DefinirInteiro(CMOE, "nCodEmp", nCodEmp);
  SQL_AbrirCursor(CMOE);
  Se (SQL_EOF(CMOE) = 0)
  {
    SQL_RetornarAlfa(CMOE, "aCodMoe", aCodMoe);
  }
  SQL_FecharCursor(CMOE);
  SQL_Destruir(CMOE);
  LimpaEspacos(aCodMoe);
  Se (aCodMoe = "")
  {
    Mensagem(Erro, "Confira a moeda do país cadastrado para a empresa.");
  }
}

Funcao definirFrete();
{
  Se (isVendaRapida=1)
  {
    nCodTra = 3;
    aSomFre = "N";
    aCifFob = "F";
  }
  Senao
  {
    SQL_Criar(CAGR);
    SQL_UsarSQLSenior2(CAGR, 1);
    SQL_DefinirComando(CAGR, "SELECT USU_TNEGCLIAGR.USU_CODCLI AS nCliCon, USU_TNEGCOM.USU_TIPFAT AS aTipFat \
    FROM USU_TNEGCLIAGR, USU_TNEGCOM \
      WHERE USU_TNEGCLIAGR.USU_CODEMP = :nCodEmp \
      AND USU_TNEGCLIAGR.USU_CLIAGR = :nCodCli \
      AND USU_TNEGCOM.USU_CODEMP = USU_TNEGCLIAGR.USU_CODEMP \
      AND USU_TNEGCOM.USU_CODCLI = USU_TNEGCLIAGR.USU_CODCLI \
      AND USU_TNEGCOM.USU_CODFIL = :nCodFil");
    SQL_DefinirInteiro(CAGR, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CAGR, "nCodCli", nCodCli);
    SQL_DefinirInteiro(CAGR, "nCodFil", nCodFil);
    SQL_AbrirCursor(CAGR);
    Se (SQL_EOF(CAGR) = 0)
    {
      SQL_RetornarAlfa(CAGR, "aTipFat", aTipFat);
      Se ((aTipFat="A") ou (aTipFat="AT") ou (aTipFat="O"))
      {
        SQL_RetornarInteiro(CAGR, "nCliCon", nCliCon);
      }
    }
    SQL_FecharCursor(CAGR);
    SQL_Destruir(CAGR);
    /* Transportadora do cliente do orçamento na empresa e filial da venda. */
    SQL_Criar(CTRA);
    SQL_UsarSQLSenior2(CTRA, 1);
    SQL_DefinirComando(CTRA, "SELECT CODTRA AS nCodTra \
    FROM E085HCL \
      WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
      AND CODCLI = :nCodCli AND CODTRA > 0");
    SQL_DefinirInteiro(CTRA, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CTRA, "nCodFil", nCodFil);
    SQL_DefinirInteiro(CTRA, "nCodCli", nCodCli);
    SQL_AbrirCursor(CTRA);
    Se (SQL_EOF(CTRA) = 0)
    {
      SQL_RetornarInteiro(CTRA, "nCodTra", nCodTra);
    }
    SQL_FecharCursor(CTRA);
    SQL_Destruir(CTRA);
    aSomFre = USU_T119OCT_USU_SOMFRE;
    aCifFob = USU_T119OCT_USU_CIFFOB;
    nVlrFre = USU_T119OCT_USU_VLRFRE;
    nVlrFrd = USU_T119OCT_USU_VLRFRD;
    Se (nCodTra > 0)
    {
      SQL_Criar(CFRE);
      SQL_UsarSQLSenior2(CFRE, 1);
      SQL_DefinirComando(CFRE, "SELECT USU_FREFIX AS aFreFixo, USU_VLRFRE AS nVlrFre \
    FROM E073TRA WHERE CODTRA = :nCodTra");
      SQL_DefinirInteiro(CFRE, "nCodTra", nCodTra);
      SQL_AbrirCursor(CFRE);
      Se (SQL_EOF(CFRE) = 0)
      {
        SQL_RetornarAlfa(CFRE, "aFreFixo", aFreFixo);
        Se (aFreFixo = "S")
        {
          aSomFre = "S";
          SQL_RetornarFlutuante(CFRE, "nVlrFre", nVlrFre);
          nVlrFrd = nVlrFre;
        }
      }
      SQL_FecharCursor(CFRE);
      SQL_Destruir(CFRE);
    }
  }
}

Funcao sugerirCabecalho();
{
  wsTns.CodEmp = nCodEmp;
  wsTns.CodFil = nCodFil;
  wsTns.CodCli = nCodCli;
  wsTns.NumPed = 0;
  wsTns.TipFat = aTipFat;
  wsTns.Executar();
  aErroWs = wsTns.ErroExecucao;
  LimpaEspacos(aErroWs);
  Se (aErroWs <> "")
  {
    Mensagem(Erro,aErroWs);
  }
  aTnsPro = wsTns.CodTns;
  LimpaEspacos(aTnsPro);
  Se (aTnsPro = "")
  {
    Mensagem(Erro,"Não foi possível determinar a transação do orçamento.");
  }
}
