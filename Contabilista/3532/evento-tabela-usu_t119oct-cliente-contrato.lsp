/* Chamado 3532 - 22/12/2026. USU_T119OCT da tela principal.
   Ao combinar eventos, declarar CodOpe uma unica vez. */
Definir Alfa CodOpe;
Definir Cursor CurPagContrato;
Definir Numero nEmpPag;
Definir Numero nFilPag;
Definir Numero nCliPag;
Se (CodOpe = "AntesAlterar")
{
  Se ((USU_T119OCT_USU_CLICON > 0) e (USU_T119OCT_USU_SITORC = "1") e
      (USU_T119OCT_USU_ORCBLO <> "S") e
      ((USU_T119OCT_USU_CLICON <> USU_T119OCT_USU_CLICON_old) ou
       (USU_T119OCT_USU_TIPFAT <> USU_T119OCT_USU_TIPFAT_old)) e
      ((USU_T119OCT_USU_TIPFAT = "A") ou (USU_T119OCT_USU_TIPFAT = "AT") ou
       (USU_T119OCT_USU_TIPFAT = "O")))
  {
    nEmpPag = USU_T119OCT_USU_CODEMP;
    nFilPag = USU_T119OCT_USU_CODFIL;
    nCliPag = USU_T119OCT_USU_CLICON;
    CurPagContrato.SQL "SELECT CODCPG, CODFPG FROM E085HCL \
      WHERE CODEMP = :nEmpPag AND CODFIL = :nFilPag \
      AND CODCLI = :nCliPag";
    CurPagContrato.AbrirCursor();
    Se (CurPagContrato.Achou)
    {
      USU_T119OCT_USU_CODCPG = CurPagContrato.CodCpg;
      USU_T119OCT_USU_CODFPG = CurPagContrato.CodFpg;
    }
    CurPagContrato.FecharCursor();
  }
}
