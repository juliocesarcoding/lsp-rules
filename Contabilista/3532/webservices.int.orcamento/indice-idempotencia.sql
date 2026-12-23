-- Oracle. Revisao pelo DBA em homologacao. A consulta deve retornar zero linhas.
SELECT USU_CODEMP, USU_CODFIL, USU_IDEEXT, COUNT(*)
FROM USU_T119INT WHERE USU_ORIINT='INT'
GROUP BY USU_CODEMP, USU_CODFIL, USU_IDEEXT HAVING COUNT(*)>1;

-- Instalar antes da publicacao para serializar a disputa pelo mesmo ID.
-- As demais origens nao geram entrada neste indice.
CREATE UNIQUE INDEX USU_119INT_IDEXT_UK ON USU_T119INT (
  CASE WHEN USU_ORIINT='INT' THEN USU_CODEMP END,
  CASE WHEN USU_ORIINT='INT' THEN USU_CODFIL END,
  CASE WHEN USU_ORIINT='INT' THEN USU_IDEEXT END
);
