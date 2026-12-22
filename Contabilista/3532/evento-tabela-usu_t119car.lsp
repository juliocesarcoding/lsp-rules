/*
  Chamado 3532 - 17/12/2026. SGI USU_T119CAR, AntesAlterar.
  K<usuario>: identifica o carrinho normal, separado do GUID do bipe.
*/
Definir Alfa CodOpe;
Definir Alfa aHashSession;
Definir Alfa aUsuarioCar;
Definir Alfa aDonoCar;
Definir Alfa aCodProCar;
Definir Alfa C_USU_T119CAR;
Se (CodOpe = "AntesAlterar")
{
  Se ((CodUsu <= 0) ou (nParamNumOrc <= 0)
      ou (USU_T119CAR_USU_CODEMP <> nParamCodEmp)
      ou (USU_T119CAR_USU_CODFIL <> nParamCodFil)
      ou (USU_T119CAR_USU_NUMORC <> nParamNumOrc))
  {
    Mensagem(Erro, "Confira o usuario e a chave da linha do carrinho.");
  }
  IntParaAlfa(CodUsu, aUsuarioCar);
  LimpaEspacos(aUsuarioCar);
  aDonoCar = "K" + aUsuarioCar + ":%";
  aCodProCar = USU_T119CAR_USU_CODPRO;
  nFaixaCar = USU_T119CAR_USU_QTDMAX;
  SQL_Criar(C_USU_T119CAR);
  SQL_UsarAbrangencia(C_USU_T119CAR, 0);
  SQL_UsarSQLSenior2(C_USU_T119CAR, 0);
  SQL_DefinirComando(C_USU_T119CAR, "SELECT USU_CODPRO FROM USU_T119CAR \
    WHERE USU_CODEMP = :nParamCodEmp AND USU_CODFIL = :nParamCodFil \
    AND USU_NUMORC = :nParamNumOrc AND USU_CODPRO = :aCodProCar \
    AND USU_QTDMAX = :nFaixaCar \
    AND (TRIM(USU_HASH) IS NULL OR USU_HASH LIKE :aDonoCar) \
    FOR UPDATE");
  SQL_DefinirInteiro(C_USU_T119CAR, "nParamCodEmp", nParamCodEmp);
  SQL_DefinirInteiro(C_USU_T119CAR, "nParamCodFil", nParamCodFil);
  SQL_DefinirInteiro(C_USU_T119CAR, "nParamNumOrc", nParamNumOrc);
  SQL_DefinirAlfa(C_USU_T119CAR, "aCodProCar", aCodProCar);
  SQL_DefinirFlutuante(C_USU_T119CAR, "nFaixaCar", nFaixaCar);
  SQL_DefinirAlfa(C_USU_T119CAR, "aDonoCar", aDonoCar);
  SQL_AbrirCursor(C_USU_T119CAR);
  nOcupado = SQL_EOF(C_USU_T119CAR);
  SQL_FecharCursor(C_USU_T119CAR);
  SQL_Destruir(C_USU_T119CAR);
  Se (nOcupado <> 0)
  {
    Mensagem(Erro, "Faixa indisponivel ou em uso em outra sessao.");
  }
  USU_T119CAR_USU_ADDPED = "N";
  Se (USU_T119CAR_USU_PROSEL = "T")
  {
    Se (USU_T119CAR_USU_PROQTD <= 0)
    {
      Mensagem(Erro, "Informe uma quantidade positiva.");
    }
    USU_T119CAR_USU_HASH = "K" + aUsuarioCar + ":" + aHashSession;
  }
  Senao
  {
    USU_T119CAR_USU_HASH = " ";
  }
}
