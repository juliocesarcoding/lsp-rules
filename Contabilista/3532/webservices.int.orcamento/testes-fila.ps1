# Executar no Windows. SQLite em memoria, sem conexao com o ERP.
$ErrorActionPreference = 'Stop'
if (-not ('OrcTeste.Base' -as [type])) {
Add-Type -Name Base -Namespace OrcTeste -MemberDefinition '
[System.Runtime.InteropServices.DllImport("winsqlite3.dll")] public static extern int sqlite3_open(string file, out System.IntPtr db);
[System.Runtime.InteropServices.DllImport("winsqlite3.dll")] public static extern int sqlite3_exec(System.IntPtr db,string sql,System.IntPtr cb,System.IntPtr arg,out System.IntPtr err);
[System.Runtime.InteropServices.DllImport("winsqlite3.dll")] public static extern int sqlite3_close(System.IntPtr db);
'
}
$db=[IntPtr]::Zero
if([OrcTeste.Base]::sqlite3_open(':memory:',[ref]$db)){throw 'SQLite'}
function testarComando([string]$sql){
  $errSql=[IntPtr]::Zero
  if([OrcTeste.Base]::sqlite3_exec($db,$sql,[IntPtr]::Zero,[IntPtr]::Zero,[ref]$errSql)){throw [Runtime.InteropServices.Marshal]::PtrToStringAnsi($errSql)}
}
try {
$src = Get-Content (Join-Path $PSScriptRoot 'webservices.int.orcamento.GravarOrcamento.lsp') -Raw -Encoding UTF8
$idx = Get-Content (Join-Path $PSScriptRoot 'indice-idempotencia.sql') -Raw
$idx=$idx.Substring($idx.IndexOf('CREATE UNIQUE INDEX'))
foreach($tab in 'OCT','OCI','INT','APV'){
  $stmt=[regex]::Match($src,'INSERT INTO USU_T119'+$tab+'[^"]+').Value.Replace('\','')
  if(!$stmt){throw $tab}
  $colunas=[regex]::Match($stmt,'\(([^)]+)\)').Groups[1].Value
  testarComando "CREATE TABLE USU_T119$tab ($colunas)"
  $stmt=$stmt.Replace(':aOrigem',"'INT'").Replace(':aIdeExt',"'X'").Replace(':nNumPed','0').Replace(':nNumOrc','@orc')
  $stmt=$stmt.Replace(':aUniMed',"'CX'")
  Set-Variable -Name "sql$tab" -Value ($stmt -replace ':\w+','1')
}
testarComando "$idx CREATE TABLE teste(n int NOT NULL CHECK(n=1));"
$etapas=@($sqlOCT,$sqlOCI,"UPDATE USU_T119OCT SET USU_SITORC='1'", $sqlINT,$sqlAPV)
foreach($falha in 0,1,2,3,4){
  testarComando 'BEGIN'
  foreach($etapa in $etapas[0..$falha]){testarComando ($etapa.Replace('@orc','17'))}
  testarComando 'ROLLBACK'
  foreach($tab in 'OCT','OCI','INT','APV'){testarComando "INSERT INTO teste SELECT COUNT(*)=0 FROM USU_T119$tab"}
}
testarComando 'BEGIN'
foreach($etapa in $etapas){testarComando ($etapa.Replace('@orc','18'))}
testarComando "COMMIT; INSERT INTO teste SELECT COUNT(*)=1 FROM USU_T119INT WHERE USU_SITINT='NP' AND USU_ORIINT='INT' AND USU_NUMPED=0"
testarComando "INSERT INTO teste SELECT COUNT(*)=1 FROM USU_T119OCI WHERE USU_NUMORC=18 AND USU_UNIMED='CX' AND USU_UNIVEN='CX'"
$rejeitou=$false
try {testarComando ($sqlINT.Replace('@orc','19'))} catch {if($_.Exception.Message -notmatch 'UNIQUE'){throw};$rejeitou=$true}
if(!$rejeitou){throw 'Duplicacao'}
foreach($origem in 'MAGENTO','WEBCONTA'){
  $entrada=$sqlINT.Replace('@orc','20').Replace("'INT'","'$origem'")
  testarComando $entrada
  $rejeitou=$false
  try {testarComando $entrada} catch {if($_.Exception.Message -notmatch 'UNIQUE'){throw};$rejeitou=$true}
  if(!$rejeitou){throw "Duplicacao em $origem"}
}
'OK - quatro INSERTs extraidos da porta, cinco reversoes, NP e indice exclusivo'
} finally {[void][OrcTeste.Base]::sqlite3_close($db)}
