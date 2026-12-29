/*
  Chamado 3532 - 28/12/2026
  Acao SGI SimularPedido. Substituir o corpo da acao apos cadastrar a porta.
  Usada no formulario principal e na venda rapida.
*/
Definir interno.com.senior.cwb.orcamento.simularPedidoOrcamento wsOrc;
Definir Alfa aErroOrc;
Definir Alfa aMsgOrc;
Definir Numero nEmpOrc;
Definir Numero nFilOrc;
Definir Numero nNumOrc;

nEmpOrc = USU_T119OCT_USU_CODEMP;
nFilOrc = USU_T119OCT_USU_CODFIL;
nNumOrc = USU_T119OCT_USU_NUMORC;
Se ((nEmpOrc <= 0) ou (nFilOrc <= 0) ou (nNumOrc <= 0))
{
  Mensagem(Erro, "Selecione um orcamento gravado.");
}
InserirValoresSGI();

wsOrc.CodEmp = nEmpOrc;
wsOrc.CodFil = nFilOrc;
wsOrc.NumOrc = nNumOrc;
wsOrc.ModoExecucao = 1;
IniciaBarraProgresso(1);
AtualizaBarraProgresso("Simulacao do Orcamento", "Simulando pedido e calculando margem", "SIM", 1);
wsOrc.Executar();
FinalizaBarraProgresso();

aErroOrc = wsOrc.ErroExecucao;
LimpaEspacos(aErroOrc);
Se (aErroOrc <> "")
{
  Mensagem(Erro, aErroOrc);
}
aMsgOrc = wsOrc.mensagemRetorno;
Se ((wsOrc.statusRetorno = 1) ou (wsOrc.statusRetorno = 2))
{
  AtualizarTabela("USU_T119OCT");
  AtualizarTabela("USU_T119OCI");
}
Se (wsOrc.statusRetorno <> 1)
{
  LimpaEspacos(aMsgOrc);
  Se (aMsgOrc = "")
  {
    aMsgOrc = "O servico nao confirmou o resultado da simulacao. Confira o orcamento.";
  }
  Mensagem(Erro, aMsgOrc);
}
Senao
{
  /* O servico retorna o aviso no lugar da mensagem padrao de sucesso. */
  LimpaEspacos(aMsgOrc);
  Se ((aMsgOrc <> "") e (aMsgOrc <> "Simulacao e margem gravadas."))
  {
    Mensagem(Retorna, aMsgOrc);
  }
}
