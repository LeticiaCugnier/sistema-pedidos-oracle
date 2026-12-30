#!/usr/bin/env python3
"""Gera a carga fictícia e simula as regras da package pkg_pedidos
para conferir os números do README sem precisar de Oracle."""
import csv, os
BASE = os.path.dirname(os.path.abspath(__file__))

CLIENTES = [
    (1, "Maria Silva", "maria.silva@email.com", "Barra Bonita", "SP"),
    (2, "João Pereira", "joao.pereira@email.com", "Jaú", "SP"),
    (3, "Fernanda Oliveira", "fernanda.oliveira@email.com", "São Paulo", "SP"),
    (4, "Carlos Lima", "carlos.lima@email.com", "Botucatu", "SP"),
    (5, "Juliana Almeida", "juliana.almeida@email.com", "Araraquara", "SP"),
    (6, "Rafael Souza", "rafael.souza@email.com", "Barra Bonita", "SP"),
    (7, "Camila Rodrigues", "camila.rodrigues@email.com", "Pederneiras", "SP"),
    (8, "Thiago Ribeiro", "thiago.ribeiro@email.com", "Bauru", "SP"),
]
# id, nome, categoria, preco, estoque inicial
PRODUTOS = [
    (1, "Camiseta estampada", "Vestuário", 59.90, 40),
    (2, "Caneca personalizada", "Presentes", 34.90, 25),
    (3, "Ecobag de algodão", "Acessórios", 29.90, 60),
    (4, "Quadro decorativo A4", "Decoração", 79.90, 12),
    (5, "Adesivos pack 10un", "Papelaria", 14.90, 100),
    (6, "Garrafa térmica 500ml", "Acessórios", 89.90, 18),
    (7, "Caderno pautado", "Papelaria", 24.90, 35),
    (8, "Boné bordado", "Vestuário", 49.90, 8),
    (9, "Vela aromática", "Decoração", 39.90, 20),
    (10, "Chaveiro acrílico", "Presentes", 12.90, 80),
]
# pedidos: (cliente, [(produto, qtd), ...], ação final)
PEDIDOS = [
    (1, [(1, 2), (5, 3)], "FINALIZADO"),
    (2, [(2, 1), (10, 2)], "FINALIZADO"),
    (3, [(4, 1), (9, 2)], "FINALIZADO"),
    (1, [(3, 4)], "FINALIZADO"),
    (4, [(6, 1), (7, 2)], "FINALIZADO"),
    (5, [(1, 1), (8, 1)], "CANCELADO"),
    (6, [(5, 10), (10, 5)], "FINALIZADO"),
    (7, [(9, 3), (2, 2)], "FINALIZADO"),
    (8, [(7, 1)], "ABERTO"),
    (3, [(1, 3), (3, 2), (5, 2)], "FINALIZADO"),
    (2, [(8, 2)], "FINALIZADO"),
    (6, [(4, 2)], "ABERTO"),
]

def main():
    estoque = {p[0]: p[4] for p in PRODUTOS}
    preco = {p[0]: p[3] for p in PRODUTOS}
    nome_prod = {p[0]: p[1] for p in PRODUTOS}
    pedidos_out, itens_out, log = [], [], []
    vendas_produto, vendas_cliente = {}, {}

    for i, (cliente, itens, acao) in enumerate(PEDIDOS, start=1):
        pid = 1000 + i
        total = 0
        for prod, qtd in itens:
            assert estoque[prod] >= qtd, f"estoque insuficiente produto {prod}"
            estoque[prod] -= qtd
            log.append((prod, pid, -qtd, "Saída por item de pedido"))
            itens_out.append((pid, prod, qtd, preco[prod]))
            total += qtd * preco[prod]
        if acao == "CANCELADO":
            for prod, qtd in itens:
                estoque[prod] += qtd
                log.append((prod, pid, qtd, "Devolução por cancelamento"))
        else:
            for prod, qtd in itens:
                vendas_produto[prod] = vendas_produto.get(prod, 0) + qtd
            if acao == "FINALIZADO":
                vendas_cliente[cliente] = vendas_cliente.get(cliente, 0) + total
        pedidos_out.append((pid, cliente, acao, round(total, 2)))

    def q(v): return "'" + str(v).replace("'", "''") + "'"
    lines = ["-- 02_carga.sql — dados fictícios: clientes, produtos e pedidos",
             "-- Os pedidos entram pelas procedures da package (arquivo 04),",
             "-- do mesmo jeito que um sistema chamaria. Rode 01, 03 e 04 antes deste,",
             "-- ou rode este arquivo depois de criar a package.", ""]
    for c in CLIENTES:
        lines.append(f"INSERT INTO clientes (id, nome, email, cidade, uf) VALUES ({c[0]}, {q(c[1])}, {q(c[2])}, {q(c[3])}, {q(c[4])});")
    lines.append("")
    for p in PRODUTOS:
        lines.append(f"INSERT INTO produtos (id, nome, categoria, preco, estoque) VALUES ({p[0]}, {q(p[1])}, {q(p[2])}, {p[3]:.2f}, {p[4]});")
    lines.append("\nCOMMIT;\n")
    lines.append("-- Pedidos criados via package (criar -> adicionar itens -> finalizar/cancelar)")
    lines.append("DECLARE v_pedido NUMBER; BEGIN")
    for cliente, itens, acao in PEDIDOS:
        lines.append(f"  pkg_pedidos.criar_pedido({cliente}, v_pedido);")
        for prod, qtd in itens:
            lines.append(f"  pkg_pedidos.adicionar_item(v_pedido, {prod}, {qtd});")
        if acao == "FINALIZADO":
            lines.append("  pkg_pedidos.finalizar_pedido(v_pedido);")
        elif acao == "CANCELADO":
            lines.append("  pkg_pedidos.cancelar_pedido(v_pedido);")
    lines.append("  COMMIT;\nEND;\n/")
    open(f"{BASE}/sql/02_carga.sql", "w", encoding="utf-8").write("\n".join(lines) + "\n")

    with open(f"{BASE}/dados/pedidos_resultado.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh); w.writerow(["pedido", "cliente_id", "status", "total"]); w.writerows(pedidos_out)

    fin = [p for p in pedidos_out if p[2] == "FINALIZADO"]
    print(f"Pedidos: {len(pedidos_out)} ({len(fin)} finalizados, "
          f"{sum(1 for p in pedidos_out if p[2]=='CANCELADO')} cancelado, "
          f"{sum(1 for p in pedidos_out if p[2]=='ABERTO')} abertos)")
    print(f"Faturamento finalizado: R$ {sum(p[3] for p in fin):.2f}")
    print("Top produtos:", sorted(((nome_prod[k], v) for k, v in vendas_produto.items()), key=lambda x: -x[1])[:3])
    print("Estoque baixo (<=10):", [(nome_prod[k], v) for k, v in estoque.items() if v <= 10])
    print("Movimentos de estoque no log:", len(log))
    nome_cli = {c[0]: c[1] for c in CLIENTES}
    print("Top clientes:", sorted(((nome_cli[k], round(v,2)) for k, v in vendas_cliente.items()), key=lambda x: -x[1])[:3])

if __name__ == "__main__":
    main()
