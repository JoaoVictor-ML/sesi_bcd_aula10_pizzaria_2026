use pizzaria;

-- excluindo o gatilho caso ja exista
drop trigger if exists atualizarvalorpedido;

-- criando o gatilho
delimiter //

create trigger atualizarvalorpedido
after insert on itens_pedido
for each row
begin

    -- atualizando o valor total do pedido
    update pedidos
    set valor = (
        select sum(valor * quantidade)
        from itens_pedido
        where pedido_id = new.pedido_id
    )
    where pedido_id = new.pedido_id;

end//

delimiter ;


-- desafio 02 - teste 1
-- claudiane mendes trigueiro silva
-- 2 aliche e 1 firense


-- criando o pedido
insert into pedidos values
(
    default,
    (select cliente_id from clientes
     where nome = 'claudiane mendes trigueiro silva'),
    curdate(),
    now(),
    null
);

set @pedidoclaudiane = last_insert_id();

-- inserindo os itens
insert into itens_pedido values
(
    @pedidoclaudiane,
    (select pizza_id from pizzas where nome = 'aliche'),
    2,
    (select valor from pizzas where nome = 'aliche')
),
(
    @pedidoclaudiane,
    (select pizza_id from pizzas where nome = 'firense'),
    1,
    (select valor from pizzas where nome = 'firense')
);


-- desafio 02 - teste 2
-- diogo matos da silva
-- 2 toscana e 1 grega


-- criando o pedido
insert into pedidos values
(
    default,
    (select cliente_id from clientes
     where nome = 'diogo matos da silva'),
    curdate(),
    now(),
    null
);

set @pedidodiogo = last_insert_id();

-- inserindo os itens
insert into itens_pedido values
(
    @pedidodiogo,
    (select pizza_id from pizzas where nome = 'toscana'),
    2,
    (select valor from pizzas where nome = 'toscana')
),
(
    @pedidodiogo,
    (select pizza_id from pizzas where nome = 'grega'),
    1,
    (select valor from pizzas where nome = 'grega')
);


-- desafio 02 - teste 3
-- eder almeida batista de oliveira
-- 1 canadense e 2 margherita


-- criando o pedido
insert into pedidos values
(
    default,
    (select cliente_id from clientes
     where nome = 'eder almeida batista de oliveira'),
    curdate(),
    now(),
    null
);

set @pedidoeder = last_insert_id();

-- inserindo os itens
insert into itens_pedido values
(
    @pedidoeder,
    (select pizza_id from pizzas where nome = 'canadense'),
    1,
    (select valor from pizzas where nome = 'canadense')
),
(
    @pedidoeder,
    (select pizza_id from pizzas where nome = 'margherita'),
    2,
    (select valor from pizzas where nome = 'margherita')
);


-- conferindo os resultados

-- consultando os pedidos
select *
from pedidos
where pedido_id in (
    @pedidoclaudiane,
    @pedidodiogo,
    @pedidoeder
);

-- consultando os itens dos pedidos
select *
from itens_pedido
where pedido_id in (
    @pedidoclaudiane,
    @pedidodiogo,
    @pedidoeder
);

-- verificando o gatilho criado
show triggers;
