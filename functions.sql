use pizzaria;

drop function if exists moeda;

delimiter //

create function moeda(v float)
returns text
begin
    declare x varchar(20);

    set x = format(v, 2, 'de_DE');

    return concat('r$ ', x);
end//

delimiter ;

select moeda(1250.50);
