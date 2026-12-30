-- 05_consultas_e_testes.sql — relatórios pelas views e testes das regras

-- Relatórios
SELECT * FROM vw_pedidos ORDER BY pedido;
SELECT * FROM vw_top_produtos;
SELECT * FROM vw_estoque_baixo;
SELECT * FROM vw_ranking_clientes;

-- Faturamento finalizado
SELECT SUM(total) AS faturamento FROM vw_pedidos WHERE status = 'FINALIZADO';

-- Auditoria de estoque (alimentada pela trigger)
SELECT * FROM estoque_log ORDER BY id;

-- Teste 1: vender mais do que tem em estoque deve dar erro -20004
DECLARE v_pedido NUMBER;
BEGIN
    pkg_pedidos.criar_pedido(1, v_pedido);
    pkg_pedidos.adicionar_item(v_pedido, 8, 999);  -- boné: estoque baixo
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Erro esperado: ' || SQLERRM);
END;
/

-- Teste 2: alterar pedido finalizado deve dar erro -20001
BEGIN
    pkg_pedidos.adicionar_item(1001, 1, 1);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro esperado: ' || SQLERRM);
END;
/
