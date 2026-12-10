/*
  Chamado: 3532
  Alteracao: 10/12/2026
  Contexto: webservice CotarFrete, cotacao Lincros por orcamento.
  Transportadora do cliente/orcamento opcional; a Lincros recebe filtro vazio.
  Modalidade: interno.com.senior.cwb.orcamento.BuscaModalidadeFrete.
  Persistencia: USU_TCOTFRE2 pela chave empresa/filial/orcamento/transportadora.
  Retorno: aceitar leitura positiva mesmo com indicador N observado na instalacao.
  Pendente de compilacao e homologacao no Senior.
*/
Definir Funcao completarCotacao();
Definir Funcao concluirEnvio();
Definir Alfa CCAB;
Definir Funcao buscarCabOrc();
Definir Funcao buscarItens();
Definir Alfa CTRA;
Definir Alfa CEXIST;
Definir Alfa CCOT;
Definir Alfa aNomCad;
Definir Alfa aCifTra;
Definir Numero nExiste;
Definir Funcao lerTra();
Definir Funcao buscarCotacao();
Definir Numero nStatus;
Definir Alfa aMsg;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nCodCli;
Definir Alfa aCodPro;
Definir Alfa aNomTra;
Definir Alfa aSomFre;
Definir Alfa aCifFob;
Definir Alfa aDias;
Definir Alfa CITENS;
Definir Alfa aDatAux;
Definir Alfa aDocFil;
Definir Alfa aCepOri;
Definir Alfa aCepDes;
Definir Alfa aModFre;
Definir Data dPreEnt;
Definir Alfa aErro;
Definir Alfa aCubagem;
Definir Alfa aModal;
Definir Alfa aEnter;
Definir Numero nCepFil;
Definir Numero nCepEnt;
Definir Data dDatPrv;
Definir Alfa aDocTra;
Definir Alfa aDocCli;
Definir Alfa aPro;
Definir Alfa aDesc;
Definir Numero nQtd;
Definir Numero nPeso;
Definir Numero nVlrIte;
Definir Alfa aCidade;
Definir Numero nVol;
Definir Alfa aCifCli;
Definir Alfa aHTTP;
Definir Alfa aCnpj;
Definir Alfa aAchou;
Definir Alfa aObteve;
Definir Alfa aToken;
Definir Alfa aResposta;
Definir Alfa aUrl;
Definir Alfa aEnvio;
Definir Alfa aStatus;
Definir Numero nLista;
Definir Alfa aProdutos;
Definir Alfa aQtdPed;
Definir Alfa aPeso;
Definir Alfa aValor;
Definir Alfa aPesoCubado;
Definir Alfa aQtdEmb;
Definir Alfa aAchouIcms;
Definir Alfa aMovimentos;
Definir Alfa aCodigo;
Definir interno.com.senior.cwb.orcamento.BuscaModalidadeFrete wsGetModalidade;
Definir Funcao cotarOrc();
Definir Funcao cotarAvulso();
Definir Funcao enviarCotacao();
Definir Funcao montarCabecalho();
Definir Funcao montarProduto();
Definir Funcao buscarIcms();
Definir Funcao limparCotacao();
Definir Funcao gravarCotacao();
Definir Numero nBarra;
Definir Numero nTrans;
Definir Numero nErro;
Definir Numero nQtdIte;
Definir Numero nCodTra;
Definir Numero nAvulsa;
Definir Numero nContador;
Definir Numero nVlrTot;
Definir Numero nPesCub;
Definir Numero nVolumes;
Definir Numero nCodRed;
Definir Numero nRetorno;
Definir Numero nInd;
Definir Numero nValor;
Definir Numero nDiasEntrega;
Definir Numero nDiaEnt;
Definir Numero nVlrEnt;
Definir Numero nVlrIcm;
Definir Numero nVlrPis;
Definir Numero nVlrCof;
Definir Numero nListaIcm;
Definir Data dData;
Definir Funcao validarEnvio();
Definir Funcao escaparJson();
Definir Alfa aTexto;
Definir Alfa aChar;
Definir Alfa aCodDer;
Definir Alfa CPROD;
Definir Alfa CAVULSO;
Definir Alfa C_Token;
Definir Numero nQtdCotadas;
Definir Numero nTamData;
Definir Funcao lerPrevisao();
/* Objeto da porta de cotacao: CotarFrete.
  Configurar os campos conforme o contrato registrado no AGENTS.md.
  Token e URL sao fornecidos pela configuracao segura do chamador.
  Modalidade calculada por orcamento.BuscaModalidadeFrete. */
nCodEmp = CotarFrete.CodEmp;
nCodFil = CotarFrete.CodFil;
nNumOrc = CotarFrete.NumOrc;
aCodPro = CotarFrete.CodPro;
LimpaEspacos(aCodDer);
Se (aCodDer = "")
{
  aCodDer = " ";
}
nCodCli = CotarFrete.CodCli;
nQtdIte = CotarFrete.QtdIte;
  SQL_Criar(C_Token);
  SQL_UsarAbrangencia(C_Token,0);
  SQL_UsarSQLSenior2(C_Token,0);
  SQL_DefinirComando(C_Token,"SELECT USU_TOKEN, USU_LINK \
  FROM USU_TCONFFRE WHERE USU_CODEMP =:nCodEmp");
  SQL_DefinirInteiro(C_Token,"nCodEmp",nCodEmp);
  SQL_AbrirCursor   (C_Token);
  Se (SQL_EOF(C_Token)=0)
  {
    SQL_RetornarAlfa (C_Token,"USU_TOKEN",aToken);
    SQL_RetornarAlfa (C_Token,"USU_LINK",aUrl);
  }
  SQL_FecharCursor(C_Token);
  SQL_Destruir(C_Token);
  
LimpaEspacos(aUrl);
LimpaEspacos(aCodPro);
CaracterParaAlfa(13, aEnter);
nStatus = 1;
aMsg = "Cotacao processada com sucesso.";
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc < 0))
{
  nStatus = 0;
  aMsg = "Informe empresa, filial e um numero de orcamento valido.";
}
Se ((aToken = "") ou (aUrl = ""))
{
  nStatus = 0;
  aMsg = "Configure o token e a URL da Lincros na tela de configuração.";
}
Se ((nStatus = 1) e (nNumOrc = 0))
{
  nAvulsa = 1;
  Se (nQtdIte = 0)
  {
    nQtdIte = 1;
  }
  Se ((nCodCli <= 0) ou (aCodPro = "") ou (nQtdIte <= 0))
  {
    nStatus = 0;
    aMsg = "Na cotacao avulsa informe cliente, produto e quantidade positiva.";
  }
  Senao
  {
    cotarAvulso();
  }
}
Senao
{
  Se (nStatus = 1)
  {
    IniciaBarraProgresso(3);
    nBarra = 1;
    AtualizaBarraProgresso("Cotação de Frete", "Montando Requisição para Cotação", "SIM", 3);
    cotarOrc();
  }
}
Se ((nStatus = 1) e (aProdutos = ""))
{
  nStatus = 0;
  aMsg = "Orcamento sem itens elegiveis, cadastro ausente ou transacao 9010D. Nenhuma cotacao foi substituida.";
}
Se ((nStatus = 1) e (nAvulsa = 0) e (nQtdCotadas = 0))
{
  nStatus = 0;
  aMsg = "Nenhuma transportadora retornada possui cotacao gravavel no ERP. Cotacoes anteriores preservadas.";
}
Se ((nStatus = 1) e (nAvulsa = 0))
{
  completarCotacao();
}
Se (nTrans = 1)
{
  Se (nStatus = 1)
  {
    FinalizarTransacao();
  }
  Senao
  {
    DesfazerTransacao();
  }
}
/* Fechar tambem nas falhas tratadas, depois de confirmar ou desfazer a transacao. */
Se (nBarra = 1)
{
  FinalizaBarraProgresso();
}
CotarFrete.statusProcesso = nStatus;
CotarFrete.mensagemProcesso = aMsg;
/*
CotarFrete.codigoHttp = nRetorno;
CotarFrete.requisicaoJson = aEnvio;
CotarFrete.respostaJson = aResposta;
*/
/* Em statusProcesso = 0 o chamador deve descartar todas as linhas de Retorno. */

Funcao cotarAvulso();
{
  SQL_Criar(CAVULSO);
  SQL_UsarAbrangencia(CAVULSO,0);
  SQL_UsarSQLSenior2(CAVULSO,0);
  SQL_DefinirComando(CAVULSO,"SELECT E070FIL.DOCIDE AS aDocFil,     \
    E070FIL.CEPFIL AS nCepFil,     \
    CASE WHEN E085ENT.SEQENT > 0   THEN E085ENT.CIDENT \
    WHEN E085CLI.CIDENT > ' ' THEN E085CLI.CIDENT \
    ELSE E085CLI.CIDCLI              \
    END  AS aCidade,               \
    CASE WHEN E085ENT.SEQENT > 0 THEN E085ENT.CEPENT \
    WHEN E085CLI.CEPENT > 0 THEN E085CLI.CEPENT \
    ELSE E085CLI.CEPCLI              \
    END AS nCepEnt,                \
    E085CLI.DOCIDE AS aDocCli,     \
    COALESCE(E073TRA.DOCIDETRA, ' ') AS aDocTra,  \
    COALESCE(E073TRA.CIFFOB, ' ') AS aCifCli      \
    FROM E085CLI                               \
    INNER JOIN E070FIL                         \
    ON E070FIL.CODEMP = :nCodEmp            \
    AND E070FIL.CODFIL = :nCodFil            \
    LEFT JOIN E085HCL                          \
    ON E085CLI.CODCLI = E085HCL.CODCLI      \
    AND E085HCL.CODEMP = :nCodEmp            \
    AND E085HCL.CODFIL = :nCodFil            \
    LEFT  JOIN E085ENT                         \
    ON E085ENT.CODCLI = E085CLI.CODCLI      \
    AND E085ENT.SEQENT = E085HCL.SEQENT      \
    LEFT  JOIN E073TRA                         \
    ON E073TRA.CODTRA = E085HCL.CODTRA      \
    WHERE E085CLI.CODCLI=:nCodCli ");
  SQL_DefinirInteiro(CAVULSO,"nCodEmp",nCodEmp);
  SQL_DefinirInteiro(CAVULSO,"nCodFil",nCodFil);
  SQL_DefinirInteiro(CAVULSO,"nCodCli",nCodCli);
  SQL_AbrirCursor   (CAVULSO);
  Se (SQL_EOF(CAVULSO)=0)
  {
    nContador++;
    SQL_RetornarAlfa (CAVULSO,"aDocFil",aDocFil);
    SQL_RetornarInteiro  (CAVULSO,"nCepFil",nCepFil);
    SQL_RetornarAlfa     (CAVULSO,"aCidade",aCidade);
    SQL_RetornarInteiro  (CAVULSO,"nCepEnt",nCepEnt);
    SQL_RetornarAlfa(CAVULSO,"aDocCli",aDocCli);
    SQL_RetornarAlfa(CAVULSO,"aDocTra",aDocTra);
    SQL_RetornarAlfa     (CAVULSO,"aCifCli",aCifCli);
  }
  SQL_FecharCursor(CAVULSO);
  SQL_Destruir(CAVULSO);
  SQL_Criar(CPROD);
  SQL_UsarAbrangencia(CPROD,0);
  SQL_UsarSQLSenior2(CPROD,0);
  SQL_DefinirComando(CPROD,"SELECT E075PRO.CODPRO AS aPro,     \
    E075PRO.DESPRO AS aDesc,     \
    E075DER.PESBRU AS nPeso,     \
    E075DER.VOLDER  AS nVol     \
    FROM E075PRO                               \
    INNER JOIN E075DER                         \
    ON E075DER.CODEMP = E075PRO.CODEMP      \
    AND E075DER.CODPRO = E075PRO.CODPRO      \
    WHERE E075PRO.CODEMP = :nCodEmp \
    AND E075PRO.CODPRO = :aCodPro \
    AND E075DER.CODDER = :aCodDer ");
  SQL_DefinirInteiro(CPROD,"nCodEmp",nCodEmp);
  SQL_DefinirAlfa   (CPROD,"aCodPro",aCodPro);
  SQL_DefinirAlfa(CPROD, "aCodDer", aCodDer);
  SQL_AbrirCursor   (CPROD);
  Se (SQL_EOF(CPROD)=0)
  {
    nContador++;
    SQL_RetornarAlfa     (CPROD,"aPro",aPro);
    SQL_RetornarAlfa     (CPROD,"aDesc",aDesc);
    SQL_RetornarFlutuante(CPROD,"nPeso",nPeso);
    SQL_RetornarFlutuante(CPROD,"nVol",nVol);
    dDatPrv = DatSis;
    nQtd = nQtdIte;
    nPeso = nPeso * nQtd;
    nVlrIte = 1.0;
    montarProduto();
    nVlrTot = nVlrIte;
  }
  SQL_FecharCursor(CPROD);
  SQL_Destruir(CPROD);
  Se ((nContador = 2) e (aProdutos <> ""))
  {
    concluirEnvio();
  }
  Senao
  {
    nStatus = 0;
    aMsg = "Cliente, filial, produto ou derivacao nao encontrado para cotacao avulsa.";
  }
}

Funcao cotarOrc();
{
  buscarCabOrc();
  Se (nStatus = 1)
  {
    buscarItens();
    Se ((nContador > 0) e (aProdutos <> ""))
    {
      concluirEnvio();
    }
  }
}

Funcao buscarCabOrc();
{
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT FIL.DOCIDE AS aDocFil, FIL.CEPFIL AS nCepFil, CLI.DOCIDE AS aDocCli, \
    OCT.USU_DATPRV AS dDatPrv, COALESCE(TRA.DOCIDETRA, ' ') AS aDocTra, COALESCE(TRA.CIFFOB, ' ') AS aCifCli, \
    COALESCE(RED.CODTRA, 0) AS nCodRed, \
    CASE WHEN RED.CODTRA > 0 THEN RED.CIDTRA \
    WHEN OCT.USU_SEQENT > 0 THEN ENT.CIDENT \
    WHEN CLI.CEPENT > 0 THEN CLI.CIDENT ELSE CLI.CIDCLI END AS aCidade, \
    CASE WHEN RED.CODTRA > 0 THEN RED.CEPTRA \
    WHEN OCT.USU_SEQENT > 0 THEN ENT.CEPENT \
    WHEN CLI.CEPENT > 0 THEN CLI.CEPENT ELSE CLI.CEPCLI END AS nCepEnt \
    FROM USU_T119OCT OCT \
    INNER JOIN E070FIL FIL ON FIL.CODEMP = OCT.USU_CODEMP AND FIL.CODFIL = OCT.USU_CODFIL \
    INNER JOIN E085CLI CLI ON CLI.CODCLI = OCT.USU_CODCLI \
    INNER JOIN E085HCL HCL ON HCL.CODEMP = OCT.USU_CODEMP \
    AND HCL.CODFIL = OCT.USU_CODFIL AND HCL.CODCLI = OCT.USU_CODCLI \
    LEFT JOIN E085ENT ENT ON ENT.CODCLI = OCT.USU_CODCLI AND ENT.SEQENT = OCT.USU_SEQENT \
    LEFT JOIN E073TRA TRA ON TRA.CODTRA = HCL.CODTRA \
    LEFT JOIN E073TRA RED ON RED.CODTRA = HCL.CODRED \
    WHERE OCT.USU_CODEMP = :nCodEmp AND OCT.USU_CODFIL = :nCodFil \
    AND OCT.USU_NUMORC = :nNumOrc AND OCT.USU_TNSPRO <> '9010D'");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  Se (SQL_EOF(CCAB) = 0)
  {
    SQL_RetornarAlfa(CCAB, "aDocFil", aDocFil);
    SQL_RetornarAlfa(CCAB, "aDocCli", aDocCli);
    SQL_RetornarAlfa(CCAB, "aDocTra", aDocTra);
    SQL_RetornarAlfa(CCAB, "aCifCli", aCifCli);
    SQL_RetornarAlfa(CCAB, "aCidade", aCidade);
    SQL_RetornarInteiro(CCAB, "nCepFil", nCepFil);
    SQL_RetornarInteiro(CCAB, "nCepEnt", nCepEnt);
    SQL_RetornarInteiro(CCAB, "nCodRed", nCodRed);
    SQL_RetornarData(CCAB, "dDatPrv", dDatPrv);
  }
  Senao
  {
    nStatus = 0;
    aMsg = "Orcamento ou cadastro ausente, ou transacao 9010D sem cotacao.";
  }
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
}

Funcao buscarItens();
{
  SQL_Criar(CITENS);
  SQL_UsarAbrangencia(CITENS, 0);
  SQL_UsarSQLSenior2(CITENS, 0);
  SQL_DefinirComando(CITENS, "SELECT ITE.USU_CODPRO AS aPro, ITE.USU_CPLIPC AS aDesc, ITE.USU_QTDORC AS nQtd, \
    ITE.USU_QTDORC * DER.PESBRU AS nPeso, \
    ITE.USU_QTDORC * ITE.USU_PREUNI AS nVlrIte, DER.VOLDER AS nVol \
    FROM USU_T119OCI ITE \
    LEFT JOIN E075DER DER ON DER.CODEMP = ITE.USU_CODEMP \
    AND DER.CODPRO = ITE.USU_CODPRO AND DER.CODDER = ITE.USU_CODDER \
    WHERE ITE.USU_CODEMP = :nCodEmp AND ITE.USU_CODFIL = :nCodFil \
    AND ITE.USU_NUMORC = :nNumOrc AND ITE.USU_QTDORC > 0 \
    ORDER BY ITE.USU_CODPRO, ITE.USU_SEQIPD");
  SQL_DefinirInteiro(CITENS, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CITENS, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CITENS, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CITENS);
  Enquanto (SQL_EOF(CITENS) = 0)
  {
    SQL_RetornarAlfa(CITENS, "aPro", aPro);
    SQL_RetornarAlfa(CITENS, "aDesc", aDesc);
    SQL_RetornarFlutuante(CITENS, "nQtd", nQtd);
    SQL_RetornarFlutuante(CITENS, "nPeso", nPeso);
    SQL_RetornarFlutuante(CITENS, "nVlrIte", nVlrIte);
    SQL_RetornarFlutuante(CITENS, "nVol", nVol);
    montarProduto();
    nVlrTot = nVlrTot + nVlrIte;
    nContador++;
    SQL_Proximo(CITENS);
  }
  SQL_FecharCursor(CITENS);
  SQL_Destruir(CITENS);
}

Funcao montarCabecalho();
{
  /*0: Por conta do remetente    1: Por conta do destinatário    2: Por conta de terceiros    3: Por conta do remetente com transporte próprio
    4: Por conta do destinatário com transporte próprio          9: A emissão da nota não envolveu frete */
  aModFre = "1";
  wsGetModalidade.CodEmp = nCodEmp;
  wsGetModalidade.CodFil = nCodFil;
  wsGetModalidade.NumOrc = nNumOrc;
  wsGetModalidade.CidEnt = aCidade;
  wsGetModalidade.VlrFin = nVlrTot;
  wsGetModalidade.ModoExecucao = 1;
  wsGetModalidade.Executar();
  Se (wsGetModalidade.statusProcesso = 1)
  {
    aModFre = wsGetModalidade.SomFre;
  }
  Senao
  {
    nStatus = 0;
    aModFre = "";
    aMsg = wsGetModalidade.mensagemProcesso;
    LimpaEspacos(aMsg);
    Se (aMsg = "")
    {
      aMsg = "Falha ao consultar BuscaModalidadeFrete.";
    }
  }
  Se ((nStatus = 1) e (nCodRed = 2))
  {
    aModFre = "1";
  }
  Se (dDatPrv = 0)
  {
    dDatPrv = DatSis;
  }
  Convertemascara(3,dDatPrv,aDatAux,"DD/MM/YYYY");
  IntParaAlfa(nCepFil,aCepOri);
  IntParaAlfa(nCepEnt,aCepDes);
  aEnvio = "  \"cnpjUnidade\": \""+aDocFil+"\",       \
    \"remetente\": \""+aDocFil+"\",         \
    \"destinatario\": \""+aDocCli+"\",\
    \"variosProdutos\": true,                \
    \"substituicaoTributaria\": \"N\",       \
    \"abono\": 0,                            \
    \"percentualValorCliente\": 0,           \
    \"cepOrigem\": "+aCepOri+",           \
    \"cepDestino\": "+aCepDes+",          \
    \"data\": \""+aDatAux+"\",               \
    \"modalidadeFrete\": "+aModFre+",    \
    \"tipoOperacao\": 1,                     \
    \"transportadora\": \"\", \
    \"simularComRedespacho\": false,         \
    \"retornarMenorValor\": false,            \
    \"retornarMenorPrazo\": false ";
}

Funcao montarProduto();
{
  Se ((nQtd <= 0) ou (nPeso <= 0) ou (nVol < 0) ou (nVlrIte <= 0))
  {
    nStatus = 0;
    aMsg = "Verifique quantidade, valor, peso e cubagem do produto " + aPro + ".";
  }
  ConverteMascara(1,nQtd,aQtdPed,"ZZZZZZZZZZZZZ9,9999");
  SubstAlfa(",",".",aQtdPed);
  LimpaEspacos(aQtdPed);
  ConverteMascara(1,nPeso,aPeso,"ZZZZZZZZZZZZZ9,9999");
  SubstAlfa(",",".",aPeso);
  LimpaEspacos(aPeso);
  ArredondarValor(nVol,4);
  ConverteMascara(1,nVol,aCubagem,"ZZZZZZZZZZZZZ9,9999");
  SubstAlfa(",",".",aCubagem);
  LimpaEspacos(aCubagem);
  ConverteMascara(1,nVlrIte,aValor,"ZZZZZZZZZZZZZ9,9999");
  SubstAlfa(",",".",aValor);
  LimpaEspacos(aValor);
  ConverteMascara(1,nPesCub,aPesoCubado,"ZZZZZZZZZZZZZ9,9999");
  SubstAlfa(",",".",aPesoCubado);
  LimpaEspacos(aPesoCubado);
  ConverteMascara(1,nVolumes,aQtdEmb,"ZZZZZZZZZZZZZ9");
  SubstAlfa(",",".",aQtdEmb);
  LimpaEspacos(aQtdEmb);
  aTexto = aPro;
  escaparJson();
  aPro = aTexto;
  aTexto = aDesc;
  escaparJson();
  aDesc = aTexto;
  Se (aProdutos<>"")
  {
    aProdutos = aProdutos + ", ";
  }
  aProdutos = aProdutos +
    "{ \"produto\": \""+aPro+"\",   \
    \"descricao\": \""+aDesc+"\", \
    \"quantidade\": "+aQtdPed+",                \
    \"peso\": "+ aPeso + ",                     \
    \"cubagem\": "+aCubagem+",                  \
    \"pesoCubado\": "+aPesoCubado+",            \
    \"valor\": " + aValor + ",                  \
    \"volumes\": "+aQtdEmb+"                    \
    }";
}

Funcao enviarCotacao();
{
  Se (nBarra = 1)
  {
    AtualizaBarraProgresso("Cotação de Frete", "Comunicando com API da Lincros", "SIM", 2);
  }
  HttpObjeto(aHTTP);
  HttpDesabilitaErroResposta(aHTTP);
  HttpAlteraCabecalhoRequisicao(aHTTP,"Content-Type","application/json");
  HttpAlteraCabecalhoRequisicao(aHTTP,"Authorization",aToken);
  HttpPost(aHTTP, aUrl, aEnvio, aResposta);
  HttpLeCodigoResposta(aHTTP, nRetorno);
  Se (nBarra = 1)
  {
    AtualizaBarraProgresso("Cotação de Frete", "Processando retorno API Lincros", "SIM", 2);
  }
  Se (nRetorno<>200)
  {
    nStatus=0;
    IntparaAlfa(nRetorno,aStatus);
    aMsg = "[LINCROS] Houve um erro na requisição para cotação do frete. Erro código " + aStatus+aEnter+aEnter+aResposta;
  }
  Senao
  {
    ValorElementoJson(aResposta, "", "status", aStatus);
    Se (aStatus <> "CALCULADO")
    {
      nStatus = 0;
      ValorElementoJson(aResposta, "","mensagem", aMsg);
      aMsg = "[LINCROS] Houve um erro na cotação do Frete. Detalhes: "+aStatus+": "+aMsg+aEnter+aEnter+aResposta;
    }
    Senao
    {
      ListaRegraCriarLista(nLista);
      ListaRegraCarregarJSon(nLista,aResposta,"transportadoras","prazoCliente;previsaoEntrega;valor;nome;cnpj;diasEntrega;movimentos;modal");
      ListaRegraPrimeiro(nLista,aAchou);
      Se (aAchou <> "S")
      {
        nStatus = 0;
        aMsg = "A Lincros nao retornou transportadoras. Cotacoes anteriores preservadas.";
      }
      Se ((nStatus = 1) e (nAvulsa = 0))
      {
        limparCotacao();
      }
      Se ((nAvulsa=0) e (nStatus=1))
      {
        Se ((aCifCli = "F") e (aDocTra <> "") e (aDocTra <> " "))
        {
          SQL_Criar(CTRA);
          SQL_UsarAbrangencia(CTRA, 1);
          SQL_UsarSQLSenior2(CTRA, 1);
          SQL_DefinirComando(CTRA, "SELECT CODTRA AS nCodTra, NOMTRA AS aNomCad, CIFFOB AS aCifTra              \
            FROM E073TRA                           \
            WHERE DOCIDETRA = :aDocTra  \
            AND SITTRA = 'A'");
          SQL_DefinirAlfa(CTRA, "aDocTra", aDocTra);
          SQL_AbrirCursor(CTRA);
          Se (SQL_EOF(CTRA) = 0)
          {
            lerTra();
            CotarFrete.Retorno.CriarLinha();
            CotarFrete.Retorno.codTra = nCodTra;
            CotarFrete.Retorno.desTra = aNomCad;
            CotarFrete.Retorno.diasEntrega = 0;
            ConverteMascara(3,DatSis,aDias,"DD/MM/YYYY");
            CotarFrete.Retorno.prevEntrega = aDias;
            CotarFrete.Retorno.valorEntrega = 0.00;
            CotarFrete.Retorno.CifFob = aCifTra;
            CotarFrete.Retorno.SomFre = "N";
            aNomTra = aNomCad;
            nDiaEnt = 0;
            nVlrEnt = 0;
            dPreEnt = DatSis;
            aCifFob = aCifTra;
            aSomFre = "N";
            Se (nCodTra = 2)
            {
              aSomFre = "S";
            }
            CotarFrete.Retorno.SomFre = aSomFre;
            buscarCotacao();
            Se (nExiste = 0)
            {
              gravarCotacao();
            }
            SQL_Proximo(CTRA);
          }
          SQL_FecharCursor(CTRA);
          SQL_Destruir(CTRA);
        }
      }
      nInd=0;
      Enquanto ((aAchou="S") e (nStatus=1))
      {
        aModal = "";
        aDias = "";
        aCnpj = "";
        aNomTra = "";
        ListaRegraObterValorAlfa(nLista,"nome",aNomTra,aObteve);
        ListaRegraObterValorAlfa(nLista,"cnpj",aCnpj,aObteve);
        /* Nesta instalacao, a leitura pode preencher valor positivo e retornar N. */
        /* -1 distingue valor nao preenchido; zero exige confirmacao S. */
        nValor = -1;
        nDiasEntrega = -1;
        aObteve = "";
        ListaRegraObterValorNumero(nLista,"valor",nValor,aObteve);
        LimpaEspacos(aObteve);
        ConverteParaMaiusculo(aObteve);
        Se ((nValor < 0) ou ((nValor = 0) e (aObteve <> "S")))
        {
          nStatus = 0;
          ConverteMascara(1,nValor,aValor,"ZZZZZZZZZZZZZ9,9999");
          LimpaEspacos(aValor);
          aMsg = "Falha na leitura do frete da transportadora " + aNomTra +
            " (CNPJ " + aCnpj + "). Valor lido: " + aValor +
            "; indicador aObteve: [" + aObteve + "]. Cotacao nao confirmada.";
          Pare;
        }
        aObteve = "";
        ListaRegraObterValorNumero(nLista,"diasEntrega",nDiasEntrega,aObteve);
        LimpaEspacos(aObteve);
        ConverteParaMaiusculo(aObteve);
        Se ((nDiasEntrega < 0) ou ((nDiasEntrega = 0) e (aObteve <> "S")))
        {
          nStatus = 0;
          IntParaAlfa(nDiasEntrega,aDias);
          aMsg = "Falha na leitura do prazo da transportadora " + aNomTra +
            ". Dias lidos: " + aDias + "; indicador aObteve: [" + aObteve + "].";
          Pare;
        }
        ListaRegraObterValorAlfa(nLista,"previsaoEntrega",aDias,aObteve);
        Se (aCnpj="34028316689012")
        {
          ListaRegraObterValorAlfa(nLista,"modal",aModal,aObteve);
          Se (aModal="PAC")
          {
            aCnpj="34028316002076";
          }
        }
        SQL_Criar(CTRA);
        SQL_UsarAbrangencia(CTRA, 0);
        SQL_UsarSQLSenior2(CTRA, 0);
        SQL_DefinirComando(CTRA, "SELECT CODTRA AS nCodTra, NOMTRA AS aNomCad, CIFFOB AS aCifTra \
          FROM E073TRA              \
          WHERE DOCIDETRA = :aCnpj   \
          AND SITTRA = 'A'");
        SQL_DefinirAlfa(CTRA, "aCnpj", aCnpj);
        SQL_AbrirCursor(CTRA);
        nCodTra = 0;
        Se (SQL_EOF(CTRA) = 0)
        {
          lerTra();
          Se ((aModal="PAC") ou (aModal="SEDEX"))
          {
            aNomTra = aNomCad;
          }
        }
        SQL_FecharCursor(CTRA);
        SQL_Destruir(CTRA);
        Se (nCodTra = 0)
        {
          aNomTra = "[Não Cad. no ERP] - " + aNomTra;
        }
        Se ((aModFre = "0") e (nCodTra <> 1) e (nCodTra <> 2) e (nCodTra <> 386))
        {
          nVlrIcm = 0;
          buscarIcms();
          nValor = nValor - nVlrIcm;
          nVlrPis= nValor * 0.0165;
          nVlrCof= nValor * 0.0760;
          nValor = nValor - nVlrPis - nVlrCof;
        }
        Se (nValor < 0)
        {
          nStatus = 0;
          aMsg = "O calculo liquido do frete retornou valor negativo. Confira os movimentos da Lincros.";
          Pare;
        }
        Se (aModFre = "0")
        {
          aSomFre = "N";
        }
        Senao
        {
          aSomFre = "S";
        }
        nDiaEnt = nDiasEntrega;
        nVlrEnt = nValor;
        lerPrevisao();
        Se (nStatus = 0)
        {
          Pare;
        }
        aCifFob = "C";
        Se (nCodTra = 2)
        {
          aSomFre = "S";
        }
        /* Publicar a linha somente depois de validar valor, prazo e data. */
        CotarFrete.Retorno.CriarLinha();
        CotarFrete.Retorno.codTra = nCodTra;
        CotarFrete.Retorno.desTra = aNomTra;
        CotarFrete.Retorno.diasEntrega = nDiasEntrega;
        CotarFrete.Retorno.prevEntrega = aDias;
        CotarFrete.Retorno.valorEntrega = nValor;
        CotarFrete.Retorno.CifFob = "C";
        CotarFrete.Retorno.SOMFRE = aSomFre;
        Se ((nAvulsa = 0) e (nCodTra > 0) e (nStatus = 1))
        {
          buscarCotacao();
          Se (nExiste = 0)
          {
            gravarCotacao();
          }
        }
        nInd++;
        ListaRegraProximo(nLista,aAchou);
      }
      ListaRegraLiberarLista();
    }
  }
}

Funcao buscarIcms();
{
  ListaRegraObterValorAlfa(nLista,"movimentos",aMovimentos,aObteve);
  ListaRegraLiberarLista();
  ListaRegraCriarLista(nListaIcm);
  aMovimentos = "{\"movimentos\":"+aMovimentos+"}";
  ListaRegraCarregarJSon(nListaIcm,aMovimentos,"movimentos","codigo;valor");
  ListaRegraPrimeiro(nListaIcm,aAchouIcms);
  Enquanto (aAchouIcms="S")
  {
    ListaRegraObterValorAlfa(nListaIcm,"codigo",aCodigo,aObteve);
    Se (aCodigo="icms")
    {
      ListaRegraObterValorNumero(nListaIcm,"valor",nVlrIcm,aObteve);
      Pare;
    }
    ListaRegraProximo(nListaIcm,aAchouIcms);
  }
  ListaRegraLiberarLista();
  ListaRegraCriarLista(nLista);
  ListaRegraCarregarJSon(nLista,aResposta,"transportadoras","prazoCliente;previsaoEntrega;valor;nome;cnpj;diasEntrega;movimentos;modal");
  ListaRegraIrPara(nLista, nInd, aObteve);
}

Funcao validarEnvio();
{
  LimpaEspacos(aDocFil);
  LimpaEspacos(aDocCli);
  LimpaEspacos(aCidade);
  LimpaEspacos(aModFre);
  Se ((aDocFil = "") ou (aDocCli = "") ou
    (nCepFil <= 0) ou (nCepEnt <= 0) ou
    (aCidade = "") ou (aProdutos = ""))
  {
    nStatus = 0;
    aMsg = "Confira documento da filial/cliente, CEP, cidade de destino e itens da cotacao.";
  }
  Se ((nStatus = 1) e (aModFre <> "0") e (aModFre <> "1"))
  {
    nStatus = 0;
    aMsg = "BuscaModalidadeFrete nao retornou modalidade valida (0 ou 1).";
  }
}

Funcao escaparJson();
{
  SubstAlfa("\\", "\\\\", aTexto);
  SubstAlfa("\"", "\\\"", aTexto);
  CaracterParaAlfa(13, aChar);
  SubstAlfa(aChar, "\\r", aTexto);
  CaracterParaAlfa(10, aChar);
  SubstAlfa(aChar, "\\n", aTexto);
  CaracterParaAlfa(9, aChar);
  SubstAlfa(aChar, "\\t", aTexto);
}

Funcao limparCotacao();
{
  /* Apenas apos HTTP e status validos, com transportadoras na resposta.
    Serializa substituicoes da mesma chave; nunca bloqueia tabelas de pedido. */
  IniciarTransacao();
  nTrans = 1;
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
  Se (nErro = 0)
  {
    SQL_Criar(CEXIST);
    SQL_UsarAbrangencia(CEXIST, 0);
    SQL_UsarSQLSenior2(CEXIST, 0);
    SQL_DefinirComando(CEXIST, "SELECT USU_NUMORC AS nExiste FROM USU_T119OCT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
    SQL_DefinirInteiro(CEXIST, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CEXIST, "nCodFil", nCodFil);
    SQL_DefinirInteiro(CEXIST, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(CEXIST);
    Se (SQL_EOF(CEXIST) = 1)
    {
      nErro = 1;
      aErro = "O orcamento deixou de existir durante a cotacao.";
    }
    SQL_FecharCursor(CEXIST);
    SQL_Destruir(CEXIST);
  }
  Se (nErro = 0)
  {
    ExecSQLEx("DELETE FROM USU_TCOTFRE2 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
  }
  Se (nErro <> 0)
  {
    nStatus = 0;
    aMsg = "Nao foi possivel substituir as cotacoes do orcamento: " + aErro;
  }
}

Funcao gravarCotacao();
{
  Se ((nAvulsa = 0) e (nNumOrc > 0) e (nCodTra > 0) e
    (nTrans = 1) e (nStatus = 1))
  {
    Se (nCodTra = 2)
    {
      aSomFre = "S";
    }
    ExecSQLEx("INSERT INTO USU_TCOTFRE2 \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_CODTRA, USU_NOMTRA, \
      USU_DIAENT, USU_VLRENT, USU_PREENT, USU_CIFFOB, USU_SOMFRE) \
      VALUES (:nCodEmp, :nCodFil, :nNumOrc, :nCodTra, :aNomTra, \
      :nDiaEnt, :nVlrEnt, :dPreEnt, :aCifFob, :aSomFre)", nErro, aErro);
    Se (nErro <> 0)
    {
      nStatus = 0;
      aMsg = "Falha ao gravar cotacao do orcamento: " + aErro;
    }
    Senao
    {
      nQtdCotadas++;
    }
  }
}

Funcao lerTra();
{
  SQL_RetornarInteiro(CTRA, "nCodTra", nCodTra);
  SQL_RetornarAlfa(CTRA, "aNomCad", aNomCad);
  SQL_RetornarAlfa(CTRA, "aCifTra", aCifTra);
}

Funcao buscarCotacao();
{
  nExiste = 0;
  SQL_Criar(CCOT);
  SQL_UsarAbrangencia(CCOT, 0);
  SQL_UsarSQLSenior2(CCOT, 0);
  SQL_DefinirComando(CCOT, "SELECT USU_CODTRA AS nExiste FROM USU_TCOTFRE2 \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc AND USU_CODTRA = :nCodTra");
  SQL_DefinirInteiro(CCOT, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCOT, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCOT, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(CCOT, "nCodTra", nCodTra);
  SQL_AbrirCursor(CCOT);
  Se (SQL_EOF(CCOT) = 0)
  {
    SQL_RetornarInteiro(CCOT, "nExiste", nExiste);
  }
  SQL_FecharCursor(CCOT);
  SQL_Destruir(CCOT);
}

Funcao concluirEnvio();
{
  Se (nStatus = 1)
  {
    montarCabecalho();
  }                                                                 
  Se (nStatus = 1)
  {
    ConverteMascara(1, nVlrTot, aValor, "ZZZZZZZZZZZZZ9,9999");
    SubstAlfa(",", ".", aValor);
    LimpaEspacos(aValor);
    aEnvio = "{ " + aEnvio + ",\"valor\":" + aValor + ",\"produtos\":[" + aProdutos + "] }";
    validarEnvio();
    Se (nStatus = 1)
    {
      enviarCotacao();
    }
  }
}
/* Opcoes comerciais legadas, somente apos cotacao valida. */

Funcao completarCotacao();
{
  SQL_Criar(CTRA);
  SQL_UsarAbrangencia(CTRA, 0);
  SQL_UsarSQLSenior2(CTRA, 0);
  SQL_DefinirComando(CTRA, "SELECT CODTRA AS nCodTra, NOMTRA AS aNomCad, CIFFOB AS aCifTra FROM E073TRA \
    WHERE CODTRA IN (382,383,384,385,3) AND SITTRA = 'A' ORDER BY CODTRA");
  SQL_AbrirCursor(CTRA);
  Enquanto ((SQL_EOF(CTRA) = 0) e (nStatus = 1))
  {
    lerTra();
    aNomTra = aNomCad;
    nDiaEnt = 0;
    nVlrEnt = 0;
    dPreEnt = DatSis;
    aCifFob = aCifTra;
    aSomFre = "N";
    buscarCotacao();
    Se (nExiste = 0)
    {
      gravarCotacao();
      CotarFrete.Retorno.CriarLinha();
      CotarFrete.Retorno.codTra = nCodTra;
      CotarFrete.Retorno.desTra = aNomTra;
      CotarFrete.Retorno.diasEntrega = nDiaEnt;
      ConverteMascara(3, dPreEnt, aDatAux, "DD/MM/YYYY");
      CotarFrete.Retorno.prevEntrega = aDatAux;
      CotarFrete.Retorno.valorEntrega = nVlrEnt;
      CotarFrete.Retorno.CifFob = aCifFob;
      CotarFrete.Retorno.SomFre = aSomFre;
    }
    SQL_Proximo(CTRA);
  }
  SQL_FecharCursor(CTRA);
  SQL_Destruir(CTRA);
}

Funcao lerPrevisao();
{
  /* aDias preserva o retorno original para diagnostico; aTexto e normalizado. */
  dPreEnt = 0;
  LimpaEspacos(aDias);
  aTexto = aDias;
  ConverteParaMaiusculo(aTexto);
  Se ((aTexto = "") ou (aTexto = "NULL"))
  {
    /* O prazo ja foi validado. Zero representa entrega na data atual. */
    dPreEnt = DatSis + nDiasEntrega;
  }
  Senao
  {
    TamanhoAlfa(aTexto, nTamData);
    Se (nTamData > 10)
    {
      aChar = aTexto;
      CopiarAlfa(aChar, 11, 1);
      Se ((aChar = "T") ou (aChar = " "))
      {
        /* Preservar a data civil informada, sem converter o fuso do horario. */
        CopiarAlfa(aTexto, 1, 10);
      }
    }
    TamanhoAlfa(aTexto, nTamData);
    Se (nTamData = 10)
    {
      aChar = aTexto;
      CopiarAlfa(aChar, 5, 1);
      aDatAux = aTexto;
      CopiarAlfa(aDatAux, 8, 1);
      Se ((aChar = "-") e (aDatAux = "-"))
      {
        /* YYYY-MM-DD para DD/MM/YYYY. */
        aDatAux = aTexto;
        CopiarAlfa(aDatAux, 9, 2);
        aChar = aTexto;
        CopiarAlfa(aChar, 6, 2);
        aDatAux = aDatAux + "/" + aChar;
        CopiarAlfa(aTexto, 1, 4);
        aTexto = aDatAux + "/" + aTexto;
      }
      aChar = aTexto;
      CopiarAlfa(aChar, 3, 1);
      aDatAux = aTexto;
      CopiarAlfa(aDatAux, 6, 1);
      Se ((aChar = "/") e (aDatAux = "/"))
      {
        AlfaParaData(aTexto, dPreEnt);
        Se (dPreEnt <> 0)
        {
          ConverteMascara(3, dPreEnt, aDatAux, "DD/MM/YYYY");
          Se (aDatAux <> aTexto)
          {
            dPreEnt = 0;
          }
        }
      }
    }
  }
  Se (dPreEnt = 0)
  {
    nStatus = 0;
    IntParaAlfa(nDiasEntrega, aDatAux);
    aMsg = "Previsao de entrega invalida da transportadora " + aNomTra +
      " (CNPJ " + aCnpj + "). Valor recebido: [" + aDias +
      "]; diasEntrega: " + aDatAux + ". Cotacoes anteriores preservadas.";
  }
  Senao
  {
    ConverteMascara(3, dPreEnt, aDias, "DD/MM/YYYY");
  }
}
