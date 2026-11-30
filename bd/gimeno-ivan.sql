-- GBD · Examen 1 · Parte 4 · Consultas a la liga

-- Base liga. Puedes usar la chuleta de SELECT, en Moodle.

-- Entrega: este fichero, guardado con tu apellido y tu nombre (garcia-ana.sql), en la tarea de Moodle
-- «Examen 1 · Consultas». Está en la carpeta «examen» del escritorio.

-- Antes de empezar, comprueba que tienes los datos:
SELECT COUNT(*) FROM jugador;   -- 48
SELECT COUNT(*) FROM gol;       -- 68

-- Equipos: 1 CD Moncayo, 2 Atlético Ebro, 3 Huesca Sala, 4 Teruel Mudéjar FS,
-- 5 Delicias FS, 6 Cinco Villas FS.


-- S1. Cierres con dorsal del 5 al 10, ordenados por dorsal y, a igual dorsal, por nombre.

select 
    nombre, 
    posicion, 
    dorsal
from jugador
where posicion = 'cierre'
and dorsal between 5 and 10
order by dorsal, nombre;

-- S2. Los cinco goles marcados más tarde: partido, jugador y minuto.

select
	id_partido,
	id_jugador,
	minuto
from gol
order by minuto desc
limit 5;


-- S3. Partidos de las jornadas 3 a 5: número, jornada, una columna diferencia con los goles
--     del local menos los del visitante y una columna marcador que diga ajustado si la diferencia
--     es de un gol o menos, gane quien gane, y amplio si no.

select id_partido,jornada, abs(goles_local - goles_visitante) as diferencia,
if(abs(goles_local - goles_visitante) <= 1, 'ajustado', 'amplio') as marcador
from partido
where jornada between 3 and 5;

-- S4. Por equipo (por número), cuántos goles ha marcado jugando en casa, de más a menos.

select
	id_local, sum(goles_local) as goles
from partido
group by id_local
order by goles desc;

-- S5. Por equipo: la fecha de nacimiento de su jugador más veterano y la de su jugador más joven,
--     empezando por el equipo con el jugador más joven.

select
	id_equipo, 
	min(fecha_nacimiento) as veterano,
	max(fecha_nacimiento) as joven
from jugador
group by id_equipo
order by joven desc;

-- S6. Equipos (por número) que han marcado 2 goles o más en casa en dos partidos o más, y en
--     cuántos partidos lo han hecho.

select
	id_local, count(*) as partidos
from partido
where goles_local >= 2
group by id_local
having count(*) >= 2;