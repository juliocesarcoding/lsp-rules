Definir numero nParamCodEmp;
Definir numero nParamCodFil;
Definir numero nParamNumPed;

Definir Cursor CurE120Ped;
Definir alfa   aTipFat;
Definir numero nCodCli;
Definir alfa   aCodTpr;
Definir alfa   aTprCon;
Definir alfa   aCodRam;         
Definir Cursor CurVConCli;
Definir alfa   aErroSql;    @@
Definir data   dDatSis;

nParamCodEmp = geraCarinho.CodEmp;
nParamCodFil = geraCarinho.codFil;
nParamNumPed = geraCarinho.NumPed;

dDatSis = DatSis;
nCliCon=0;

CurE120Ped.SQL "Select USU_TIPFAT,CODCLI,USU_CLICON  \
                  From E120PED                       \
                 where codemp=:nParamCodEmp          \
                   and codfil=:nParamCodFil          \
                   and numped=:nParamNumPed";
CurE120Ped.AbrirCursor();
se (CurE120Ped.Achou){
  aTipFat = CurE120Ped.USU_TIPFAT;
  nCodCli = CurE120Ped.CodCli;
  nCliCon = nCodCli;
  
  se ((aTipFat="AT") ou (aTipFat="O") ou (aTipFat="A"))
    nCliCon = CurE120Ped.USU_CLICON;
}
CurE120Ped.FecharCursor();
  
CurVConCli.SQL "Select CODRAM, TPRCON from USU_VCONCLI where CODCLI = :nCodCli ";
CurVConCli.AbrirCursor();
aTprCon="";
se (CurVConCli.Achou){
   aTprCon = CurVConCli.TprCon;
   aCodRam = CurVConCli.CodRam;
   
   se (aCodRam="R"){
     se (nParamCodFil=4)
       aCodTpr = "RSC";
     senao
       aCodTpr = "RPR";
   } senao {
     se (nParamCodFil=4)
       aCodTpr = "GSC";
     senao
       aCodTpr = "GPR";
   }
}
CurVConCli.FecharCursor();

ExecSqlEx ("UPDATE E120PED                 \
               SET USU_DATCAR = :dDatSis   \
             where CODEMP = :nParamCodEmp  \
               and CodFil = :nParamCodFil  \
               and NumPed = :nParamNumPed",nErro,aErroSql);
               
ExecSqlEx ("Delete from USU_TPEDPRO            \
             where USU_PROSEL = 'F'            \
               and USU_CODEMP = :nParamCodEmp  \
               and USU_CodFil = :nParamCodFil  \
               and USU_NumPed = :nParamNumPed",nErro,aErroSql);
  
Se (aTprCon <> ""){
  ExecSqlEx(" INSERT into USU_TPEDPRO \
                SELECT distinct \                
                  usu_V081ITP.CodEmp,       \
                  :nParamCodFil AS CodFil,  \
                  :nParamNumPed AS NumPed,  \
                  usu_V081ITP.CodPro,       \
                  'F',                      \
                  1.0,                      \
                  usu_V081ITP.PreBas,       \
                  usu_V081ITP.QtdMax,       \
                  0,                        \
                  usu_V081ITP.DesPro,       \
                  CAST('Sim' AS VARCHAR(3)) AS PreCon, \
                  CONCAT(                   \
                  	CONCAT(                 \
                  		CASE WHEN usu_V081ITP.QtdMax=999999999 THEN 1          \
                  		     ELSE (SELECT max(a.QTDMAX) FROM VE081ITPQTDDMAX a \
                	                   WHERE a.CODEMP = usu_V081ITP.CodEmp     \
                	                     AND a.QtdMax < usu_V081ITP.QTDMAX     \
                	                     AND a.CODPRO = usu_V081ITP.CODPRO     \
                	                     AND a.CODTPR = usu_V081ITP.CODTPR     \
                	                     AND a.CODDER = usu_V081ITP.codder)    \
                	        end,' até '), usu_V081ITP.QtdMax) AS Compra_Qtde,  \
                  CASE WHEN usu_V081ITP.TIPPRE='P' THEN                      \
                      	  Coalesce((SELECT a.PREBAS FROM E081ITP a           \        
                      	            WHERE a.CODEMP = usu_V081ITP.CodEmp      \
                      	              AND a.CODTPR = usu_V081ITP.CODTPR      \
                      	              AND a.CODPRO = usu_V081ITP.CODPRO      \
                      	              AND a.CODDER = usu_V081ITP.CODDER      \
                      		          AND a.QTDMAX = usu_V081ITP.QTDMAX        \
                      		          AND a.SITREG = 'A'                       \
                      		          AND a.DATINI < usu_V081ITP.DATINI        \
                      	              AND rownum=1),0.0)                     \   
                	   ELSE 0.0                                                \
                  END AS ULTPRE,                                             \
                  CASE WHEN usu_V081ITP.TIPPRE='P' THEN 'Sim' ELSE 'Não' END AS PrePro, \
                  CASE WHEN usu_V081ITP.TIPPRE='P' THEN Concat('Valido até ',usu_V081ITP.datfim) ELSE ' ' END AS Validade, \
                  usu_vWProEst.EstMtz,                                       \
                  usu_vWProEst.EstFl2,                                       \
                  usu_vWProEst.EstFl3,                                       \
                  usu_vWProEst.EstFl4,                                       \
                  usu_vWProEst.EstFl5,                                       \
                  usu_vWProEst.OrdMtz,                                       \
                  usu_V081ITP.CODTPR,                                        \
                  Coalesce(VE120PED.PREUNI,0.0) AS PREANT,                   \
                  E075ppc.ProCli,                                            \
                  ' ' AS PEDCLI,                                             \
                  0 AS SEQPCL,                                               \
                  usu_V081ITP.CLAFIS,                                        \
                  Coalesce(                                                  \
                  	(SELECT qtdemb FROM VE075BAR                             \
                  	 WHERE VE075BAR.CODPRO=usu_V081ITP.CodPro                \
                  	   AND VE075BAR.CODDER=usu_V081ITP.CodDer                \
                  	   AND VE075BAR.CODEMP=usu_V081ITP.CodEmp)               \
                	,0.0) as QtdMaster,                                        \
                  Coalesce(VE120PED.datemi,Cast('31/12/1900' AS DATE)) as UltCom, \
                  'N' as AddPed,\
                  ' '  as Hash  \   
                FROM usu_V081ITP                                             \
                INNER JOIN usu_vWProEst ON usu_vWProEst.CODPRO=usu_V081ITP.CODPRO \
                LEFT JOIN E075PPC ON E075PPC.CODEMP=usu_V081ITP.CODEMP AND E075PPC.CODPRO=usu_V081ITP.CODPRO AND E075PPC.CODDER=' ' AND E075PPC.CODCLI=:nCliCon \
                LEFT JOIN VE120PED ON VE120PED.CODEMP=usu_V081ITP.CODEMP AND VE120PED.CODPRO=usu_V081ITP.CODPRO AND VE120PED.CODDER=usu_V081ITP.CODDER AND VE120PED.CODCLI=:nCliCon \
                WHERE usu_V081ITP.CODEMP = :nParamCodEmp   \
                  AND usu_V081ITP.CODTPR = :aTprCon        \
                  AND NOT EXISTS(SELECT 1 FROM usu_tpedpro \
                                 WHERE usu_tpedpro.USU_CODEMP=usu_V081ITP.CODEMP \
                                   AND usu_tpedpro.USU_CODFIL=:nParamCodFil      \
                                   AND usu_tpedpro.USU_NUMPED=:nParamNumPed      \
                                   AND usu_tpedpro.USU_CODPRO=usu_V081ITP.CODPRO) ",nErro,aErroSql);
  Se (nErro > 0)
  {
    Mensagem(erro,aErroSql);
  }
}
  
ExecSqlEx( " INSERT into USU_TPEDPRO        \
               SELECT distinct              \
                  usu_V081ITP.CodEmp,       \
                  :nParamCodFil AS CodFil,  \
                  :nParamNumPed AS NumPed,  \
                  usu_V081ITP.CodPro,       \
                  'F',                      \
                  1.0,                      \
                  usu_V081ITP.PreBas,       \
                  usu_V081ITP.QtdMax,       \
                  0,                        \
                  usu_V081ITP.DesPro,       \
                  CAST('Não' AS VARCHAR(3)) AS PreCon, \
                  CONCAT(                   \
                  	CONCAT(                 \
                  		CASE WHEN usu_V081ITP.QtdMax=999999999 THEN 1          \
                  		     ELSE (SELECT max(a.QTDMAX) FROM VE081ITPQTDDMAX a \
                	                   WHERE a.CODEMP = usu_V081ITP.CodEmp     \
                	                     AND a.QtdMax < usu_V081ITP.QTDMAX     \
                	                     AND a.CODPRO = usu_V081ITP.CODPRO     \
                	                     AND a.CODTPR = usu_V081ITP.CODTPR     \
                	                     AND a.CODDER = usu_V081ITP.codder)    \
                	        end,' até '), usu_V081ITP.QtdMax) AS Compra_Qtde,  \
                  CASE WHEN usu_V081ITP.TIPPRE='P' THEN                      \
                	        Coalesce((SELECT a.PREBAS FROM E081ITP a           \        
                      	            WHERE a.CODEMP = usu_V081ITP.CodEmp      \
                      	              AND a.CODTPR = usu_V081ITP.CODTPR      \
                      	              AND a.CODPRO = usu_V081ITP.CODPRO      \
                      	              AND a.CODDER = usu_V081ITP.CODDER      \
                      		          AND a.QTDMAX = usu_V081ITP.QTDMAX        \
                      		          AND a.SITREG = 'A'                       \
                      		          AND a.DATINI < usu_V081ITP.DATINI        \
                      	              AND rownum=1),0.0)                     \    
                	   ELSE 0.0                                                \
                  END AS ULTPRE,                                             \
                  CASE WHEN usu_V081ITP.TIPPRE='P' THEN 'Sim' ELSE 'Não' END AS PrePro, \
                  CASE WHEN usu_V081ITP.TIPPRE='P' THEN Concat('Valido até ',usu_V081ITP.datfim) ELSE ' ' END AS Validade, \
                  usu_vWProEst.EstMtz,                                       \
                  usu_vWProEst.EstFl2,                                       \
                  usu_vWProEst.EstFl3,                                       \
                  usu_vWProEst.EstFl4,                                       \
                  usu_vWProEst.EstFl5,                                       \
                  usu_vWProEst.OrdMtz,                                       \
                  usu_V081ITP.CODTPR,                                        \
                  Coalesce(VE120PED.PREUNI,0.0) AS PREANT,                   \
                  E075ppc.ProCli,                                            \
                  ' ' AS PEDCLI,                                             \
                  0 AS SEQPCL,                                               \
                  usu_V081ITP.CLAFIS,                                        \
                  Coalesce(                                                  \
                  	(SELECT qtdemb FROM VE075BAR                             \
                  	 WHERE VE075BAR.CODPRO=usu_V081ITP.CodPro                \
                  	   AND VE075BAR.CODDER=usu_V081ITP.CodDer                \
                  	   AND VE075BAR.CODEMP=usu_V081ITP.CodEmp)               \
                	,0.0) as QtdMaster,                                        \
                  Coalesce(VE120PED.datemi,Cast('31/12/1900' AS DATE)) as UltCom,\
                  'N' as AddPed,\
                  ' '  as Hash  \     
                FROM usu_V081ITP                                             \
                INNER JOIN usu_vWProEst ON usu_vWProEst.CODPRO=usu_V081ITP.CODPRO \
                LEFT JOIN E075PPC ON E075PPC.CODEMP=usu_V081ITP.CODEMP AND E075PPC.CODPRO=usu_V081ITP.CODPRO AND E075PPC.CODDER=' ' AND E075PPC.CODCLI=:nCodCli \
                LEFT JOIN VE120PED ON VE120PED.CODEMP=usu_V081ITP.CODEMP AND VE120PED.CODPRO=usu_V081ITP.CODPRO AND VE120PED.CODDER=usu_V081ITP.CODDER AND VE120PED.CODCLI=:nCodCli \
                WHERE usu_V081ITP.CODEMP = :nParamCodEmp   \
                  AND usu_V081ITP.CODTPR = :aCodTpr        \
                  AND NOT EXISTS(SELECT 1 FROM usu_tpedpro \
                                 WHERE usu_tpedpro.USU_CODEMP=usu_V081ITP.CODEMP \
                                   AND usu_tpedpro.USU_CODFIL=:nParamCodFil      \
                                   AND usu_tpedpro.USU_NUMPED=:nParamNumPed      \
                                   AND usu_tpedpro.USU_CODPRO=usu_V081ITP.CODPRO) ",nErro,aErroSql);
Se (nErro > 0)
{
  Mensagem(erro,aErroSql);
}                                     
                             