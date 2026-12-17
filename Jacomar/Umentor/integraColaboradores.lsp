Definir interno.com.senior.cwb.umentor.getToken getToken;
Definir Alfa C_USU_TINT34FUN;
Definir Alfa C_R034FUN;
Definir Alfa aUrl;
Definir Alfa aToken;
Definir Alfa aHttp;
Definir Alfa aDados;
Definir Alfa aRetorno;
Definir Alfa aNumCpf;
Definir Alfa aNumCad;
Definir Numero nCodInt;
Definir Numero nIdRet;
Definir Numero nHttp;
Definir Numero nErro;
Definir Alfa aErro;
Definir Numero nFalhas;
Definir Numero nEnvios;
Definir Alfa aFalhas;
Definir Alfa aFalhaLog;
Definir Alfa aEnvios;
Definir Data dDatAtu;
Definir Numero nHorAtu;
Definir Alfa aDatEnv;
Definir Alfa aSitReg;
Definir Alfa aMotivo;
Definir Alfa aColab;
Definir Alfa aLista;
Definir Alfa aItem;
Definir Alfa aChave;
Definir Numero nTem;
Definir Numero nItens;
Definir Numero nTotal;
Definir Alfa aResultado;
Definir Alfa aCpfRet;
Definir Alfa aMatRet;
Definir Alfa aDataRet;

Definir Funcao EnviarPendencias();
Definir Funcao MontarJson();
Definir Funcao Enviar();
Definir Funcao TratarRetorno();
Definir Funcao LerLista();
Definir Funcao GravarRetorno();
Definir Funcao GravarLog();
Definir Funcao InformarRetorno();
Definir Alfa C_USU_TUMECFG;
Definir Numero nEmpFiltro;
Definir Numero nTipFiltro;
Definir Numero nCadFiltro;
Definir Numero nNumEmp;
Definir Numero nTipCol;
Definir Numero nNumCad;
Definir Alfa aTipoOpe;

Definir Funcao Integrar();

aTipoOpe = IntegrarColaboradores.TipoOperacao;
nEmpFiltro = IntegrarColaboradores.NumEmp;
nTipFiltro = IntegrarColaboradores.TipCol;
nCadFiltro = IntegrarColaboradores.NumCad;

Se ((aTipoOpe <> "I") E (aTipoOpe <> "U"))
{
  IntegrarColaboradores.Mensagem = "Operação inválida. Informe I ou U.";
}
Senao
{
  IntegrarColaboradores.Mensagem = "Sem pendências elegíveis.";
  SQL_Criar(C_USU_TUMECFG);
  SQL_UsarAbrangencia(C_USU_TUMECFG, 0);
  SQL_UsarSQLSenior2(C_USU_TUMECFG, 0);
  SQL_DefinirComando(C_USU_TUMECFG,
    "SELECT USU_NUMEMP, USU_URLENV \
       FROM USU_TUMECFG \
      WHERE USU_INTATV = 'S' \
        AND (:nEmpFiltro <= 0 OR USU_NUMEMP = :nEmpFiltro)");
  SQL_DefinirInteiro(C_USU_TUMECFG, "nEmpFiltro", nEmpFiltro);
  SQL_AbrirCursor(C_USU_TUMECFG);
  Enquanto (SQL_EOF(C_USU_TUMECFG) = 0)
  {
    SQL_RetornarInteiro(C_USU_TUMECFG, "USU_NUMEMP", nNumEmp);
    SQL_RetornarAlfa(C_USU_TUMECFG, "USU_URLENV", aUrl);
    aUrl = aUrl + "colaboradores";
    Integrar();
    SQL_Proximo(C_USU_TUMECFG);
  }
  SQL_FecharCursor(C_USU_TUMECFG);
  SQL_Destruir(C_USU_TUMECFG);
  Se (nEnvios > 0)
  {
    IntParaAlfa(nEnvios, aEnvios);
    IntParaAlfa(nFalhas, aFalhas);
    IntegrarColaboradores.Mensagem = "Envios: " + aEnvios +
      ". Falhas: " + aFalhas + ". " + aFalhaLog;
  }
}

Funcao Integrar();
{
  getToken.NumEmp = nNumEmp;
  getToken.ModoExecucao = 1;
  getToken.Executar();
  Se (getToken.mensagemUmentor = "Login efetuado e token gerado com sucesso.")
  {
    aToken = "Bearer " + getToken.tokenUmentor;
    EnviarPendencias();
  }
  Senao
  {
    nFalhas++;
    IntegrarColaboradores.Mensagem = getToken.mensagemUmentor;
  }
}

Funcao EnviarPendencias();
{
  SQL_Criar(C_USU_TINT34FUN);
  SQL_UsarAbrangencia(C_USU_TINT34FUN, 0);
  SQL_UsarSQLSenior2(C_USU_TINT34FUN, 0);
  SQL_DefinirComando(C_USU_TINT34FUN,
    "SELECT USU_TIPCOL, USU_NUMCAD, \
            LPAD(TO_CHAR(USU_NUMCPF), 11, '0') AS USU_NUMCPF \
       FROM USU_TINT34FUN \
      WHERE USU_NUMEMP = :nNumEmp \
        AND USU_TIPOPE = :aTipoOpe \
        AND (USU_SITREG = 'NP' \
             OR (USU_SITREG = 'ER' AND USU_TIPOPE = 'I')) \
        AND (:nTipFiltro <= 0 OR USU_TIPCOL = :nTipFiltro) \
        AND (:nCadFiltro <= 0 OR USU_NUMCAD = :nCadFiltro) \
      ORDER BY USU_ESTCAR, USU_CODCAR, USU_NUMCAD");
  SQL_DefinirInteiro(C_USU_TINT34FUN, "nNumEmp", nNumEmp);
  SQL_DefinirAlfa(C_USU_TINT34FUN, "aTipoOpe", aTipoOpe);
  SQL_DefinirInteiro(C_USU_TINT34FUN, "nTipFiltro", nTipFiltro);
  SQL_DefinirInteiro(C_USU_TINT34FUN, "nCadFiltro", nCadFiltro);
  SQL_AbrirCursor(C_USU_TINT34FUN);
  Enquanto (SQL_EOF(C_USU_TINT34FUN) = 0)
  {
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_TIPCOL", nTipCol);
    SQL_RetornarInteiro(C_USU_TINT34FUN, "USU_NUMCAD", nNumCad);
    SQL_RetornarAlfa(C_USU_TINT34FUN, "USU_NUMCPF", aNumCpf);
    IntParaAlfa(nNumCad, aNumCad);
    MontarJson();
    Se (aDados <> "")
    {
      Enviar();
      TratarRetorno();
      GravarLog();
      GravarRetorno();
      InformarRetorno();
    }
    SQL_Proximo(C_USU_TINT34FUN);
  }
  SQL_FecharCursor(C_USU_TINT34FUN);
  SQL_Destruir(C_USU_TINT34FUN);
}

Funcao MontarJson();
{
  @ Conferir o vínculo no Senior inclusive fora da fila de pendências. @
  aDados = "";
  SQL_Criar(C_R034FUN);
  SQL_UsarAbrangencia(C_R034FUN, 0);
  SQL_UsarSQLSenior2(C_R034FUN, 0);
  SQL_DefinirComando(C_R034FUN,
    "SELECT NVL(USU_CODINT, 0) AS USU_CODINT, JSON_OBJECT( \
      'colaboradores' VALUE JSON_ARRAY(JSON_OBJECT( \
        'nome' VALUE USU_NOMFUN, \
        'cpf' VALUE SUBSTR(:aNumCpf, 1, 3) || '.' || \
                    SUBSTR(:aNumCpf, 4, 3) || '.' || \
                    SUBSTR(:aNumCpf, 7, 3) || '-' || \
                    SUBSTR(:aNumCpf, 10, 2), \
        'descricaoIntegracao' VALUE :aNumCpf, \
        'email' VALUE COALESCE(TRIM(USU_EMACOM), TRIM(USU_EMAPAR), \
                               :aNumCpf || '@jacomarsm.com.br'), \
        'gestor' VALUE CASE WHEN USU_FUNGES = 'true' \
                       THEN 'true' ELSE 'false' END FORMAT JSON, \
        'cpfGestor' VALUE USU_CPFGEST, \
        'matricula' VALUE TO_CHAR(USU_NUMCAD), \
        'cidade' VALUE USU_NOMCID, \
        'uf' VALUE USU_NOMEST, \
        'sexo' VALUE CASE WHEN USU_TIPSEX IN ('M','1') THEN 'Masculino' \
                          WHEN USU_TIPSEX IN ('F','2') THEN 'Feminino' \
                          ELSE 'Não informado' END, \
        'dataAdmissao' VALUE TO_CHAR(USU_DATADM, 'DD/MM/YYYY'), \
        'dataNascimento' VALUE TO_CHAR(USU_DATNAS, 'DD/MM/YYYY'), \
        'desligamento' VALUE CASE WHEN SITAFA IN (3,5,6,7,22,24) \
                             THEN 'true' ELSE 'false' END FORMAT JSON, \
        'cargos' VALUE ( \
          SELECT JSON_ARRAYAGG(JSON_OBJECT( \
            'descricaoIntegracao' VALUE USU_TINT24CAR.USU_ESTCAR || \
                                     '-' || USU_TINT24CAR.USU_CODCAR)) \
            FROM USU_TINT24CAR \
           WHERE USU_TINT24CAR.USU_ESTCAR = USU_TINT34FUN.USU_ESTCAR \
             AND USU_TINT24CAR.USU_CODCAR = USU_TINT34FUN.USU_CODCAR \
        ) FORMAT JSON, \
        'filial' VALUE JSON_OBJECT('id' VALUE USU_UNIFIL), \
        'grupoTreinamentos' VALUE JSON_OBJECT('id' VALUE 3826), \
        'area' VALUE JSON_OBJECT('descricaoIntegracao' VALUE USU_POSTRA) \
        RETURNING CLOB) RETURNING CLOB) RETURNING CLOB) AS DADOS \
       FROM USU_TINT34FUN \
       JOIN R034FUN ON NUMEMP = USU_NUMEMP AND TIPCOL = USU_TIPCOL \
        AND NUMCAD = USU_NUMCAD \
      WHERE USU_NUMEMP = :nNumEmp AND USU_TIPCOL = :nTipCol \
        AND USU_NUMCAD = :nNumCad AND USU_TIPOPE = :aTipoOpe \
        AND USU_NUMCPF = :aNumCpf AND NUMCPF = USU_NUMCPF \
        AND NUMCPF > 0 AND DATADM <= TRUNC(SYSDATE) \
        AND (USU_SITREG = 'NP' \
             OR (USU_SITREG = 'ER' AND USU_TIPOPE = 'I')) \
        AND NOT EXISTS ( \
            SELECT 1 FROM R034FUN FUN \
             WHERE FUN.NUMEMP = R034FUN.NUMEMP \
               AND FUN.NUMCPF = R034FUN.NUMCPF \
               AND FUN.DATADM <= TRUNC(SYSDATE) \
               AND (FUN.DATADM > R034FUN.DATADM \
                    OR (FUN.DATADM = R034FUN.DATADM \
                        AND FUN.SITAFA <> 7 AND R034FUN.SITAFA = 7)))");
  SQL_DefinirAlfa(C_R034FUN, "aNumCpf", aNumCpf);
  SQL_DefinirInteiro(C_R034FUN, "nNumEmp", nNumEmp);
  SQL_DefinirInteiro(C_R034FUN, "nTipCol", nTipCol);
  SQL_DefinirInteiro(C_R034FUN, "nNumCad", nNumCad);
  SQL_DefinirAlfa(C_R034FUN, "aTipoOpe", aTipoOpe);
  SQL_AbrirCursor(C_R034FUN);
  Se (SQL_EOF(C_R034FUN) = 0)
  {
    SQL_RetornarInteiro(C_R034FUN, "USU_CODINT", nCodInt);
    SQL_RetornarAlfa(C_R034FUN, "DADOS", aDados);
  }
  SQL_FecharCursor(C_R034FUN);
  SQL_Destruir(C_R034FUN);
}

Funcao Enviar();
{
  nEnvios++;
  aRetorno = "";
  nHttp = 0;
  HttpObjeto(aHttp);
  HttpDesabilitaErroResposta(aHttp);
  HttpAlteraCabecalhoRequisicao(aHttp, "Accept", "application/json");
  HttpAlteraCabecalhoRequisicao(aHttp, "Content-Type", "application/json");
  HttpAlteraCabecalhoRequisicao(aHttp, "Authorization", aToken);
  HttpAlteraCodifCaracPadrao(aHttp, "UTF-8");
  HttpPut(aHttp, aUrl, aDados, aRetorno);
  HttpLeCodigoResposta(aHttp, nHttp);
  dDatAtu = DatSis;
  nHorAtu = HorSis;
}

Funcao TratarRetorno();
{
  aSitReg = "ER";
  aResultado = "";
  aMotivo = "Falha HTTP no envio para a Umentor. Consulte o log.";
  aColab = "";
  nIdRet = 0;
  nTotal = 0;
  aDataRet = "";
  aCpfRet = "";
  aMatRet = "";
  Se ((nHttp >= 200) E (nHttp < 300))
  {
    aMotivo = "Retorno sem confirmação individual da Umentor.";
    Se (aRetorno <> "")
    {
      hasKeyJSON(aRetorno, "colaboradores", nTem);
      Se (nTem = 1)
      {
        getJSONObj(aRetorno, "colaboradores", aColab);
        aChave = "inseridos";
        LerLista();
        aChave = "atualizados";
        LerLista();
        aChave = "naoInseridos";
        LerLista();
        aChave = "naoAtualizados";
        LerLista();
      }
      Senao
      {
        hasKeyJSON(aRetorno, "mensagem", nTem);
        Se (nTem = 1)
        {
          getJSONString(aRetorno, "mensagem", aMotivo);
        }
      }
    }
    Se (nTotal > 1)
    {
      aMotivo = "A Umentor retornou mais de um resultado para o vínculo.";
    }
    Senao Se ((nTotal = 1) E (nIdRet > 0))
    {
      Se ((nCodInt > 0) E (nIdRet <> nCodInt))
      {
        aMotivo = "ID retornado difere do usuário integrado anteriormente.";
      }
      Senao Se (((aCpfRet <> "") E (aCpfRet <> "null") E
                 (aCpfRet <> aNumCpf)) OU
                ((aMatRet <> "") E (aMatRet <> "null") E
                 (aMatRet <> aNumCad)))
      {
        aMotivo = "CPF ou matrícula divergente no retorno da Umentor.";
      }
      Senao
      {
        aSitReg = "PR";
        aMotivo = "";
      }
    }
  }
}

Funcao LerLista();
{
  hasKeyJSON(aColab, aChave, nTem);
  Se (nTem = 1)
  {
    aLista = "";
    nItens = 0;
    getJSONArrayObj(aColab, aChave, aLista);
    getJSONArrayLength(aLista, nItens);
    nTotal = nTotal + nItens;
    Se ((nItens = 1) E (nTotal = 1))
    {
      aItem = "";
      getItemJSONArrayString(aLista, 0, aItem);
      aResultado = aChave;
      Se ((aChave = "inseridos") OU (aChave = "atualizados"))
      {
        hasKeyJSON(aItem, "id", nTem);
        Se (nTem = 1)
        {
          getJSONInteger(aItem, "id", nIdRet);
        }
        hasKeyJSON(aItem, "descricaoIntegracao", nTem);
        Se (nTem = 1)
        {
          getJSONString(aItem, "descricaoIntegracao", aCpfRet);
        }
        hasKeyJSON(aItem, "matricula", nTem);
        Se (nTem = 1)
        {
          getJSONString(aItem, "matricula", aMatRet);
        }
        hasKeyJSON(aItem, "atualizadoEm", nTem);
        Se (nTem = 1)
        {
          getJSONString(aItem, "atualizadoEm", aDataRet);
        }
      }
      Senao
      {
        hasKeyJSON(aItem, "motivo", nTem);
        Se (nTem = 1)
        {
          getJSONString(aItem, "motivo", aMotivo);
        }
      }
    }
  }
}

Funcao GravarLog();
{
  ConverteMascara(3, dDatAtu, aDatEnv, "dd/mm/yyyy");
  ExecSQLEx("INSERT INTO USU_TLOGAPIUME \
    (USU_NUMEMP, USU_SEQLOG, USU_DATENV, USU_HORENV, USU_STAENV, \
     USU_REQENV, USU_REQOUT, USU_REQAPI, USU_ENDPOINT, USU_NUMCAD) \
    SELECT :nNumEmp, NVL(MAX(USU_SEQLOG), 0) + 1, \
           TO_DATE(:aDatEnv, 'DD/MM/YYYY'), \
           :nHorAtu, :nHttp, :aDados, :aRetorno, :aUrl, :aUrl, :nNumCad \
      FROM USU_TLOGAPIUME WHERE USU_NUMEMP = :nNumEmp", nErro, aErro);
  Se (nErro <> 0)
  {
    nFalhas++;
    aFalhaLog = "Erro ao gravar log: " + aErro;
  }
}

Funcao GravarRetorno();
{
  @ Em erro preservar o código confirmado antes desta tentativa. @
  ExecSQLEx("UPDATE USU_TINT34FUN \
    SET USU_SITREG = :aSitReg, USU_DATALT = :dDatAtu, \
        USU_HORALT = :nHorAtu, \
        USU_CODINT = CASE WHEN :aSitReg = 'PR' THEN :nIdRet \
                          ELSE USU_CODINT END, \
        USU_REQENV = :aDados, USU_OBSREG = :aMotivo \
    WHERE USU_NUMEMP = :nNumEmp AND USU_TIPCOL = :nTipCol \
      AND USU_NUMCAD = :nNumCad AND USU_TIPOPE = :aTipoOpe \
      AND USU_NUMCPF = :aNumCpf \
      AND USU_SITREG IN ('NP','ER')", nErro, aErro);
  Se (nErro <> 0)
  {
    aSitReg = "ER";
    aMotivo = aErro;
  }
}

Funcao InformarRetorno();
{
  Se (aSitReg = "PR")
  {
    Se (aResultado = "inseridos")
    {
      IntegrarColaboradores.Inseridos.CriarLinha();
      IntegrarColaboradores.Inseridos.idIntegracao = nIdRet;
      IntegrarColaboradores.Inseridos.Matricula = aNumCad;
      IntegrarColaboradores.Inseridos.atualizadoEm = aDataRet;
    }
    Senao
    {
      IntegrarColaboradores.Atualizados.CriarLinha();
      IntegrarColaboradores.Atualizados.idIntegracao = nIdRet;
      IntegrarColaboradores.Atualizados.Matricula = aNumCad;
      IntegrarColaboradores.Atualizados.atualizadoEm = aDataRet;
    }
  }
  Senao
  {
    nFalhas++;
    Se ((aResultado = "naoInseridos") OU
        ((aResultado <> "naoAtualizados") E (aTipoOpe = "I")))
    {
      IntegrarColaboradores.NaoInseridos.CriarLinha();
      IntegrarColaboradores.NaoInseridos.motivoErro = aMotivo;
      IntegrarColaboradores.NaoInseridos.descricaoIntegracao = aNumCpf;
    }
    Senao
    {
      IntegrarColaboradores.NaoAtualizados.CriarLinha();
      IntegrarColaboradores.NaoAtualizados.motivoErro = aMotivo;
      IntegrarColaboradores.NaoAtualizados.descricaoIntegracao = aNumCpf;
    }
  }
}
