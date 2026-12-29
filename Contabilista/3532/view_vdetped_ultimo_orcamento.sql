SELECT
  CodEmp,
  CodFil,
  NumPed,
  FILREM,
  PEDREM,
  CASE
  	WHEN SITPED = 1 AND APRPCP = 'N' AND PedBlo = 'S' THEN 'Aguardando Apr. WebConta'
   	WHEN SITPED = 1 AND AprCpr = 'N' AND AprVen = 'N' THEN 'Para Análise'
   	WHEN SITPED = 1 AND AprCpr = 'N' AND AprVen = 'S' THEN 'Liberado'
  	WHEN SITPED = 1 AND AprCpr = 'S' AND AprFin = 'N' THEN 'Análise Financeira'
   	WHEN SITPED = 1 AND APRPCP = 'S' AND AprCpr = 'S' AND AprFin = 'S' AND AprVen = 'S' AND PedBlo = 'N' THEN 'Aguardando Separação'
  	ELSE STATUS
  END STATUS,
  PEDINT,
  Fase,
  HorFas,
  DatFas,
  TipFat,
  descFat,
  ResEst,
  MarAbs,
  CodCli,
  NomCli,
  ApeCli,
  CgcCpf,
  NumNfv,
  DatEmi,
  VlrLiq,
  PedCli,
  Sitped,
  PedBlo,
  AprFin,
  AprCpr,
  AprVen,
  APRPCP,
  CodRep,
  Nomrep,
  UsuGer,
  NomCom,
  CodFpg,
  DesFpg,
  CodTra,
  nomTra,
  IDESIS,
  NfvFat,
  ObsPed,
  (SELECT MAX(ORC.USU_NUMORC)
     FROM USU_T119OCT ORC
    WHERE ORC.USU_CODEMP = PED.CODEMP
      AND ORC.USU_CODFIL = PED.CODFIL
      AND ORC.USU_NUMPED = PED.NUMPED
      AND ORC.USU_SITORC = '5') AS NUMORC
FROM (
    SELECT
	  e120ped.CODEMP,
	  e120ped.CODFIL,
	  e120ped.NUMPED,
	  Coalesce(NULLIF(CAST(E120PED.USU_IDMAGENTO AS VARCHAR(20)),'0'),E120PED.USU_PEDINT) AS PEDINT,
	  case when Coalesce(PEDGER.SitPed,e120ped.sitped) = 1 and e120ped.pedblo = 'S' then 'Para Análise' 
	       when Coalesce(PEDGER.SitPed,e120ped.sitped) = 1 and e120ped.pedblo = 'N' then 'Liberado'
	       when Coalesce(PEDGER.SitPed,e120ped.sitped) = 2 then 'Faturado Parcial' 
	       when Coalesce(PEDGER.SitPed,e120ped.sitped) = 3 then 'Suspenso'  
	       when Coalesce(PEDGER.SitPed,e120ped.sitped) = 4 then 'Faturado'  
	       when Coalesce(PEDGER.SitPed,e120ped.sitped) = 5 then 'Cancelado' 
	       when Coalesce(PEDGER.SitPed,e120ped.sitped) IN(8,6) then 'Em Separação' 
	       when Coalesce(PEDGER.SitPed,e120ped.sitped) = 9 then 'Orçamento' 
		   else 'Situação indefinida'  
	  end AS STATUS,
	  COALESCE(CASE 
	     WHEN e120ped.SITPED=9 THEN 
	       (SELECT E120Obs.obsPed FROM E120OBS 
			WHERE E120Obs.codemp=e120ped.codemp
			  AND E120Obs.CODFIL=e120ped.codfil
			  AND E120Obs.numped=e120ped.numped 
			  AND E120Obs.TipObs='M' 
			  AND E120Obs.SITOBS='G'
			  AND E120Obs.APRRPR='A'
			  AND E120Obs.SEQOBS=(SELECT max(a.seqobs) FROM E120OBS a 
			                      WHERE E120Obs.codemp=a.codemp
									AND E120Obs.CODFIL=a.codfil
									AND E120Obs.numped=a.numped 
									AND a.TipObs='M' 
									AND a.SITOBS='G'
									AND a.APRRPR='A'))
	     ELSE (SELECT usu_desOco FROM(
	            SELECT USU_DesOco FROM USU_TOCORPED OCORPED
			    WHERE OCORPED.USU_CODEMP=E120PED.CODEMP 
			      AND ((E120PED.SITPED=4 AND 
			           OCORPED.USU_CODFIL=E120PED.CODFIL AND 
			           OCORPED.USU_NUMPED=E120PED.NUMPED) OR 
			          (E120PED.SITPED != 4 AND 
			           OCORPED.USU_CODFIL=Coalesce(PEDGER.CODFIL,E120PED.CODFIL) AND 
			           OCORPED.USU_NUMPED=Coalesce(PEDGER.NUMPED,E120PED.NUMPED)))
			     ORDER BY CAST(usu_datoco AS DATE) desc, CAST(usu_horoco AS INTEGER) DESC, usu_seqreg desc)
			   WHERE rownum=1)
	  END,' ') as Fase,
	  Coalesce(
	  	CASE WHEN e120ped.SITPED=9 THEN 0
	  		ELSE (SELECT usu_HorOco from(
	  		        SELECT CAST(USU_HorOco AS NUMBER) USU_HorOco FROM USU_TOCORPED OCORPED
			        WHERE OCORPED.USU_CODEMP=E120PED.CODEMP 
			          AND ((E120PED.SITPED=4 AND 
			                OCORPED.USU_CODFIL=E120PED.CODFIL AND 
			                OCORPED.USU_NUMPED=E120PED.NUMPED) OR 
			               (E120PED.SITPED != 4 AND 
			                OCORPED.USU_CODFIL=Coalesce(PEDGER.CODFIL,E120PED.CODFIL) AND 
			                OCORPED.USU_NUMPED=Coalesce(PEDGER.NUMPED,E120PED.NUMPED))) 
			        ORDER BY CAST(usu_datoco AS DATE) desc, CAST(usu_horoco AS INTEGER) DESC, usu_seqreg desc)
			      WHERE RowNum=1)
	  	END, 0) AS HorFas,
	  Coalesce(
	  	CASE WHEN e120ped.SITPED=9 THEN ' '
	  		ELSE (SELECT USU_DatOco from(
	  		        SELECT USU_DatOco FROM USU_TOCORPED OCORPED
			        WHERE OCORPED.USU_CODEMP=E120PED.CODEMP 
			          AND ((E120PED.SITPED=4 AND 
			                OCORPED.USU_CODFIL=E120PED.CODFIL AND 
			                OCORPED.USU_NUMPED=E120PED.NUMPED) OR 
			               (E120PED.SITPED != 4 AND 
			                OCORPED.USU_CODFIL=Coalesce(PEDGER.CODFIL,E120PED.CODFIL) AND 
			                OCORPED.USU_NUMPED=Coalesce(PEDGER.NUMPED,E120PED.NUMPED))) 
			        ORDER BY CAST(usu_datoco AS DATE) desc, CAST(usu_horoco AS INTEGER) desc, usu_seqreg desc)
			      WHERE rownum=1)
	  	END, ' ') AS DatFas,
	  COALESCE(NULLIF(E120PED.USU_TIPFAT,' '),'N') AS TIPFAT,
	  DECODE(NVL(NULLIF(E120PED.USU_TIPFAT,' '),'N'),
	  		 'A','Agrupado',
	  		 'O','Conta e Ordem',
	  		 'T','Transfere Filial',
	  		 'AF','Antecipa Faturamento',
	  		 'N','Normal',
	  		 'AT','Agrupado Transfere Filial',
	  		 'D','Acerto Est/Fin',
	  		 'E','Acerto Estoque',
	  		 'F','Acerto Financeiro',
	  		 'I','Industrialização') AS descFat,
	  COALESCE(NULLIF(e120ped.USU_ResEst,' '),'N') AS RESEST,
	  E120PED.USU_MarAbs AS MarAbs,
	  E120PED.CODCLI,
	  E085CLI.NOMCLI,
	  E085CLI.APECLI,
	  trim(CASE WHEN e085cli.TIPCLI = 'J' THEN 
	      REGEXP_REPLACE(TO_CHAR(E085CLI.CGCCPF,'00000000000000'), '(d{2})(d{3})(d{3})(d{4})(d{2})', '1.2.3/4-5')
	    else
	      REGEXP_REPLACE(TO_CHAR(E085CLI.CGCCPF,'00000000000'), '(d{3})(d{3})(d{3})(d{2})', '1.2.3-4')
	  END) AS CGCCPF,
	  COALESCE((SELECT min(E140IPV.NUMNFV) FROM E140IPV 
	   WHERE E140IPV.CODEMP = e120ped.CODEMP
	     AND E140IPV.FILPED = e120ped.CODFIL
	     AND E140IPV.NUMPED = e120ped.NUMPED),0)AS NUMNFV,
	  e120ped.DATEMI,
	  CASE WHEN e120ped.SITPED NOT IN(2,4,5) THEN e120ped.vlrliq
	       ELSE e120ped.vlrori
	  END AS VlrLiq,
	  COALESCE(PEDGER.SITPED,e120ped.SITPED) AS SITPED,
	  COALESCE(PEDGER.CODFIL,0) AS FILREM,
	  COALESCE(PEDGER.NUMPED,0) AS PEDREM,
      e120ped.PedCli,
	  e120ped.pedblo,  
	  COALESCE((SELECT 'N' FROM E120OBS 
		        WHERE E120OBS.SITOBS = 'G'
		         AND E120OBS.AREOBS = 'FIN' 
		         AND E120OBS.APRRPR = 'N' 
		         AND e120obs.SEQOBS = (SELECT max(a.seqobs) FROM E120OBS a
		                                WHERE a.codemp=e120obs.CODEMP
		                                  AND a.codfil=e120obs.CODFIL
		                                  AND a.numped=e120obs.NUMPED
		                                  AND a.areobs=e120obs.AREOBS
		                                  AND a.sitobs=e120obs.sitobs
		                                  AND a.aprrpr=e120obs.aprrpr)
		         AND E120OBS.CODEMP = E120PED.CODEMP 
		         AND E120OBS.CODFIL = E120PED.CODFIL 
		         AND E120OBS.NUMPED = E120PED.NUMPED),'S') AS APRFIN,
	  COALESCE((SELECT 'N' FROM E120OBS 
		        WHERE E120OBS.SITOBS = 'G' 
		         AND E120OBS.AREOBS = 'CPR' 
		         AND E120OBS.APRRPR = 'N' 
		         AND e120obs.SEQOBS = (SELECT max(a.seqobs) FROM E120OBS a
		                                WHERE a.codemp=e120obs.CODEMP
		                                  AND a.codfil=e120obs.CODFIL
		                                  AND a.numped=e120obs.NUMPED
		                                  AND a.areobs=e120obs.AREOBS
		                                  AND a.sitobs=e120obs.sitobs
		                                  AND a.aprrpr=e120obs.aprrpr)
		         AND E120OBS.CODEMP = E120PED.CODEMP 
		         AND E120OBS.CODFIL = E120PED.CODFIL 
		         AND E120OBS.NUMPED = E120PED.NUMPED),'S') AS APRCPR,
	  COALESCE((SELECT 'N' FROM E120OBS
		        WHERE E120OBS.SITOBS = 'G'
		          AND E120OBS.AREOBS = 'VEN'
		          AND E120OBS.APRRPR = 'N'
		          AND e120obs.SEQOBS = (SELECT max(a.seqobs) FROM E120OBS a
		                                WHERE a.codemp=e120obs.CODEMP
		                                  AND a.codfil=e120obs.CODFIL
		                                  AND a.numped=e120obs.NUMPED
		                                  AND a.areobs=e120obs.AREOBS
		                                  AND a.sitobs=e120obs.sitobs
		                                  AND a.aprrpr=e120obs.aprrpr)
		          AND E120OBS.CODEMP = E120PED.CODEMP 
		          AND E120OBS.CODFIL = E120PED.CODFIL 
		          AND E120OBS.NUMPED = E120PED.NUMPED),'S') AS APRVEN,
	  COALESCE((SELECT 'N' FROM E120OBS
		        WHERE E120OBS.SITOBS = 'G'
		          AND E120OBS.AREOBS = 'PCP'
		          AND E120OBS.APRRPR = 'N'
		          AND e120obs.SEQOBS = (SELECT max(a.seqobs) FROM E120OBS a
		                                WHERE a.codemp=e120obs.CODEMP
		                                  AND a.codfil=e120obs.CODFIL
		                                  AND a.numped=e120obs.NUMPED
		                                  AND a.areobs=e120obs.AREOBS
		                                  AND a.sitobs=e120obs.sitobs
		                                  AND a.aprrpr=e120obs.aprrpr)
		          AND E120OBS.CODEMP = E120PED.CODEMP 
		          AND E120OBS.CODFIL = E120PED.CODFIL 
		          AND E120OBS.NUMPED = E120PED.NUMPED),'S') AS APRPCP,
	  e120ped.CODREP,
	  e090rep.NOMREP,
	  E120PED.USUGER,
	  R910USU.NOMCOM,
	  e120ped.CODFPG,
	  e066fpg.DESFPG,
	  E120Ped.CODTRA,
	  E073TRA.NomTra,
	  e120ped.USU_IDESIS AS IDESIS,
         CASE WHEN E120PED.USU_TIPFAT='O' THEN
	  	(SELECT usu_TPedCtr.USU_NUMNFV FROM usu_TPedCtr
	  	 WHERE usu_TPedCtr.USU_EMPORI=e120ped.codemp
	  	   AND usu_TPedCtr.USU_FILORI=e120ped.codfil
	  	   AND usu_TPedCtr.USU_PEDORI=e120ped.numped)
	  END AS NfvFat,
	  E120PED.OBSPED 
	FROM e120ped
	INNER JOIN E085CLI ON E085CLI.CODCLI = E120PED.CODCLI
	INNER JOIN E090REP ON E090REP.CODREP = E120PED.CODREP
	INNER JOIN R910USU ON R910USU.CODENT = E120PED.USUGER
	LEFT JOIN e066fpg ON e066fpg.CODEMP = e120ped.CODEMP AND e066fpg.CODFPG=e120ped.CODFPG
	LEFT JOIN E120PED PEDGER ON PEDGER.CODEMP=E120PED.CODEMP AND PEDGER.USU_FILORI=E120ped.CODFIL AND PEDGER.USU_PEDORI=E120PED.NUMPED
	LEFT JOIN E073tra ON E073tra.CODTRA = e120ped.CODTRA
) PED
