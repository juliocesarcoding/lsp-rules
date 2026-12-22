/* Corpo do evento DepoisSelecionar da tabela USU_T119OCT. */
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
Definir Alfa C_USU_T119INT;
Definir Alfa CodOpe;
Definir Data dSemCar;
Definir Cursor CurPagContrato;
Definir Numero nEmpPag;
Definir Numero nFilPag;
Definir Numero nCliPag;
Definir Funcao VerificaStatus();
Definir interno.com.senior.cwb.utils.sugereTransacao wsTnsTipoOrc;
Definir Alfa aErroTnsTipo;
Definir Alfa aTnsTipoOrc;


Se (CodOpe = "AntesAlterar")
{
 Se ((USU_T119OCT_USU_SITORC = "1") e (USU_T119OCT_USU_ORCBLO <> "S"))
  {
  /* Mesmos dados da abertura do orcamento, inclusive ao voltar para N. */
  Se (USU_T119OCT_USU_TIPFAT <> USU_T119OCT_USU_TIPFAT_old)
  {
    wsTnsTipoOrc.CodEmp = USU_T119OCT_USU_CODEMP;
    wsTnsTipoOrc.CodFil = USU_T119OCT_USU_CODFIL;
    wsTnsTipoOrc.CodCli = USU_T119OCT_USU_CODCLI;
    wsTnsTipoOrc.NumPed = 0;
    wsTnsTipoOrc.TipFat = USU_T119OCT_USU_TIPFAT;
    wsTnsTipoOrc.ModoExecucao = 1;
    wsTnsTipoOrc.Executar();
    aErroTnsTipo = wsTnsTipoOrc.ErroExecucao;
    LimpaEspacos(aErroTnsTipo);
    Se (aErroTnsTipo <> "")
      Mensagem(Erro, aErroTnsTipo);
    aTnsTipoOrc = wsTnsTipoOrc.CodTns;
    LimpaEspacos(aTnsTipoOrc);
    Se (aTnsTipoOrc = "")
      Mensagem(Erro, "Nao foi possivel determinar a transacao para o novo tipo de faturamento.");
    USU_T119OCT_USU_TNSPRO = aTnsTipoOrc;
  }

  Se ((USU_T119OCT_USU_CLICON > 0) e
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
}


Se(CodOpe = "DepoisSelecionar")
{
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
  VerificaStatus();
}

Funcao VerificaStatus();
{
  USU_T119OCT_CALC_STATUSINT = "";
  Se (USU_T119OCT_USU_SITORC = "4")
  {
    nEmpSit = USU_T119OCT_USU_CODEMP;
    nFilSit = USU_T119OCT_USU_CODFIL;
    nOrcSit = USU_T119OCT_USU_NUMORC;

    SQL_Criar(C_USU_T119INT);
    SQL_UsarAbrangencia(C_USU_T119INT, 0);
    SQL_UsarSQLSenior2(C_USU_T119INT, 0);
    SQL_DefinirComando(C_USU_T119INT, "SELECT USU_SITINT FROM USU_T119INT \
      WHERE USU_CODEMP = :nEmpSit AND USU_CODFIL = :nFilSit \
      AND USU_NUMORC = :nOrcSit AND USU_SITINT = 'ER' AND ROWNUM = 1");
    SQL_DefinirInteiro(C_USU_T119INT, "nEmpSit", nEmpSit);
    SQL_DefinirInteiro(C_USU_T119INT, "nFilSit", nFilSit);
    SQL_DefinirInteiro(C_USU_T119INT, "nOrcSit", nOrcSit);
    SQL_AbrirCursor(C_USU_T119INT);
    Se (SQL_EOF(C_USU_T119INT) = 0)
    {
      USU_T119OCT_CALC_STATUSINT = "Erro na integração do pedido.";
    }
    SQL_FecharCursor(C_USU_T119INT);
    SQL_Destruir(C_USU_T119INT);
  }
}





