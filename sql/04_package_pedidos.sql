-- 04_package_pedidos.sql — package com as regras de negócio dos pedidos
-- Quem usa o sistema não faz INSERT direto: chama as procedures,
-- que validam estoque, status e devolvem o estoque no cancelamento.

CREATE OR REPLACE PACKAGE pkg_pedidos AS
    PROCEDURE criar_pedido(p_cliente NUMBER, p_pedido OUT NUMBER);
    PROCEDURE adicionar_item(p_pedido NUMBER, p_produto NUMBER, p_qtd NUMBER);
    PROCEDURE finalizar_pedido(p_pedido NUMBER);
    PROCEDURE cancelar_pedido(p_pedido NUMBER);
END pkg_pedidos;
/

CREATE OR REPLACE PACKAGE BODY pkg_pedidos AS

    -- Só pedido ABERTO pode ser alterado
    PROCEDURE garantir_aberto(p_pedido NUMBER) IS
        v_status pedidos.status%TYPE;
    BEGIN
        SELECT status INTO v_status FROM pedidos WHERE id = p_pedido;
        IF v_status <> 'ABERTO' THEN
            RAISE_APPLICATION_ERROR(-20001,
                'Pedido ' || p_pedido || ' está ' || v_status || ' e não pode ser alterado.');
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'Pedido ' || p_pedido || ' não existe.');
    END;

    PROCEDURE criar_pedido(p_cliente NUMBER, p_pedido OUT NUMBER) IS
    BEGIN
        p_pedido := seq_pedidos.NEXTVAL;
        INSERT INTO pedidos (id, cliente_id) VALUES (p_pedido, p_cliente);
    END;

    PROCEDURE adicionar_item(p_pedido NUMBER, p_produto NUMBER, p_qtd NUMBER) IS
        v_preco   produtos.preco%TYPE;
        v_estoque produtos.estoque%TYPE;
        v_ativo   produtos.ativo%TYPE;
    BEGIN
        garantir_aberto(p_pedido);

        SELECT preco, estoque, ativo
          INTO v_preco, v_estoque, v_ativo
          FROM produtos
         WHERE id = p_produto
         FOR UPDATE;

        IF v_ativo = 'N' THEN
            RAISE_APPLICATION_ERROR(-20003, 'Produto inativo não pode ser vendido.');
        END IF;
        IF v_estoque < p_qtd THEN
            RAISE_APPLICATION_ERROR(-20004,
                'Estoque insuficiente: disponível ' || v_estoque || ', pedido ' || p_qtd || '.');
        END IF;

        -- Se o produto já está no pedido, soma a quantidade
        MERGE INTO itens_pedido i
        USING (SELECT p_pedido AS pedido_id, p_produto AS produto_id FROM dual) s
           ON (i.pedido_id = s.pedido_id AND i.produto_id = s.produto_id)
         WHEN MATCHED THEN
            UPDATE SET i.quantidade = i.quantidade + p_qtd
         WHEN NOT MATCHED THEN
            INSERT (pedido_id, produto_id, quantidade, preco_unit)
            VALUES (p_pedido, p_produto, p_qtd, v_preco);

        UPDATE produtos SET estoque = estoque - p_qtd WHERE id = p_produto;
    END;

    PROCEDURE finalizar_pedido(p_pedido NUMBER) IS
        v_itens NUMBER;
    BEGIN
        garantir_aberto(p_pedido);
        SELECT COUNT(*) INTO v_itens FROM itens_pedido WHERE pedido_id = p_pedido;
        IF v_itens = 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'Pedido sem itens não pode ser finalizado.');
        END IF;
        UPDATE pedidos SET status = 'FINALIZADO' WHERE id = p_pedido;
    END;

    PROCEDURE cancelar_pedido(p_pedido NUMBER) IS
    BEGIN
        garantir_aberto(p_pedido);
        -- Devolve o estoque de todos os itens
        FOR item IN (SELECT produto_id, quantidade
                       FROM itens_pedido
                      WHERE pedido_id = p_pedido) LOOP
            UPDATE produtos
               SET estoque = estoque + item.quantidade
             WHERE id = item.produto_id;
        END LOOP;
        UPDATE pedidos SET status = 'CANCELADO' WHERE id = p_pedido;
    END;

END pkg_pedidos;
/
