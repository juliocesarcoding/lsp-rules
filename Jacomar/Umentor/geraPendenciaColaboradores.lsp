Definir interno.com.senior.cwb.umentor.BuscaGestor wsBuscaGestor;
Definir Alfa C_R034FUN;
Definir Alfa C_USU_TINT34FUN;
Definir Numero nFilFiltro;
Definir Alfa aSql;
Definir Alfa aGesUni;
Definir Alfa aObsInt;
Definir Alfa aSitInt;
Definir Alfa aOpeInt;
Definir Numero nCodInt;
Definir Numero nErro;
Definir Alfa aErro;
Definir Numero nFalhas;
Definir Data dDatHoje;
Definir Numero nHorAgora;
Definir Numero nMudou;
Definir Numero nComPad;
Definir Numero nParPad;
Definir Alfa aEmailCpf;
Definir Alfa aNumCpf;
Definir Alfa aNumCpfInt;
Definir Alfa aEmaCom;
Definir Alfa aEmaComInt;
Definir Alfa aEmaPar;
Definir Alfa aEmaParInt;
Definir Alfa aNomFun;
Definir Alfa aNomFunInt;
Definir Alfa aNomCid;
Definir Alfa aNomCidInt;
Definir Alfa aNomEst;
Definir Alfa aNomEstInt;
Definir Alfa aTipSex;
Definir Alfa aTipSexInt;
Definir Numero nEstCar;
Definir Numero nEstCarInt;
Definir Alfa aCodCar;
Definir Alfa aCodCarInt;
Definir Data dDatNas;
Definir Data dDatNasInt;
Definir Data dDatAdm;
Definir Alfa aDatAdm;
Definir Data dDatAdmInt;
Definir Data dDatAfa;
Definir Data dDatAfaInt;
Definir Alfa aPosTra;
Definir Alfa aPosTraInt;
Definir Numero nCodFil;
Definir Numero nCodFilInt;
Definir Numero nUniFil;
Definir Numero nUniFilInt;
Definir Alfa aCpfGest;
Definir Alfa aCpfGestInt;
Definir Alfa aFunGes;
Definir Alfa aFunGesInt;
Definir Numero nEstGer;
Definir Numero nEstGerInt;
Definir Alfa aCarGer;
Definir Alfa aCarGerInt;

Definir Funcao ValidarEmail();
Definir Funcao VerGestor();
Definir Funcao BuscaHistorico();
Definir Funcao ComparaValores();
Definir Funcao GravarPendencia();
Definir Funcao Inserir();
Definir Funcao Atualizar();
Definir Alfa C_USU_TUMECFG;
Definir Numero nEmpFiltro;
Definir Numero nTipFiltro;
Definir Numero nCadFiltro;
Definir Numero nNumEmp;
Definir Numero nTipCol;
Definir Numero nNumCad;
Definir Alfa aTipoOpe;

Definir Funcao Integrar();

aTipoOpe = gerarPendenciaColaboradores.TipoOperacao;
nEmpFiltro = gerarPendenciaColaboradores.NumEmp;
nTipFiltro = gerarPendenciaColaboradores.TipCol;
nCadFiltro = gerarPendenciaColaboradores.NumCad;
nFilFiltro = gerarPendenciaColaboradores.CodFil;
Se ((aTipoOpe <> "I") E (aTipoOpe <> "U"))
{
  gerarPendenciaColaboradores.Mensagem = "Operação inválida. Informe I ou U.";
}
Senao
{
  SQL_Criar(C_USU_TUMECFG);
  SQL_UsarAbrangencia(C_USU_TUMECFG, 0);
  SQL_UsarSQLSenior2(C_USU_TUMECFG, 0);
  SQL_DefinirComando(C_USU_TUMECFG,
    "SELECT USU_NUMEMP \
       FROM USU_TUMECFG \
      WHERE USU_INTATV = 'S' \
        AND (:nEmpFiltro <= 0 OR USU_NUMEMP = :nEmpFiltro)");
  SQL_DefinirInteiro(C_USU_TUMECFG, "nEmpFiltro", nEmpFiltro);
  SQL_AbrirCursor(C_USU_TUMECFG);
  Enquanto (SQL_EOF(C_USU_TUMECFG) = 0)
  {
    SQL_RetornarInteiro(C_USU_TUMECFG, "USU_NUMEMP", nNumEmp);
    Integrar();
    SQL_Proximo(C_USU_TUMECFG);
  }
  SQL_FecharCursor(C_USU_TUMECFG);
  SQL_Destruir(C_USU_TUMECFG);
}

Funcao Integrar();
{
  dDatHoje = DatSis;
  nHorAgora = HorSis;
  SQL_Criar(C_R034FUN);
  SQL_UsarAbrangencia(C_R034FUN, 0);
  SQL_UsarSQLSenior2(C_R034FUN, 0);
  aSql = "SELECT R034FUN.NUMCAD, R034FUN.TIPCOL, R034FUN.CODFIL, \
            LPAD(TO_CHAR(R034FUN.NUMCPF), 11, '0') AS NUMCPF, \
            R034FUN.ESTCAR, R034FUN.CODCAR, R024CAR.USU_GESUNI, \
            R034CPL.EMACOM, R034CPL.EMAPAR, R034FUN.NOMFUN, \
            R074CID.NOMCID, R074EST.DESEST, R034FUN.TIPSEX, \
            R034FUN.DATNAS, R034FUN.DATADM, R034FUN.DATAFA, \
            R034FUN.POSTRA, R030FIL.USU_UNIFIL \
       FROM R034FUN \
       JOIN R034CPL ON R034CPL.NUMEMP = R034FUN.NUMEMP \
        AND R034CPL.TIPCOL = R034FUN.TIPCOL \
        AND R034CPL.NUMCAD = R034FUN.NUMCAD \
       JOIN R074CID ON R074CID.CODCID = R034CPL.CODCID \
       JOIN R074EST ON R074EST.CODEST = R034CPL.CODEST \
       JOIN R024CAR ON R024CAR.CODCAR = R034FUN.CODCAR \
        AND R024CAR.ESTCAR = R034FUN.ESTCAR \
       JOIN R030FIL ON R030FIL.NUMEMP = R034FUN.NUMEMP \
        AND R030FIL.CODFIL = R034FUN.CODFIL \
      WHERE R034FUN.POSTRA <> '1' \
        AND R034FUN.NUMEMP = :nNumEmp \
        AND (:nTipFiltro <= 0 OR R034FUN.TIPCOL = :nTipFiltro) \
        AND (:nCadFiltro <= 0 OR R034FUN.NUMCAD = :nCadFiltro) \
        AND (:nFilFiltro <= 0 OR R034FUN.CODFIL = :nFilFiltro) \
        AND (R034FUN.DATAFA = DATE '1900-12-31' ";
  Se (aTipoOpe = "I")
  {
    aSql = aSql + "OR R034FUN.DATAFA > DATE '2000-09-01') \
                   AND NOT EXISTS (";
  }
  Senao
  {
    aSql = aSql + "OR R034FUN.DATAFA > DATE '2020-09-01') \
                   AND EXISTS (";
  }
  aSql = aSql + " \
            SELECT 1 FROM USU_TINT34FUN \
             WHERE USU_NUMEMP = R034FUN.NUMEMP \
               AND USU_TIPCOL = R034FUN.TIPCOL \
               AND USU_NUMCAD = R034FUN.NUMCAD) \
      ORDER BY R034FUN.ESTCAR, R034FUN.CODCAR";
  SQL_DefinirComando(C_R034FUN, aSql);
  SQL_DefinirInteiro(C_R034FUN, "nNumEmp", nNumEmp);
  SQL_DefinirInteiro(C_R034FUN, "nTipFiltro", nTipFiltro);
  SQL_DefinirInteiro(C_R034FUN, "nCadFiltro", nCadFiltro);
  SQL_DefinirInteiro(C_R034FUN, "nFilFiltro", nFilFiltro);
  SQL_AbrirCursor(C_R034FUN);
  Enquanto (SQL_EOF(C_R034FUN) = 0)
  {
    SQL_RetornarInteiro(C_R034FUN, "NUMCAD", nNumCad);
    SQL_RetornarInteiro(C_R034FUN, "TIPCOL", nTipCol);
    SQL_RetornarAlfa(C_R034FUN, "USU_GESUNI", aGesUni);
    SQL_RetornarAlfa(C_R034FUN, "NUMCPF", aNumCpf);
    SQL_RetornarAlfa(C_R034FUN, "EMACOM", aEmaCom);
    SQL_RetornarAlfa(C_R034FUN, "EMAPAR", aEmaPar);
    SQL_RetornarAlfa(C_R034FUN, "NOMFUN", aNomFun);
    SQL_RetornarAlfa(C_R034FUN, "NOMCID", aNomCid);
    SQL_RetornarAlfa(C_R034FUN, "DESEST", aNomEst);
    SQL_RetornarAlfa(C_R034FUN, "TIPSEX", aTipSex);
    SQL_RetornarInteiro(C_R034FUN, "ESTCAR", nEstCar);
    SQL_RetornarAlfa(C_R034FUN, "CODCAR", aCodCar);
    SQL_RetornarData(C_R034FUN, "DATNAS", dDatNas);
    SQL_RetornarData(C_R034FUN, "DATADM", dDatAdm);
    SQL_RetornarData(C_R034FUN, "DATAFA", dDatAfa);
    SQL_RetornarAlfa(C_R034FUN, "POSTRA", aPosTra);
    SQL_RetornarInteiro(C_R034FUN, "CODFIL", nCodFil);
    SQL_RetornarInteiro(C_R034FUN, "UNIFIL", nUniFil);
    ValidarEmail();
    VerGestor();
    Se (aTipoOpe = "I")
    {
      BuscaHistorico();
      nMudou = 1;
    }
    Senao
    {
      ComparaValores();
    }
    Se ((nMudou = 1) OU (nComPad = 1) OU (nParPad = 1))
    {
      GravarPendencia();
    }
    SQL_Proximo(C_R034FUN);
  }
  SQL_FecharCursor(C_R034FUN);
  SQL_Destruir(C_R034FUN);
}

Funcao ValidarEmail();
{
  nComPad = 0;
  nParPad = 0;
  aEmailCpf = aNumCpf + "@jacomarsm.com.br";
  Se (aEmaCom = "colabrh@jacomar.com.br")
  {
    nComPad = 1;
    aEmaCom = aEmailCpf;
  }
  Se (aEmaPar = "colabrh@jacomar.com.br")
  {
    nParPad = 1;
    aEmaPar = aEmailCpf;
  }
}

Funcao VerGestor();
{
  wsBuscaGestor.posto = aPosTra;
  wsBuscaGestor.ModoExecucao = 1;
  wsBuscaGestor.Executar();
  aCpfGest = wsBuscaGestor.cpf;
  Se (aCpfGest = "")
  {
    nEstGer = 0;
    aCarGer = "";
    aObsInt = "Cargo do gestor sem indicativo 'S' de Gestor UniJacomar.";
    aSitInt = "ER";
  }
  Senao
  {
    nEstGer = wsBuscaGestor.estcar;
    aCarGer = wsBuscaGestor.codcar;
    aObsInt = "";
    aSitInt = "NP";
  }
  Se (aGesUni = "S")
  {
    aFunGes = "true";
  }
  Senao
  {
    aFunGes = "false";
  }
}

Funcao BuscaHistorico();
{
  @ O código permanece após um sucesso, mesmo com nova alteração pendente. @
  aOpeInt = "I";
  nCodInt = 0;
  ConverteMascara(3, dDatAdm, aDatAdm, "DD/MM/YYYY");
  SQL_Criar(C_USU_TINT34FUN);
  SQL_UsarAbrangencia(C_USU_TINT34FUN, 0);
  SQL_UsarSQLSenior2(C_USU_TINT34FUN, 0);
  SQL_DefinirComando(C_USU_TINT34FUN,
    "SELECT USU_CODINT \
       FROM USU_TINT34FUN \
      WHERE USU_NUMEMP = :nNumEmp \
        AND USU_NUMCPF = :aNumCpf \
        AND USU_CODINT > 0 \
        AND USU_DATADM <= TO_DATE(:aDatAdm, 'DD/MM/YYYY') \
      ORDER BY USU_DATADM DESC, USU_NUMCAD DESC");
  SQL_DefinirInteiro(C_USU_TINT34FUN, "nNumEmp", nNumEmp);
  SQL_DefinirAlfa(C_USU_TINT34FUN, "aDatAdm", aDatAdm);
  SQL_DefinirAlfa(C_USU_TINT34FUN, "aNumCpf", aNumCpf);
  SQL_AbrirCursor(C_USU_TINT34FUN);
  Se (SQL_EOF(C_USU_TINT34FUN) = 0)
  {
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_CODINT", nCodInt);
    aOpeInt = "U";
  }
  SQL_FecharCursor(C_USU_TINT34FUN);
  SQL_Destruir(C_USU_TINT34FUN);
}

Funcao ComparaValores();
{
  nMudou = 0;
  SQL_Criar(C_USU_TINT34FUN);
  SQL_UsarAbrangencia(C_USU_TINT34FUN, 0);
  SQL_UsarSQLSenior2(C_USU_TINT34FUN, 0);
  SQL_DefinirComando(C_USU_TINT34FUN,
    "SELECT LPAD(TO_CHAR(USU_NUMCPF), 11, '0') AS USU_NUMCPF, \
            USU_EMACOM, USU_EMAPAR, USU_NOMFUN, USU_NOMCID, \
            USU_NOMEST, USU_TIPSEX, USU_ESTCAR, USU_CODCAR, \
            USU_DATNAS, USU_DATADM, USU_DATAFA, USU_POSTRA, \
            USU_CODFIL, USU_UNIFIL, USU_CPFGEST, USU_FUNGES, \
            USU_ESTGER, USU_CARGER, USU_CODINT \
       FROM USU_TINT34FUN \
      WHERE USU_NUMEMP = :nNumEmp AND USU_TIPCOL = :nTipCol \
        AND USU_NUMCAD = :nNumCad");
  SQL_DefinirInteiro(C_USU_TINT34FUN, "nNumEmp", nNumEmp);
  SQL_DefinirInteiro(C_USU_TINT34FUN, "nTipCol", nTipCol);
  SQL_DefinirInteiro(C_USU_TINT34FUN, "nNumCad", nNumCad);
  SQL_AbrirCursor(C_USU_TINT34FUN);
  Se (SQL_EOF(C_USU_TINT34FUN) = 0)
  {
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_CODINT", nCodInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_NUMCPF", aNumCpfInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_EMACOM", aEmaComInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_EMAPAR", aEmaParInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_NOMFUN", aNomFunInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_NOMCID", aNomCidInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_NOMEST", aNomEstInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_TIPSEX", aTipSexInt);
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_ESTCAR", nEstCarInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_CODCAR", aCodCarInt);
    SQL_RetornarData(C_USU_TINT34FUN, "USU_DATNAS", dDatNasInt);
    SQL_RetornarData(C_USU_TINT34FUN, "USU_DATADM", dDatAdmInt);
    SQL_RetornarData(C_USU_TINT34FUN, "USU_DATAFA", dDatAfaInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_POSTRA", aPosTraInt);
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_CODFIL", nCodFilInt);
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_UNIFIL", nUniFilInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_CPFGEST", aCpfGestInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_FUNGES", aFunGesInt);
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_ESTGER", nEstGerInt);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_CARGER", aCarGerInt);
    Se ((aNumCpf <> aNumCpfInt) OU
        (aEmaCom <> aEmaComInt) OU
        (aEmaPar <> aEmaParInt) OU
        (aNomFun <> aNomFunInt) OU
        (aNomCid <> aNomCidInt) OU
        (aNomEst <> aNomEstInt) OU
        (aTipSex <> aTipSexInt) OU
        (nEstCar <> nEstCarInt) OU
        (aCodCar <> aCodCarInt) OU
        (dDatNas <> dDatNasInt) OU
        (dDatAdm <> dDatAdmInt) OU
        (dDatAfa <> dDatAfaInt) OU
        (aPosTra <> aPosTraInt) OU
        (nCodFil <> nCodFilInt) OU
        (nUniFil <> nUniFilInt) OU
        (aCpfGest <> aCpfGestInt) OU
        (aFunGes <> aFunGesInt) OU
        (nEstGer <> nEstGerInt) OU
        (aCarGer <> aCarGerInt))
    {
      nMudou = 1;
    }
  }
  SQL_FecharCursor(C_USU_TINT34FUN);
  SQL_Destruir(C_USU_TINT34FUN);
  aOpeInt = "U";
  Se ((nMudou = 1) E (nCodInt <= 0))
  {
    BuscaHistorico();
  }
}

Funcao GravarPendencia();
{
  IniciarTransacao();
  nErro = 0;
  Se (nComPad = 1)
  {
    ExecSQLEx("UPDATE R034CPL SET EMACOM = :aEmaCom \
                WHERE NUMEMP = :nNumEmp AND TIPCOL = :nTipCol \
                  AND NUMCAD = :nNumCad \
                  AND EMACOM = 'colabrh@jacomar.com.br'", nErro, aErro);
  }
  Se ((nErro = 0) E (nParPad = 1))
  {
    ExecSQLEx("UPDATE R034CPL SET EMAPAR = :aEmaPar \
                WHERE NUMEMP = :nNumEmp AND TIPCOL = :nTipCol \
                  AND NUMCAD = :nNumCad \
                  AND EMAPAR = 'colabrh@jacomar.com.br'", nErro, aErro);
  }
  Se ((nErro = 0) E (nMudou = 1))
  {
    Se (aTipoOpe = "I")
    {
      Inserir();
    }
    Senao
    {
      Atualizar();
    }
  }
  Se (nErro <> 0)
  {
    DesfazerTransacao();
    nFalhas++;
    gerarPendenciaColaboradores.Mensagem = aErro;
  }
  Senao
  {
    FinalizarTransacao();
    Se (nFalhas = 0)
    {
      gerarPendenciaColaboradores.Mensagem = "Cadastro processado com sucesso.";
    }
  }
}

Funcao Inserir();
{
  ExecSQLEx("INSERT INTO USU_TINT34FUN \
    (USU_NUMEMP, USU_TIPCOL, USU_NUMCAD, USU_CODFIL, USU_NUMCPF, \
     USU_EMACOM, USU_EMAPAR, USU_NOMFUN, USU_CPFGEST, USU_NOMCID, \
     USU_NOMEST, USU_TIPSEX, USU_ESTCAR, USU_CODCAR, USU_DATNAS, \
     USU_DATADM, USU_DATAFA, USU_POSTRA, USU_TIPOPE, USU_SITREG, \
     USU_OBSREG, USU_DATALT, USU_HORALT, USU_FUNGES, USU_ESTGER, \
     USU_CARGER, USU_UNIFIL, USU_CODINT) \
    VALUES (:nNumEmp, :nTipCol, :nNumCad, :nCodFil, :aNumCpf, \
     :aEmaCom, :aEmaPar, :aNomFun, :aCpfGest, :aNomCid, \
     :aNomEst, :aTipSex, :nEstCar, :aCodCar, :dDatNas, \
     :dDatAdm, :dDatAfa, :aPosTra, :aOpeInt, :aSitInt, \
     :aObsInt, :dDatHoje, :nHorAgora, :aFunGes, :nEstGer, \
     :aCarGer, :nUniFil, :nCodInt)", nErro, aErro);
}

Funcao Atualizar();
{
  ExecSQLEx("UPDATE USU_TINT34FUN \
    SET USU_NUMCPF = :aNumCpf, USU_EMACOM = :aEmaCom, \
        USU_EMAPAR = :aEmaPar, USU_NOMFUN = :aNomFun, \
        USU_CPFGEST = :aCpfGest, USU_NOMCID = :aNomCid, \
        USU_NOMEST = :aNomEst, USU_TIPSEX = :aTipSex, \
        USU_ESTCAR = :nEstCar, USU_CODCAR = :aCodCar, \
        USU_DATNAS = :dDatNas, USU_DATADM = :dDatAdm, \
        USU_DATAFA = :dDatAfa, USU_POSTRA = :aPosTra, \
        USU_TIPOPE = :aOpeInt, USU_SITREG = :aSitInt, \
        USU_OBSREG = :aObsInt, USU_DATALT = :dDatHoje, \
        USU_HORALT = :nHorAgora, USU_FUNGES = :aFunGes, \
        USU_CODFIL = :nCodFil, USU_ESTGER = :nEstGer, \
        USU_CARGER = :aCarGer, USU_UNIFIL = :nUniFil, \
        USU_CODINT = :nCodInt \
    WHERE USU_NUMEMP = :nNumEmp AND USU_TIPCOL = :nTipCol \
      AND USU_NUMCAD = :nNumCad", nErro, aErro);
}






     
