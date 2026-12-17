/*
  Chamado 3532 - 17/12/2026. USU_T119OCT na tela principal de orcamento.
  Invalidar o catalogo na mesma gravacao que altera as condicoes comerciais.
*/
Definir Alfa CodOpe;
Definir Data dSemCar;
Se (CodOpe = "AntesAlterar")
{
  Se ((USU_T119OCT_USU_CODCLI <> USU_T119OCT_USU_CODCLI_old) ou
      (USU_T119OCT_USU_CLICON <> USU_T119OCT_USU_CLICON_old) ou
      (USU_T119OCT_USU_TIPFAT <> USU_T119OCT_USU_TIPFAT_old))
  {
    MontaData(31, 12, 1900, dSemCar);
    USU_T119OCT_USU_DATCAR = dSemCar;
  }
}
