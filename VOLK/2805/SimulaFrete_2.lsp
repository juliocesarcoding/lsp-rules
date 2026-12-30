definir alfa vHTTP;
definir alfa vHTML;
definir alfa vDados;
Definir Alfa aUrl;
Definir Alfa aBearer;
Definir Alfa aJson;                                                                                              

Definir Alfa C_TTMSSIM;
Definir ALfa C_E070EMP;
Definir Cursor C_E070FIL;                                          
Definir Cursor C_E073TRA;                              
Definir Funcao ExecutaRequisicao();                                        
Definir Funcao ConsultaPrenotaStatus();
Definir Funcao AtualizaBancoSimulacao();                                               
Definir Funcao SimularFrete();
Definir Funcao MontarEnderecoTrecho();
Definir Funcao IncluirCampoEndereco();
Definir Funcao SimularFreteComTransportadora();            
Definir Funcao AtualizaBancoStatus();
Definir Funcao AlteraTransportadoraNoPedido();
Definir Funcao FechaPedido();
Definir Funcao ReabilitaPedido();
Definir Funcao AlteraPedido();

Definir Alfa aNumPed;
Definir Alfa aCodFil;
Definir Alfa aCodEmp;

Definir Alfa aStaPrt;
Definir Alfa aNumPrt;
Definir Alfa aNumCgc;
Definir Alfa aSitSim;
Definir ALfa aStatus;
Definir Alfa aAchou;
Definir Alfa aObteve;
Definir Alfa aCgcTra;
Definir Alfa aObsSim;
Definir ALfa xSql;
Definir ALfa xSqlEmp;
Definir Alfa aCodTra;
Definir Alfa aValorFrete;
Definir Alfa aMsgRetorno;
Definir Alfa aCepFil;
Definir Alfa aMensagem; 
Definir Alfa aSomFre;

Definir Data dDatHoje;
Definir Numero nHorAgora;
Definir ALfa aDatHoje;
Definir Numero nRetSql;
Definir Alfa aRetSql;
Definir Alfa aCepColeta;
Definir Alfa aCepEntrega;
Definir Alfa  aCnpjTransportadora;
Definir Alfa aDadosPrenota;
Definir Alfa aGrupoEndereco;
Definir Alfa aCampoEndereco;
Definir Alfa aValorEndereco;
Definir Alfa aJsonEndereco;
Definir Alfa aJsonColeta;
Definir Alfa aJsonEntrega;
Definir Alfa aBarraJson;
Definir Alfa aAspasJson;
Definir Alfa aControleJson;
Definir Alfa aEscapeJson;
Definir Alfa aSimulacaoOk;
Definir Alfa aValorObtido;
Definir Alfa aCnpjObtido;
Definir Numero nQtdTrechos;
Definir Numero nDadosValidos;
dDatHoje = DatSis;
ConverteMascara(3, dDatHoje, aDatHoje, "DD/MM/YYYY");
nHorAgora = HorSis;  

aObsSim = "";


C_E070FIL.SQL"SELECT  NUMCGC, CEPFIL, CODFIL, CODEMP FROM E070FIL WHERE USU_SIMFRE = 'S'"; 
C_E070FIL.AbrirCursor();
Enquanto (C_E070FIL.Achou)
{
  nNumCgc = C_E070FIL.NUMCGC;IntParaALfa(nNumCgc, aNumCgc); 
  nCepFil = C_E070FIL.CEPFIL;IntParaALfa(nCepFil, aCepFil);
  nCodFil = C_E070FIL.CODFIL;IntParaALfa(nCodFil, aCodFil);
  nCodEmp = C_E070FIL.CODEMP;IntParaALfa(nCodEmp, aCodEmp);


  SQL_Criar(C_TTMSSIM);
  SQL_UsarAbrangencia(C_TTMSSIM,0);                                       
  SQL_UsarSQLSenior2(C_TTMSSIM,0);
  xSql = "SELECT                                 \
    T.USU_CODEMP                                  \
  , T.USU_CODFIL                                   \
  , T.USU_NUMPED                                    \
  , T.USU_NUMPRT                                     \
  , T.USU_STAPRT                                      \
  , PED.SOMFRE                                         \
  , T.USU_OBSPRE                                       \
  FROM usu_ttmssim T                                    \
  INNER JOIN E120PED PED ON PED.CODEMP = T.USU_CODEMP AND PED.CODFIL = T.USU_CODFIL AND  \
  PED.NUMPED = T.USU_NUMPED AND T.USU_NUMPED = 124506 \
  where 1=1  AND T.USU_SITPRE = 'PR' AND T.USU_SITPRT= 'PR'                 \
  AND T.USU_SITSIM IN ('NP', 'ER') ";
  
  Se(nCodFil > 0)
  {
    xSql = xSql + " AND T.USU_CODFIL = " + aCodFil;
  }
  
  Se(nCodEmp > 0)
  {
    xSql = xSql + " AND T.USU_CODEMP = " + aCodEmp;
  }
  SQL_DefinirComando(C_TTMSSIM,xSql);                        
  SQL_AbrirCursor(C_TTMSSIM);
  Enquanto (SQL_EOF(C_TTMSSIM) = 0)
  {
    SQL_RetornarInteiro(C_TTMSSIM, "USU_CODEMP", nCodEmp);IntParaAlfa(nCodEmp, aCodEmp);
    SQL_RetornarInteiro(C_TTMSSIM, "USU_CODFIL", nCodFil);IntParaAlfa(nCodFil, aCodFil);
    SQL_RetornarInteiro(C_TTMSSIM, "USU_NUMPED", nNumPed);IntParaAlfa(nNumPed, aNumPed);
    SQL_RetornarAlfa(C_TTMSSIM, "USU_NUMPRT", aNumPrt);
    SQL_RetornarAlfa(C_TTMSSIM, "USU_STAPRT", aStaPrt);
    SQL_RetornarAlfa(C_TTMSSIM, "SOMFRE", aSomFre);
    SQL_RetornarAlfa(C_TTMSSIM, "USU_OBSPRE", aDadosPrenota);
    Se(aDadosPrenota <> "")
      DeletarAlfa(aDadosPrenota, 1, 15);

        
    aObsSim = "";
    aMensagem = "";
    aStatus = "";
    aCgcTra = "";
    aValorFrete = "";
    nValorFrete = 0;
    aSimulacaoOk = "N";
    aSitSim = "NP";

    Se(aStaPrt <> "CONFIRMADO")
    {
      ConsultaPrenotaStatus();
      Se(aStatus = "")
      {
        aSitSim = "ER";
        aObsSim = "Consulta da pré-nota sem status no retorno.";
      }
      Senao
      {
        Se(aStatus = "ERRO")
        {
          aSitSim = "ER";
          ValorElementoJson(vHTML, "", "mensagem", aMensagem);
          aObsSim = "Erro ao consultar pré-nota - " + aMensagem;
        }
      }
      AtualizaBancoStatus();
      aStaPrt = aStatus;
    }

    Se(aStaPrt = "CONFIRMADO")
    {
      Se(aSomFre = "S")
        SimularFreteComTransportadora();
      Senao
        SimularFrete();
      Se(aSimulacaoOk = "S")
        AlteraTransportadoraNoPedido();
    }
    SQL_Proximo(C_TTMSSIM);
  }
  SQL_FecharCursor(C_TTMSSIM);
  SQL_Destruir(C_TTMSSIM);
  C_E070FIL.Proximo();
}
C_E070FIL.FecharCursor();


Funcao ConsultaPrenotaStatus();
{
  aBearer = "Bearer woqwWGXeTuygPBh2YDIW6hWcQpeWvFUQEDC8wiaKFf";
  aUrl = "https://deployment-tms.lincros.com/api/prenota/situacao/importacao";
  aJson = "{\"protocolos\":[" + aNumPrt + "]}";
  
  vHTML = "";
  aStatus = "";
  HttpObjeto(vHTTP);
  HttpAlteraCabecalhoRequisicao(vHTTP, "Accept", "*/*");
  HttpAlteraCabecalhoRequisicao(vHTTP, "Content-Type", "application/json");
  HttpAlteraCabecalhoRequisicao(vHTTP, "Authorization", aBearer);
  HttpAlteraConfiguracaoSSL(vHTTP, 0);
  HttpAlteraCodifCaracPadrao(vHTTP,"UTF-8");
  HttpDesabilitaErroResposta(vHTTP);
  HttpPost(vHTTP, aUrl, aJson, vHTML);
  ValorElementoJson(vHTML, "", "status", aStatus);
}

Funcao SimularFrete();
{
  /*Colocar isso numa tabela de configuração e criar uma tela para gravar a url base.*/
  aBearer = "Bearer woqwWGXeTuygPBh2YDIW6hWcQpeWvFUQEDC8wiaKFf";
  aUrl = "https://deployment-tms.lincros.com/api/v2/prenota/selecao/simulacao";    

  aJson = "{\"cnpjEmissorPreNotaFiscal\":\"" + aNumCgc +
        "\",\"numeroPreNotaFiscal\":" + aNumPed +
        ",\"seriePreNotaFiscal\":\"" + aCodFil + "\"}";                                                    
  
  vHTML = "";
  aStatus = "";
  HttpObjeto(vHTTP);
  HttpAlteraCabecalhoRequisicao(vHTTP, "Accept", "*/*");
  HttpAlteraCabecalhoRequisicao(vHTTP, "Content-Type", "application/json");
  HttpAlteraCabecalhoRequisicao(vHTTP, "Authorization", aBearer);
  HttpAlteraConfiguracaoSSL(vHTTP, 0);
  HttpAlteraCodifCaracPadrao(vHTTP,"UTF-8");
  HttpDesabilitaErroResposta(vHTTP);
  HttpPost(vHTTP, aUrl, aJson, vHTML);
  ValorElementoJson(vHTML, "", "status", aStatus);
  Se((aStatus <> "ERRO") E (aStatus <> ""))
  {
    ListaRegraCriarLista(nListaTrechos);
    ListaRegraCarregarJson(nListaTrechos, vHTML, "trechos", "cnpjTransportadora;valor");
    ListaRegraPrimeiro(nListaTrechos,aAchou);
    nQtdTrechos = 0;
    nDadosValidos = 0;
    Enquanto(aAchou = "S")
    {
      nQtdTrechos = nQtdTrechos + 1;
      aValorFrete = "";
      aCgcTra = "";
      nValorFrete = 0;

      ListaRegraObterValorAlfa(nListaTrechos,"cnpjTransportadora", aCgcTra, aCnpjObtido);
      ListaRegraObterValorNumero(nListaTrechos,"valor", nValorFrete, aValorObtido);
      Se((aCnpjObtido = "S") E (aCgcTra <> "") E (nValorFrete >= 0))
        nDadosValidos = nDadosValidos + 1;
      ListaRegraProximo(nListaTrechos, aAchou);
    }
    Se((nQtdTrechos = 1) E (nDadosValidos = 1))
    {
      DecimalParaAlfa(nValorFrete, aValorFrete);
      aSimulacaoOk = "S";
    }
    Senao
    {
      aSitSim = "ER";
      aObsSim = "Retorno da simulação sem trecho válido, sem valor ou sem CNPJ da transportadora.";
      Se(nQtdTrechos > 1)
        aObsSim = "Simulação com vários trechos. Necessário definir o tratamento antes de atualizar o pedido.";
      AtualizaBancoStatus();
    }
  }
  Senao
  { 
    ValorElementoJson(vHTML, "", "mensagem", aMensagem);
    aObsSim = "Erro ao processar simulação - " + aMensagem;
    Se(aStatus = "")
      aObsSim = "Simulação sem status no retorno.";
    aSitSIm = "ER";
    AtualizaBancoStatus();
  }
}
Funcao IncluirCampoEndereco();
{
  aValorEndereco = "";
  ValorElementoJson(aDadosPrenota, aGrupoEndereco, aCampoEndereco, aValorEndereco);
  Se(aValorEndereco <> "")
  {
    aEscapeJson = aBarraJson + aBarraJson;
    SubstAlfa(aBarraJson, aEscapeJson, aValorEndereco);
    aEscapeJson = aBarraJson + aAspasJson;
    SubstAlfa(aAspasJson, aEscapeJson, aValorEndereco);
    CaracterParaAlfa(13, aControleJson);
    SubstAlfa(aControleJson, " ", aValorEndereco);
    CaracterParaAlfa(10, aControleJson);
    SubstAlfa(aControleJson, " ", aValorEndereco);
    CaracterParaAlfa(9, aControleJson);
    SubstAlfa(aControleJson, " ", aValorEndereco);
    aJsonEndereco = aJsonEndereco + ",\"" + aCampoEndereco + "\":\"" + aValorEndereco + "\"";
  }
}

Funcao MontarEnderecoTrecho();
{
  aCampoEndereco = "logradouro";
  IncluirCampoEndereco();
  aCampoEndereco = "numero";
  IncluirCampoEndereco();
  aCampoEndereco = "bairro";
  IncluirCampoEndereco();
  /* A rota de simulacao espera cidade numerica e a pre-nota fornece o nome. */
  aCampoEndereco = "complemento";
  IncluirCampoEndereco();
  aCampoEndereco = "uf";
  IncluirCampoEndereco();
  aJsonEndereco = aJsonEndereco + "}";
}

Funcao SimularFreteComTransportadora();
{
  aCepColeta = "";
  aCepEntrega = "";
  aCnpjTransportadora = "";
  Se(aDadosPrenota <> "")
  {
    ValorElementoJson(aDadosPrenota, "enderecoRetirada", "cep", aCepColeta);
    ValorElementoJson(aDadosPrenota, "enderecoEntrega", "cep", aCepEntrega);
    ValorElementoJson(aDadosPrenota, "transportadora", "cnpj", aCnpjTransportadora);
  }
  Se((aCepColeta <> "") E (aCepEntrega <> "") E (aCnpjTransportadora <> ""))
  {
    CaracterParaAlfa(92, aBarraJson);
    CaracterParaAlfa(34, aAspasJson);
    aGrupoEndereco = "enderecoRetirada";
    aJsonEndereco = "{\"cep\":\"" + aCepColeta + "\"";
    MontarEnderecoTrecho();
    aJsonColeta = aJsonEndereco;

    aGrupoEndereco = "enderecoEntrega";
    aJsonEndereco = "{\"cep\":\"" + aCepEntrega + "\"";
    MontarEnderecoTrecho();
    aJsonEntrega = aJsonEndereco;

    /*Colocar isso numa tabela de configuração e criar uma tela para gravar a url base.*/
    aBearer = "Bearer woqwWGXeTuygPBh2YDIW6hWcQpeWvFUQEDC8wiaKFf";
    aUrl = "https://deployment-tms.lincros.com/api/prenota/selecao/transportadora";   

    aJson = "{\"cnpjEmissorPreNotaFiscal\":\"" + aNumCgc +
          "\",\"numeroPreNotaFiscal\":" + aNumPed +
          ",\"seriePreNotaFiscal\":\"" + aCodFil +
          "\",\"trechos\":[{" +
          "\"enderecoColeta\":" + aJsonColeta + "," +
          "\"enderecoEntrega\":" + aJsonEntrega + "," +
          "\"transportadora\":{\"cnpj\":\"" + aCnpjTransportadora + "\"}" +
          "}]}";                                                    
    
    vHTML = "";
    aStatus = "";
    HttpObjeto(vHTTP);
    HttpAlteraCabecalhoRequisicao(vHTTP, "Accept", "*/*");
    HttpAlteraCabecalhoRequisicao(vHTTP, "Content-Type", "application/json");
    HttpAlteraCabecalhoRequisicao(vHTTP, "Authorization", aBearer);
    HttpAlteraConfiguracaoSSL(vHTTP, 0);
    HttpAlteraCodifCaracPadrao(vHTTP,"UTF-8");
    HttpDesabilitaErroResposta(vHTTP);
    HttpPost(vHTTP, aUrl, aJson, vHTML);
    ValorElementoJson(vHTML, "", "status", aStatus);
    Se((aStatus <> "ERRO") E (aStatus <> ""))
    {
      ListaRegraCriarLista(nListaTrechos);
      ListaRegraCarregarJson(nListaTrechos, vHTML, "trechos", "cnpjTransportadora;valor");
      ListaRegraPrimeiro(nListaTrechos,aAchou);
      nQtdTrechos = 0;
      nDadosValidos = 0;
      Enquanto(aAchou = "S")
      {
        nQtdTrechos = nQtdTrechos + 1;
        aValorFrete = "";
        aCgcTra = "";
        nValorFrete = 0;

        ListaRegraObterValorAlfa(nListaTrechos,"cnpjTransportadora", aCgcTra, aCnpjObtido);
        ListaRegraObterValorNumero(nListaTrechos,"valor", nValorFrete, aValorObtido);
        Se((aCnpjObtido = "S") E (aCgcTra <> "") E (nValorFrete >= 0))
          nDadosValidos = nDadosValidos + 1;
        ListaRegraProximo(nListaTrechos, aAchou);
      }
      Se((nQtdTrechos = 1) E (nDadosValidos = 1))
      {
        DecimalParaAlfa(nValorFrete, aValorFrete);
        aSimulacaoOk = "S";
      }
      Senao
      {
        aSitSim = "ER";
        aObsSim = "Retorno da simulação sem trecho válido, sem valor ou sem CNPJ da transportadora.";
        Se(nQtdTrechos > 1)
          aObsSim = "Simulação com vários trechos. Necessário definir o tratamento antes de atualizar o pedido.";
        AtualizaBancoStatus();
      }
    }
    Senao
    { 
      ValorElementoJson(vHTML, "", "mensagem", aMensagem);
      aObsSim = "Erro ao processar simulação - " + aMensagem;
      Se(aStatus = "")
        aObsSim = "Simulação sem status no retorno.";
      aSitSIm = "ER";
      AtualizaBancoStatus();
    }
  }
  Senao
  {
    aSitSim = "ER";
    aStatus = "ERRO";
    aObsSim = "Pré-nota sem CEP de coleta, CEP de entrega ou CNPJ da transportadora.";
    AtualizaBancoStatus();
  }
}
Funcao AtualizaBancoStatus();
{
  dDatHoje = DatSis;
  nHorAgora = HorSis;
  ConverteMascara(3, dDatHoje, aDatHoje, "DD/MM/YYYY");


  ExecSql"UPDATE USU_TTMSSIM SET USU_SITSIM =:aSitSim, USU_STAPRT =:aStatus , \
  USU_DATPRT =:aDatHoje, USU_HORPRT =:nHorAgora, USU_OBSSIM =:aObsSim  \
  WHERE USU_NUMPED =:nNumPed AND USU_CODFIL =:nCodFil AND USU_CODEMP =:nCodEmp";

}

Funcao AtualizaBancoSimulacao();
{                                                                                                                             
  Definir Numero nRetSql;
  Definir Alfa aRetSql;
  ExecSql"UPDATE USU_TTMSSIM SET USU_CGCTRA =:aCgcTra, USU_VLRFRE =:nValorFrete, USU_SITSIM = 'PR', USU_DATSIM =:aDatHoje, USU_HORSIM =:nHorAgora,  \
  USU_STAPRT =:aStatus, USU_OBSSIM =:aObsSim WHERE USU_NUMPED =:nNumPed AND USU_CODFIL =:nCodFil AND USU_CODEMP =:nCodEmp";
}


Funcao AlteraTransportadoraNoPedido();
{
  dDatHoje = DatSis;
  nHorAgora = HorSis;
  ConverteMascara(3, dDatHoje, aDatHoje, "DD/MM/YYYY");
  C_E073TRA.SQL"SELECT CODTRA FROM E073TRA WHERE CGCCPF = :aCgcTra"; 
  C_E073TRA.AbrirCursor();
  Se (C_E073TRA.Achou)
  {
    nCodTra = C_E073TRA.CODTRA;IntParaAlfa(nCodTra, aCodTra);
    AlteraPedido();
  }
  Senao
  {
    aObsSim = "Transportadora não encontrada. Pedido não foi atualizado com valor simulado.";
    ExecSQL"UPDATE USU_TTMSSIM SET USU_DATSIM =:aDatHoje, USU_HORSIM =:nHorAgora, USU_SITSIM = 'ER', USU_OBSSIM = :aObsSim  \
      WHERE USU_NUMPED =:nNumPed AND USU_CODFIL =:nCodFil AND USU_CODEMP =:nCodEmp"; 
  }  
  C_E073TRA.FecharCursor();    
}

Funcao AlteraPedido();
{
  Definir interno.com.senior.g5.co.mcm.ven.pedidos.GravarPedidos_15 wsPedidos;
  wsPedidos.pedido.opeExe = "A";
  wsPedidos.pedido.numPed = nNumPed;
  wsPedidos.pedido.codemp = nCodEmp;
  wsPedidos.pedido.codfil = nCodFil;
  wsPedidos.pedido.codTra = aCodtra;
  Se(aSomFre = "S")
    wsPedidos.pedido.vlrfre = aValorFrete;
  Senao
  {
    wsPedidos.pedido.usuario.criarLinha();
    wsPedidos.pedido.usuario.cmpUsu = "USU_FRETMS";
    wsPedidos.pedido.usuario.vlrUsu = aValorFrete; 
  }
  wsPedidos.modoExecucao = 1;   
  wsPedidos.Executar();
  
  nRetorno = wsPedidos.respostaPedido.tipRet;
  aMsgRetorno = wsPedidos.respostaPedido.retorno;
  
  

  Se(nRetorno = 2)
  {
     ExecSQL"UPDATE USU_TTMSSIM SET USU_DATSIM =:aDatHoje, USU_HORSIM =:nHorAgora, USU_SITSIM = 'ER', USU_OBSSIM = :aMsgRetorno  \
      WHERE USU_NUMPED =:nNumPed AND USU_CODFIL =:nCodFil AND USU_CODEMP =:nCodEmp";  
  }
  Senao
  {
    AtualizaBancoSimulacao();  
  }   
}


