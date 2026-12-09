-- GBD · SQL 4 · JOIN en la liga
-- Base: liga (sql-1/liga.sql). Teoría: teoría 3, apartado 6.
-- Individual, en DBeaver. Debajo de cada enunciado, la consulta y cuántas filas salen.
-- Ctrl+Intro ejecuta la consulta donde está el cursor.
--
-- Claves ajenas de la liga: cada JOIN sigue una.
--   gol.id_jugador        ->  jugador.id_jugador
--   gol.id_partido        ->  partido.id_partido
--   jugador.id_equipo     ->  equipo.id_equipo
--   partido.id_local      ->  equipo.id_equipo
--   partido.id_visitante  ->  equipo.id_equipo
USE liga;

-- Comprobación: 6 / 48 / 15 / 68
SELECT COUNT(*) FROM equipo;
SELECT COUNT(*) FROM jugador;
SELECT COUNT(*) FROM partido;
SELECT COUNT(*) FROM gol;

-- =====================================================================
-- Composición interna: INNER JOIN
-- =====================================================================

-- 1 · Los goles del partido 6, ordenados por minuto: minuto, nombre y dorsal del goleador · filas:

select
    gol.minuto,
    jugador.nombre,
    jugador.dorsal
from gol
inner JOIN
    jugador on gol.id_jugador = jugador.id_jugador
where gol.id_partido = 6
order by gol.minuto


-- 2 · Los jugadores de los equipos de Zaragoza: equipo, dorsal, nombre y posición,
--     ordenados por equipo y dorsal · filas:

select
    equipo.nombre as nombre_equipo,
    jugador.dorsal,
    jugador.nombre,
    jugador.posicion
from equipo
inner join
    jugador on jugador.id_equipo = equipo.id_equipo
where equipo.ciudad = "Zaragoza"
order by
    equipo.id_equipo,
    jugador.dorsal

-- 3 · Los partidos de la jornada 4 con el nombre del local, el resultado y el nombre del
--     visitante · filas:

SELECT 
    el.nombre AS local,
    CONCAT(p.goles_local, ' - ', p.goles_visitante) AS resultado,
    ev.nombre AS visitante
FROM partido p
INNER JOIN equipo el ON p.id_local = el.id_equipo
INNER JOIN equipo ev ON p.id_visitante = ev.id_equipo
WHERE p.jornada = 4;
    

-- 4 · Los partidos que ha ganado el equipo local: jornada, los dos nombres y el resultado,
--     ordenados por jornada · filas:

select
    jornada,
    el.nombre as local,
    ev.nombre as visitante,
    CONCAT(p.goles_local, '-', p.goles_visitante) as resultado
from partido p
inner join equipo el on p.id_local = el.id_equipo
inner join equipo ev on p.id_visitante = ev.id_equipo
where p.goles_local > p.goles_visitante
order by jornada

-- 5 · Goles marcados por cada equipo, con el nombre del equipo, de más a menos · filas:


SELECT 
    e.nombre AS equipo,
    COUNT(g.id_gol) AS total_goles
FROM equipo e
INNER JOIN jugador j ON e.id_equipo = j.id_equipo
INNER JOIN gol g ON j.id_jugador = g.id_jugador
GROUP BY e.id_equipo, e.nombre
ORDER BY total_goles DESC;

-- 6 · Los jugadores con 3 goles o más: nombre, equipo y goles, de más a menos · filas:

select
    jugador.nombre,
    equipo.nombre,
    count(gol.id_gol) as total_goles
from jugador
inner join equipo ON jugador.id_jugador = equipo.id_jugador
inner join gol on jugador.id_jugador = gol.id_jugador
order by total_goles desc;

-- =====================================================================
-- Composición externa: LEFT JOIN
-- =====================================================================

-- 7 · Cada equipo con los partidos que ha jugado en casa y los goles que ha marcado como
--     local. Tienen que salir los seis, con 0 y no con NULL · filas:

select
    equipo.nombre,
    count(partido.id_local),
    sum(partido.goles_local)
from partido
left join equipo on partido.id_locaL = equipo.id_equipo
group by equipo.nombre;

-- 8 · Los jugadores que no han marcado ningún gol: equipo, nombre y posición · filas:

SELECT 
    e.nombre AS equipo,
    j.nombre AS jugador,
    j.posicion
FROM jugador j
INNER JOIN equipo e ON j.id_equipo = e.id_equipo
LEFT JOIN gol g ON j.id_jugador = g.id_jugador
WHERE g.id_gol IS NULL;