-- 02_carga.sql — dados fictícios: clientes, produtos e pedidos
-- Os pedidos entram pelas procedures da package (arquivo 04),
-- do mesmo jeito que um sistema chamaria. Rode 01, 03 e 04 antes deste,
-- ou rode este arquivo depois de criar a package.

INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (1, 'Maria Silva', 'maria.silva@email.com', 'Barra Bonita', 'SP');
INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (2, 'João Pereira', 'joao.pereira@email.com', 'Jaú', 'SP');
INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (3, 'Fernanda Oliveira', 'fernanda.oliveira@email.com', 'São Paulo', 'SP');
INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (4, 'Carlos Lima', 'carlos.lima@email.com', 'Botucatu', 'SP');
INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (5, 'Juliana Almeida', 'juliana.almeida@email.com', 'Araraquara', 'SP');
INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (6, 'Rafael Souza', 'rafael.souza@email.com', 'Barra Bonita', 'SP');
INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (7, 'Camila Rodrigues', 'camila.rodrigues@email.com', 'Pederneiras', 'SP');
INSERT INTO clientes (id, nome, email, cidade, uf) VALUES (8, 'Thiago Ribeiro', 'thiago.ribeiro@email.com', 'Bauru', 'SP');

INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (1, 'Camiseta estampada', 'Vestuário', 59.90, 40);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (2, 'Caneca personalizada', 'Presentes', 34.90, 25);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (3, 'Ecobag de algodão', 'Acessórios', 29.90, 60);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (4, 'Quadro decorativo A4', 'Decoração', 79.90, 12);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (5, 'Adesivos pack 10un', 'Papelaria', 14.90, 100);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (6, 'Garrafa térmica 500ml', 'Acessórios', 89.90, 18);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (7, 'Caderno pautado', 'Papelaria', 24.90, 35);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (8, 'Boné bordado', 'Vestuário', 49.90, 8);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (9, 'Vela aromática', 'Decoração', 39.90, 20);
INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES (10, 'Chaveiro acrílico', 'Presentes', 12.90, 80);

COMMIT;

-- Pedidos criados via package (criar -> adicionar itens -> finalizar/cancelar)
DECLARE v_pedido NUMBER; BEGIN
  pkg_pedidos.criar_pedido(1, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 1, 2);
  pkg_pedidos.adicionar_item(v_pedido, 5, 3);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(2, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 2, 1);
  pkg_pedidos.adicionar_item(v_pedido, 10, 2);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(3, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 4, 1);
  pkg_pedidos.adicionar_item(v_pedido, 9, 2);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(1, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 3, 4);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(4, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 6, 1);
  pkg_pedidos.adicionar_item(v_pedido, 7, 2);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(5, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 1, 1);
  pkg_pedidos.adicionar_item(v_pedido, 8, 1);
  pkg_pedidos.cancelar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(6, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 5, 10);
  pkg_pedidos.adicionar_item(v_pedido, 10, 5);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(7, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 9, 3);
  pkg_pedidos.adicionar_item(v_pedido, 2, 2);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(8, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 7, 1);
  pkg_pedidos.criar_pedido(3, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 1, 3);
  pkg_pedidos.adicionar_item(v_pedido, 3, 2);
  pkg_pedidos.adicionar_item(v_pedido, 5, 2);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(2, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 8, 2);
  pkg_pedidos.finalizar_pedido(v_pedido);
  pkg_pedidos.criar_pedido(6, v_pedido);
  pkg_pedidos.adicionar_item(v_pedido, 4, 2);
  COMMIT;
END;
/
