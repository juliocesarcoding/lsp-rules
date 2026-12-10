$ErrorActionPreference = 'Stop'
$sourcePath = Join-Path $PSScriptRoot '../webservices.frete.cotacaoOrcamento.lsp'
$source = [IO.File]::ReadAllText($sourcePath)
function Assert-Rule($condition, $message) {
  if (-not $condition) { throw $message }
}

# Lexical check only: this does not compile or execute Senior LSP.
$code = [Text.StringBuilder]::new()
$strings = [Collections.Generic.List[string]]::new()
$stack = [Collections.Generic.Stack[char]]::new()
for ($i = 0; $i -lt $source.Length; $i++) {
  $ch = $source[$i]
  if ($ch -eq '/' -and $i + 1 -lt $source.Length -and $source[$i + 1] -eq '*') {
    $end = $source.IndexOf('*/', $i + 2)
    Assert-Rule ($end -ge 0) 'Unterminated comment'
    $i = $end + 1
    [void]$code.Append(' ')
    continue
  }
  if ($ch -eq '"') {
    $text = [Text.StringBuilder]::new()
    $closed = $false
    for ($i++; $i -lt $source.Length; $i++) {
      if ($source[$i] -eq '\') {
        $i++
        Assert-Rule ($i -lt $source.Length) 'Incomplete string escape'
        if ($source[$i] -eq "`r" -or $source[$i] -eq "`n") {
          [void]$text.Append(' ')
        } else {
          [void]$text.Append($source[$i])
        }
      } elseif ($source[$i] -eq '"') {
        $closed = $true
        break
      } else {
        [void]$text.Append($source[$i])
      }
    }
    Assert-Rule $closed 'Unterminated string'
    $strings.Add($text.ToString())
    [void]$code.Append(' STRING ')
    continue
  }
  if ($ch -eq '{' -or $ch -eq '(') { $stack.Push($ch) }
  if ($ch -eq '}' -or $ch -eq ')') {
    Assert-Rule ($stack.Count -gt 0) 'Unexpected closing delimiter'
    $opening = $stack.Pop()
    Assert-Rule (($opening -eq '{' -and $ch -eq '}') -or ($opening -eq '(' -and $ch -eq ')')) 'Mismatched delimiter'
  }
  [void]$code.Append($ch)
}
Assert-Rule ($stack.Count -eq 0) 'Unclosed delimiter'
$plain = $code.ToString()
$queries = @($strings | Where-Object { $_ -match '^\s*(SELECT|INSERT|UPDATE|DELETE)\b' })
Assert-Rule ($queries.Count -ge 8) 'Expected query set missing'
foreach ($query in $queries) {
  Assert-Rule ($query -notmatch '(?i)\b(E120PED|E120IPD|USU_TCOTFRE|USU_TTMSLOGINT|USU_NUMPED)\b') 'Legacy order dependency in SQL'
  if ($query -match '(?i)\b(USU_TCOTFRE2|USU_T119OCT)\b') {
    foreach ($key in @('nCodEmp', 'nCodFil', 'nNumOrc')) {
      Assert-Rule ($query -match ":$key\b") "Missing quotation key filter: $key"
    }
  }
}
Assert-Rule ($source -notmatch 'SQL_UsarSQLSenior2\([^,]+,\s*0\)') 'SQL Senior 2 disabled'
Assert-Rule ($source -notmatch '\bcotacao\.NumPed|\bnNumPed\b') 'Order number used in new operation'
Assert-Rule ($source -notmatch 'Bearer\s+[A-Za-z0-9_-]{15,}') 'Embedded token'
Assert-Rule ($source -match 'USU_T119OCT\.USU_IDMAGENTO') 'Magento not read from quotation'
Assert-Rule ($source -match 'aStatus <> "CALCULADO"') 'Missing exact API status check'
Assert-Rule ($source -match 'Se \(aAchou <> "S"\)') 'Empty carrier list not checked'
Assert-Rule ($source -match 'DesfazerTransacao\(\)' -and $source -match 'FinalizarTransacao\(\)') 'Missing transaction outcome handling'
Assert-Rule ($source -match 'nCotaIndividual = 0\) e \(nNumOrc > 0') 'Individual quote persistence guard missing'
Assert-Rule ($source -match 'nStatusProcesso = 1\) e \(nCotaIndividual = 0\) e \(nQtdCotadas = 0') 'Unknown-only response accepted as persisted success'
Assert-Rule ($source -notmatch '=\s*cotacaoOrcamento\.Retorno\.') 'Output fields read as local variables'

$definitions = [regex]::Matches($plain, '(?im)^Definir\s+(?:Alfa|Numero|Data|Cursor)\s+(\w+)')
$duplicates = $definitions | ForEach-Object { $_.Groups[1].Value.ToLowerInvariant() } | Group-Object | Where-Object Count -gt 1
Assert-Rule (@($duplicates).Count -eq 0) 'Duplicate variable declarations'
$functions = [regex]::Matches($plain, '(?im)^Definir\s+Funcao\s+(\w+)\(\);')
foreach ($function in $functions) {
  $name = $function.Groups[1].Value
  Assert-Rule ($plain -match "(?im)^Funcao\s+$name\(\);\s*\{") "Function implementation missing: $name"
}
Write-Output "OK: lexical structure, $($queries.Count) SQL statements, quotation isolation, bindings, transaction guards and service contract."
Write-Output 'These checks do not replace compilation and integration tests in Senior/Lincros.'
