$ErrorActionPreference = 'Stop'
$fonte = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'webservices.int.orcamento.GravarOrcamento.lsp') -Raw -Encoding UTF8
$indice = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'indice-idempotencia.sql') -Raw
if ($fonte.Replace('(aOrigem = "VENDA_RAPIDA")', '') -match 'InserirValoresSGI|AtualizarTabela|Mensagem\(|BarraProgresso|GravarPedidos_|VENDA_RAPIDA|USU_T119OCT_USU_') {throw 'Dependencia indevida'}
if (($fonte.Split('{').Length -ne $fonte.Split('}').Length)) {throw 'Blocos'}
foreach ($op in 'IniciarTransacao','FinalizarTransacao','DesfazerTransacao','wsSim.Executar'){
  if ([regex]::Matches($fonte,[regex]::Escape($op+'();')).Count -ne 1) {throw $op}
}
foreach ($cursor in [regex]::Matches($fonte,'(?i)\b(\w+)\.SQL\s*"([^"]+)"')) {
  if ($cursor.Groups[2].Value -match '\b(JOIN|COALESCE|NVL|DECODE|ROWNUM|AS)\b') {
    throw "SQL nativo no cursor comum $($cursor.Groups[1].Value): $($Matches[0])"
  }
}
if ($fonte -match "\bDATE\s+'\d{4}-\d{2}-\d{2}'") {throw 'Usar MontaData e parametro Data nos comandos SQL'}
if (!$fonte.Contains('MontaData(31, 12, 1900, dBaseSim);')) {throw 'Data de referencia ausente'}
foreach ($campo in 'pedido.codMcp','pedido.codFcr','pedido.itemProduto.codMcp','pedido.itemProduto.codMoe') {
  $atribuicao = [regex]::Escape("wsSim.$campo = aMoedaEnvio;")
  if ($fonte -notmatch ('LimpaEspacos\(aMoedaEnvio\);\s*Se \(aMoedaEnvio <> ""\)\s*\{\s*'+$atribuicao)) {
    throw "Moeda opcional sem validacao: $campo"
  }
}
foreach ($campo in 'aItemUniVen = curIte.USU_UNIVEN;', 'wsSim.pedido.itemProduto.uniVen = aItemUniVen;', 'iUniVen = itensOriginais[nPosItemSim].aItemUniVen;') {
  if (!$fonte.Contains($campo)) {throw "Unidade de venda: $campo"}
}
$pos=-1
foreach($fase in 'curAnterior.AbrirCursor()', 'IniciarTransacao()', 'USU_SEQ_T119OCT.NEXTVAL', 'INSERT INTO USU_T119OCT','INSERT INTO USU_T119OCI','wsSim.Executar()', 'invalidarMargem();','aEtapa = "Margem"', 'calcularItens();','aEtapa = "Liberacao"', 'FROM USU_TFPGCPGTRA', 'INSERT INTO USU_T119INT','INSERT INTO USU_T119APV', "USU_SITORC = '4'",'FinalizarTransacao()', 'EncerrarLinha:', 'DesfazerTransacao()', 'GravarOrcamento.retorno.CriarLinha()'){
  $pos=$fonte.IndexOf($fase,$pos+1)
  if ($pos -lt 0){throw $fase}
}
foreach ($trecho in 'Se (nItemQtdVen > 0)','wsSim.pedido.itemProduto.codStr = aItemCodStr;', 'retornoItemProduto.codStr;', 'Se (nStatus <> 1) VaPara EncerrarLinha;', 'aMsg = aFalhasSim; VaPara EncerrarLinha;', 'nSucesso = 2;', 'aOrigem = GravarOrcamento.orcamento.oriInt;', 'ConverteParaMaiusculo(aOrigem);', 'USU_ORIINT = :aOrigem', '(aOrigem = "VENDA_RAPIDA")', 'aOrigem = "INT";', 'nMarAbs = 0;', 'nQtdDisp = nQtdDisp - curSoma.USU_QTDORC;', 'wsSim.pedido.ExcluirLinha();'){
  if (!$fonte.Contains($trecho)){throw $trecho}
}
if (!$indice.Contains('CREATE UNIQUE INDEX') -or !$indice.Contains('USU_IDEEXT')){throw 'Indice'}
'OK - estrutura, ordem transacional, falhas, idempotencia e independencia de tela'
