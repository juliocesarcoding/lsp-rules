/*
  Chamado: 3532 - 11/12/2026
  Contexto: eventos da tabela USU_T119PAR na tela de parcelas.
  Regra independente: todas as funcoes chamadas estao neste arquivo.
  Transacao pertence a SGI; homologar atomicidade Antes/Depois e rollback.
  Campos/fomulas da grid devem apontar para USU_T119PAR.
*/
Definir Alfa CCAB;
Definir Alfa CPAR;
Definir Alfa CSAL;
Definir Alfa aErroPar;
Definir Alfa aMsgPar;
Definir Numero nCodEmp;
Definir Numero nCodFil;
Definir Numero nNumOrc;
Definir Numero nCodCli;
Definir Numero nPodePar;
Definir Numero nErroPar;
Definir Numero nSeqPar;
Definir Numero nVlrLiq;
Definir Numero nVlrPar;
Definir Numero nPerPar;
Definir Numero nSaldoNovo;
Definir Numero nCredPar;
Definir Numero nUsoPed;
Definir Numero nUsoOrc;
Definir Numero nAlterou;
Definir Data dEmiPar;
Definir Data dVctPar;
Definir Funcao conferirOrcamentoPar();
Definir Funcao validarSaldoPar();
Definir Funcao conferirSqlPar();
Definir Funcao falharPar();
Definir Alfa CodOpe;
Definir Alfa CVCT;
Definir Data dAntPar;
Definir Numero nDiaPar;
Definir Numero nSacPar;
Definir Numero nFpgPar;
Definir Numero nUsuPar;
Definir Numero nFpgVal;
Definir Funcao calcularVencimentoOrc();

Se ((CodOpe = "AntesInserir") ou (CodOpe = "AntesAlterar") ou
    (CodOpe = "AntesExcluir"))
{
  conferirOrcamentoPar();
  Se ((USU_T119PAR_USU_CODEMP <> nCodEmp) ou
      (USU_T119PAR_USU_CODFIL <> nCodFil) ou
      (USU_T119PAR_USU_NUMORC <> nNumOrc))
  {
    Mensagem(Erro, "A parcela nao pertence ao orcamento selecionado.");
  }
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COUNT(*) AS nSacPar FROM USU_T119OCT O \
    INNER JOIN USU_TSACPRO S ON S.USU_CODEMP = O.USU_CODEMP \
    AND S.USU_NROPRO = O.USU_NROPRO \
    WHERE O.USU_CODEMP = :nCodEmp AND O.USU_CODFIL = :nCodFil \
    AND O.USU_NUMORC = :nNumOrc AND O.USU_NROPRO > 0");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarInteiro(CPAR, "nSacPar", nSacPar);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
  Se (nSacPar = 0)
  {
    Mensagem(Erro, "Informe um SAC valido em Diversos.");
  }
}
Se ((CodOpe = "AntesInserir") ou (CodOpe = "AntesAlterar"))
{
  nSeqPar = USU_T119PAR_USU_SEQPAR;
  nPerPar = USU_T119PAR_USU_PERPAR;
  Se ((nSeqPar <= 0) ou (nSeqPar > 999) ou
      (nPerPar < 0) ou (nPerPar > 100) ou (nVlrLiq <= 0))
  {
    Mensagem(Erro, "Confira sequencia, percentual e total simulado.");
  }
  calcularVencimentoOrc();
  Se (nPerPar > 0)
  {
    nVlrPar = nVlrLiq * nPerPar / 100;
    ArredondarValor(nVlrPar, 2);
    USU_T119PAR_USU_VLRPAR = nVlrPar;
  }
  Se ((USU_T119PAR_USU_VLRPAR <= 0) ou (USU_T119PAR_USU_CODFPG <= 0))
  {
    Mensagem(Erro, "Informe valor e forma de pagamento da parcela.");
  }
  /* Preservar pesquisa de formas por empresa e usuario. */
  nFpgPar = USU_T119PAR_USU_CODFPG;
  nUsuPar = CodUsu;
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COUNT(*) AS nFpgVal FROM USU_VE066FPG \
    WHERE CODEMP = :nCodEmp AND CODFPG = :nFpgPar \
    AND CODUSU = :nUsuPar");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nFpgPar", nFpgPar);
  SQL_DefinirInteiro(CPAR, "nUsuPar", nUsuPar);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarInteiro(CPAR, "nFpgVal", nFpgVal);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
  Se (nFpgVal = 0)
  {
    Mensagem(Erro, "Forma de pagamento nao permitida para o usuario.");
  }
  USU_T119PAR_USU_HORGER = HorSis;
  USU_T119PAR_USU_DATGER = DatSis;
  USU_T119PAR_USU_USUGER = CodUsu;
  USU_T119PAR_USU_CODCRP = "C";
  USU_T119PAR_USU_CODFCR = "01";
  Se (nFpgPar = 11)
  {
  SQL_Criar(CPAR);
  SQL_UsarAbrangencia(CPAR, 0);
  SQL_UsarSQLSenior2(CPAR, 0);
  SQL_DefinirComando(CPAR, "SELECT COALESCE(SUM(USU_VLRPAR), 0) AS nUsoOrc \
    FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
    AND USU_CODFPG = 11 AND USU_SEQPAR <> :nSeqPar");
  SQL_DefinirInteiro(CPAR, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CPAR, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CPAR, "nNumOrc", nNumOrc);
  SQL_DefinirInteiro(CPAR, "nSeqPar", nSeqPar);
  SQL_AbrirCursor(CPAR);
  SQL_RetornarFlutuante(CPAR, "nUsoOrc", nUsoOrc);
  SQL_FecharCursor(CPAR);
  SQL_Destruir(CPAR);
    nSaldoNovo = nUsoOrc + USU_T119PAR_USU_VLRPAR;
    validarSaldoPar();
  }
}
Se ((CodOpe = "DepoisInserir") ou (CodOpe = "DepoisAlterar") ou
    (CodOpe = "DepoisExcluir"))
{
  /* Nao completar o total a cada inclusao: o usuario ainda pode estar
     digitando a segunda parcela. Ajuste final no botao ConfirmarParcelas. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_TEMPAR = CASE WHEN EXISTS \
    (SELECT 1 FROM USU_T119PAR P WHERE P.USU_CODEMP = :nCodEmp \
    AND P.USU_CODFIL = :nCodFil AND P.USU_NUMORC = :nNumOrc) \
    THEN 'S' ELSE 'N' END WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc",
    nErroPar, aErroPar);
  conferirSqlPar();
  nAlterou = 1;
}

Funcao calcularVencimentoOrc();
{
  nDiaPar = USU_T119PAR_USU_DIAPAR;
  dVctPar = USU_T119PAR_USU_VCTPAR;
  Se (nDiaPar < 0)
  {
    Mensagem(Erro, "Dias da parcela nao podem ser negativos.");
  }
  Se (nDiaPar > 0)
  {
    dAntPar = dEmiPar;
    Se (nSeqPar > 1)
    {
      SQL_Criar(CVCT);
      SQL_UsarAbrangencia(CVCT, 0);
      SQL_UsarSQLSenior2(CVCT, 0);
      SQL_DefinirComando(CVCT, "SELECT USU_VCTPAR AS dAntPar \
        FROM USU_T119PAR WHERE USU_CODEMP = :nCodEmp \
        AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc \
        AND USU_SEQPAR = :nSeqPar - 1");
      SQL_DefinirInteiro(CVCT, "nCodEmp", nCodEmp);
      SQL_DefinirInteiro(CVCT, "nCodFil", nCodFil);
      SQL_DefinirInteiro(CVCT, "nNumOrc", nNumOrc);
      SQL_DefinirInteiro(CVCT, "nSeqPar", nSeqPar);
      SQL_AbrirCursor(CVCT);
      dAntPar = 0;
      Se (SQL_EOF(CVCT) = 0)
      {
        SQL_RetornarData(CVCT, "dAntPar", dAntPar);
      }
      SQL_FecharCursor(CVCT);
      SQL_Destruir(CVCT);
    }
    Se (dAntPar <= 0)
    {
      Mensagem(Erro, "Informe a emissao ou o vencimento da parcela anterior.");
    }
    dVctPar = dAntPar + nDiaPar;
  }
  Se (dVctPar <= 0)
  {
    Mensagem(Erro, "Informe o vencimento da parcela.");
  }
  USU_T119PAR_USU_VCTPAR = dVctPar;
  USU_T119PAR_USU_DIAPAR = 0;
}



Funcao conferirOrcamentoPar();
{
  nCodEmp = USU_T119OCT_USU_CODEMP;
  nCodFil = USU_T119OCT_USU_CODFIL;
  nNumOrc = USU_T119OCT_USU_NUMORC;
  Se ((nCodEmp <= 0) ou (nCodFil <= 0) ou (nNumOrc <= 0))
  {
    aMsgPar = "Selecione um orcamento gravado.";
    falharPar();
  }
  /* Trava mantida ate a SGI confirmar ou desfazer a gravacao. */
  ExecSQLEx("UPDATE USU_T119OCT SET USU_ORCBLO = USU_ORCBLO \
    WHERE USU_CODEMP = :nCodEmp AND USU_CODFIL = :nCodFil \
    AND USU_NUMORC = :nNumOrc", nErroPar, aErroPar);
  conferirSqlPar();
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT COUNT(*) AS nPodePar \
    FROM USU_T119OCT O WHERE O.USU_CODEMP = :nCodEmp \
    AND O.USU_CODFIL = :nCodFil AND O.USU_NUMORC = :nNumOrc \
    AND O.USU_SITORC = '1' AND COALESCE(O.USU_ORCBLO, 'N') <> 'S' \
    AND COALESCE(O.USU_NUMPED, 0) = 0 AND NOT EXISTS \
    (SELECT 1 FROM USU_T119INT I WHERE I.USU_CODEMP = O.USU_CODEMP \
    AND I.USU_CODFIL = O.USU_CODFIL AND I.USU_NUMORC = O.USU_NUMORC)");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  SQL_RetornarInteiro(CCAB, "nPodePar", nPodePar);
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
  Se (nPodePar = 0)
  {
    aMsgPar = "Orcamento indisponivel para edicao.";
    falharPar();
  }
  SQL_Criar(CCAB);
  SQL_UsarAbrangencia(CCAB, 0);
  SQL_UsarSQLSenior2(CCAB, 0);
  SQL_DefinirComando(CCAB, "SELECT USU_CODCLI AS nCodCli, \
    USU_DATEMI AS dEmiPar, COALESCE(USU_VLRLIQ, 0) AS nVlrLiq \
    FROM USU_T119OCT WHERE USU_CODEMP = :nCodEmp \
    AND USU_CODFIL = :nCodFil AND USU_NUMORC = :nNumOrc");
  SQL_DefinirInteiro(CCAB, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CCAB, "nCodFil", nCodFil);
  SQL_DefinirInteiro(CCAB, "nNumOrc", nNumOrc);
  SQL_AbrirCursor(CCAB);
  SQL_RetornarInteiro(CCAB, "nCodCli", nCodCli);
  SQL_RetornarData(CCAB, "dEmiPar", dEmiPar);
  SQL_RetornarFlutuante(CCAB, "nVlrLiq", nVlrLiq);
  SQL_FecharCursor(CCAB);
  SQL_Destruir(CCAB);
}

Funcao validarSaldoPar();
{
  /* nSaldoNovo inclui todas as parcelas forma 11 do orcamento.
     Leitura do pedido e somente consumo real, nunca NumOrc como NumPed.
     Nao implementa reserva de credito entre orcamentos concorrentes. */
  SQL_Criar(CSAL);
  SQL_UsarAbrangencia(CSAL, 0);
  SQL_UsarSQLSenior2(CSAL, 0);
  SQL_DefinirComando(CSAL, "SELECT COALESCE(SUM(VLRABE), 0) AS nCredPar \
    FROM E301TCR WHERE CODEMP = :nCodEmp AND CODCLI = :nCodCli \
    AND CODTPT = 'DEV' AND SITTIT = 'AB' AND VLRABE > 0 \
    AND CODTNS <> '90330'");
  SQL_DefinirInteiro(CSAL, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CSAL, "nCodCli", nCodCli);
  SQL_AbrirCursor(CSAL);
  SQL_RetornarFlutuante(CSAL, "nCredPar", nCredPar);
  SQL_FecharCursor(CSAL);
  SQL_Destruir(CSAL);
  SQL_Criar(CSAL);
  SQL_UsarAbrangencia(CSAL, 0);
  SQL_UsarSQLSenior2(CSAL, 0);
  SQL_DefinirComando(CSAL, "SELECT COALESCE(SUM(P.VLRPAR), 0) AS nUsoPed \
    FROM E120PAR P INNER JOIN E120PED C ON C.CODEMP = P.CODEMP \
    AND C.CODFIL = P.CODFIL AND C.NUMPED = P.NUMPED \
    WHERE P.CODEMP = :nCodEmp AND C.CODCLI = :nCodCli \
    AND C.SITPED = 1 AND P.CODFPG = 11");
  SQL_DefinirInteiro(CSAL, "nCodEmp", nCodEmp);
  SQL_DefinirInteiro(CSAL, "nCodCli", nCodCli);
  SQL_AbrirCursor(CSAL);
  SQL_RetornarFlutuante(CSAL, "nUsoPed", nUsoPed);
  SQL_FecharCursor(CSAL);
  SQL_Destruir(CSAL);
  nCredPar = nCredPar - nUsoPed - nSaldoNovo;
  ArredondarValor(nCredPar, 2);
  Se (nCredPar < 0)
  {
    aMsgPar = "Parcelas de saldo em conta excedem o credito disponivel.";
    falharPar();
  }
}

Funcao conferirSqlPar();
{
  Se (nErroPar <> 0)
  {

    aMsgPar = "Falha ao gravar dados do orcamento: " + aErroPar;
    falharPar();
  }
}

Funcao falharPar();
{

  Mensagem(Erro, aMsgPar);
}
