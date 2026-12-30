# Sistema de Pedidos — Oracle PL/SQL

Projeto de portfólio da **Letícia Cúgnier** mostrando os objetos clássicos de um banco Oracle trabalhando juntos: **tabelas com constraints, sequences, índices, views, functions, procedures, package e trigger** — num sistema de pedidos de lojinha com regra de negócio de verdade.

> Todos os dados são fictícios, criados para este projeto.

## O que tem aqui

| Objeto | Onde | Para quê |
|---|---|---|
| Tabelas + PK/FK/UNIQUE/CHECK | `sql/01_objetos.sql` | clientes, produtos, pedidos, itens e log de estoque |
| Sequences e índices | `sql/01_objetos.sql` | geração de IDs e busca rápida por cliente/status/produto |
| Functions | `sql/03_funcoes_views_trigger.sql` | `fn_total_pedido`, `fn_estoque`, `fn_classificacao_cliente` (OURO/PRATA/BRONZE) |
| Views | `sql/03_funcoes_views_trigger.sql` | `vw_pedidos`, `vw_top_produtos`, `vw_estoque_baixo`, `vw_ranking_clientes` |
| Trigger | `sql/03_funcoes_views_trigger.sql` | `trg_audita_estoque` registra toda mudança de estoque |
| Package + procedures | `sql/04_package_pedidos.sql` | `pkg_pedidos`: criar, adicionar item, finalizar e cancelar pedido |

## Regras de negócio (na package, não no INSERT solto)

- Só pedido **ABERTO** pode ser alterado — mexer num finalizado/cancelado dá erro tratado (`-20001`)
- Não vende produto inativo nem acima do estoque (`-20003` / `-20004`), com `SELECT ... FOR UPDATE` para não vender o mesmo item duas vezes
- Item repetido no mesmo pedido soma a quantidade (`MERGE`)
- Cancelar **devolve o estoque** de todos os itens
- Pedido sem itens não finaliza (`-20005`)
- Toda saída/devolução de estoque cai no log pela trigger de auditoria

## Resultado com a carga de exemplo

- 12 pedidos: **9 finalizados, 1 cancelado, 2 abertos**
- Faturamento finalizado: **R$ 1.416,30**
- Mais vendidos: Adesivos pack 10un (15), Chaveiro acrílico (7), Ecobag de algodão (6)
- Estoque baixo para reposição: Boné bordado (6) e Quadro decorativo A4 (9)
- Top cliente: Fernanda Oliveira, R$ 429,00 — classificação OURO

## Como rodar

Em qualquer Oracle (Oracle APEX, Live SQL ou XE local), nesta ordem:

1. `sql/01_objetos.sql` — tabelas, sequences e índices
2. `sql/03_funcoes_views_trigger.sql` — functions, views e trigger
3. `sql/04_package_pedidos.sql` — a package
4. `sql/02_carga.sql` — clientes, produtos e pedidos (criados chamando a package)
5. `sql/05_consultas_e_testes.sql` — relatórios e testes de erro

Sem Oracle, rode `python3 simular.py` — ele aplica as mesmas regras e confere os números acima.

## Tecnologias

Oracle Database · PL/SQL (package, procedures, functions, trigger, MERGE, exceções) · SQL (views, constraints, sequences, índices)
