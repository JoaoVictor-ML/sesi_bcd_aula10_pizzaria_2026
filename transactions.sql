use pizzaria;

drop procedure if exists registrarPedido;

delimiter //

create procedure registrarPedido(
    cli_id int,
    piz1 int,
    qtd1 int,
    piz2 int,
    qtd2 int,
    piz3 int,
    qtd3 int
)
begin

    declare novo_pedido int;

    -- identificando erros na transacao
    declare exit handler for sqlexception
    begin
        rollback;
        select 'erro na transacao - alteracoes desfeitas' as resultado;
    end;

    -- iniciando a transacao
    start transaction;

    -- criando o pedido
    insert into pedidos values
    (default, cli_id, curdate(), now(), null);

    -- guardando o id do pedido
    set novo_pedido = last_insert_id();

    -- guardando o id para conferir depois
    set @pedido_teste = novo_pedido;

    -- inserindo o primeiro item
    insert into itens_pedido values
    (
        novo_pedido,
        piz1,
        qtd1,
        (select valor from pizzas where pizza_id = piz1)
    );

    -- inserindo o segundo item
    insert into itens_pedido values
    (
        novo_pedido,
        piz2,
        qtd2,
        (select valor from pizzas where pizza_id = piz2)
    );

    -- inserindo o terceiro item
    insert into itens_pedido values
    (
        novo_pedido,
        piz3,
        qtd3,
        (select valor from pizzas where pizza_id = piz3)
    );

    -- calculando o valor total do pedido
    update pedidos
    set valor = (
        select sum(valor * quantidade)
        from itens_pedido
        where pedido_id = novo_pedido
    )
    where pedido_id = novo_pedido;

    -- confirmando a transacao
    commit;

    select 'transacao efetivada com sucesso' as resultado;

end//

delimiter ;

-- TESTE 1 - TRANSACAO COM COMMIT
-- cliente walter paulo costenaro
-- 1 atum, 2 napolitanas e 1 toscana

set @cliente = 98;

set @pizza1 = 5;

set @pizza2 = 28;

set @pizza3 = (
    select pizza_id from pizzas
    where nome = 'toscana'
);

-- executando a procedure
call registrarPedido(
    @cliente,
    @pizza1, 1,
    @pizza2, 2,
    @pizza3, 1
);

-- conferindo o pedido criado
select * from pedidos
where pedido_id = @pedido_teste;

-- conferindo os itens do pedido
select * from itens_pedido
where pedido_id = @pedido_teste;

-- TESTE 2 - TRANSACAO COM ROLLBACK
-- utilizando um pizza_id inexistente
-- para provocar um erro na terceira insercao

call registrarPedido(
    @cliente,
    @pizza1, 1,
    @pizza2, 2,
    999999, 1
);

-- verificando se o pedido foi desfeito
select * from pedidos
where pedido_id = @pedido_teste;

-- verificando se os itens foram desfeitos
select * from itens_pedido
where pedido_id = @pedido_teste;

-- CONFERINDO OS RESULTADOS

select * from pedidos
order by pedido_id desc
limit 5;

select * from itens_pedido
order by pedido_id desc
limit 10;
