-- 03_funcoes_views_trigger.sql — functions, views e trigger

-- FUNCTION: total de um pedido (soma dos itens)
CREATE OR REPLACE FUNCTION fn_total_pedido(p_pedido NUMBER) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(quantidade * preco_unit), 0)
      INTO v_total
      FROM itens_pedido
     WHERE pedido_id = p_pedido;
    RETURN v_total;
END;
/

-- FUNCTION: estoque disponível de um produto
CREATE OR REPLACE FUNCTION fn_estoque(p_produto NUMBER) RETURN NUMBER IS
    v_estoque NUMBER;
BEGIN
    SELECT estoque INTO v_estoque FROM produtos WHERE id = p_produto;
    RETURN v_estoque;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN NULL;
END;
/

-- FUNCTION: classificação do cliente pelo total já comprado (finalizado)
CREATE OR REPLACE FUNCTION fn_classificacao_cliente(p_cliente NUMBER) RETURN VARCHAR2 IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(fn_total_pedido(p.id)), 0)
      INTO v_total
      FROM pedidos p
     WHERE p.cliente_id = p_cliente
       AND p.status = 'FINALIZADO';
    RETURN CASE
             WHEN v_total >= 400 THEN 'OURO'
             WHEN v_total >= 200 THEN 'PRATA'
             WHEN v_total > 0    THEN 'BRONZE'
             ELSE 'NOVO'
           END;
END;
/

-- VIEW: pedidos com cliente e total, prontos para relatório
CREATE OR REPLACE VIEW vw_pedidos AS
SELECT p.id AS pedido,
       c.nome AS cliente,
       p.status,
       fn_total_pedido(p.id) AS total,
       p.criado_em
  FROM pedidos p
  JOIN clientes c ON c.id = p.cliente_id;

-- VIEW: produtos mais vendidos (pedidos não cancelados)
CREATE OR REPLACE VIEW vw_top_produtos AS
SELECT pr.nome AS produto,
       pr.categoria,
       SUM(i.quantidade) AS unidades,
       SUM(i.quantidade * i.preco_unit) AS receita
  FROM itens_pedido i
  JOIN pedidos p  ON p.id = i.pedido_id AND p.status <> 'CANCELADO'
  JOIN produtos pr ON pr.id = i.produto_id
 GROUP BY pr.nome, pr.categoria
 ORDER BY unidades DESC;

-- VIEW: estoque baixo, para reposição
CREATE OR REPLACE VIEW vw_estoque_baixo AS
SELECT id, nome, categoria, preco, estoque
  FROM produtos
 WHERE ativo = 'S'
   AND estoque <= 10
 ORDER BY estoque;

-- VIEW: ranking de clientes por faturamento finalizado
CREATE OR REPLACE VIEW vw_ranking_clientes AS
SELECT c.nome AS cliente,
       COUNT(p.id) AS pedidos_finalizados,
       SUM(fn_total_pedido(p.id)) AS total_comprado,
       fn_classificacao_cliente(c.id) AS classificacao
  FROM clientes c
  JOIN pedidos p ON p.cliente_id = c.id AND p.status = 'FINALIZADO'
 GROUP BY c.id, c.nome
 ORDER BY total_comprado DESC;

-- TRIGGER: audita toda mudança de estoque do produto
CREATE OR REPLACE TRIGGER trg_audita_estoque
AFTER UPDATE OF estoque ON produtos
FOR EACH ROW
WHEN (NEW.estoque <> OLD.estoque)
BEGIN
    INSERT INTO estoque_log (id, produto_id, movimento, motivo)
    VALUES (seq_estoque_log.NEXTVAL, :NEW.id,
            :NEW.estoque - :OLD.estoque, 'Movimento de estoque');
END;
/
