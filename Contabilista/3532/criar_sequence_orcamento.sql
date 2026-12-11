-- Chamado: 3532 | Alteracao: 10/12/2026 | Oracle 19c
-- Executar uma vez no schema proprietario de USU_T119OCT, sem novas
-- inclusoes de orcamento durante a criacao e a troca da regra na tela.
-- Todos os fluxos de inclusao devem passar a usar a mesma sequence.
-- Nao remover/recriar uma sequence existente: este script falha nesse caso.
-- DDL efetua commit implicito; usar sessao sem transacoes pendentes.
DECLARE
  nInicio NUMBER;
BEGIN
  SELECT NVL(MAX(USU_NUMORC), 0) + 1
    INTO nInicio
    FROM USU_T119OCT;

  IF nInicio < 1 OR nInicio > 99999999 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Limite do numero de orcamento excedido.');
  END IF;

  EXECUTE IMMEDIATE
    'CREATE SEQUENCE USU_SEQ_T119OCT START WITH ' ||
    TO_CHAR(nInicio, 'FM99999999') ||
    ' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999' ||
    ' NOCYCLE CACHE 20 NOORDER';
END;
/
