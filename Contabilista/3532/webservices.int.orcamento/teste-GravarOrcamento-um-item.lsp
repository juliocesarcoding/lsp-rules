/*
  Regra de teste independente. webservices.int.orcamento / GravarOrcamento.
  Somente em homologacao. Confirmar no editor o nome interno cadastrado
  (prefixo com.senior.cwb proposto conforme as outras portas do projeto).
  A chamada GRAVA um orcamento e a fila NP. Isolar o consumidor da fila
  antes do teste se nao quiser gerar o pedido. Nao envolver em rollback.
  Ver CONTRATO.md e conferir o indice de idempotencia antes de testar.
  Repetir o mesmo par oriInt e idExterno para consultar o resultado apos timeout.
  Mudar o ID apenas para uma nova inclusao, nunca para repetir a anterior.
*/
Definir interno.com.senior.cwb.int.orcamento.GravarOrcamento wsTeste;
Definir Numero nEmpresaTeste;
Definir Numero nFilialTeste;
Definir Numero nClienteTeste;
Definir Numero nRepresentanteTeste;
Definir Numero nTransportadoraTeste;
Definir Numero nQuantidadeTeste;
Definir Alfa aProdutoTeste;
Definir Alfa aDerivacaoTeste;
Definir Alfa aIdTeste;
Definir Alfa aErroTeste;
Definir Alfa aGeralTeste;
Definir Alfa aMensagemTeste;
Definir Alfa aSituacaoTeste;
Definir Alfa aNumeroTeste;
Definir Alfa aTotalTeste;
Definir Alfa aRetId;
Definir Numero nOrcTeste;
Definir Numero nStatusTeste;
Definir Numero nTamanhoTeste;

/* SUBSTITUIR pelos cadastros da base de homologacao.
   Usar cliente com pagamento cadastrado e produto com preco e estoque. */
nEmpresaTeste = CodEmp;
nFilialTeste = CodFil;
nClienteTeste = 0;
nRepresentanteTeste = 0;
nTransportadoraTeste = 0;
aProdutoTeste = "";
aDerivacaoTeste = " ";
nQuantidadeTeste = 1;
aIdTeste = "HML-ORC-0001";

LimpaEspacos(aProdutoTeste);
LimpaEspacos(aIdTeste);
TamanhoAlfa(aIdTeste, nTamanhoTeste);
Se ((nClienteTeste <= 0) ou (nRepresentanteTeste <= 0) ou (nTransportadoraTeste <= 0) ou
    (aProdutoTeste = "") ou (nQuantidadeTeste <= 0) ou (nTamanhoTeste < 1) ou (nTamanhoTeste > 20))
{
  Mensagem(Erro, "Configure cliente, representante, transportadora, produto, quantidade e ID de 1 a 20 caracteres.");
}

wsTeste.orcamento.CriarLinha();
wsTeste.orcamento.idExterno = aIdTeste;
wsTeste.orcamento.oriInt = "MAGENTO";
wsTeste.orcamento.codEmp = nEmpresaTeste;
wsTeste.orcamento.codFil = nFilialTeste;
wsTeste.orcamento.codCli = nClienteTeste;
wsTeste.orcamento.codRep = nRepresentanteTeste;
wsTeste.orcamento.codTra = nTransportadoraTeste;
wsTeste.orcamento.tipFat = "N";
wsTeste.orcamento.resEst = "N";
wsTeste.orcamento.somFre = "N";
wsTeste.orcamento.vlrFrd = 0;
wsTeste.orcamento.obsOrc = "Homologacao de integracao com um produto.";
/* A porta consulta pagamento do cliente e modalidade da transportadora. */
wsTeste.orcamento.produto.CriarLinha();
wsTeste.orcamento.produto.codPro = aProdutoTeste;
wsTeste.orcamento.produto.codDer = aDerivacaoTeste;
wsTeste.orcamento.produto.qtdPed = nQuantidadeTeste;
/* Tabela e preco pela faixa. Testar sugestao fiscal. */
wsTeste.orcamento.produto.codStr = "";

wsTeste.ModoExecucao = 1;
wsTeste.Executar();
aErroTeste = wsTeste.ErroExecucao;
LimpaEspacos(aErroTeste);
Se (aErroTeste <> "")
{
  aMensagemTeste = "Confira a fila antes de repetir com o mesmo ID " + aIdTeste + ". " + aErroTeste;
  Mensagem(Erro, aMensagemTeste);
}
aGeralTeste = wsTeste.mensagemRetorno;
Se (wsTeste.retorno.QtdLinhas <> 1)
{
  aMensagemTeste = "Retorno diferente de uma linha. Confira a fila pelo ID " + aIdTeste + ". " + aGeralTeste;
  Mensagem(Erro, aMensagemTeste);
}
wsTeste.retorno.LinhaAtual = 0;
aRetId = wsTeste.retorno.idExterno;
LimpaEspacos(aRetId);
Se ((aRetId <> aIdTeste) ou (wsTeste.retorno.codEmp <> nEmpresaTeste) ou
    (wsTeste.retorno.codFil <> nFilialTeste))
{
  Mensagem(Erro, "Chave de retorno divergente. Confira a fila pelo ID original.");
}
nStatusTeste = wsTeste.retorno.status;
nOrcTeste = wsTeste.retorno.numOrc;
aSituacaoTeste = wsTeste.retorno.sitInt;
LimpaEspacos(aSituacaoTeste);
Se ((wsTeste.statusRetorno <> 1) ou ((nStatusTeste <> 1) e (nStatusTeste <> 2)) ou (nOrcTeste <= 0))
{
  aMensagemTeste = "Falha no ID " + aIdTeste + ". " + wsTeste.retorno.mensagem + " " + aGeralTeste;
  Mensagem(Erro, aMensagemTeste);
}
IntParaAlfa(nOrcTeste, aNumeroTeste);
DecimalParaAlfa(wsTeste.retorno.vlrLiq, aTotalTeste);
Se (nStatusTeste = 2)
  aMensagemTeste = "Solicitacao existente, sem reenvio. ";
Senao
  aMensagemTeste = "Orcamento incluido. ";
aMensagemTeste = aMensagemTeste + "ID " + aIdTeste + ". Orcamento " + aNumeroTeste +
                 ". Total " + aTotalTeste + ". Fila " + aSituacaoTeste + ". " + wsTeste.retorno.mensagem;
Se ((aSituacaoTeste = "ER") ou (aSituacaoTeste = "") ou ((nStatusTeste = 1) e (aSituacaoTeste <> "NP")))
  Mensagem(Erro, aMensagemTeste);
Senao
  Mensagem(Retorna, aMensagemTeste);
