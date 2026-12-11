/*
  Chamado: 3532 | Data: 11/12/2026
  Contexto: funcao Oracle fornecida por Julio via ALL_SOURCE.
  Logica preservada; fonte formatada com CREATE OR REPLACE e terminador /.
  Arquivo de referencia. Nao executado pelo agente no banco.
*/
CREATE OR REPLACE FUNCTION getLimitCompra(p_CodCli IN NUMBER)
  RETURN NUMBER
IS
  v_Limit NUMBER;
  aCodRam VARCHAR(5);
  nCodGre NUMBER;
  nVlrLim NUMBER;
  nVlrPed NUMBER;

  CURSOR CurE085CLI IS
    SELECT CODRAM, CODGRE
      FROM E085CLI
     WHERE CODCLI = p_CodCli;

  CURSOR CurE085HCL IS
    SELECT COALESCE(VLRLIM + SALCRE - SALDUP - SALOUT, 0)
      FROM E085HCL
     WHERE CODEMP = 1
       AND CODFIL = 1
       AND CODCLI = p_CodCli;

  CURSOR CurE069GRE IS
    SELECT COALESCE(VLRLIM + SALCRE - SALDUP - SALOUT, 0)
      FROM E069HGR
     WHERE CODEMP = 1
       AND CODFIL = 1
       AND CODGRE = nCodGre;

  CURSOR CurE120PED IS
    SELECT COALESCE(SUM(VLRLIQ), 0) AS VLRLIQ
      FROM E120PED
     WHERE CODEMP = 1
       AND SITPED IN (1, 2)
       AND ((CODCLI = p_CodCli AND 0 = nCodGre)
         OR (CODCLI IN (SELECT CODCLI
                         FROM E085CLI
                        WHERE E085CLI.CODGRE = nCodGre)
             AND nCodGre > 0));

BEGIN
  /* Buscar dados do Cliente. */
  OPEN CurE085CLI;
  FETCH CurE085CLI INTO aCodRam, nCodGre;

  /* Quando for Cliente de Grupo e Ramo <> D buscar Limit pelo Grupo. */
  IF (aCodRam <> 'D' AND nCodGre > 0) THEN
    OPEN CurE069GRE;
    FETCH CurE069GRE INTO nVlrLim;
  ELSE
    OPEN CurE085HCL;
    FETCH CurE085HCL INTO nVlrLim;
  END IF;

  /* Pegar pedidos Fechados. */
  OPEN CurE120PED;
  FETCH CurE120PED INTO nVlrPed;

  /* Subtrair o valor de pedidos em abertos do valor de limite do cliente. */
  v_Limit := nVlrLim - nVlrPed;

  RETURN v_Limit;
END;
/
