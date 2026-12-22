/* Chamado 3532 - 22/12/2026. USU_T119OCT.Finalizar do carrinho normal.
   C consome todas as pesquisas do vendedor. O bipe continua usando F. */
Definir interno.com.senior.cwb.orcamento.geraCarrinho wsCar;
Definir Alfa aMsgCar;
Definir Numero nEmpFimCar;
Definir Numero nFilFimCar;
Definir Numero nOrcFimCar;
Definir Funcao conferirFimCar();
Definir Funcao enviarFimCar();
Definir Alfa C_USU_T119CAR;
Definir Alfa aUsuarioFim;
Definir Alfa aDonoFim;
Definir Alfa aNumFim;
Definir Alfa aQtdFim;
Definir Numero nMarcFim;
Definir Numero nPrevFim;
Definir Numero nBaseFim;
Definir Numero nNovosFim;
Definir Numero nMaxFim;
nEmpFimCar = USU_T119OCT_USU_CODEMP;
nFilFimCar = USU_T119OCT_USU_CODFIL;
nOrcFimCar = USU_T119OCT_USU_NUMORC;
Se ((nEmpFimCar <= 0) ou (nFilFimCar <= 0) ou (nOrcFimCar <= 0) ou
    (nEmpFimCar <> nParamCodEmp) ou (nFilFimCar <> nParamCodFil) ou
    (nOrcFimCar <> nParamNumOrc))
{
  Mensagem(Erro, "Confira a empresa, filial e orcamento antes de finalizar.");
}
InserirValoresSGI();
Se ((nEmpFimCar <> USU_T119OCT_USU_CODEMP) ou
    (nFilFimCar <> USU_T119OCT_USU_CODFIL) ou
    (nOrcFimCar <> USU_T119OCT_USU_NUMORC))
{
  Mensagem(Erro, "O orcamento mudou ao salvar a grade.");
}
IntParaAlfa(CodUsu, aUsuarioFim);
LimpaEspacos(aUsuarioFim);
aDonoFim = "K" + aUsuarioFim + ":%";
IntParaAlfa(nOrcFimCar, aNumFim);
nBaseFim = 0;
conferirFimCar();
nBaseFim = nMaxFim;
nPrevFim = nMarcFim;
Se (nPrevFim = 0)
{
  aMsgCar = "Orcamento " + aNumFim + ": nenhuma selecao gravada para o usuario " +
            aUsuarioFim + ". Confira USU_PROSEL e USU_HASH na USU_T119CAR.";
  Mensagem(Erro, aMsgCar);
}
Senao
{
  enviarFimCar();
}

Funcao conferirFimCar();
{
  SQL_Criar(C_USU_T119CAR);
  SQL_UsarAbrangencia(C_USU_T119CAR, 0);
  SQL_UsarSQLSenior2(C_USU_T119CAR, 0);
  SQL_DefinirComando(C_USU_T119CAR, "SELECT \
    (SELECT COUNT(*) FROM USU_T119CAR WHERE USU_CODEMP = :nEmpFimCar \
      AND USU_CODFIL = :nFilFimCar AND USU_NUMORC = :nOrcFimCar \
      AND USU_PROSEL = 'T' AND COALESCE(USU_ADDPED,'N') <> 'S' \
      AND USU_HASH LIKE :aDonoFim) AS nMarcFim, \
    itens.nNovosFim, itens.nMaxFim FROM ( \
    SELECT COUNT(*) AS nNovosFim, COALESCE(MAX(USU_SEQIPD),0) AS nMaxFim \
    FROM USU_T119OCI WHERE USU_CODEMP = :nEmpFimCar \
      AND USU_CODFIL = :nFilFimCar AND USU_NUMORC = :nOrcFimCar \
      AND USU_SEQIPD > :nBaseFim) itens");
  SQL_DefinirInteiro(C_USU_T119CAR, "nEmpFimCar", nEmpFimCar);
  SQL_DefinirInteiro(C_USU_T119CAR, "nFilFimCar", nFilFimCar);
  SQL_DefinirInteiro(C_USU_T119CAR, "nOrcFimCar", nOrcFimCar);
  SQL_DefinirInteiro(C_USU_T119CAR, "nBaseFim", nBaseFim);
  SQL_DefinirAlfa(C_USU_T119CAR, "aDonoFim", aDonoFim);
  SQL_AbrirCursor(C_USU_T119CAR);
  SQL_RetornarInteiro(C_USU_T119CAR, "nMarcFim", nMarcFim);
  SQL_RetornarInteiro(C_USU_T119CAR, "nNovosFim", nNovosFim);
  SQL_RetornarInteiro(C_USU_T119CAR, "nMaxFim", nMaxFim);
  SQL_FecharCursor(C_USU_T119CAR);
  SQL_Destruir(C_USU_T119CAR);
}

Funcao enviarFimCar();
{
  wsCar.CodEmp = nEmpFimCar;
  wsCar.CodFil = nFilFimCar;
  wsCar.NumOrc = nOrcFimCar;
  wsCar.HashSession = "";
  wsCar.Acao = "C";
  wsCar.ModoExecucao = 1;
  wsCar.Executar();
  aMsgCar = wsCar.ErroExecucao;
  LimpaEspacos(aMsgCar);
  Se (aMsgCar <> "")
  {
    Mensagem(Erro, aMsgCar);
  }
  Senao Se (wsCar.statusRetorno <> 1)
  {
    aMsgCar = wsCar.mensagemRetorno;
    LimpaEspacos(aMsgCar);
    Se (aMsgCar = "")
      aMsgCar = "O servico nao confirmou a inclusao. Confira os itens antes de repetir.";
    Mensagem(Erro, aMsgCar);
  }
  Senao
  {
    conferirFimCar();
    Se ((nNovosFim <> nPrevFim) ou (nMarcFim <> 0))
    {
      IntParaAlfa(nNovosFim, aQtdFim);
      aMsgCar = "Orcamento " + aNumFim + ": novas linhas na OCI = " + aQtdFim +
                ". Confira antes de repetir. Retorno da porta C: " + wsCar.mensagemRetorno;
      Mensagem(Erro, aMsgCar);
    }
    Senao
    {
      FecharFormularioSGI();
    }
  }
}
