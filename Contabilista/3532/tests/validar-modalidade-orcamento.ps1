$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$legacy = [IO.File]::ReadAllText((Join-Path $root 'webservices.pedido.getCobraFrete.LSP'))
$source = [IO.File]::ReadAllText((Join-Path $root 'webservices.orcamento.getCobraFrete.LSP'))
$caller = [IO.File]::ReadAllText((Join-Path $root 'webservices.frete.cotacaoOrcamento.lsp'))
function Assert-Rule($condition, $message) { if (-not $condition) { throw $message } }
$start = $legacy.IndexOf('  se (nIdMagento > 0)')
$end = $legacy.IndexOf('  getCobraFrete.SomFre', $start)
$business = $legacy.Substring($start, $end - $start).Replace('aSql_E120PED_CIFFOB', 'aCifFobOrc').Replace("`r`n", "`n").Trim()
Assert-Rule ($source.Replace("`r`n", "`n").Contains($business)) 'Commercial branches differ from supplied legacy'
Assert-Rule ($source -notmatch '\b(E120PED|E120IPD|NumPed|nParamNumPed)\b') 'Order dependency remains'
Assert-Rule ($source -notmatch '\b(INSERT|UPDATE|DELETE|HttpPost)\b') 'Modality service should only read'
Assert-Rule ($source -match 'SUM\(USU_QTDORC \* USU_PREUNI\)') 'Wrong amount basis'
Assert-Rule ($source -match 'nQtdItens = 0' -and $source -match 'nAchouOrc = 0') 'Missing document/item validation'
foreach ($cursor in @('xCursorCab', 'xCursorItens')) {
  foreach ($operation in @('SQL_Criar', 'SQL_AbrirCursor', 'SQL_FecharCursor', 'SQL_Destruir')) {
    Assert-Rule ($source.Contains("$operation($cursor)")) "Missing $operation for $cursor"
  }
  Assert-Rule ($source.Contains("SQL_UsarSQLSenior2($cursor, 1)")) 'Senior SQL 2 not enabled'
  foreach ($key in @('nParamCodEmp', 'nParamCodFil', 'nParamNumOrc')) {
    Assert-Rule ($source.Contains("SQL_DefinirInteiro($cursor, `"$key`", $key)")) "Missing consistent binding $key"
  }
}
Assert-Rule ($caller -match 'pedidoVendas\.getCobraFreteOrcamento wsGetModalidade') 'Caller still uses legacy port'
Assert-Rule ($caller -match 'wsGetModalidade.NumOrc = nNumOrc;' -and $caller -match 'wsGetModalidade.CodEmp = nCodEmp;') 'Caller omitted document key'
Assert-Rule ($caller -match 'Se \(wsGetModalidade.statusProcesso = 1\)') 'Caller ignores business failure'

# Regression model derived from the unchanged city groups; not an LSP runtime.
$joinvilleStart = $business.IndexOf('/*(Televendas) Joinville*/')
$citiesPR = @([regex]::Matches($business.Substring(0, $joinvilleStart), 'aParamCidEnt\s*=\s*"([^"]+)"') | ForEach-Object {$_.Groups[1].Value})
$citiesSC = @([regex]::Matches($business.Substring($joinvilleStart), 'aParamCidEnt\s*=\s*"([^"]+)"') | ForEach-Object {$_.Groups[1].Value})
function Get-ModalityModel($city, $branch, $amount, $magento, $cif) {
  if ($magento -gt 0) { if ($cif -eq 'C') { return '0' }; return '1' }
  if ($amount -gt 250 -and ($citiesPR -contains $city -or ($branch -eq 4 -and $citiesSC -contains $city))) { return '0' }
  if ($amount -gt 450) { return '0' }
  return '1'
}
$cases = @(
  @('CURITIBA',1,250,0,'C','1'), @('CURITIBA',1,250.01,0,'C','0'),
  @('JOINVILLE',4,250.01,0,'C','0'), @('JOINVILLE',1,250.01,0,'C','1'),
  @('OUTRA',1,450,0,'C','1'), @('OUTRA',1,450.01,0,'C','0'),
  @('OUTRA',1,1,123,'C','0'), @('CURITIBA',1,1000,123,'F','1'),
  @('SÃO JOSÉ DOS PINHAIS',1,251,0,'C','0'), @('JARAGUÁ DO SUL',4,251,0,'C','0')
)
foreach ($case in $cases) {
  $actual = Get-ModalityModel $case[0] $case[1] $case[2] $case[3] $case[4]
  Assert-Rule ($actual -eq $case[5]) "Unexpected modality: $case"
}
Write-Output 'OK: unchanged commercial rules, two quotation queries, caller contract and 10 boundary scenarios in model. Compile and test in Senior.'
