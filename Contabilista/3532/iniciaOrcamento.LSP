/*
  Chamado: 3532
  Alteracao: 22/12/2026
  Contexto: acao SGI InserirNovoOrcamento.
  Adaptacao da versao funcional para USU_SEQ_T119OCT.NEXTVAL.
  Criar a sequence antes de usar; compilacao e homologacao pendentes.
*/
/* Ação InserirNovoOrcamento. */
Definir Funcao iniciaOrcamento();
Definir Numero nNumOrcTela;
Definir Numero nNumOrcGerado;
Definir Alfa aCodCpg;
Definir Alfa aCurMoeOrc;
Definir Alfa aCodMoe;
Definir Data dDatSis;
Definir Numero nHorSis;
Definir interno.com.senior.cwb.utils.sugereTransacao wsSugereCabOrc;
Definir Alfa aCurAgrOrc;
Definir Cursor CurPagInicio;
Definir Alfa aCurTraCliOrc;
Definir Alfa aCurFreOrc;
Definir Alfa aFreFixoOrc;
Definir Alfa aNomTraOrc;
Definir Alfa aTipFatOrc;
Definir Alfa aTnsCabOrc;
Definir Alfa aErroWsOrc;
Definir Alfa aCifCabOrc;
Definir Alfa aSomaCabOrc;
Definir Numero nCliConOrc;
Definir Numero nTraCabOrc;
Definir Numero nRepCabOrc;
Definir Numero nFreCabOrc;
Definir Numero nFrdCabOrc;
Definir Funcao montarEnderecoOrc();

nNumOrcTela = USU_T119OCT_USU_NUMORC;
Se (nNumOrcTela = 0)
{
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nCodCli = USU_T119OCT_USU_CODCLI;

  Se ((isVendaRapida = 1) e
      ((nCodEmp <> CodEmp) ou (nCodFil <> CodFil)))
  {
    Mensagem(Erro, "Confira a empresa e a filial na abertura da venda rápida.");
  }

  Se ((nCodEmp <= 0) ou (nCodFil <= 0))
    Mensagem(Erro, "Informe a empresa e a filial.");
  Se (nCodCli <= 0)
    Mensagem(Erro, "Informe o cliente antes de iniciar o orçamento.");

  aCodCpg = "001";
  nCodFpg = 1;
  dDatSis = DatSis;
  nHorSis = HorSis;
  nCodUsu = CodUsu;
  nSitOrc = 1;

  aTipFatOrc = "N";
  nCliConOrc = 0;
  nRepCabOrc = 1;
  Se (nCodRepLogado > 0)
    nRepCabOrc = nCodRepLogado;

  aCodMoe = "";
  SQL_Criar(aCurMoeOrc);
  SQL_UsarSQLSenior2(aCurMoeOrc, 1);
  SQL_DefinirComando(aCurMoeOrc, "SELECT E006PAI.CODMOE \
                                  FROM E070EMP, E006PAI \
                                  WHERE E070EMP.CODEMP = :nCodEmp \
                                    AND E006PAI.CODPAI = E070EMP.CODPAI");
  SQL_DefinirInteiro(aCurMoeOrc, "nCodEmp", nCodEmp);
  SQL_AbrirCursor(aCurMoeOrc);
  Se (SQL_EOF(aCurMoeOrc) = 0)
    SQL_RetornarAlfa(aCurMoeOrc, "CODMOE", aCodMoe);
  SQL_FecharCursor(aCurMoeOrc);
  SQL_Destruir(aCurMoeOrc);
  LimpaEspacos(aCodMoe);
  Se (aCodMoe = "")
    Mensagem(Erro, "Confira a moeda do país cadastrado para a empresa.");

  aFreFixoOrc = "N";
  Se (isVendaRapida=1)
  {
    nTraCabOrc = 3;
    aSomaCabOrc = "N";
    aCifCabOrc = "F";
    nFreCabOrc = 0;
    nFrdCabOrc = 0;
  }
  Senao
  {
    SQL_Criar(aCurAgrOrc);
    SQL_UsarSQLSenior2(aCurAgrOrc, 1);
    SQL_DefinirComando(aCurAgrOrc, "SELECT USU_TNEGCLIAGR.USU_CODCLI, USU_TNEGCOM.USU_TIPFAT \
                                    FROM USU_TNEGCLIAGR, USU_TNEGCOM \
                                    WHERE USU_TNEGCLIAGR.USU_CODEMP = :nCodEmp \
                                      AND USU_TNEGCLIAGR.USU_CLIAGR = :nCodCli \
                                      AND USU_TNEGCOM.USU_CODEMP = USU_TNEGCLIAGR.USU_CODEMP \
                                      AND USU_TNEGCOM.USU_CODCLI = USU_TNEGCLIAGR.USU_CODCLI \
                                      AND USU_TNEGCOM.USU_CODFIL = :nCodFil");
    SQL_DefinirInteiro(aCurAgrOrc, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(aCurAgrOrc, "nCodCli", nCodCli);
    SQL_DefinirInteiro(aCurAgrOrc, "nCodFil", nCodFil);
    SQL_AbrirCursor(aCurAgrOrc);
    Se (SQL_EOF(aCurAgrOrc) = 0)
    {
      SQL_RetornarAlfa(aCurAgrOrc, "USU_TIPFAT", aTipFatOrc);
      Se ((aTipFatOrc="A") ou (aTipFatOrc="AT") ou (aTipFatOrc="O"))
        SQL_RetornarInteiro(aCurAgrOrc, "USU_CODCLI", nCliConOrc);
    }
    SQL_FecharCursor(aCurAgrOrc);
    SQL_Destruir(aCurAgrOrc);

    Se ((nCliConOrc > 0))
    {
      CurPagInicio.SQL "SELECT CODCPG, CODFPG FROM E085HCL \
        WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
        AND CODCLI = :nCliConOrc";
      CurPagInicio.AbrirCursor();
      Se (CurPagInicio.Achou)
      {
        aCodCpg = CurPagInicio.CodCpg;
        nCodFpg = CurPagInicio.CodFpg;
      }
      CurPagInicio.FecharCursor();
    }

    /* Transportadora do cliente do orçamento na empresa e filial da venda. */
    nTraCabOrc = 0;
    SQL_Criar(aCurTraCliOrc);
    SQL_UsarSQLSenior2(aCurTraCliOrc, 1);
    SQL_DefinirComando(aCurTraCliOrc, "SELECT CODTRA FROM E085HCL \
                                      WHERE CODEMP = :nCodEmp AND CODFIL = :nCodFil \
                                        AND CODCLI = :nCodCli AND CODTRA > 0");
    SQL_DefinirInteiro(aCurTraCliOrc, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(aCurTraCliOrc, "nCodFil", nCodFil);
    SQL_DefinirInteiro(aCurTraCliOrc, "nCodCli", nCodCli);
    SQL_AbrirCursor(aCurTraCliOrc);
    Se (SQL_EOF(aCurTraCliOrc) = 0)
      SQL_RetornarInteiro(aCurTraCliOrc, "CODTRA", nTraCabOrc);
    SQL_FecharCursor(aCurTraCliOrc);
    SQL_Destruir(aCurTraCliOrc);
    aSomaCabOrc = USU_T119OCT_USU_SOMFRE;
    aCifCabOrc = USU_T119OCT_USU_CIFFOB;
    nFreCabOrc = 0;
    nFrdCabOrc = 0;
    Se (nTraCabOrc > 0)
    {
      SQL_Criar(aCurFreOrc);
      SQL_UsarSQLSenior2(aCurFreOrc, 1);
      /* Somente frete fixo com valor informado gera cotacao inicial. Zero e valido. */
      SQL_DefinirComando(aCurFreOrc, "SELECT USU_VLRFRE, NOMTRA, CIFFOB \
        FROM E073TRA WHERE CODTRA = :nTraCabOrc \
          AND USU_FREFIX = 'S' AND USU_VLRFRE IS NOT NULL");
      SQL_DefinirInteiro(aCurFreOrc, "nTraCabOrc", nTraCabOrc);
      SQL_AbrirCursor(aCurFreOrc);
      Se (SQL_EOF(aCurFreOrc) = 0)
      {
        aFreFixoOrc = "S";
        aSomaCabOrc = "S";
        SQL_RetornarAlfa(aCurFreOrc, "NOMTRA", aNomTraOrc);
        SQL_RetornarAlfa(aCurFreOrc, "CIFFOB", aCifCabOrc);
        SQL_RetornarFlutuante(aCurFreOrc, "USU_VLRFRE", nFreCabOrc);
        nFrdCabOrc = nFreCabOrc;
      }
      Senao
      {
        /* Sem linha em USU_TCOTFRE2, aguardar a escolha em Calcular Frete. */
        nTraCabOrc = 0;
      }
      SQL_FecharCursor(aCurFreOrc);
      SQL_Destruir(aCurFreOrc);
      Se ((aFreFixoOrc = "S") e (nFreCabOrc < 0))
        Mensagem(Erro, "Confira o valor de frete fixo no cadastro da transportadora.");
    }
  }

  wsSugereCabOrc.CodEmp = nCodEmp;
  wsSugereCabOrc.CodFil = nCodFil;
  wsSugereCabOrc.CodCli = nCodCli;
  wsSugereCabOrc.NumPed = 0;
  wsSugereCabOrc.TipFat = aTipFatOrc;
  wsSugereCabOrc.Executar();
  aErroWsOrc = wsSugereCabOrc.ErroExecucao;
  LimpaEspacos(aErroWsOrc);
  Se (aErroWsOrc <> "")
    Mensagem(Erro,aErroWsOrc);
  aTnsCabOrc = wsSugereCabOrc.CodTns;
  LimpaEspacos(aTnsCabOrc);
  Se (aTnsCabOrc = "")
    Mensagem(Erro,"Não foi possível determinar a transação do orçamento.");

  nNumOrcGerado = 0;
  iniciaOrcamento();
  Se (nNumOrcGerado > 0)
  {
    USU_T119OCT_USU_NUMORC = nNumOrcGerado;
    /* O INSERT ja foi confirmado; apenas recarregar o cabecalho. */
    AtualizarTabela("USU_T119OCT");
    montarEnderecoOrc();
    Se (isVendaRapida = 1)
    {
      USU_T119OCT_filQtdPed = 1;
      AtribuirFocoComponenteSGI("USU_T119OCT.USU_CODCPG");
    }
    Senao
    {
      AtribuirFocoComponenteSGI("USU_T119OCT.USU_TIPFAT");
    }
  }

}

Funcao iniciaOrcamento();
{
  Definir Alfa CORC;
  Definir Alfa aErroOrc;
  Definir Numero nErroOrc;
  Definir Numero nProxOrc;

  /* Reservar um numero global; rollback nao devolve o NEXTVAL. */
  SQL_Criar(CORC);
  SQL_UsarAbrangencia(CORC, 0);
  SQL_UsarSQLSenior2(CORC, 0);
  SQL_DefinirComando(CORC, "SELECT USU_SEQ_T119OCT.NEXTVAL AS nProxOrc \
    FROM DUAL");
  SQL_AbrirCursor(CORC);
  Se (SQL_EOF(CORC) = 0)
  {
    SQL_RetornarInteiro(CORC, "nProxOrc", nProxOrc);
  }
  SQL_FecharCursor(CORC);
  SQL_Destruir(CORC);
  Se ((nProxOrc <= 0) ou (nProxOrc > 99999999))
  {
    Mensagem(Erro, "A sequence nao retornou um numero de orcamento valido.");
  }

  IniciarTransacao();
  ExecSQLEx("INSERT INTO USU_T119OCT \
    (USU_CODEMP,USU_CODFIL,USU_NUMORC,USU_CODCLI,USU_CODCPG, \
    USU_CODFPG,USU_CODREP,USU_CODMOE, \
    USU_DATEMI,USU_HOREMI,USU_DATGER,USU_HORGER,USU_USUGER, \
    USU_TIPPED,USU_PRCPED,USU_CATCLI,USU_PGTANT,USU_TEMPAR,USU_ACEPAR, \
    USU_TIPFAT,USU_CLICON,USU_TIPLIG,USU_RESEST,USU_ALTCFR,USU_TNSPRO, \
    USU_CODTRA,USU_SOMFRE,USU_CIFFOB,USU_VLRFRE,USU_VLRFRD, USU_SITORC) \
    VALUES (:nCodEmp,:nCodFil,:nProxOrc,:nCodCli,:aCodCpg, \
    :nCodFpg,:nRepCabOrc,:aCodMoe, \
    :dDatSis,:nHorSis,:dDatSis,:nHorSis,:nCodUsu, \
    1,1,0,'N','N','S', \
    :aTipFatOrc,:nCliConOrc,'A','N','N',:aTnsCabOrc, \
    :nTraCabOrc,:aSomaCabOrc,:aCifCabOrc, \
    :nFreCabOrc,:nFrdCabOrc, :nSitOrc)", nErroOrc, aErroOrc);
  /* A consulta da SGI precisa encontrar a transportadora ao recarregar.
     Frete fixo inclui retirada gratuita. Usar o prazo inicial das retiradas. */
  Se ((nErroOrc = 0) e (aFreFixoOrc = "S"))
  {
    ExecSQLEx("INSERT INTO USU_TCOTFRE2 \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_CODTRA, USU_NOMTRA, \
       USU_DIAENT, USU_VLRENT, USU_PREENT, USU_CIFFOB, USU_SOMFRE) \
      VALUES (:nCodEmp, :nCodFil, :nProxOrc, :nTraCabOrc, :aNomTraOrc, \
       0, :nFreCabOrc, :dDatSis, :aCifCabOrc, :aSomaCabOrc)", nErroOrc, aErroOrc);
  }
  Se (nErroOrc = 0)
  {
    FinalizarTransacao();
    nNumOrcGerado = nProxOrc;
  }
  Senao
  {
    DesfazerTransacao();
    Mensagem(Erro, aErroOrc);
  }
}

Funcao montarEnderecoOrc();
{
  Definir Alfa aCurEndOrc;
  Definir Numero nClienteEndOrc;
  Definir Numero nSeqEndOrc;
  Definir Numero nCepEnt;
  Definir Alfa aEndEnt;
  Definir Alfa aCplEnt;
  Definir Alfa aBaiEnt;
  Definir Alfa aCidEnt;
  Definir Alfa aEstEnt;
  Definir Alfa aNenEnt;
  Definir Alfa aCepTexto;
  Definir Alfa aTextoEndereco;

  nClienteEndOrc = USU_T119OCT_USU_CODCLI;
  nSeqEndOrc = USU_T119OCT_USU_SEQENT;
  USU_T119OCT_aEnderecoEntrega = "";
  Se (nClienteEndOrc > 0)
  {
    SQL_Criar(aCurEndOrc);
    SQL_UsarSQLSenior2(aCurEndOrc, 1);
    Se (nSeqEndOrc > 0)
    {
      SQL_DefinirComando(aCurEndOrc, "SELECT CepEnt, EndEnt, CplEnt, BaiEnt, CidEnt, EstEnt, NenEnt \
                                     FROM E085ENT WHERE CodCli = :nClienteEndOrc AND SeqEnt = :nSeqEndOrc");
      SQL_DefinirInteiro(aCurEndOrc, "nSeqEndOrc", nSeqEndOrc);
    }
    Senao
    {
      SQL_DefinirComando(aCurEndOrc, "SELECT CepEnt, EndEnt, CplEnt, BaiEnt, CidEnt, EstEnt, NenEnt, \
                                     CepCli, EndCli, CplEnd, BaiCli, CidCli, SigUfs, NenCli \
                                     FROM E085CLI WHERE CodCli = :nClienteEndOrc");
    }
    SQL_DefinirInteiro(aCurEndOrc, "nClienteEndOrc", nClienteEndOrc);
    SQL_AbrirCursor(aCurEndOrc);
    Se (SQL_EOF(aCurEndOrc) = 0)
    {
      SQL_RetornarInteiro(aCurEndOrc, "CepEnt", nCepEnt);
      Se ((nSeqEndOrc > 0) ou (nCepEnt > 0))
      {
        SQL_RetornarAlfa(aCurEndOrc, "EndEnt", aEndEnt);
        SQL_RetornarAlfa(aCurEndOrc, "CplEnt", aCplEnt);
        SQL_RetornarAlfa(aCurEndOrc, "BaiEnt", aBaiEnt);
        SQL_RetornarAlfa(aCurEndOrc, "CidEnt", aCidEnt);
        SQL_RetornarAlfa(aCurEndOrc, "EstEnt", aEstEnt);
        SQL_RetornarAlfa(aCurEndOrc, "NenEnt", aNenEnt);
      }
      Senao
      {
        SQL_RetornarInteiro(aCurEndOrc, "CepCli", nCepEnt);
        SQL_RetornarAlfa(aCurEndOrc, "EndCli", aEndEnt);
        SQL_RetornarAlfa(aCurEndOrc, "CplEnd", aCplEnt);
        SQL_RetornarAlfa(aCurEndOrc, "BaiCli", aBaiEnt);
        SQL_RetornarAlfa(aCurEndOrc, "CidCli", aCidEnt);
        SQL_RetornarAlfa(aCurEndOrc, "SigUfs", aEstEnt);
        SQL_RetornarAlfa(aCurEndOrc, "NenCli", aNenEnt);
      }
      LimpaEspacos(aEndEnt);
      LimpaEspacos(aCplEnt);
      LimpaEspacos(aBaiEnt);
      LimpaEspacos(aCidEnt);
      LimpaEspacos(aEstEnt);
      LimpaEspacos(aNenEnt);
      aTextoEndereco = aEndEnt;
      Se (aNenEnt <> "")
        aTextoEndereco = aTextoEndereco + ", " + aNenEnt;
      Se (aCplEnt <> "")
        aTextoEndereco = aTextoEndereco + " - " + aCplEnt;
      Se (aBaiEnt <> "")
        aTextoEndereco = aTextoEndereco + ", " + aBaiEnt;
      Se (aCidEnt <> "")
        aTextoEndereco = aTextoEndereco + ", " + aCidEnt;
      Se (aEstEnt <> "")
        aTextoEndereco = aTextoEndereco + "-" + aEstEnt;
      Se (nCepEnt > 0)
      {
        ConverteMascara(1, nCepEnt, aCepTexto, "99.999-999");
        LimpaEspacos(aCepTexto);
        aTextoEndereco = aTextoEndereco + " - " + aCepTexto;
      }
      USU_T119OCT_aEnderecoEntrega = aTextoEndereco;
    }
    SQL_FecharCursor(aCurEndOrc);
    SQL_Destruir(aCurEndOrc);
  }
}
