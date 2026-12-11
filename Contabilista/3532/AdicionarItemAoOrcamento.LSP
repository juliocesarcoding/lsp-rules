/*
  Chamado: 3532
  Alteracao: 09/12/2026
  Contexto: acao SGI de inclusao de item no orcamento.
  Refatoracao de padrao. Compilacao e homologacao pendentes no Senior.
  11/12/2026: conferir liberacao sob trava antes de incluir item (3532).
*/
Definir Funcao abrirProduto();
Definir Funcao abrirSaldo();
Definir Numero nQtdEst;
Definir Numero nQtdBlo;
Definir Numero nQtdRes;
Definir Numero nQtdRae;
Definir Funcao abrirSequencia();
Definir Numero nUltSeq;
Definir Funcao abrirCliente();
Definir Funcao abrirSub();
Definir Funcao abrirSub2();
Definir Funcao abrirOrigem();
Definir Funcao abrirTransacao();
Definir Funcao abrirDeposito();
Definir Funcao sugerirTransacao();
Definir Alfa CORIG;
Definir Alfa CCLI;
Definir Alfa CSUB;
Definir Alfa CDEP;
Definir Alfa CTNS;
Definir Alfa CSALDO;
Definir Alfa CSEQ;
Definir Alfa CPROD;
Definir Alfa CLIB;
Definir Numero nPodeIte;
Definir Alfa aCodPro;
Definir Alfa aUniMed;
Definir Alfa aCplIpc;
Definir Alfa aCodTpr;
Definir Alfa aCodDep;
Definir Alfa aDepEst;
Definir Alfa aTnsPro;
Definir Alfa aRetTns;
Definir Alfa aFatItem;
Definir Alfa aTipFat;
Definir Alfa aSigUfs;
Definir Alfa aCodRam;
Definir Alfa aConFin;
Definir Alfa aCliCon;
Definir Alfa aOrcCli;
Definir Alfa aErro;
Definir Data dDatSuf;
Definir ALfa aMsg;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nCodCli;
Definir Numero nOrcOri;
Definir Numero nFilOri;
Definir Numero nQtdOrc;
Definir Numero nPreUni;
Definir Numero nUltPre;
Definir Numero nSeqItem;
Definir Alfa aSeqPcl;
Definir Numero nErro;
Definir Numero nQtdDisp;
Definir Numero nTemSaldo;
Definir Numero nZonFra;
Definir Numero nNulSuf;
Definir Numero nNulPro;
Definir Numero nNulTns;
Definir Numero nNulUni;
Definir Numero nNulDes;
nCodEmp = USU_T119OCT_USU_CODEMP;
nCodFil = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
nCodCli = USU_T119OCT_USU_CODCLI;
aFatItem = USU_T119OCT_USU_TIPFAT;
aTnsPro = USU_T119OCT_USU_TNSPRO;
nOrcOri = USU_T119OCT_USU_ORCORI;
nFilOri = USU_T119OCT_USU_FILORI;
aOrcCli = USU_T119OCT_USU_ORCCLI;
aCodPro = USU_T119OCT_filCodPro;
aCodTpr = USU_T119OCT_filCodTpr;
nQtdOrc = USU_T119OCT_filQtdPed;
nPreUni = USU_T119OCT_filPreUni;
nUltPre = USU_T119OCT_filUltPre;
LimpaEspacos(aCodPro);
LimpaEspacos(aCodTpr);
LimpaEspacos(aOrcCli);
Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0) ou (nCodCli <= 0))
{
  Mensagem(Erro, "Selecione um orcamento com cliente.");
}
Se (aCodPro = "")
{
  Mensagem(Erro, "Informe o produto.");
}
Se (aCodTpr = "")
{
  Mensagem(Erro, "Informe a tabela de preco.");
}
Se ((nQtdOrc <= 0) ou (nPreUni <= 0))
{
  Mensagem(Erro, "Informe quantidade e preco maiores que zero.");
}
abrirProduto();
SQL_FecharCursor(CPROD);
SQL_Destruir(CPROD);
LimpaEspacos(aUniMed);
Se (aUniMed = "")
{
  aMsg = "Verifique a unidade de medida do produto " + aCodPro ;
  Mensagem(Erro, aMsg);
}
LimpaEspacos(aCplIpc);
Se (aCplIpc = "")
{
  aMsg = "Verifique a descricao do produto " + aCodPro ;
  Mensagem(Erro, aMsg);
}
sugerirTransacao();
LimpaEspacos(aCodDep);
Se ((aCodDep = "") ou (aRetTns = ""))
{
  Mensagem(Erro, "Verifique a transacao e o deposito do item.");
}
Se (aFatItem <> "D")
{
  aDepEst = aCodDep;
  Se ((aFatItem = "T") e (nCodFil = 4))
  {
    aDepEst = "104";
  }
  abrirSaldo();
  Se ((SQL_EOF(CSALDO) = 0))
  {
    nTemSaldo = 1;
    nQtdDisp = nQtdEst - nQtdBlo - nQtdRes - nQtdRae;
  }
  SQL_FecharCursor(CSALDO);
  SQL_Destruir(CSALDO);
  Se (nTemSaldo = 0)
  {
    aMsg = "Produto sem ligacao com o deposito " + aDepEst + ".";
    Mensagem(Retorna, aMsg );
  }
  Se (nQtdDisp < nQtdOrc)
  {
    aMsg = "Estoque insuficiente para a quantidade informada no deposito " + aDepEst + ".";
    Mensagem(Retorna, aMsg);
  }
}
IniciarTransacao();
/* Mesma trava da liberacao: nao inserir depois de enfileirar o orcamento. */
ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
  WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
  AND USU_NUMORC = :nNumOrc", nErro, aErro);
Se (nErro <> 0)
{
  DesfazerTransacao();
  Mensagem(Erro, aErro);
}
SQL_Criar(CLIB);
SQL_UsarAbrangencia(CLIB, 0);
SQL_UsarSQLSenior2(CLIB, 0);
SQL_DefinirComando(CLIB, "SELECT COUNT(*) AS nPodeIte \
  FROM USU_T119OCT OCT WHERE OCT.USU_CODEMP = :nCodEmp \
  AND OCT.USU_CODFIL = :nCodFil AND OCT.USU_NUMORC = :nNumOrc \
  AND OCT.USU_SITORC = '1' AND COALESCE(OCT.USU_ORCBLO, 'N') <> 'S' \
  AND COALESCE(OCT.USU_NUMPED, 0) = 0 AND NOT EXISTS \
  (SELECT 1 FROM USU_T119INT FILA \
  WHERE FILA.USU_CODEMP = OCT.USU_CODEMP \
  AND FILA.USU_CODFIL = OCT.USU_CODFIL \
  AND FILA.USU_NUMORC = OCT.USU_NUMORC)");
SQL_DefinirInteiro(CLIB, "nCodEmp", nCodEmp);
SQL_DefinirInteiro(CLIB, "nCodFil", nCodFil);
SQL_DefinirInteiro(CLIB, "nNumOrc", nNumOrc);
SQL_AbrirCursor(CLIB);
SQL_RetornarInteiro(CLIB, "nPodeIte", nPodeIte);
SQL_FecharCursor(CLIB);
SQL_Destruir(CLIB);
Se (nPodeIte = 0)
{
  DesfazerTransacao();
  aMsg = "Orcamento indisponivel para edicao ou ja enviado para integracao.";
  Mensagem(Erro, aMsg);
}
abrirSequencia();
nSeqItem = 1;
Se ((SQL_EOF(CSEQ) = 0))
{
  nSeqItem = nUltSeq + 1;
}
SQL_FecharCursor(CSEQ);
SQL_Destruir(CSEQ);
aSeqPcl = " ";
Se ((aOrcCli <> "") e (aOrcCli <> "0"))
{
  IntParaAlfa(nSeqItem, aSeqPcl);
}
ExecSQLEx("INSERT INTO USU_T119OCI \
  (USU_CODEMP, USU_CODFIL, USU_NUMORC, USU_SEQIPD, USU_CODPRO, USU_CODDER, USU_CODDEP, \
  USU_TNSPRO, USU_CODTPR, USU_QTDORC, USU_QTDABE, USU_PREUNI, USU_ULTPRE, USU_ORCCLI, USU_SEQPCL, USU_UNIMED, USU_CPLIPC) \
  VALUES (:nCodEmp, :nCodFil, :nNumOrc, :nSeqItem, :aCodPro, ' ', :aCodDep, \
  :aRetTns, :aCodTpr, :nQtdOrc, :nQtdOrc, :nPreUni, :nUltPre, :aOrcCli, :aSeqPcl, :aUniMed, :aCplIpc)", nErro, aErro);
Se (nErro <> 0)
{
  DesfazerTransacao();
  Mensagem(Erro, aErro);
}
Senao
{
  FinalizarTransacao();
  AtualizarTabela("USU_T119OCI");
  AtribuirFocoComponenteSGI("USU_T119OCT.filCodPro");
}

Funcao sugerirTransacao();
{
  nNulSuf = 1;
  EstaNulo(aCodPro, nNulPro);
  LimpaEspacos(aFatItem);
  Se (aFatItem="")
  {
    aFatItem="N";
  }
  abrirCliente();
  SQL_FecharCursor(CCLI);
  SQL_Destruir(CCLI);
  Se(((nZonFra = 1) ou (nZonFra = 2) ou (nZonFra = 3)) e (nNulSuf = 0) e (dDatSuf <> 0))
  {
    aRetTns = "90115";
  }
  Senao
  {
    aRetTns = "90100";
  }
  Se ((aCodPro<>"") e (nCodCli>0) e (aSigUfs<>"PR") e (aCodRam <> "R") e (aConFin="S") e (aCliCon="S") e (aFatItem="N"))
  {
    abrirSub();
    Se ((SQL_EOF(CSUB) = 0))
    {
      Se(((nZonFra = 1) ou (nZonFra = 2) ou (nZonFra = 3)) e (nNulSuf = 0) e (dDatSuf <> 0))
      {
        aRetTns = "9015C";
      }
      Senao
      {
        Se(aTnsPro = "90117")
        {
          aRetTns = "901AC";
        }
        Senao
        {
          aRetTns = "90110";
        }
      }
    }
    SQL_FecharCursor(CSUB);
    SQL_Destruir(CSUB);
  }
  Senao
  {
    Se ((aFatItem = "N") e (nNulPro = 0))
    {
      Se ((aSigUfs<>"PR") e (aCodRam<>"R") e (aCliCon="S") e (aConFin="S"))
      {
        abrirSub2();
        Se((SQL_EOF(CSUB) = 0))
        {
          aRetTns = "90100";
        }
        Senao
        {
          Se(aTnsPro = "90117")
          {
            aRetTns = "901AC";
          }
          Senao
          {
            aRetTns = "90110";
          }
        }
        SQL_FecharCursor(CSUB);
        SQL_Destruir(CSUB);
      }
    }
  }
  Se (((aFatItem="N") ou (aFatItem="")) e (nOrcOri > 0))
  {
    Se ((aTnsPro <> "90100") e (aTnsPro<>"90110"))
    {
      abrirOrigem();
      Se ((SQL_EOF(CORIG) = 0))
      {
        Se (aTipFat="T")
        {
          aRetTns="9012T";
        }
        Se (aTipFat="A")
        {
          aRetTns="9012A";
        }
      }
      SQL_FecharCursor(CORIG);
      SQL_Destruir(CORIG);
    }
  }
  Se (aFatItem = "T")
  {
    aRetTns = "9010T";
  }
  Se (aFatItem = "A")
  {
    aRetTns = "9011A";
  }
  Se (aFatItem = "AT")
  {
    aRetTns = "9011A";
  }
  Se (aFatItem = "O")
  {
    aRetTns = "9011C";
  }
  Se (aFatItem = "AF")
  {
    aRetTns = "90122";
  }
  Se (aFatItem = "CP")
  {
    aRetTns = "90125";
  }
  Se (aFatItem = "D")
  {
    aRetTns = "9010D";
  }
  Se (aFatItem = "E")
  {
    aRetTns = "9011E";
  }
  Se (aFatItem = "F")
  {
    aRetTns = "9010F";
  }
  Se (aFatItem = "I")
  {
    aRetTns = "90120";
  }
  Se (aFatItem = "ZF")
  {
    aRetTns = "90115";
  }
  Se (aFatItem = "SC")
  {
    aRetTns = "9011E";
    EstaNulo(aTnsPro, nNulTns);
    Se(nNulTns = 0)
    {
      abrirTransacao();
      Se ((SQL_EOF(CTNS) = 0))
      {
        aRetTns = aTnsPro;
      }
      Senao
      {
        aRetTns = "9010H";
      }
      SQL_FecharCursor(CTNS);
      SQL_Destruir(CTNS);
    }
  }
  Se (aFatItem = "TA")
  {
    aRetTns = "9011T";
  }
  Se (nCodFil=1)
  {
    abrirDeposito();
    SQL_FecharCursor(CDEP);
    SQL_Destruir(CDEP);
    Se ((aCodDep = "") ou (aCodDep = " "))
    {
      aCodDep="104";
    }
    Se (aRetTns = "9012A")
    {
      aCodDep = "199";
    }
  }
  Se (nCodFil=2)
  {
    aCodDep = "204";
  }
  Se (nCodFil=3)
  {
    aCodDep = "304";
  }
  Se (nCodFil=5)
  {
    aCodDep = "504";
  }
  Se (nCodFil=4)
  {
    aCodDep = "404";
    Se ((aRetTns = "9010A") ou (aRetTns = "9010T"))
    {
      aCodDep = "499";
    }
  }
  Se ((aRetTns="9010D") ou
    (aRetTns="9010F") ou
    (aRetTns="9011D") ou
    (aRetTns="9011F") ou
    (aRetTns="90129") ou
    (aRetTns="9012D") ou
    (aRetTns="90159") ou
    (aRetTns="PND"))
  {
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"99";
  }
  Se ((aRetTns="9010H") ou
    (aRetTns="90113") ou
    (aRetTns="90115") ou
    (aRetTns="9011E") ou
    (aRetTns="90152") ou
    (aRetTns="90125") ou
    (aRetTns="90127"))
  {
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"04";
  }
  Se ((aRetTns="9010G") ou
    (aRetTns="90114") ou
    (aRetTns="90126") ou
    (aRetTns="90128"))
  {
    IntParaAlfa(nCodFil,aCodDep);
    LimpaEspacos(aCodDep);
    aCodDep=aCodDep+"06";
  }
  Se (aFatItem = "TA")
  {
    aCodDep = "104";
  }
}

Funcao abrirProduto();
{
  SQL_Criar(CPROD);
  SQL_UsarAbrangencia(CPROD, 0);
  SQL_UsarSQLSenior2(CPROD, 1);
  SQL_DefinirComando(CPROD, "SELECT UNIMED AS aUniMed, DESPRO AS aCplIpc, CASE WHEN UNIMED IS NULL THEN 1 ELSE 0 END AS nNulUni, \
    CASE WHEN DESPRO IS NULL THEN 1 ELSE 0 END AS nNulDes \
    FROM E075PRO \
    WHERE CODEMP = :nCodEmp AND CODPRO = :aCodPro");
  SQL_DefinirInteiro(CPROD, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(CPROD, "aCodPro", aCodPro);
  SQL_AbrirCursor(CPROD);
  Se (SQL_EOF(CPROD) = 0)
  {
    SQL_RetornarInteiro(CPROD, "nNulUni", nNulUni);
    SQL_RetornarInteiro(CPROD, "nNulDes", nNulDes);
    Se (nNulUni = 0)
    {
      SQL_RetornarAlfa(CPROD, "aUniMed", aUniMed);
    }
    Se (nNulDes = 0)
    {
      SQL_RetornarAlfa(CPROD, "aCplIpc", aCplIpc);
    }
  }
}

Funcao abrirSaldo();
{
  SQL_Criar(CSALDO);
  SQL_UsarAbrangencia(CSALDO, 0);
  SQL_UsarSQLSenior2(CSALDO, 1);
  SQL_DefinirComando(CSALDO, "SELECT QTDEST AS nQtdEst, QTDBLO AS nQtdBlo, QTDRES AS nQtdRes, QTDRAE AS nQtdRae \
    FROM E210EST \
    WHERE CODEMP = :nCodEmp AND CODPRO = :aCodPro AND CODDEP = :aDepEst");
  SQL_DefinirInteiro(CSALDO, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(CSALDO, "aCodPro", aCodPro);
  SQL_DefinirAlfa(CSALDO, "aDepEst", aDepEst);
  SQL_AbrirCursor(CSALDO);
  Se (SQL_EOF(CSALDO) = 0)
  {
    SQL_RetornarFlutuante(CSALDO, "nQtdEst", nQtdEst);
    SQL_RetornarFlutuante(CSALDO, "nQtdBlo", nQtdBlo);
    SQL_RetornarFlutuante(CSALDO, "nQtdRes", nQtdRes);
    SQL_RetornarFlutuante(CSALDO, "nQtdRae", nQtdRae);
  }
}

Funcao abrirSequencia();
{
  SQL_Criar(CSEQ);
  SQL_UsarAbrangencia(CSEQ, 0);
  SQL_UsarSQLSenior2(CSEQ, 1);
  SQL_DefinirComando(CSEQ, "SELECT USU_SEQIPD AS nUltSeq \
    FROM USU_T119OCI \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    ORDER BY USU_SEQIPD DESC");
  SQL_DefinirInteiro(CSEQ, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CSEQ, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CSEQ, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CSEQ);
  Se (SQL_EOF(CSEQ) = 0)
  {
    SQL_RetornarInteiro(CSEQ, "nUltSeq", nUltSeq);
  }
}

Funcao abrirCliente();
{
  SQL_Criar(CCLI);
  SQL_UsarAbrangencia(CCLI, 0);
  SQL_UsarSQLSenior2(CCLI, 1);
  SQL_DefinirComando(CCLI, "SELECT E085CLI.SIGUFS AS aSigUfs, E085CLI.CODRAM AS aCodRam, E085CLI.CLICON AS aCliCon, \
    E085CLI.ZONFRA AS nZonFra, E085CLI.DATSUF AS dDatSuf, E085HCL.CONFIN AS aConFin, \
    CASE WHEN E085CLI.CODSUF IS NULL THEN 1 ELSE 0 END AS nNulSuf \
    FROM E085CLI, E085HCL  \
    WHERE E085CLI.CODCLI = E085HCL.CODCLI \
    AND E085HCL.CODEMP = :nCodEmp  \
    AND E085HCL.CODFIL = :nCodFil  \
    AND E085CLI.CODCLI = :nCodCli ");
  SQL_DefinirInteiro(CCLI, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCLI, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCLI, "nCodCli", nCodCli);
  SQL_AbrirCursor(CCLI);
  Se (SQL_EOF(CCLI) = 0)
  {
    SQL_RetornarAlfa(CCLI, "aSigUfs", aSigUfs);
    SQL_RetornarAlfa(CCLI, "aCodRam", aCodRam);
    SQL_RetornarAlfa(CCLI, "aCliCon", aCliCon);
    SQL_RetornarInteiro(CCLI, "nZonFra", nZonFra);
    SQL_RetornarData(CCLI, "dDatSuf", dDatSuf);
    SQL_RetornarAlfa(CCLI, "aConFin", aConFin);
    SQL_RetornarInteiro(CCLI, "nNulSuf", nNulSuf);
  }
}

Funcao abrirSub();
{
  SQL_Criar(CSUB);
  SQL_UsarAbrangencia(CSUB, 0);
  SQL_UsarSQLSenior2(CSUB, 1);
  SQL_DefinirComando(CSUB, "SELECT E075PRO.CODPRO, E075PRO.CODTST \
    FROM E075PRO, E019SUB \
    WHERE E075PRO.CODEMP = E019SUB.CODEMP \
    AND E075PRO.CODTST = E019SUB.CODTST \
    AND E075PRO.CODEMP = :nCodEmp \
    AND E019SUB.CODFIL = :nCodFil \
    AND E019SUB.SIGUFS = :aSigUfs      \
    AND E019SUB.APLSUB = 'S'           \
    AND E075PRO.CODPRO = :aCodPro \
    AND E075PRO.CODTST <> 'IND'");
  SQL_DefinirInteiro(CSUB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CSUB, "nCodFil", nCodFil);
  SQL_DefinirAlfa(CSUB, "aSigUfs", aSigUfs);
  SQL_DefinirAlfa(CSUB, "aCodPro", aCodPro);
  SQL_AbrirCursor(CSUB);
}

Funcao abrirSub2();
{
  SQL_Criar(CSUB);
  SQL_UsarAbrangencia(CSUB, 0);
  SQL_UsarSQLSenior2(CSUB, 1);
  SQL_DefinirComando(CSUB, "SELECT E075PRO.CODPRO, E075PRO.CODTST \
    FROM E075PRO, E019SUB                \
    WHERE E075PRO.CODEMP = E019SUB.CODEMP \
    AND E075PRO.CODTST = E019SUB.CODTST \
    AND E075PRO.CODEMP = :nCodEmp  \
    AND E019SUB.CODFIL = :nCodFil  \
    AND E019SUB.APLSUB = 'S'            \
    AND E075PRO.CODPRO = :aCodPro  \
    AND (E019SUB.CODTST = ' ' OR        \
    E019SUB.CODTST = ''  OR        \
    E019SUB.CODTST IS NULL OR      \
    (E019SUB.CODTST <> 'IND' AND   \
    E019SUB.SIGUFS <> :aSigUfs))");
  SQL_DefinirInteiro(CSUB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CSUB, "nCodFil", nCodFil);
  SQL_DefinirAlfa(CSUB, "aCodPro", aCodPro);
  SQL_DefinirAlfa(CSUB, "aSigUfs", aSigUfs);
  SQL_AbrirCursor(CSUB);
}

Funcao abrirOrigem();
{
  SQL_Criar(CORIG);
  SQL_UsarAbrangencia(CORIG, 0);
  SQL_UsarSQLSenior2(CORIG, 1);
  SQL_DefinirComando(CORIG, "SELECT USU_TIPFAT AS aTipFat \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nFilOri AND USU_NUMORC = :nOrcOri ");
  SQL_DefinirInteiro(CORIG, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CORIG, "nFilOri", nFilOri);
  SQL_DefinirInteiro(CORIG, "nOrcOri", nOrcOri);
  SQL_AbrirCursor(CORIG);
  Se (SQL_EOF(CORIG) = 0)
  {
    SQL_RetornarAlfa(CORIG, "aTipFat", aTipFat);
  }
}

Funcao abrirTransacao();
{
  SQL_Criar(CTNS);
  SQL_UsarAbrangencia(CTNS, 0);
  SQL_UsarSQLSenior2(CTNS, 1);
  SQL_DefinirComando(CTNS, "SELECT CODTNS \
    FROM E001TNS WHERE CODEMP=1 AND USU_DSPSAC='S' AND CODTNS=:aTnsPro");
  SQL_DefinirAlfa(CTNS, "aTnsPro", aTnsPro);
  SQL_AbrirCursor(CTNS);
}

Funcao abrirDeposito();
{
  SQL_Criar(CDEP);
  SQL_UsarAbrangencia(CDEP, 0);
  SQL_UsarSQLSenior2(CDEP, 1);
  SQL_DefinirComando(CDEP, "SELECT DEPPAD AS aCodDep \
    FROM E075PRO WHERE CODEMP=:nCodEmp AND CODPRO = :aCodPro");
  SQL_DefinirInteiro(CDEP, "nCodEmp", nCodEmp);
  SQL_DefinirAlfa(CDEP, "aCodPro", aCodPro);
  SQL_AbrirCursor(CDEP);
  Se (SQL_EOF(CDEP) = 0)
  {
    SQL_RetornarAlfa(CDEP, "aCodDep", aCodDep);
  }
}
