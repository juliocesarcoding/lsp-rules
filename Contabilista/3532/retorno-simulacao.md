# Retorno da simulação do orçamento

Levantamento histórico anterior à ampliação. Consulte o [mapa atualizado](testes/antes-simulacao-231226/mapa.md) para ver o que passou a ser enviado e recebido.

Comparação estática de 23/12/2026 entre [a documentação pública da Senior 5.10.4](https://documentacao.senior.com.br/gestaoempresarialerp/5.10.4/webservices/com_senior_g5_co_mcm_ven_pedidos/) e [SimularPedido.LSP](SimularPedido.LSP). O contrato local SimularPedidos_2 e a resposta de uma execução real ainda precisam ser conferidos. Um campo sem leitura pode estar ausente da porta instalada ou vir vazio.

## Pontos de conferência

- Produto. Conferir preStr e vlrPli para valores sem tributos, vlrCsl e perOur para retenções e icmBfc, breFcp, areFcp e vreFcp para FCP. Verificar também os grupos de IBS, CBS e IS conforme a versão. Confirmar o destino em USU_T119OCI antes de gravar.
- Cabeçalho. Conferir breFcp e vreFcp. A regra preserva USU_VLRPLI porque a porta local não foi confirmada para vlrPli.
- O retorno codStr já é lido e só preenche o código vazio. Evitar substituir automaticamente transação, quantidades, situação, datas e demais entradas do orçamento.
- Cada grupo abaixo lista todos os campos simples documentados sem leitura. A comparação usa nomes iguais nas atribuições diretas, sem inferir equivalências de negócio. A geração corresponde à versão 3. As contagens excluem os próprios contêineres de listas.

| Grupo | Documentados | Lidos | Sem leitura |
|---|---:|---:|---:|
| retornoPedido | 227 | 102 | 125 |
| retornoItemProduto | 252 | 124 | 128 |
| cbsIbsProduto | 20 | 0 | 20 |
| isProduto | 12 | 0 | 12 |
| retornoItemServico | 182 | 3 | 179 |
| cbsIbsServico | 20 | 0 | 20 |
| isServico | 12 | 0 | 12 |
| retornoObservacao | 22 | 3 | 19 |
| retornoParcela | 45 | 44 | 1 |
| cbsIbsGeral | 2 | 0 | 2 |
| isGeral | 2 | 0 | 2 |

## retornoPedido

**Enviados à simulação sem leitura do retorno da simulação**

tipPed, tnsPro, datEmi, horEmi, datPrv, obsPed, codCli, catCli, seqEnt, pedCli, codRep, codMoe, codCpg, pgtAnt, codFpg, codTra, cifFob, temPar, acePar, somFre.

**Enviados à geração sem leitura do retorno da simulação**

numPed, tipPed, prcPed, tnsPro, datEmi, datPrv, obsPed, codCli, catCli, seqEnt, pedCli, codRoe, codRep, codMoe, codCpg, pgtAnt, codFpg, codTra, cifFob, temPar, acePar, somFre.

**Todos os campos sem leitura**

- numPed, tipPed, prcPed, tnsPro, tnsSer, datEmi, horEmi, datPrv, horPrv, obsPed
- codCli, catCli, indAgr, seqEnt, seqCob, seqCto, pedCli, codRoe, seqRoe, codRep
- codMoe, datMfp, datMoe, codFcr, datFcr, codCpg, pgtAnt, codFpg, qtdAbe, qtdAen
- codTra, codRed, codVia, plaVei, qtdFre, forFre, cifFob, vlrPli, temPar, codPor
- codCrt, sitPed, codMot, obsMot, pedBlo, usuBlo, datBlo, horBlo, indSig, verCal
- horIni, horFim, usuGer, datGer, horGer, codSac, docIdeSac, codOpe, codVen, pedPal
- acePar, usuFec, datFec, horFec, cliRel, codSro, filFat, codCdi, codLip, cepFre
- anaEmb, numEmp, qtdAne, datAge, filNco, snfNco, numNco, expWms, codApc, somFre
- rotAnx, numAnx, numNsu, datNsu, horNsu, indExp, fatPed, numCes, venCal, desDef
- anoVei, numRen, desMod, tipDav, temAva, codTab, senApr, usuApr, datApr, horApr
- sitPac, usuPac, qtdPac, codSaf, datPre, indPre, curMil, sitMes, motWms, tipEnt
- forEnt, seqHas, eqfImp, cooImp, croEcf, numInt, ideEvt, breFcp, vreFcp, indItm
- codItm, cgcItm, docIdeItm, cadItm, cnpjFilial

## retornoItemProduto

**Enviados à simulação sem leitura do retorno da simulação**

tnsPro, pedCli, seqPcl, codDer, cplIpd, codDep, qtdPed, uniMed, codTpr, datEnt.

**Enviados à geração sem leitura do retorno da simulação**

tnsPro, pedCli, seqPcl, codDer, cplIpd, codDep, resEst, qtdPed, uniMed, codTpr, datEnt.

**Todos os campos sem leitura**

- numPed, tnsPro, pedCli, seqPcl, pedPrv, codDer, cplIpd, codAgr, codDep, codLot
- resEst, qtdPed, qtdAen, qtdPoc, qtdFat, qtdCan, qtdAbe, qtdRae, qtdNlp, qtdRes
- uniMed, datMfp, datMoe, codTpr, preStr, datEnt, datAne, datPoc, codPvp, numPrj
- codFpj, ctaFin, ctaRed, codCcu, vlrPli, sitIpd, codMot, obsMot, gerNec, gerCga
- resMan, indAed, numCtr, datCpt, usuGer, datGer, horGer, qtdPpf, seqCvp, cmpKit
- filOcp, numOcp, seqIpo, qtdVen, filCtr, ctrCvs, cptCvs, seqCvs, codAvc, codFxa
- codPgr, idxGrd, filPrd, vlrCsl, perOur, filNfc, forNfc, numNfc, snfNfc, seqIpc
- nctLcl, nreCli, nosIcl, nosFcl, nocCl1, nocCl2, nocCl3, codAgc, ctrCvp, cptCvp
- seqCtr, indApe, obsIpd, seqIsp, empOcp, agrNec, agrPai, oriRes, filRem, snfRem
- nfvRem, ipvRem, codCnv, codRep, proMon, proEnt, varSer, retMat, senApr, usuApr
- datApr, horApr, tipCur, codBar, indBrd, brdMan, dscPrm, filNco, snfNco, numNco
- seqNco, motDes, seqRem, numRec, seqRei, seqHas, datAlt, horAlt, usuAlt, iteCan
- filOri, obsEnt, forEnt, numInt, icmBfc, breFcp, areFcp, vreFcp

## cbsIbsProduto

**Todos os campos sem leitura**

- seqIte, strCla, codImp, basCal, aliImp, perDif, vlrDif, perRed, aliEfe, strDes
- perDes, vlrDes, vlrImp, perPci, vlrPci, conSus, perRcg, perCgo, vlrCgo, dedCre

## isProduto

**Todos os campos sem leitura**

- seqIte, strCla, codImp, basCal, modAli, aliImp, aliAdr, qtdTri, uniMed, perRed
- aliEfe, vlrImp

## retornoItemServico

**Todos os campos sem leitura**

- codEmp, codFil, numPed, tnsSer, codSer, cplIsp, codFam, codTri, numCad, qtdPed
- qtdRea, qtdFat, qtdCan, qtdAbe, uniMed, codMcp, datMfp, cotMfp, datMoe, cotMoe
- fecMoe, datEnt, codTpr, preUni, preStr, codMoe, perDsc, perIss, perIrf, perIns
- perCom, numPrj, codFpj, ctaFin, ctaRed, codCcu, vlrEnc, vlrOut, vlrDar, vlrBru
- vlrDsc, vlrDs1, vlrDs2, vlrDs3, vlrDs4, vlrBis, vlrIss, vlrBir, vlrIrf, vlrBin
- vlrIns, vlrBco, vlrCom, vlrLse, vlrLou, vlrLiq, vlrPli, vlrFin, sitIsp, codMot
- obsMot, numCtr, datCpt, seqCvs, pedCli, seqPcl, usuGer, datGer, horGer, obsIsp
- filOcp, numOcp, seqIso, codTic, codTrd, codTst, perIpi, perIcm, vlrDzf, vlrBip
- vlrIpi, vlrBic, vlrIcm, vlrBsi, vlrIcs, vlrBct, vlrCrt, perCrt, vlrBpt, vlrPit
- perPit, vlrBcl, vlrCsl, perCsl, vlrBor, vlrOur, perOur, perDs1, perDs2, perDs3
- perDs4, vlrRis, gerNec, empOcp, vlrBpf, perPif, vlrPif, vlrBcf, perCff, vlrCff
- perDs5, vlrDs5, qtdBpf, aliPif, qtdBcf, aliCff, qtdBip, aliIpi, filCtr, ctrCvs
- seqCtr, cptCvs, filRef, pedRef, seqRef, vlrPfm, varSer, senApr, empFre, tabFre
- datIni, locEnt, seqFlc, filFre, codRep, perMgc, perJur, vlrOud, perDif, basIdf
- perIdf, vlrIdf, codStr, filNco, snfNco, numNco, seqNco, motDes, vlrIcd, icmAor
- icmVor, icmAde, icmVde, icmBde, icmAfc, icmVfc, filNfv, snfNfv, numNfv, seqIpv
- seqHas, datAlt, horAlt, usuAlt, vlrTot, iteCan, dscVar, pdsVar, numInt, icmBfc
- basFcp, aliFcp, vlrFcp, bstFcp, astFcp, vstFcp, breFcp, areFcp, vreFcp

## cbsIbsServico

**Todos os campos sem leitura**

- seqIte, strCla, codImp, basCal, aliImp, perDif, vlrDif, perRed, aliEfe, strDes
- perDes, vlrDes, vlrImp, perPci, vlrPci, conSus, perRcg, perCgo, vlrCgo, dedCre

## isServico

**Todos os campos sem leitura**

- seqIte, strCla, codImp, basCal, modAli, aliImp, aliAdr, qtdTri, uniMed, perRed
- aliEfe, vlrImp

## retornoObservacao

**Todos os campos sem leitura**

- codEmp, codFil, numPed, tipObs, codMot, obsPed, obsUsu, obsDat, obsHor, solObs
- solUsu, solDat, solHor, sitObs, areObs, aprRpr, seqIpd, seqIsp, tipInf

## retornoParcela

**Todos os campos sem leitura**

- numPed

## cbsIbsGeral

**Todos os campos sem leitura**

- codImp, vlrImp

## isGeral

**Todos os campos sem leitura**

- codImp, vlrImp
