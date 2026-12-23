Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nSeqIpd;
Definir Numero nQtdOrc;
Definir Numero nPreUni;
Definir Numero nResposta;
Definir Numero nErro;
Definir Numero nNumPed;
Definir Numero nUsuGer;
Definir Numero nHorGer;
Definir Data dDatGer;
Definir Alfa aCodPro;
Definir Alfa aErro;
Definir Alfa aNumOrc;
Definir Alfa aSeqIpd;
Definir Alfa aQtdOrc;
Definir Alfa aPergunta;
Definir Cursor curCabLiberado;
Definir Cursor curItemRestante;

nCodEmp = USU_T119OCI_USU_CODEMP;
nCodFil = USU_T119OCI_USU_CODFIL;
nNumOrc = USU_T119OCI_USU_NUMORC;
nSeqIpd = USU_T119OCI_USU_SEQIPD;
aCodPro = USU_T119OCI_USU_CODPRO;
nQtdOrc = USU_T119OCI_USU_QTDORC;
nPreUni = USU_T119OCI_USU_PREUNI;
LimpaEspacos(aCodPro);

Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0) ou (nSeqIpd <= 0) ou (aCodPro = ""))
  Mensagem(Erro, "Selecione uma linha na grid de itens.");

Se ((nCodEmp <> USU_T119OCT_USU_CODEMP) ou (nCodFil <> USU_T119OCT_USU_CODFIL) ou (nNumOrc <> USU_T119OCT_USU_NUMORC))
  Mensagem(Erro, "O item pertence a outro orçamento. Atualize a grid.");

Se ((USU_T119OCT_USU_SITORC <> "1") ou (USU_T119OCT_USU_ORCBLO = "S"))
  Mensagem(Erro, "Só é possível excluir itens de um orçamento em edição e desbloqueado.");

nNumPed = 0;
Se (USU_T119OCT_USU_NUMPED > 0)
  nNumPed = USU_T119OCT_USU_NUMPED;

IntParaAlfa(nNumOrc, aNumOrc);
IntParaAlfa(nSeqIpd, aSeqIpd);
DecimalParaAlfa(nQtdOrc, aQtdOrc);
aPergunta = "Orçamento " + aNumOrc + ". Item selecionado " + aSeqIpd +
            ", produto " + aCodPro + ", quantidade " + aQtdOrc + ". O que deseja fazer? [&Manter,Excluir &selecionado,Excluir &todos]";
Se (nNumPed > 0)
  aPergunta = "A exclusão de itens do pedido será enviada na integração. " + aPergunta;
nResposta = Mensagem(Retorna, aPergunta);

Se ((nResposta = 1) ou (nResposta = 2))
{
  IniciarTransacao();

  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErro, aErro);

  Se (nErro = 0)
  {
    curCabLiberado.SQL "SELECT USU_NUMORC FROM USU_T119OCT \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
      AND USU_NUMORC = :nNumOrc AND USU_SITORC = '1' \
      AND (USU_NUMPED = :nNumPed OR (USU_NUMPED IS NULL AND :nNumPed = 0)) \
      AND (USU_ORCBLO IS NULL OR USU_ORCBLO = ' ' OR USU_ORCBLO = 'N') \
      AND NOT EXISTS (SELECT 1 FROM USU_T119INT \
        WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc)";
    curCabLiberado.AbrirCursor();
    Se (curCabLiberado.NaoAchou)
    {
      nErro = 1;
      aErro = "Exclusão bloqueada. Confira a situação, o bloqueio, a fila e o pedido do orçamento.";
    }
    curCabLiberado.FecharCursor();
  }

  @ Registrar somente linhas reais do pedido. A chave inclui a copia porque APV e duplicada. @
  Se ((nErro = 0) e (nNumPed > 0))
  {
    nUsuGer = CodUsu;
    dDatGer = DatSis;
    nHorGer = HorSis;
    ExecSQLEx("INSERT INTO USU_T119APV \
      (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQAPV, USU_DATGER, USU_HORGER, USU_USUGER, USU_OBSAPV) \
      SELECT :nCodEmp, :nCodFil, :nNumOrc, \
        (SELECT COALESCE(MAX(USU_SEQAPV), 0) FROM USU_T119APV WHERE USU_CODEMP = :nCodEmp \
         AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc) + ROW_NUMBER() OVER (ORDER BY IPD.SEQIPD), \
        :dDatGer, :nHorGer, :nUsuGer, 'EXCIPD|' || :nNumOrc || '|' || IPD.NUMPED || '|' || IPD.SEQIPD || '|' || \
        LENGTH(RTRIM(IPD.CODPRO)) || ':' || RTRIM(IPD.CODPRO) || '|' || COALESCE(RTRIM(IPD.CODDER), ' ') || '|' \
      FROM USU_T119OCI OCI JOIN E120IPD IPD ON IPD.CODEMP = OCI.USU_CODEMP \
        AND IPD.CODFIL = OCI.USU_CODFIL AND IPD.NUMPED = :nNumPed AND IPD.SEQIPD = OCI.USU_SEQIPD \
        AND IPD.CODPRO = OCI.USU_CODPRO AND COALESCE(IPD.CODDER, ' ') = COALESCE(OCI.USU_CODDER, ' ') \
      WHERE OCI.USU_CODEMP = :nCodEmp AND OCI.USU_CODFIL = :nCodFil AND OCI.USU_NUMORC = :nNumOrc \
        AND (:nResposta = 2 OR OCI.USU_SEQIPD = :nSeqIpd) \
        AND IPD.QTDPED > 0 AND IPD.QTDABE = IPD.QTDPED", nErro, aErro);
  }

  Se (nErro = 0)
  {
    ExecSQLEx("DELETE FROM USU_T119OCI \
               WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
                 AND (:nResposta = 2 OR (USU_SEQIPD = :nSeqIpd AND USU_CODPRO = :aCodPro \
                 AND USU_QTDORC = :nQtdOrc AND USU_PREUNI = :nPreUni)) \
                 AND (USU_SITIPD = '1' OR USU_SITIPD IS NULL OR USU_SITIPD = ' ') \
                 AND (USU_QTDVEN IS NULL OR USU_QTDVEN = 0) \
                 AND (USU_QTDCAN IS NULL OR USU_QTDCAN = 0) \
                 AND (:nNumPed = 0 OR NOT EXISTS (SELECT 1 FROM E120IPD IPD \
                   WHERE IPD.CODEMP = :nCodEmp AND IPD.CODFIL = :nCodFil AND IPD.NUMPED = :nNumPed \
                   AND IPD.SEQIPD = USU_T119OCI.USU_SEQIPD AND (IPD.CODPRO <> USU_T119OCI.USU_CODPRO \
                   OR COALESCE(IPD.CODDER, ' ') <> COALESCE(USU_T119OCI.USU_CODDER, ' ') \
                   OR IPD.QTDPED <= 0 OR COALESCE(IPD.QTDABE, 0) <> IPD.QTDPED)))", nErro, aErro);
  }

  Se (nErro = 0)
  {
    curItemRestante.SQL "SELECT USU_SEQIPD FROM USU_T119OCI \
                         WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
                           AND USU_NUMORC = :nNumOrc AND (:nResposta = 2 OR USU_SEQIPD = :nSeqIpd)";
    curItemRestante.AbrirCursor();
    Se (curItemRestante.Achou)
    {
      nErro = 1;
      Se (nResposta = 2)
        aErro = "A exclusão de todos foi desfeita. Confira se há itens fora de edição, vendidos ou cancelados e atualize a grade.";
      Senao
        aErro = "Confira a situação do item, as quantidades vendidas ou canceladas e atualize a grade.";
    }
    curItemRestante.FecharCursor();
  }

  Se (nErro = 0)
  {
    ExecSQLEx("UPDATE USU_T119OCT SET USU_VLRLIQ = 0, USU_MARABS = 0 \
      WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc", nErro, aErro);
  }
  Se (nErro <> 0)
  {
    DesfazerTransacao();
    AtualizarTabela("USU_T119OCI");
    Mensagem(Erro, aErro);
  }
  Senao
  {
    FinalizarTransacao();
    AtualizarTabela("USU_T119OCT");
    AtualizarTabela("USU_T119OCI");
  }
}
