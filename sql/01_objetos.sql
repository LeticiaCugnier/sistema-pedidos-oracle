-- 01_objetos.sql — objetos do banco: tabelas, constraints, sequences e índices
-- Sistema de pedidos de uma lojinha (dados fictícios)

CREATE TABLE clientes (
    id        NUMBER PRIMARY KEY,
    nome      VARCHAR2(100) NOT NULL,
    email     VARCHAR2(120) NOT NULL UNIQUE,
    cidade    VARCHAR2(80),
    uf        CHAR(2),
    criado_em DATE DEFAULT SYSDATE
);

CREATE TABLE produtos (
    id        NUMBER PRIMARY KEY,
    nome      VARCHAR2(100) NOT NULL,
    categoria VARCHAR2(50)  NOT NULL,
    preco     NUMBER(10,2)  NOT NULL CHECK (preco > 0),
    estoque   NUMBER        NOT NULL CHECK (estoque >= 0),
    ativo     CHAR(1) DEFAULT 'S' CHECK (ativo IN ('S','N'))
);

CREATE TABLE pedidos (
    id         NUMBER PRIMARY KEY,
    cliente_id NUMBER NOT NULL REFERENCES clientes(id),
    status     VARCHAR2(12) DEFAULT 'ABERTO'
               CHECK (status IN ('ABERTO','FINALIZADO','CANCELADO')),
    criado_em  DATE DEFAULT SYSDATE
);

CREATE TABLE itens_pedido (
    pedido_id  NUMBER NOT NULL REFERENCES pedidos(id),
    produto_id NUMBER NOT NULL REFERENCES produtos(id),
    quantidade NUMBER NOT NULL CHECK (quantidade > 0),
    preco_unit NUMBER(10,2) NOT NULL CHECK (preco_unit > 0),
    PRIMARY KEY (pedido_id, produto_id)
);

-- Auditoria: toda mudança de estoque fica registrada (alimentada por trigger)
CREATE TABLE estoque_log (
    id         NUMBER PRIMARY KEY,
    produto_id NUMBER NOT NULL REFERENCES produtos(id),
    pedido_id  NUMBER,
    movimento  NUMBER NOT NULL,  -- negativo = saída, positivo = entrada/devolução
    motivo     VARCHAR2(80),
    criado_em  DATE DEFAULT SYSDATE
);

CREATE SEQUENCE seq_clientes  START WITH 100;
CREATE SEQUENCE seq_produtos  START WITH 100;
CREATE SEQUENCE seq_pedidos   START WITH 1000;
CREATE SEQUENCE seq_estoque_log START WITH 1;

CREATE INDEX idx_pedidos_cliente ON pedidos(cliente_id);
CREATE INDEX idx_pedidos_status  ON pedidos(status);
CREATE INDEX idx_itens_produto   ON itens_pedido(produto_id);
CREATE INDEX idx_produtos_categoria ON produtos(categoria);
