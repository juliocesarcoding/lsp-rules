-- Oracle / SQL*Plus. Usar uma sessao nova, sem transacao pendente.
-- Executar antes e depois da simulacao. Informar o mesmo orcamento e etapas diferentes.
-- As saidas podem conter dados pessoais e comerciais. Manter em pasta de acesso restrito.
ACCEPT empresa NUMBER PROMPT 'Empresa: '
ACCEPT filial NUMBER PROMPT 'Filial: '
ACCEPT orcamento NUMBER PROMPT 'Orcamento: '
ACCEPT etapa CHAR PROMPT 'Etapa (antes ou depois): '
SET VERIFY OFF
SET FEEDBACK OFF
SET MARKUP CSV ON DELIMITER ; QUOTE ON
SET LONG 1000000
SET TRANSACTION READ ONLY;
SPOOL &etapa._&empresa._&filial._&orcamento._T119OCT.csv
SELECT * FROM USU_T119OCT
WHERE USU_CODEMP = &empresa AND USU_CODFIL = &filial AND USU_NUMORC = &orcamento;
SPOOL OFF
SPOOL &etapa._&empresa._&filial._&orcamento._T119OCI.csv
SELECT * FROM USU_T119OCI
WHERE USU_CODEMP = &empresa AND USU_CODFIL = &filial AND USU_NUMORC = &orcamento
ORDER BY USU_SEQIPD;
SPOOL OFF
SPOOL &etapa._&empresa._&filial._&orcamento._T119PAR.csv
SELECT * FROM USU_T119PAR
WHERE USU_CODEMP = &empresa AND USU_CODFIL = &filial AND USU_NUMORC = &orcamento
ORDER BY USU_SEQPAR;
SPOOL OFF
SPOOL &etapa._&empresa._&filial._&orcamento._T119OBS.csv
SELECT * FROM USU_T119OBS
WHERE USU_CODEMP = &empresa AND USU_CODFIL = &filial AND USU_NUMORC = &orcamento
ORDER BY USU_SEQOBS;
SPOOL OFF
SPOOL &etapa._&empresa._&filial._&orcamento._T119APV.csv
SELECT * FROM USU_T119APV
WHERE USU_CODEMP = &empresa AND USU_CODFIL = &filial AND USU_NUMORC = &orcamento
ORDER BY USU_SEQAPV;
SPOOL OFF
SPOOL &etapa._&empresa._&filial._&orcamento._T119INT.csv
SELECT * FROM USU_T119INT
WHERE USU_CODEMP = &empresa AND USU_CODFIL = &filial AND USU_NUMORC = &orcamento
ORDER BY USU_SEQINT;
SPOOL OFF
ROLLBACK;
SET MARKUP CSV OFF
SET FEEDBACK ON
SET VERIFY ON
