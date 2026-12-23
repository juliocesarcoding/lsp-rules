# Simulação de orçamento em 23/12/2026

A [cópia do fonte anterior](SimularPedido.LSP.txt) tem o mesmo identificador Git do original antes da alteração, `fc33e8ff0499dd33cbac4d19bc345286602ebf81`. Este mapa registra as regras dos fontes. Não contém registros reais do ERP.

Para capturar os registros, usar [foto-orcamento.sql](foto-orcamento.sql) em uma sessão SQL*Plus nova com acesso de leitura, uma vez antes e outra depois da simulação. Informar as mesmas chaves e etapas diferentes. Os CSVs são locais e podem conter dados comerciais ou pessoais. Não os versionar.

## Conferência com o dicionário

As 600 colunas das quatro tabelas coincidem com o [sapiens.tbs](../../base_conhecimento/sapiens.tbs) fornecido. A máscara reproduz a definição local de exibição. Ela não determina a obrigatoriedade dos parâmetros nem as sugestões da porta.

- USU_T119OCI.USU_CODSTR usa U[3]. Manter os zeros à esquerda. USU_SITIPD é A[1] localmente e o retorno sitIpd é numérico. A simulação conserva a situação local.
- USU_T119PAR.USU_CHECTA aceita 7 posições e a documentação permite 14 no retorno. A gravação já verifica o comprimento. USU_T119OCT.USU_IDEEVT tem 38 posições e o retorno documentado pode ter 50. Esse retorno fica apenas em memória.

## Cobertura

| Tabela | Colunas na cópia | Enviava | Envia | Lia | Lê | Novas sugestões graváveis |
|---|---:|---:|---:|---:|---:|---:|
| USU_T119OCT | 284 | 35 | 96 | 100 | 220 | 75 |
| USU_T119OCI | 249 | 18 | 88 | 122 | 237 | 59 |
| USU_T119PAR | 47 | 0 | 7 | 42 | 42 | 0 |
| USU_T119OBS | 20 | 0 | 8 | 1 | 19 | 0 |

Os totais contam campos por grupo, inclusive as chaves lidas. TIPFAT e RESEST do cabeçalho continuam em camposUsuarioPedido, fora da contagem. O levantamento usa os INSERTs dos dois fluxos de duplicação para identificar as colunas e o [contrato público de pedidos](https://documentacao.senior.com.br/gestaoempresarialerp/5.10.4/webservices/com_senior_g5_co_mcm_ven_pedidos/) para os nomes de entrada e retorno. Conferir na porta instalada SimularPedidos_2 antes de publicar. A documentação atual descreve a versão 4. VLRPLI continua preservado conforme a definição local.

- **Inclusão** mostra o valor ou variável usado no INSERT inicial. A ausência de um valor indica que o INSERT analisado não o informa. As colunas podem receber dados por outros eventos. Os itens mostram a inclusão direta, rápida e por carrinho, nessa ordem, quando os valores diferem.
- **Cópias** mostra o que a duplicação normal e a com pedido gravam, nessa ordem. Igual indica cópia da própria coluna.
- **Entrada e retorno** informam os nomes na porta. O sinal + indica um mapeamento novo. O traço indica ausência de mapeamento direto. A leitura não garante que o serviço tenha devolvido um valor.
- **Destino** mostra a política de gravação. Sugestão completa apenas texto em branco, número zero ou nulo e data vazia. A derivação de um pedido já vinculado é preservada. Controles de edição, vínculos, senhas, aprovações e histórico de observações não são substituídos pelo retorno.
- Os totais de envio indicam campos mapeados. A regra omite numéricos opcionais sem valor e datas vazias. QtdVen e PreVen só seguem quando positivos. QtdPed e PreUni vêm da inclusão. O zero intencional do frete no cabeçalho permanece. Quando há desconto percentual, a regra omite vlrDsc. CodStr continua sendo enviado mesmo vazio.
- Apenas parcelas especiais são entradas. Parcelas automáticas permanecem resultado da simulação. Revalidar frete, impostos e descontos em duas simulações consecutivas para detectar reaplicação de valores anteriores.

## USU_T119OCT · pedido / retornoPedido

| Campo | Máscara TBS | Inclusão | Cópias | Entrada | Retorno | Destino |
|---|---|---|---|---|---|---|
| USU_CODEMP | `ZZZ9` | :nCodEmp | igual | codEmp | codEmp | Conferência |
| USU_CODFIL | `ZZZZ9` | :nCodFil | igual | codFil | codFil | Conferência |
| USU_NUMORC | `ZZ.ZZZ.ZZ9` | :nProxOrc | :nNovo | – | – | – |
| USU_ALTCFR | `A[1]` | 'N' | igual | – | – | – |
| USU_CIFFOB | `A[1]` | :aCifCabOrc | igual | cifFob | + cifFob | Sugestão |
| USU_CLICON | `ZZZ.ZZZ.ZZ9` | :nCliConOrc | igual | – | – | – |
| USU_CODCLI | `ZZZ.ZZZ.ZZ9` | :nCodCli | igual | codCli | + codCli | Só leitura |
| USU_CODCPG | `U[6]` | :aCodCpg | igual | codCpg | + codCpg | Sugestão |
| USU_CODFPG | `Z9` | :nCodFpg | igual | codFpg | + codFpg | Sugestão |
| USU_CODREP | `ZZZ.ZZZ.ZZ9` | :nRepCabOrc | igual | codRep | + codRep | Sugestão |
| USU_CODROE | `U[3]` | – | igual | + codRoe | + codRoe | Sugestão |
| USU_CODTRA | `ZZZ.ZZZ.ZZ9` | :nTraCabOrc | igual | codTra | + codTra | Sugestão |
| USU_DATCAR | `DD/MM/YYYY` | – | DATE '1900-12-31' | – | – | – |
| USU_DATEMI | `DD/MM/YYYY` | :dDatSis | igual | datEmi | + datEmi | Sugestão |
| USU_DATPRV | `DD/MM/YYYY` | – | igual | datPrv | + datPrv | Sugestão |
| USU_EMAREQ | `A[200]` | – | igual | – | – | – |
| USU_FATPDV | `A[1]` | – | igual | – | – | – |
| USU_FILORI | `ZZZZ9` | – | igual | – | – | – |
| USU_HOREMI | `hh:mm` | :nHorSis | igual | horEmi | + horEmi | Sugestão |
| USU_IDESIS | `A[3]` | – | igual | – | – | – |
| USU_IDMAGENTO | `Z.ZZZ.ZZZ.ZZ9` | – | igual | – | – | – |
| USU_MARABS | `#-#ZZZZ9,99` | – | igual | – | – | – |
| USU_NROPRO | `Z[8]9` | – | igual | – | – | – |
| USU_OBSORC | `A[999]` | – | igual | obsPed | + obsPed | Sugestão |
| USU_ORCCLI | `A[20]` | – | igual | – | – | – |
| USU_ORCORI | `ZZ.ZZZ.ZZ9` | – | igual | – | – | – |
| USU_ORCBLO | `A[1]` | – | 'N' | – | – | – |
| USU_ORCINT | `A[8]` | – | igual | – | – | – |
| USU_RESEST | `A[1]` | 'N' | igual | Personalizado | – | – |
| USU_SEQENT | `ZZ.ZZ9` | – | igual | seqEnt | + seqEnt | Sugestão |
| USU_SITORC | `A[1]` | :nSitOrc | '1' | – | – | – |
| USU_SOMFRE | `LsimNAo` | :aSomaCabOrc | igual | somFre | + somFre | Sugestão |
| USU_TEMPAR | `A[1]` | 'N' | igual | temPar | + temPar | Só leitura |
| USU_TIPFAT | `A[2]` | :aTipFatOrc | igual | Personalizado | – | – |
| USU_TIPLIG | `A[1]` | 'A' | igual | – | – | – |
| USU_TNSPRO | `A[5]` | :aTnsCabOrc | igual | tnsPro | + tnsPro | Sugestão |
| USU_VLRDPR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDpr | Grava |
| USU_VLRFRD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | :nFrdCabOrc | igual | vlrFrd | vlrFrd | Grava |
| USU_VLRFRE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | :nFreCabOrc | igual | vlrFre | vlrFre | Grava |
| USU_VLRORI | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrOri | Grava |
| USU_VLRLIQ | `#-#Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | 0 | – | vlrLiq | Grava |
| USU_DATGER | `DD/MM/YYYY` | :dDatSis | igual | – | + datGer | Só leitura |
| USU_HORGER | `hh:mm` | :nHorSis | igual | – | + horGer | Só leitura |
| USU_USUGER | `Z[9]9` | :nCodUsu | igual | – | + usuGer | Só leitura |
| USU_NUMPED | `Z[7]9` | – | 0 / igual | + numPed | + numPed | Só leitura |
| USU_TIPPED | `9[1]` | 1 | igual | tipPed | + tipPed | Sugestão |
| USU_PRCPED | `9[2]` | 1 | igual | – | + prcPed | Sugestão |
| USU_HORPRV | `hh:mm` | – | igual | + horPrv | + horPrv | Sugestão |
| USU_OBSPED | `A[999]` | – | igual | – | – | – |
| USU_CATCLI | `ZZ9` | 0 | igual | catCli | + catCli | Sugestão |
| USU_QTDVPF | `ZZ9` | – | igual | – | qtdVpf | Grava |
| USU_QTDMFP | `ZZ9` | – | igual | – | qtdMfp | Grava |
| USU_INDAGR | `A[1]` | – | igual | – | + indAgr | Sugestão |
| USU_SEQCOB | `ZZ.ZZ9` | – | igual | + seqCob | + seqCob | Sugestão |
| USU_SEQCTO | `ZZ.ZZ9` | – | igual | + seqCto | + seqCto | Sugestão |
| USU_PEDCLI | `A[20]` | – | igual | pedCli | + pedCli | Sugestão |
| USU_SEQROE | `ZZZ9` | – | igual | + seqRoe | + seqRoe | Sugestão |
| USU_CODMOE | `U[3]` | :aCodMoe | igual | codMoe | + codMoe | Sugestão |
| USU_CODMCP | `U[3]` | – | igual | + codMcp | codMcp | Grava |
| USU_DATMFP | `DD/MM/YYYY` | – | igual | + datMfp | + datMfp | Sugestão |
| USU_COTMFP | `ZZZ.ZZZ.ZZ9,99` | – | igual | + cotMfp | cotMfp | Grava |
| USU_DATMOE | `DD/MM/YYYY` | – | igual | + datMoe | + datMoe | Sugestão |
| USU_COTMOE | `ZZZ.ZZZ.ZZ9,99` | – | igual | + cotMoe | cotMoe | Grava |
| USU_FECMOE | `A[1]` | – | igual | + fecMoe | fecMoe | Grava |
| USU_CODFCR | `U[3]` | – | igual | + codFcr | + codFcr | Sugestão |
| USU_DATFCR | `DD/MM/YYYY` | – | igual | + datFcr | + datFcr | Sugestão |
| USU_PGTANT | `A[1]` | 'N' | igual | pgtAnt | + pgtAnt | Sugestão |
| USU_QTDABE | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdAbe | Só leitura |
| USU_QTDAEN | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdAen | Só leitura |
| USU_CODRED | `ZZZ.ZZZ.ZZ9` | – | igual | + codRed | + codRed | Sugestão |
| USU_CODVIA | `U[3]` | – | igual | + codVia | + codVia | Sugestão |
| USU_PLAVEI | `U[10]` | – | igual | + plaVei | + plaVei | Sugestão |
| USU_VLRFUM | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrFum | Grava |
| USU_QTDFRE | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | + qtdFre | + qtdFre | Sugestão |
| USU_FORFRE | `ZZZ.ZZZ.ZZ9` | – | igual | + forFre | + forFre | Sugestão |
| USU_VLRSEG | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | vlrSeg | vlrSeg | Grava |
| USU_VLREMB | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | vlrEmb | vlrEmb | Grava |
| USU_VLRENC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | vlrEnc | vlrEnc | Grava |
| USU_VLROUT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | vlrOut | vlrOut | Grava |
| USU_VLRDAR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | vlrDar | vlrDar | Grava |
| USU_VLROUD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | vlrOud | vlrOud | Grava |
| USU_PERDS1 | `ZZ9,99` | – | igual | perDs1 | perDs1 | Grava |
| USU_PERDS2 | `ZZ9,99` | – | igual | perDs2 | perDs2 | Grava |
| USU_PERDS3 | `ZZ9,99` | – | igual | perDs3 | perDs3 | Grava |
| USU_PERDS4 | `ZZ9,99` | – | igual | perDs4 | perDs4 | Grava |
| USU_VLRBPR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBpr | Grava |
| USU_VLRBSE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBse | Grava |
| USU_VLRDSE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDse | Grava |
| USU_VLRDS1 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs1 | Grava |
| USU_VLRDS2 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs2 | Grava |
| USU_VLRDS3 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs3 | Grava |
| USU_VLRDS4 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs4 | Grava |
| USU_VLROFE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrOfe | Grava |
| USU_VLRDZF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDzf | Grava |
| USU_VLRBIP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBip | Grava |
| USU_VLRIPI | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIpi | Grava |
| USU_VLRBIC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBic | Grava |
| USU_VLRICM | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIcm | Grava |
| USU_VLRBSI | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBsi | Grava |
| USU_VLRSIC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrSic | Grava |
| USU_VLRBSP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBsp | Grava |
| USU_VLRSTP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrStp | Grava |
| USU_VLRBSC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBsc | Grava |
| USU_VLRSTC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrStc | Grava |
| USU_VLRBIS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBis | Grava |
| USU_VLRISS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIss | Grava |
| USU_VLRBIR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBir | Grava |
| USU_VLRIRF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIrf | Grava |
| USU_VLRBIN | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBin | Grava |
| USU_VLRINS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIns | Grava |
| USU_VLRBCO | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBco | Grava |
| USU_VLRCOM | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrCom | Grava |
| USU_VLRLPR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrLpr | Grava |
| USU_VLRLSE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrLse | Grava |
| USU_VLRLOU | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrLou | Grava |
| USU_VLRFIN | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrFin | Grava |
| USU_VLRADT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrAdt | vlrAdt | Grava |
| USU_QTDORI | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | qtdOri | Grava |
| USU_CODPOR | `U[4]` | – | igual | + codPor | + codPor | Sugestão |
| USU_CODCRT | `U[2]` | – | igual | + codCrt | + codCrt | Sugestão |
| USU_SITPED | `9[1]` | – | igual | – | + sitPed | Só leitura |
| USU_CODMOT | `ZZZ.ZZ9` | – | igual | + codMot | + codMot | Sugestão |
| USU_OBSMOT | `A[999]` | – | igual | + obsMot | + obsMot | Sugestão |
| USU_PEDBLO | `A[1]` | – | igual | + pedBlo | + pedBlo | Só leitura |
| USU_USUBLO | `Z[9]9` | – | igual | – | + usuBlo | Só leitura |
| USU_DATBLO | `DD/MM/YYYY` | – | igual | – | + datBlo | Só leitura |
| USU_HORBLO | `hh:mm` | – | igual | – | + horBlo | Só leitura |
| USU_INDSIG | `A[1]` | – | igual | – | + indSig | Sugestão |
| USU_VERCAL | `ZZZ9` | – | igual | – | + verCal | Só leitura |
| USU_HORINI | `hh:mm` | – | igual | – | + horIni | Só leitura |
| USU_HORFIM | `hh:mm` | – | igual | – | + horFim | Só leitura |
| USU_PERFRE | `ZZ9,99` | – | igual | + perFre | perFre | Grava |
| USU_PERSEG | `ZZ9,99` | – | igual | + perSeg | perSeg | Grava |
| USU_PEREMB | `ZZ9,99` | – | igual | + perEmb | perEmb | Grava |
| USU_PERENC | `ZZ9,99` | – | igual | + perEnc | perEnc | Grava |
| USU_PEROUT | `ZZ9,99` | – | igual | + perOut | perOut | Grava |
| USU_CODSAC | `9[14]` | – | igual | + codSac | + codSac | Sugestão |
| USU_DOCIDESAC | `UU.UUU.UUU/UUUU-UU` | – | igual | – | + docIdeSac | Sugestão |
| USU_CODOPE | `ZZZ.ZZZ.ZZ9` | – | igual | + codOpe | + codOpe | Sugestão |
| USU_CODVEN | `ZZZ.ZZZ.ZZ9` | – | igual | + codVen | + codVen | Sugestão |
| USU_PEDPAL | `ZZZ.ZZZ.ZZ9` | – | igual | + pedPal | + pedPal | Sugestão |
| USU_ACEPAR | `A[1]` | 'S' | igual | acePar | + acePar | Sugestão |
| USU_PEROF1 | `ZZ9,99` | – | igual | + perOf1 | perOf1 | Grava |
| USU_PEROF2 | `ZZ9,99` | – | igual | + perOf2 | perOf2 | Grava |
| USU_USUFEC | `Z[9]9` | – | igual | – | + usuFec | Só leitura |
| USU_DATFEC | `DD/MM/YYYY` | – | igual | – | + datFec | Só leitura |
| USU_HORFEC | `hh:mm` | – | igual | – | + horFec | Só leitura |
| USU_CLIREL | `ZZZ.ZZZ.ZZ9` | – | igual | + cliRel | + cliRel | Sugestão |
| USU_VLRBCL | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBcl | Grava |
| USU_VLRCSL | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrCsl | Grava |
| USU_VLRBPT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBpt | Grava |
| USU_VLRPIT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrPit | Grava |
| USU_VLRBCT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBct | Grava |
| USU_VLRCRT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrCrt | Grava |
| USU_VLRBOR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBor | Grava |
| USU_VLROUR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrOur | Grava |
| USU_CODMAR | `U[10]` | – | igual | + codMar | codMar | Grava |
| USU_CODSRO | `U[3]` | – | igual | + codSro | + codSro | Sugestão |
| USU_FILFAT | `ZZZZ9` | – | igual | – | + filFat | Sugestão |
| USU_CODCDI | `ZZ9` | – | igual | + codCdi | + codCdi | Sugestão |
| USU_CODLIP | `U[5]` | – | igual | + codLip | + codLip | Sugestão |
| USU_CEPFRE | `9[5]-999` | – | igual | + cepFre | + cepFre | Sugestão |
| USU_VLRRIS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrRis | Grava |
| USU_ANAEMB | `A[1]` | – | igual | – | + anaEmb | Sugestão |
| USU_NUMEMP | `A[20]` | – | igual | – | + numEmp | Sugestão |
| USU_QTDANE | `ZZZ.ZZZ.ZZ9` | – | igual | – | + qtdAne | Só leitura |
| USU_DATAGE | `DD/MM/YYYY` | – | igual | + datAge | + datAge | Sugestão |
| USU_FILNCO | `ZZZZ9` | – | igual | – | + filNco | Só leitura |
| USU_SNFNCO | `U[3]` | – | igual | – | + snfNco | Só leitura |
| USU_NUMNCO | `ZZZ.ZZZ.ZZ9` | – | igual | – | + numNco | Só leitura |
| USU_EXPWMS | `9[1]` | – | igual | – | + expWms | Só leitura |
| USU_VLRBPF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBpf | Grava |
| USU_VLRPIF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrPif | Grava |
| USU_VLRBCF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBcf | Grava |
| USU_VLRCFF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrCff | Grava |
| USU_CODAPC | `ZZZ.ZZZ.ZZ9` | – | igual | – | + codApc | Só leitura |
| USU_QTDITP | `ZZZ9` | – | igual | – | qtdItp | Grava |
| USU_QTDITS | `ZZZ9` | – | igual | – | qtdIts | Grava |
| USU_PERDS5 | `ZZ9,99` | – | igual | perDs5 | perDs5 | Grava |
| USU_VLRDS5 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs5 | Grava |
| USU_ROTANX | `Z9` | – | igual | – | + rotAnx | Só leitura |
| USU_NUMANX | `Z.ZZZ.ZZZ.ZZ9` | – | igual | – | + numAnx | Só leitura |
| USU_NUMNSU | `Z[9]9` | – | igual | – | + numNsu | Só leitura |
| USU_DATNSU | `DD/MM/YYYY` | – | igual | – | + datNsu | Só leitura |
| USU_HORNSU | `hh:mm` | – | igual | – | + horNsu | Só leitura |
| USU_INDEXP | `9[1]` | – | igual | – | + indExp | Só leitura |
| USU_FATPED | `9[1]` | – | igual | + fatPed | + fatPed | Sugestão |
| USU_QTDBPF | `ZZZ.ZZZ.ZZZ.ZZ9,999` | – | igual | – | qtdBpf | Grava |
| USU_QTDBCF | `ZZZ.ZZZ.ZZZ.ZZ9,999` | – | igual | – | qtdBcf | Grava |
| USU_QTDBIP | `ZZZ.ZZZ.ZZZ.ZZ9,999` | – | igual | – | qtdBip | Grava |
| USU_NUMCES | `Z.ZZZ.ZZZ.ZZ9` | – | igual | – | + numCes | Só leitura |
| USU_VENCAL | `A[1]` | – | igual | – | + venCal | Sugestão |
| USU_DESDEF | `U[40]` | – | igual | – | + desDef | Sugestão |
| USU_ANOVEI | `U[10]` | – | igual | – | + anoVei | Sugestão |
| USU_NUMREN | `A[20]` | – | igual | – | + numRen | Sugestão |
| USU_DESMOD | `U[20]` | – | igual | – | + desMod | Sugestão |
| USU_TIPDAV | `9[1]` | – | igual | – | + tipDav | Sugestão |
| USU_VLRECF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrEcf | vlrEcf | Grava |
| USU_PERECF | `ZZ9,99` | – | igual | + perEcf | perEcf | Grava |
| USU_TEMAVA | `U[1]` | – | igual | + temAva | + temAva | Sugestão |
| USU_CODTAB | `U[4]` | – | igual | + codTab | + codTab | Sugestão |
| USU_SENAPR | `U[50]` | – | igual | – | + senApr | Só leitura |
| USU_USUAPR | `Z[9]9` | – | igual | + usuApr | + usuApr | Só leitura |
| USU_DATAPR | `DD/MM/YYYY` | – | igual | + datApr | + datApr | Só leitura |
| USU_HORAPR | `hh:mm` | – | igual | + horApr | + horApr | Só leitura |
| USU_SITPAC | `9[2]` | – | igual | + sitPac | + sitPac | Só leitura |
| USU_USUPAC | `Z[9]9` | – | igual | – | + usuPac | Só leitura |
| USU_QTDPAC | `Z9` | – | igual | – | + qtdPac | Sugestão |
| USU_CODSAF | `U[10]` | – | igual | – | + codSaf | Sugestão |
| USU_DATPRE | `DD/MM/YYYY` | – | igual | – | + datPre | Sugestão |
| USU_INDPRE | `A[1]` | – | igual | + indPre | + indPre | Sugestão |
| USU_CURMIL | `A[50]` | – | igual | – | + curMil | Sugestão |
| USU_BASIDF | `Z[12]9,99` | – | igual | – | basIdf | Grava |
| USU_VLRIDF | `Z[12]9,99` | – | igual | – | vlrIdf | Grava |
| USU_SITMES | `9[1]` | – | igual | – | + sitMes | Só leitura |
| USU_VLRICD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIcd | Grava |
| USU_MOTWMS | `ZZZ.ZZ9` | – | igual | – | + motWms | Sugestão |
| USU_TIPENT | `9[1]` | – | igual | – | + tipEnt | Sugestão |
| USU_FORENT | `A[1]` | – | igual | – | + forEnt | Sugestão |
| USU_SEQHAS | `ZZZ.ZZZ.ZZ9` | – | igual | – | + seqHas | Só leitura |
| USU_EQFIMP | `ZZ9` | – | igual | – | + eqfImp | Só leitura |
| USU_COOIMP | `ZZZ.ZZZ.ZZ9` | – | igual | – | + cooImp | Só leitura |
| USU_CROECF | `ZZZ.ZZ9` | – | igual | – | + croEcf | Só leitura |
| USU_VLRTOT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrTot | Grava |
| USU_NUMINT | `A[20]` | – | igual | + numInt | + numInt | Só leitura |
| USU_IDEEVT | `A[38]` | – | igual | – | + ideEvt | Só leitura |
| USU_VLRIOR | `Z[12]9,99` | – | igual | – | vlrIor | Grava |
| USU_VLRBDE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBde | Grava |
| USU_VLRIDE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIde | Grava |
| USU_BASFCP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | basFcp | Grava |
| USU_VLRFCP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrFcp | Grava |
| USU_BSTFCP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | bstFcp | Grava |
| USU_VSTFCP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vstFcp | Grava |
| USU_ICMBFC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | icmBfc | Grava |
| USU_ICMVFC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | icmVfc | Grava |
| USU_CEPINI | `9[5]-999` | – | igual | + cepIni | – | – |
| USU_CEPFIM | `9[5]-999` | – | igual | + cepFim | – | – |
| USU_INDITM | `U[1]` | – | igual | + indItm | + indItm | Sugestão |
| USU_CODITM | `ZZZ9` | – | igual | + codItm | + codItm | Sugestão |
| USU_CGCITM | `99.999.999/9999-99` | – | igual | + cgcItm | + cgcItm | Sugestão |
| USU_DOCIDEITM | `UU.UUU.UUU/UUUU-UU` | – | igual | + docIdeItm | + docIdeItm | Sugestão |
| USU_CADITM | `A[60]` | – | igual | + cadItm | + cadItm | Sugestão |
| USU_IDEEXT | `Z[8]9` | – | igual | – | – | – |
| USU_IDCEXT | `ZZZ.ZZZ.ZZ9` | – | igual | – | – | – |
| USU_CTREXT | `A[20]` | – | igual | – | – | – |
| USU_CODINT | `Z9` | – | igual | – | – | – |
| USU_INDPAC | `A[1]` | – | igual | – | – | – |
| USU_VDIFCS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_EFIFCS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_VICSDT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_REIFCX | `ZZ9` | – | igual | – | – | – |
| USU_QTMBIC | `ZZ.ZZZ.ZZZ.ZZ9,9999` | – | igual | – | – | – |
| USU_VMOICM | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_QTMBIR | `ZZ.ZZZ.ZZZ.ZZ9,9999` | – | igual | – | – | – |
| USU_VMOICR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_QTMBIF | `ZZ.ZZZ.ZZZ.ZZ9,9999` | – | igual | – | – | – |
| USU_VMOICF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_QTMBID | `ZZ.ZZZ.ZZZ.ZZ9,9999` | – | igual | – | – | – |
| USU_VMOICD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_TIPGUA | `9[1]` | – | igual | – | – | – |
| USU_UFGUIA | `U[2]` | – | igual | – | – | – |
| USU_SERGUI | `A[9]` | – | igual | – | – | – |
| USU_NUMGUI | `Z[8]9` | – | igual | – | – | – |
| USU_IDESAC | `A[38]` | – | igual | – | – | – |
| USU_CODIMO | `U[20]` | – | igual | – | – | – |
| USU_CODOBR | `U[20]` | – | igual | – | – | – |
| USU_IMOCLI | `U[20]` | – | igual | – | – | – |
| USU_TPOGOV | `9[1]` | – | igual | – | – | – |
| USU_INDSPF | `A[1]` | – | igual | – | – | – |
| USU_CODIOP | `U[6]` | – | igual | – | – | – |
| USU_CODDES | `ZZZ.ZZZ.ZZ9` | – | igual | – | – | – |
| USU_VLRPLI | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_PEDORI | `ZZ.ZZZ.ZZ9` | – | igual | – | – | – |
| USU_PROTMS | `A[30]` | – | igual | – | – | – |
| USU_CATTEF | `U[100]` | – | igual | – | – | – |
| USU_NSUTEF | `U[100]` | – | igual | – | – | – |
| USU_PEDINT | `A[20]` | – | igual | – | – | – |
| USU_ENTITYID | `Z.ZZZ.ZZZ.ZZ9` | – | igual | – | – | – |
| USU_PEDLOJ | `A[1]` | – | igual | – | – | – |
| USU_PEDCON | `A[1]` | – | igual | – | – | – |
| USU_IDSNOWLINK | `A[30]` | – | igual | – | – | – |
| USU_PEDWMW | `A[15]` | – | igual | – | – | – |
| USU_ORIWMW | `U[1]` | – | igual | – | – | – |
| USU_PROFEC | `A[1]` | – | igual | – | – | – |

## USU_T119OCI · itemProduto / retornoItemProduto

| Campo | Máscara TBS | Inclusão | Cópias | Entrada | Retorno | Destino |
|---|---|---|---|---|---|---|
| USU_CODEMP | `ZZZ9` | :nCodEmp | igual | – | codEmp | Conferência |
| USU_CODFIL | `ZZZZ9` | :nCodFil | igual | – | codFil | Conferência |
| USU_NUMORC | `ZZ.ZZZ.ZZ9` | :nNumOrc | :nNovo | – | – | – |
| USU_SEQIPD | `ZZZ9` | :nSeqItem | igual | seqIpd | seqIpd | Conferência |
| USU_CODPRO | `U[14]` | :aCodPro | igual | codPro | codPro | Conferência |
| USU_CODDER | `U[7]` | ' ' | igual | codDer | + codDer | Sugestão |
| USU_CODDEP | `U[10]` | :aCodDep | igual | codDep | + codDep | Sugestão |
| USU_CODTPR | `U[4]` | :aCodTpr | igual | codTpr | + codTpr | Sugestão |
| USU_CPLIPC | `A[250]` | :aCplIpc | igual | cplIpd | + cplIpd | Sugestão |
| USU_DEPORI | `A[10]` | – | igual | – | – | – |
| USU_QTDORC | `9[14]` | :nQtdOrc | igual | qtdPed | + qtdPed | Só leitura |
| USU_QTDABE | `9[14]` | :nQtdOrc | igual | – | + qtdAbe | Só leitura |
| USU_QTDCAN | `9[14]` | – | igual | + qtdCan | + qtdCan | Só leitura |
| USU_QTDVEN | `9[14]` | – | igual | + qtdVen | + qtdVen | Só leitura |
| USU_ICMADE | `ZZ9,99` | – | igual | + icmAde | icmAde | Grava |
| USU_ICMVDE | `9[15]` | – | igual | + icmVde | icmVde | Grava |
| USU_ORCCLI | `A[20]` | – | igual | – | – | – |
| USU_PERCFF | `Z.ZZ9,9999` | – | igual | + perCff | perCff | Grava |
| USU_PERDIF | `ZZ9,9999` | – | igual | – | perDif | Grava |
| USU_PERICM | `ZZ9,99` | – | igual | + perIcm | perIcm | Grava |
| USU_PERIDF | `ZZ9,99` | – | igual | – | perIdf | Grava |
| USU_PERMAR | `#-#ZZZ.ZZ9,9999` | – | igual | – | – | – |
| USU_PERPIF | `Z.ZZ9,9999` | – | igual | + perPif | perPif | Grava |
| USU_PRECUS | `Z.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_PREUNI | `#-#ZZ.ZZZ.ZZZ.ZZ9,9999` | :nPreUni | igual | preUni | preUni | Grava |
| USU_SEQPCL | `A[10]` | :aSeqPcl | igual | seqPcl | + seqPcl | Sugestão |
| USU_TAXFIN | `ZZ.ZZ9,99` | – | igual | – | – | – |
| USU_SITIPD | `A[1]` | '1' | '1' | – | + sitIpd | Só leitura |
| USU_ULTPRE | `ZZZ.ZZZ.ZZZ.ZZ9,99` | :nUltPre | igual | – | – | – |
| USU_VLRBIC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBic | Grava |
| USU_VLRCFF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrCff | Grava |
| USU_VLRDAR | `#-#Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrDar | vlrDar | Grava |
| USU_VLRDS1 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs1 | Grava |
| USU_VLRDS2 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs2 | Grava |
| USU_VLRDS3 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs3 | Grava |
| USU_VLRDS4 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs4 | Grava |
| USU_VLRDS5 | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDs5 | Grava |
| USU_VLRDSC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | vlrDsc | vlrDsc | Grava |
| USU_VLRENC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrEnc | vlrEnc | Grava |
| USU_VLRFRD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrFrd | vlrFrd | Grava |
| USU_VLRFRE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrFre | vlrFre | Grava |
| USU_VLRICM | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIcm | Grava |
| USU_VLROUT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrOut | vlrOut | Grava |
| USU_VLRPIF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrPif | Grava |
| USU_VLRSEG | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrSeg | vlrSeg | Grava |
| USU_TNSPRO | `U[5]` | :aRetTns | igual | tnsPro | + tnsPro | Sugestão |
| USU_PEDCLI | `A[20]` | :aPedCli | igual | pedCli | + pedCli | Sugestão |
| USU_PEDPRV | `U[1]` | – | igual | – | + pedPrv | Só leitura |
| USU_CODFAM | `U[6]` | – | igual | – | codFam | Grava |
| USU_CODTIC | `U[3]` | – | igual | + codTic | codTic | Grava |
| USU_CODTRD | `U[3]` | – | igual | + codTrd | codTrd | Grava |
| USU_CODTST | `U[3]` | – | igual | + codTst | codTst | Grava |
| USU_CODSTP | `U[3]` | – | igual | + codStp | codStp | Grava |
| USU_CODSTC | `U[3]` | – | igual | + codStc | codStc | Grava |
| USU_CODLOT | `U[50]` | – | igual | + codLot | + codLot | Sugestão |
| USU_RESEST | `A[1]` | – | igual | + resEst | + resEst | Sugestão |
| USU_QTDPED | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | – | – |
| USU_QTDAEN | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdAen | Só leitura |
| USU_QTDPOC | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdPoc | Só leitura |
| USU_QTDFAT | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdFat | Só leitura |
| USU_QTDRAE | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdRae | Só leitura |
| USU_QTDNLP | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdNlp | Só leitura |
| USU_QTDRES | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdRes | Só leitura |
| USU_UNIMED | `U[3]` | :aUniMed | igual | uniMed | + uniMed | Sugestão |
| USU_CODMCP | `U[3]` | – | igual | + codMcp | codMcp | Grava |
| USU_DATMFP | `DD/MM/YYYY` | – | igual | + datMfp | + datMfp | Sugestão |
| USU_COTMFP | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | + cotMfp | cotMfp | Grava |
| USU_DATMOE | `DD/MM/YYYY` | – | igual | + datMoe | + datMoe | Sugestão |
| USU_COTMOE | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | + cotMoe | cotMoe | Grava |
| USU_FECMOE | `A[1]` | – | igual | + fecMoe | fecMoe | Grava |
| USU_CODMOE | `U[3]` | – | igual | + codMoe | codMoe | Grava |
| USU_PREFIX | `A[1]` | – | igual | + preFix | preFix | Grava |
| USU_PERDSC | `ZZ9,99` | – | igual | perDsc | perDsc | Grava |
| USU_PEROFE | `ZZ.ZZ9,9[5]` | – | igual | perOfe | perOfe | Grava |
| USU_PERACR | `ZZ.ZZ9,9[5]` | – | igual | perAcr | perAcr | Grava |
| USU_PERIPI | `Z.ZZ9,9999` | – | igual | + perIpi | perIpi | Grava |
| USU_PERCOM | `ZZ9,99` | – | igual | + perCom | perCom | Grava |
| USU_DATENT | `DD/MM/YYYY` | – | igual | datEnt | + datEnt | Sugestão |
| USU_DATANE | `DD/MM/YYYY` | – | igual | – | + datAne | Sugestão |
| USU_DATPOC | `DD/MM/YYYY` | – | igual | – | + datPoc | Sugestão |
| USU_CODPVP | `U[8]` | – | igual | – | + codPvp | Sugestão |
| USU_NUMPRJ | `ZZ.ZZZ.ZZ9` | – | igual | + numPrj | + numPrj | Sugestão |
| USU_CODFPJ | `ZZZ9` | – | igual | + codFpj | + codFpj | Sugestão |
| USU_CTAFIN | `Z.ZZZ.ZZ9` | – | igual | + ctaFin | + ctaFin | Sugestão |
| USU_CTARED | `Z.ZZZ.ZZ9` | – | igual | + ctaRed | + ctaRed | Sugestão |
| USU_CODCCU | `U[9]` | – | igual | + codCcu | + codCcu | Sugestão |
| USU_VLREMB | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrEmb | vlrEmb | Grava |
| USU_VLROUD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + vlrOud | vlrOud | Grava |
| USU_VLRBRU | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBru | Grava |
| USU_VLROFE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrOfe | Grava |
| USU_VLRDZF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrDzf | Grava |
| USU_VLRBIP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBip | Grava |
| USU_VLRIPI | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIpi | Grava |
| USU_VLRBSI | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBsi | Grava |
| USU_VLRICS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIcs | Grava |
| USU_VLRBSP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBsp | Grava |
| USU_VLRSTP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrStp | Grava |
| USU_VLRBSC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBsc | Grava |
| USU_VLRSTC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrStc | Grava |
| USU_VLRBCO | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBco | Grava |
| USU_VLRCOM | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrCom | Grava |
| USU_VLRLPR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrLpr | Grava |
| USU_VLRLOU | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrLou | Grava |
| USU_VLRLIQ | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrLiq | Grava |
| USU_VLRFIN | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrFin | Grava |
| USU_CODMOT | `ZZZ.ZZ9` | – | igual | + codMot | + codMot | Sugestão |
| USU_OBSMOT | `A[250]` | – | igual | + obsMot | + obsMot | Sugestão |
| USU_GERNEC | `9[1]` | – | igual | – | + gerNec | Sugestão |
| USU_GERCGA | `A[1]` | – | igual | – | + gerCga | Sugestão |
| USU_RESMAN | `A[1]` | – | igual | – | + resMan | Sugestão |
| USU_INDAED | `A[1]` | – | igual | – | + indAed | Sugestão |
| USU_NUMCTR | `ZZZ.ZZ9` | – | igual | – | + numCtr | Só leitura |
| USU_DATCPT | `MM/YYYY` | – | igual | – | + datCpt | Sugestão |
| USU_SEQCVP | `ZZZ9` | – | igual | + seqCvp | + seqCvp | Só leitura |
| USU_USUGER | `Z[9]9` | – | igual | – | + usuGer | Só leitura |
| USU_DATGER | `DD/MM/YYYY` | – | igual | + datGer | + datGer | Só leitura |
| USU_HORGER | `hh:mm` | – | igual | – | + horGer | Só leitura |
| USU_QTDPPF | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | – | + qtdPpf | Só leitura |
| USU_CMPKIT | `A[1]` | – | igual | + cmpKit | + cmpKit | Sugestão |
| USU_FILOCP | `ZZZZ9` | – | igual | – | + filOcp | Só leitura |
| USU_NUMOCP | `ZZ.ZZZ.ZZ9` | – | igual | – | + numOcp | Só leitura |
| USU_SEQIPO | `ZZZ9` | – | igual | – | + seqIpo | Só leitura |
| USU_UNIVEN | `U[3]` | – | igual | + uniVen | uniVen | Grava |
| USU_PREVEN | `ZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + preVen | preVen | Grava |
| USU_PREBRU | `ZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + preBru | preBru | Grava |
| USU_FILCTR | `ZZZZ9` | – | igual | – | + filCtr | Só leitura |
| USU_CTRCVS | `ZZZ.ZZZ.ZZ9` | – | igual | – | + ctrCvs | Só leitura |
| USU_CPTCVS | `MM/YYYY` | – | igual | – | + cptCvs | Só leitura |
| USU_SEQCVS | `ZZ9` | – | igual | – | + seqCvs | Só leitura |
| USU_CODAVC | `ZZZ.ZZZ.ZZ9` | – | igual | – | + codAvc | Sugestão |
| USU_CODFXA | `U[15]` | – | igual | – | + codFxa | Sugestão |
| USU_CODPGR | `U[5]` | – | igual | – | + codPgr | Sugestão |
| USU_IDXGRD | `ZZZ.ZZ9` | – | igual | – | + idxGrd | Sugestão |
| USU_CODMAR | `U[10]` | – | igual | – | codMar | Grava |
| USU_CODCLC | `U[10]` | – | igual | – | codClc | Grava |
| USU_PERDS1 | `ZZ9,99` | – | igual | – | perDs1 | Grava |
| USU_PERDS2 | `ZZ9,99` | – | igual | – | perDs2 | Grava |
| USU_PERDS3 | `ZZ9,99` | – | igual | – | perDs3 | Grava |
| USU_PERDS4 | `ZZ9,99` | – | igual | – | perDs4 | Grava |
| USU_FILPRD | `ZZZZ9` | – | igual | – | + filPrd | Sugestão |
| USU_VLRRIS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrRis | Grava |
| USU_INDPCE | `A[1]` | – | igual | – | indPce | Grava |
| USU_INDPCR | `U[1]` | – | igual | – | indPcr | Grava |
| USU_PERPIT | `Z9,99` | – | igual | – | perPit | Grava |
| USU_VLRBPT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBpt | Grava |
| USU_VLRPIT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrPit | Grava |
| USU_PERCRT | `Z9,99` | – | igual | – | perCrt | Grava |
| USU_VLRBCT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBct | Grava |
| USU_VLRCRT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrCrt | Grava |
| USU_PERCS1 | `Z9,99` | – | igual | – | perCsl | Grava |
| USU_VLRBCL | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBcl | Grava |
| USU_VLRBOR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBor | Grava |
| USU_VLROUR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrOur | Grava |
| USU_PERIRF | `Z9,99` | – | igual | – | perIrf | Grava |
| USU_VLRBIR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBir | Grava |
| USU_VLRIRF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIrf | Grava |
| USU_FILNFC | `ZZZZ9` | – | igual | – | + filNfc | Só leitura |
| USU_FORNFC | `ZZZ.ZZZ.ZZ9` | – | igual | – | + forNfc | Só leitura |
| USU_NUMNFC | `ZZZ.ZZZ.ZZ9` | – | igual | – | + numNfc | Só leitura |
| USU_SNFNFC | `U[3]` | – | igual | – | + snfNfc | Só leitura |
| USU_NCTLCL | `A[20]` | – | igual | + nctLcl | + nctLcl | Sugestão |
| USU_NRECLI | `A[20]` | – | igual | + nreCli | + nreCli | Sugestão |
| USU_NOSICL | `Z.ZZZ.ZZZ.ZZ9` | – | igual | – | + nosIcl | Sugestão |
| USU_NOSFCL | `Z.ZZZ.ZZZ.ZZ9` | – | igual | – | + nosFcl | Sugestão |
| USU_NOCCL1 | `A[20]` | – | igual | – | + nocCl1 | Sugestão |
| USU_NOCCL2 | `A[20]` | – | igual | – | + nocCl2 | Sugestão |
| USU_NOCCL3 | `A[20]` | – | igual | – | + nocCl3 | Sugestão |
| USU_CODAGC | `U[5]` | – | igual | – | + codAgc | Sugestão |
| USU_CTRCVP | `ZZZ.ZZZ.ZZ9` | – | igual | – | + ctrCvp | Só leitura |
| USU_CPTCVP | `MM/YYYY` | – | igual | – | + cptCvp | Só leitura |
| USU_SEQCTR | `ZZ9` | – | igual | – | + seqCtr | Só leitura |
| USU_INDAPE | `9[1]` | – | igual | – | + indApe | Sugestão |
| USU_OBSIPD | `A[999]` | – | igual | + obsIpd | + obsIpd | Sugestão |
| USU_SEQISP | `ZZ9` | – | igual | – | + seqIsp | Só leitura |
| USU_EMPOCP | `ZZZ9` | – | igual | – | + empOcp | Só leitura |
| USU_VLRBPF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBpf | Grava |
| USU_VLRBCF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrBcf | Grava |
| USU_PERDS5 | `ZZ9,99` | – | igual | – | perDs5 | Grava |
| USU_AGRNEC | `U[25]` | – | igual | – | + agrNec | Sugestão |
| USU_AGRPAI | `U[25]` | – | igual | – | + agrPai | Sugestão |
| USU_ORIRES | `U[1]` | – | igual | – | + oriRes | Sugestão |
| USU_QTDBPF | `ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | qtdBpf | Grava |
| USU_ALIPIF | `ZZ.ZZZ.ZZZ.ZZ9,9999` | – | igual | – | aliPif | Grava |
| USU_QTDBCF | `ZZ.ZZZ.ZZZ.ZZ9,9999` | – | igual | – | qtdBcf | Grava |
| USU_ALICFF | `ZZ.ZZZ.ZZZ.ZZ9,9999` | – | igual | – | aliCff | Grava |
| USU_QTDBIP | `ZZ.ZZZ.ZZZ.ZZ9,999` | – | igual | – | qtdBip | Grava |
| USU_ALIIPI | `ZZ.ZZZ.ZZZ.ZZ9,999` | – | igual | – | aliIpi | Grava |
| USU_INDIPM | `A[1]` | – | igual | – | indIpm | Grava |
| USU_FILREM | `ZZZZ9` | – | igual | – | + filRem | Só leitura |
| USU_SNFREM | `U[3]` | – | igual | – | + snfRem | Só leitura |
| USU_NFVREM | `ZZZ.ZZZ.ZZ9` | – | igual | – | + nfvRem | Só leitura |
| USU_IPVREM | `ZZ9` | – | igual | – | + ipvRem | Só leitura |
| USU_CODCNV | `ZZZ9` | – | igual | + codCnv | + codCnv | Sugestão |
| USU_PROMON | `U[1]` | – | igual | + proMon | + proMon | Sugestão |
| USU_PROENT | `U[1]` | – | igual | + proEnt | + proEnt | Sugestão |
| USU_PERMGC | `ZZZ.ZZZ.ZZ9,9[5]` | – | igual | + perMgc | perMgc | Grava |
| USU_VARSER | `A[1]` | – | igual | + varSer | + varSer | Sugestão |
| USU_RETMAT | `A[1]` | – | igual | + retMat | + retMat | Sugestão |
| USU_SENAPR | `U[50]` | – | igual | + senApr | + senApr | Só leitura |
| USU_USUAPR | `Z[9]9` | – | igual | + usuApr | + usuApr | Só leitura |
| USU_DATAPR | `DD/MM/YYYY` | – | igual | + datApr | + datApr | Só leitura |
| USU_HORAPR | `hh:mm` | – | igual | + horApr | + horApr | Só leitura |
| USU_TIPCUR | `9[1]` | – | igual | + tipCur | + tipCur | Sugestão |
| USU_CODFIN | `ZZZ9` | – | igual | + codFin | codFin | Grava |
| USU_CODBAR | `A[50]` | – | igual | – | + codBar | Sugestão |
| USU_INDBRD | `A[1]` | – | igual | – | + indBrd | Sugestão |
| USU_DSCPRM | `A[1]` | – | igual | – | + dscPrm | Sugestão |
| USU_PERJUR | `ZZ9,99` | – | igual | – | perJur | Grava |
| USU_BASIDF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | basIdf | Grava |
| USU_VLRIDF | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIdf | Grava |
| USU_CODSTR | `U[3]` | – | igual | codStr | codStr | Sugestão |
| USU_FILNCO | `ZZZZ9` | – | igual | – | + filNco | Só leitura |
| USU_SNFNCO | `U[3]` | – | igual | – | + snfNco | Só leitura |
| USU_NUMNCO | `ZZZ.ZZZ.ZZ9` | – | igual | – | + numNco | Só leitura |
| USU_SEQNCO | `ZZ9` | – | igual | – | + seqNco | Só leitura |
| USU_MOTDES | `Z9` | – | igual | – | + motDes | Sugestão |
| USU_VLRICD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrIcd | Grava |
| USU_SEQREM | `Z[9]9` | – | igual | + seqRem | + seqRem | Só leitura |
| USU_NUMREC | `Z[8]9` | – | igual | + numRec | + numRec | Só leitura |
| USU_SEQREI | `Z[9]9` | – | igual | + seqRei | + seqRei | Só leitura |
| USU_ICMAOR | `ZZ9,99` | – | igual | + icmAor | icmAor | Grava |
| USU_ICMVOR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + icmVor | icmVor | Grava |
| USU_ICMBDE | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + icmBde | icmBde | Grava |
| USU_ICMAFC | `ZZ9,9999` | – | igual | + icmAfc | icmAfc | Grava |
| USU_ICMVFC | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | + icmVfc | icmVfc | Grava |
| USU_SEQHAS | `ZZZ.ZZZ.ZZ9` | – | igual | – | + seqHas | Só leitura |
| USU_DATALT | `DD/MM/YYYY` | – | igual | – | + datAlt | Só leitura |
| USU_HORALT | `hh:mm` | – | igual | – | + horAlt | Só leitura |
| USU_USUALT | `Z[9]9` | – | igual | – | + usuAlt | Só leitura |
| USU_VLRTOT | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrTot | Grava |
| USU_ITECAN | `A[1]` | – | igual | – | + iteCan | Só leitura |
| USU_DSCVAR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | dscVar | Grava |
| USU_ACRVAR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | acrVar | Grava |
| USU_PDSVAR | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | pdsVar | Grava |
| USU_PACVAR | `#-#ZZ.ZZ9,9[5]` | – | igual | – | pacVar | Grava |
| USU_FILORI | `ZZZZ9` | – | igual | + filOri | + filOri | Só leitura |
| USU_OBSENT | `A[250]` | – | igual | + obsEnt | + obsEnt | Sugestão |
| USU_FORENT | `A[1]` | – | igual | – | + forEnt | Sugestão |
| USU_NUMINT | `A[20]` | – | igual | – | + numInt | Só leitura |
| USU_CMPMTG | `A[1]` | – | igual | – | – | – |
| USU_BASFCP | `Z.ZZZ.ZZZ.ZZ.ZZ9,99` | – | igual | – | basFcp | Grava |
| USU_ALIFCP | `ZZ9,9999` | – | igual | – | aliFcp | Grava |
| USU_VLRFCP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrFcp | Grava |
| USU_BSTFCP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | bstFcp | Grava |
| USU_ASTFCP | `ZZ9,9999` | – | igual | – | astFcp | Grava |
| USU_VSTFCP | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vstFcp | Grava |
| USU_VICSTD | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | – | – |
| USU_MTDIST | `Z9` | – | igual | – | – | – |
| USU_VLRMAR | `#-#ZZZ.ZZZ.ZZ9,9999` | – | igual | – | – | – |

## USU_T119PAR · parcela / retornoParcela

| Campo | Máscara TBS | Inclusão | Cópias | Entrada | Retorno | Destino |
|---|---|---|---|---|---|---|
| USU_CODEMP | `ZZZ9` | – | igual | – | codEmp | Conferência |
| USU_CODFIL | `ZZZZ9` | – | igual | – | codFil | Conferência |
| USU_NUMORC | `ZZ.ZZZ.ZZ9` | – | :nNovo | – | – | – |
| USU_SEQPAR | `9[3]` | – | igual | + seqPar | seqPar | Automática |
| USU_CODCRP | `A[3]` | – | igual | – | codCrp | Automática |
| USU_CODFCR | `A[3]` | – | igual | – | codFcr | Automática |
| USU_CODFPG | `9[2]` | – | igual | + codFpg | codFpg | Automática |
| USU_DATGER | `DD/MM/YYYY` | – | igual | – | datGer | Automática |
| USU_HORGER | `hh:mm` | – | igual | – | horGer | Automática |
| USU_DIAPAR | `9[4]` | – | igual | + diaPar | diaPar | Automática |
| USU_PERPAR | `ZZ9,9999` | – | igual | + perPar | perPar | Automática |
| USU_VCTPAR | `DD/MM/YYYY` | – | igual | + vctPar | vctPar | Automática |
| USU_VLRPAR | `Z[12]9,99` | – | igual | + vlrPar | vlrPar | Automática |
| USU_USUGER | `Z[9]9` | – | igual | – | usuGer | Automática |
| USU_DATFCR | `DD/MM/YYYY` | – | igual | – | datFcr | Automática |
| USU_DSCPAR | `ZZ9,99` | – | igual | – | dscPar | Automática |
| USU_OBSPAR | `A[250]` | – | igual | – | obsPar | Automática |
| USU_CODTPT | `U[3]` | – | igual | – | codTpt | Automática |
| USU_CODPOR | `U[4]` | – | igual | – | codPor | Automática |
| USU_DATNEG | `DD/MM/YYYY` | – | igual | – | datNeg | Automática |
| USU_DSCNEG | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | dscNeg | Automática |
| USU_CODSAC | `9[4]` | – | igual | – | codSac | Automática |
| USU_DOCIDESAC | `UU.UUU.UUU/UUUU-UU` | – | igual | – | – | – |
| USU_CHEBAN | `U[3]` | – | igual | – | cheBan | Automática |
| USU_CHEAGE | `U[7]` | – | igual | – | cheAge | Automática |
| USU_CHECTA | `U[7]` | – | igual | – | cheCta | Automática |
| USU_CHENUM | `U[10]` | – | igual | – | cheNum | Automática |
| USU_CODBAR | `U[50]` | – | igual | – | codBar | Automática |
| USU_CATTEF | `U[128]` | – | igual | – | catTef | Automática |
| USU_NSUTEF | `U[100]` | – | igual | – | nsuTef | Automática |
| USU_CATEXT | `U[100]` | – | igual | – | catExt | Automática |
| USU_VLRRPS | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrRps | Automática |
| USU_CODOPE | `ZZZ9` | – | igual | – | codOpe | Automática |
| USU_CARCOV | `U[100]` | – | igual | – | carCov | Automática |
| USU_CARPRE | `U[50]` | – | igual | – | carPre | Automática |
| USU_CODCNV | `ZZZ9` | – | igual | – | codCnv | Automática |
| USU_VLRTRO | `Z.ZZZ.ZZZ.ZZZ.ZZ9,99` | – | igual | – | vlrTro | Automática |
| USU_FPGTRO | `Z9` | – | igual | – | fpgTro | Automática |
| USU_DSCANT | `Z9,99` | – | igual | – | dscAnt | Automática |
| USU_DSCPON | `Z9,99` | – | igual | – | dscPon | Automática |
| USU_JURVEN | `A[1]` | – | igual | – | jurVen | Automática |
| USU_DATPPT | `DD/MM/YYYY` | – | igual | – | datPpt | Automática |
| USU_ENTPAR | `U[1]` | – | igual | – | entPar | Automática |
| USU_INDPAG | `A[1]` | – | igual | + indPag | indPag | Automática |
| USU_TIPINT | `A[1]` | – | igual | – | – | – |
| USU_BANOPE | `A[2]` | – | igual | – | – | – |
| USU_IDESAC | `A[38]` | – | igual | – | – | – |

## USU_T119OBS · observacao / retornoObservacao

| Campo | Máscara TBS | Inclusão | Cópias | Entrada | Retorno | Destino |
|---|---|---|---|---|---|---|
| USU_CODEMP | `ZZZ9` | – | igual | – | + codEmp | Só leitura |
| USU_CODFIL | `ZZZZ9` | – | igual | – | + codFil | Só leitura |
| USU_NUMORC | `Z[7]9` | – | :nNovo | – | – | – |
| USU_SEQOBS | `ZZ.ZZZ.ZZ9` | – | igual | – | seqObs | Conferência |
| USU_TIPOBS | `U[1]` | – | igual | – | + tipObs | Só leitura |
| USU_CODMOT | `ZZZ.ZZ9` | – | igual | + codMot | + codMot | Só leitura |
| USU_OBSPED | `A[250]` | – | igual | + obsPed | + obsPed | Só leitura |
| USU_OBSUSU | `Z[9]9` | – | igual | – | + obsUsu | Só leitura |
| USU_OBSDAT | `DD/MM/YYYY` | – | igual | – | + obsDat | Só leitura |
| USU_OBSHOR | `hh:mm` | – | igual | – | + obsHor | Só leitura |
| USU_SOLOBS | `A[250]` | – | igual | + solObs | + solObs | Só leitura |
| USU_SOLUSU | `Z[9]9` | – | igual | – | + solUsu | Só leitura |
| USU_SOLDAT | `DD/MM/YYYY` | – | igual | – | + solDat | Só leitura |
| USU_SOLHOR | `hh:mm` | – | igual | – | + solHor | Só leitura |
| USU_SITOBS | `A[1]` | – | igual | + sitObs | + sitObs | Só leitura |
| USU_AREOBS | `A[3]` | – | igual | + areObs | + areObs | Só leitura |
| USU_APRRPR | `A[1]` | – | igual | – | + aprRpr | Só leitura |
| USU_SEQIPD | `ZZZ9` | – | igual | + seqIpd | + seqIpd | Só leitura |
| USU_SEQISP | `ZZ9` | – | igual | + seqIsp | + seqIsp | Só leitura |
| USU_TIPINF | `9[1]` | – | igual | + tipInf | + tipInf | Só leitura |
