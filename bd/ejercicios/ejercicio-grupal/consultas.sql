-- 1. JOIN de dos tablas con un filtro
select c.nombre as cliente, m.nombre as mascota, m.especie
from cliente c
join mascota m on c.dni = m.dni_cliente
where m.especie = 'gato';

-- 2. JOIN de tres o más tablas, pasando por la tabla intermedia
select m.nombre as mascota, c.nombre as cliente, co.fecha, co.motivo, v.nombre as veterinario
from consulta co
join mascota m on co.id_mascota = m.id_mascota
join cliente c on m.dni_cliente = c.dni
join veterinario v on co.num_colegiado = v.num_colegiado;

-- 3. JOIN con GROUP BY y COUNT
select v.nombre as veterinario, count(co.id_consulta) as num_consultas
from veterinario v
join consulta co on v.num_colegiado = co.num_colegiado
group by v.num_colegiado, v.nombre;

-- 4. JOIN con GROUP BY, SUM y HAVING
select c.nombre as cliente, sum(co.importe) as total_gastado
from cliente c
join mascota m on c.dni = m.dni_cliente
join consulta co on m.id_mascota = co.id_mascota
group by c.dni, c.nombre
having sum(co.importe) > 100;

-- 5. LEFT JOIN: que salgan todos, también los que tienen 0
select m.nombre as mascota, count(co.id_consulta) as num_consultas
from mascota m
left join consulta co on m.id_mascota = co.id_mascota
group by m.id_mascota, m.nombre;

-- 6. LEFT JOIN ... IS NULL: los que no tienen ninguno
select m.nombre as mascota, m.especie
from mascota m
left join consulta co on m.id_mascota = co.id_mascota
where co.id_consulta is null;

-- 7. JOIN que repite filas y DISTINCT para que cada uno salga una vez
select distinct c.nombre as cliente
from cliente c
join mascota m on c.dni = m.dni_cliente
where m.especie = 'gato';

-- 8. "El que más": ORDER BY ... DESC y LIMIT 1
select c.nombre as cliente, sum(co.importe) as total_gastado
from cliente c
join mascota m on c.dni = m.dni_cliente
join consulta co on m.id_mascota = co.id_mascota
group by c.dni, c.nombre
order by total_gastado desc
limit 1;

-- 9. La pregunta 6 otra vez, con GROUP BY ... HAVING COUNT(...) = 0
select m.nombre as mascota, m.especie
from mascota m
left join consulta co on m.id_mascota = co.id_mascota
group by m.id_mascota, m.nombre, m.especie
having count(co.id_consulta) = 0;