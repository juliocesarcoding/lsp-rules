/*
  Chamado: 3532
  Alteracao: 09/12/2026
  Contexto: webservice interno.com.senior.cwb.orcamento.BuscaModalidadeFrete.
  NumOrc positivo consulta o orcamento; zero utiliza cidade e valor recebidos.
  SomFre: modalidade 0/1, nao o indicador S/N. Regra somente de consulta.
  Refatoracao de padrao; pendente de compilacao no Senior.
*/
Definir Funcao validarEntrada();
Definir Funcao buscarOrcamento();
Definir Funcao validarDestino();
Definir Funcao calcularModalidade();
Definir Alfa aCidade;
Definir Alfa aModFre;
Definir Alfa aCifFob;
Definir Alfa CCAB;
Definir Alfa CITENS;
Definir Alfa aMsg;
nCodEmp = BuscaModalidadeFrete.CodEmp;
nCodFil = BuscaModalidadeFrete.CodFil;
nNumOrc = BuscaModalidadeFrete.NumOrc;
aCidade = BuscaModalidadeFrete.CidEnt;
nVlrTot = BuscaModalidadeFrete.VlrFin;
nStatus = 1;
aMsg = "Modalidade calculada com sucesso.";
aModFre = "1";
validarEntrada();
Se ((nStatus = 1) e (nNumOrc > 0))
{
  buscarOrcamento();
}
validarDestino();
Se (nStatus = 1)
{
  calcularModalidade();
}
Senao
{
  aModFre = "";
}
BuscaModalidadeFrete.SomFre = aModFre;
BuscaModalidadeFrete.statusProcesso = nStatus;
BuscaModalidadeFrete.mensagemProcesso = aMsg;

Funcao validarEntrada();
{
  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc < 0))
  {
    nStatus = 0;
    aMsg = "Informe empresa, filial e numero de orcamento valido.";
  }
}

Funcao buscarOrcamento();
{
  /* Contexto do documento prevalece sobre cidade/valor enviados pelo chamador. */
  aCidade = "";
  nVlrTot = 0;
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT OCT.USU_IDMAGENTO AS nMagento, \
    OCT.USU_CIFFOB AS aCifFob, \
    CASE WHEN RED.CODTRA > 0 THEN RED.CIDTRA \
    WHEN OCT.USU_SEQENT > 0 THEN ENT.CIDENT \
    WHEN CLI.CEPENT > 0 THEN CLI.CIDENT \
    ELSE CLI.CIDCLI END AS aCidade \
    FROM USU_T119OCT OCT \
    INNER JOIN E085CLI CLI ON CLI.CODCLI = OCT.USU_CODCLI \
    INNER JOIN E085HCL HCL ON HCL.CODEMP = OCT.USU_CODEMP \
    AND HCL.CODFIL = OCT.USU_CODFIL AND HCL.CODCLI = OCT.USU_CODCLI \
    LEFT JOIN E085ENT ENT ON ENT.CODCLI = OCT.USU_CODCLI \
    AND ENT.SEQENT = OCT.USU_SEQENT \
    LEFT JOIN E073TRA RED ON RED.CODTRA = HCL.CODRED \
    WHERE OCT.USU_CODEMP = :nCodEmp \
    AND OCT.USU_CODFIL = :nCodFil \
    AND OCT.USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  Se (SQL_EOF(CCAB) = 0)
  {
    nAchou = 1;
    SQL_RetornarAlfa(CCAB, "aCidade", aCidade);
    SQL_RetornarInteiro(CCAB, "nMagento", nMagento);
    SQL_RetornarAlfa(CCAB, "aCifFob", aCifFob);
  }
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
  Se (nAchou = 0)
  {
    nStatus = 0;
    aMsg = "Orcamento ou cadastro do cliente na empresa/filial nao encontrado.";
  }
  Senao
  {
    SQL_Criar(CITENS);
    SQL_UsarAbrangencia(CITENS, 0);
    SQL_UsarSQLSenior2(CITENS, 0);
    SQL_DefinirComando(CITENS, "SELECT COUNT(*) AS nQtd, \
      SUM(USU_QTDORC * USU_PREUNI) AS nVlrTot \
      FROM USU_T119OCI \
      WHERE USU_CODEMP = :nCodEmp \
      AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc");
    SQL_DefinirInteiro(CITENS, "nCodEmp", nCodEmp);
    SQL_DefinirInteiro(CITENS, "nCodFil", nCodFil);
    SQL_DefinirInteiro(CITENS, "nNumOrc", nNumOrc);
    SQL_AbrirCursor(CITENS);
    Se (SQL_EOF(CITENS) = 0)
    {
      SQL_RetornarInteiro(CITENS, "nQtd", nQtd);
      Se (nQtd > 0)
      {
        SQL_RetornarFlutuante(CITENS, "nVlrTot", nVlrTot);
      }
    }
    SQL_FecharCursor(CITENS);
    SQL_Destruir(CITENS);
    Se (nQtd = 0)
    {
      nStatus = 0;
      aMsg = "Inclua itens no orcamento antes de calcular a modalidade do frete.";
    }
  }
}

Funcao validarDestino();
{
  LimpaEspacos(aCidade);
  LimpaEspacos(aCifFob);
  ConverteParaMaiusculo(aCifFob);
  Se ((nStatus = 1) e ((aCidade = "") ou (nVlrTot < 0)))
  {
    nStatus = 0;
    aMsg = "Informe cidade de destino e valor nao negativo para calcular o frete.";
  }
}

Funcao calcularModalidade();
{
  Se (nMagento > 0)
  {
    Se (aCifFob="C")
    {
      aModFre = "0";
    }
  }
  Senao
  {
    ConverteParaMaiusculo(aCidade);
    /*(Televendas)Curitiba e Região Metropolitana*/
    Se (((aCidade = "CURITIBA")  ou (aCidade = "PARANAGUÁ") ou (aCidade = "PARANAGUA") ou (aCidade = "PONTA GROSSA") ou (aCidade = "ALMIRANTE TAMANDARE") ou
      (aCidade = "ARAUCARIA") ou (aCidade = "ARAUCÁRIA") ou (aCidade = "CAMPINA GRANDE DO SUL")ou (aCidade = "CAMPO LARGO") ou (aCidade = "CAMPO MAGRO") ou
      (aCidade = "COLOMBO")   ou (aCidade = "FAZENDA RIO GRANDE") ou (aCidade = "ITAPERUCU") ou (aCidade = "ITAPERUÇU") ou (aCidade = "PINHAIS") ou
      (aCidade = "PIRAQUARA") ou (aCidade = "QUATRO BARRAS") ou (aCidade = "RIO BRANCO DO SUL") ou (aCidade = "SAO JOSE DOS PINHAIS")ou (aCidade = "SAO JOSÉ DOS PINHAIS") ou
      (aCidade = "SÃO JOSE DOS PINHAIS") ou (aCidade = "SÃO JOSÉ DOS PINHAIS")) e (nVlrTot > 250))
    {
      aModFre = "0";
    }
    Senao
    {
      /*(Televendas) Joinville*/
      Se ((nCodFil = 4) e ((aCidade="JOINVILLE") ou (aCidade="SAO BENTO DO SUL")ou (aCidade="SÃO BENTO DO SUL") ou
        (aCidade="GUARAMIRIM") ou (aCidade="JARAGUA DO SUL")ou (aCidade="JARAGUÁ DO SUL") ou (aCidade="BALNEARIO BARRA DO SUL") ou (aCidade="BALNEÁRIO BARRA DO SUL") ou
        (aCidade="SAO FRANCISCO DO SUL") ou (aCidade="SÃO FRANCISCO DO SUL") ou (aCidade="ARAQUARI") ou
        (aCidade="SAO JOAO DO ITAPERIU") ou (aCidade="SAO JOÃO DO ITAPERIÚ") ou
        (aCidade="SÃO JOAO DO ITAPERIÚ") ou (aCidade="SÃO JOÃO DO ITAPERIU") ou (aCidade="SÃO JOÃO DO ITAPERIÚ") ou
        (aCidade="GARUVA") ou (aCidade="BARRA VELHA") ou (aCidade="SCHROEDER")) e (nVlrTot > 250))
      {
        aModFre = "0";
      }
      Senao
      {
        Se (nVlrTot>450)
        {
          aModFre = "0";
        }
      }
    }
  }
}
