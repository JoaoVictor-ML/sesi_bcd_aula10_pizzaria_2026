use pizzaria;

-- parte 1 - cliente walter paulo
-- 1 pizza de atum e 2 napolitanas


-- consultando os valores das pizzas
select valor from pizzas where pizza_id = 5;
select valor from pizzas where pizza_id = 28;

-- criando o pedido
insert into pedidos values
(default, 98, curdate(), now(), null);

-- guardando o id do pedido
set @pedido = last_insert_id();

-- inserindo os itens do pedido
insert into itens_pedido values
(@pedido, 5, 1, (select valor from pizzas where pizza_id = 5)),
(@pedido, 28, 2, (select valor from pizzas where pizza_id = 28));

-- calculando o valor total
update pedidos
set valor = (
    select sum(valor * quantidade)
    from itens_pedido
    where pedido_id = @pedido
)
where pedido_id = @pedido;

-- conferindo o resultado
select * from pedidos where pedido_id = @pedido;
select * from itens_pedido where pedido_id = @pedido;

-- parte 2 - procedure atualizar valor

drop procedure if exists atualizavalorpedido;

delimiter //

create procedure atualizavalorpedido(id int)
begin

    update pedidos
    set valor = (
        select sum(valor * quantidade)
        from itens_pedido
        where pedido_id = id
    )
    where pedido_id = id;

end//

delimiter ;

-- testando a procedure

update pedidos
set valor = null
where pedido_id = @pedido;

call atualizavalorpedido(@pedido);

-- conferindo o resultado
select * from pedidos where pedido_id = @pedido;

-- consultando procedures existentes
show procedure status where db = 'pizzaria';


-- parte 3 - desafio 01
-- procedure pedidodeumitem

drop procedure if exists pedidodeumitem;

delimiter //

create procedure pedidodeumitem(
    cli_id int,
    piz_id int,
    qtd int
)
begin

    declare novopedido int;

    -- criando o pedido
    insert into pedidos values
    (default, cli_id, curdate(), now(), null);

    -- guardando o id do pedido
    set novopedido = last_insert_id();

    -- inserindo a pizza no pedido
    insert into itens_pedido values
    (
        novopedido,
        piz_id,
        qtd,
        (select valor from pizzas where pizza_id = piz_id)
    );

    -- calculando o valor total
    call atualizavalorpedido(novopedido);

end//

delimiter ;


-- teste 1 - thamires de campos luz
-- 1 pizza vienense


set @cliente = (
    select cliente_id from clientes
    where nome = 'thamires de campos luz'
);

set @pizza = (
    select pizza_id from pizzas
    where nome = 'vienense'
);

call pedidodeumitem(@cliente, @pizza, 1);


-- teste 2 - everton jose de souza
-- 2 pizzas toscana


set @cliente = (
    select cliente_id from clientes
    where nome = 'everton jose de souza'
);

set @pizza = (
    select pizza_id from pizzas
    where nome = 'toscana'
);

call pedidodeumitem(@cliente, @pizza, 2);


-- teste 3 - silvia roberta de jesus garcia
-- 1 canadense e 2 cubanas


-- criando o pedido
insert into pedidos values
(
    default,
    (select cliente_id from clientes
     where nome = 'silvia roberta de jesus garcia'),
    curdate(),
    now(),
    null
);

set @pedidosilvia = last_insert_id();

-- inserindo as pizzas
insert into itens_pedido values
(
    @pedidosilvia,
    (select pizza_id from pizzas where nome = 'canadense'),
    1,
    (select valor from pizzas where nome = 'canadense')
),
(
    @pedidosilvia,
    (select pizza_id from pizzas where nome = 'cubana'),
    2,
    (select valor from pizzas where nome = 'cubana')
);

-- calculando o valor total
call atualizavalorpedido(@pedidosilvia);



-- conferindo desafio 01


select * from pedidos
order by pedido_id desc
limit 5;

select * from itens_pedido
order by pedido_id desc
limit 10;
