# Caso 2 · Clínica veterinaria (castores)
## 1. El caso

**El caso, en tres o cuatro líneas con vuestras palabras.**

Una clínica veterinaria almacena los datos de los clientes. Los clientes pueden tener varias mascotas. Las mascotas son atendidas en consultas. En cada consulta hay un veterinario.

Atributos para cada tabla:
* **Cliente**: dni_cliente (PK), nombre, teléfono
* **Mascota**: id_mascota (PK), nombre, especie, fecha_nacimiento ?
* **Consulta**: id_fecha (PK), motivo, importe
* **Veterinario**: num_colegiado (PK), nombre

## 2. El diseño

**El diagrama y, para cada relación, por qué es 1:N o N:M y dónde ha quedado la clave ajena. Las decisiones que habéis tomado y el enunciado no decía.**
![diseno](diseno.png)

En este caso, todas las relaciones son 1:N. Revisemos:
* Relacion `tiene`: un cliente puede tener ninguna o muchas mascotas (0:N) y una mascota *es tenida* o *poseída* por un cliente (1:1).  
* Relación `acude`: una mascota acude a ninguna o muchas consultas (0:N) y una consulta la acude una mascota (1:1).
* Relación `atiende`: un veterinario atiende ninguna o muchas consultas (0:N) y una consulta es atendida por un veterinario (1:1).

En las relaciones 1:N, la clave ajena (FK) siempre pasa a la tabla del lado N (el lado de "muchos"):

Relación ``tiene`` (``Cliente`` 1:N ``Mascota``): la clave ajena ``dni_cliente`` va en la tabla ``Mascota``, porque cada mascota pertenece a un único cliente.

Relación ``acude`` (``Mascota`` 1:N ``Consulta``): la clave ajena ``id_mascota`` va en la tabla ``Consulta``, porque cada consulta corresponde a una sola mascota.

Relación ``atiende`` (``Veterinario`` 1:N ``Consulta``): la clave ajena ``num_colegiado`` va en la tabla ``Consulta``, porque cada consulta la atiende un único veterinario.

Decisiones tomadas que el enunciado no especificaba:

Se asume que un cliente puede registrarse antes de tener mascotas (cardinalidad mínima 0) y que una mascota no puede ser compartida por varios dueños (máxima 1).

Se asume que un veterinario o una mascota recién registrados pueden no tener aún consultas (mínima 0).

Se asume que en cada consulta solo interviene un veterinario y se atiende a una única mascota.

## 3. Las restricciones

**Cuáles pone el gestor (NOT NULL, UNIQUE, CHECK, claves ajenas) y cuáles no puede comprobar y por qué (teoría 4, apartado 4.6).**

### A. Restricciones que sí comprueba el gestor (SGBD)
Son aquellas que pueden validarse de forma automática con los datos almacenados en la propia base de datos mediante la definición de tablas (DDL):

* ``NOT NULL`` (Obligatoriedad):

    * En ``Cliente``: nombre, apellidos y al menos un medio de contacto (teléfono o correo).

    * En ``Mascota``: nombre, especie y la clave ajena ``id_cliente`` (no puede haber mascotas huérfanas sin dueño).

    * En ``Veterinario``: nombre, apellidos y número de colegiado.

    * En ``Consulta``: fecha/hora, ``id_mascota`` e ``id_veterinario`` (una consulta no puede existir sin paciente ni veterinario).

* ``UNIQUE`` (Unicidad):

    * En ``Cliente``: DNI/NIF y correo electrónico (evita duplicar al mismo cliente).

    * En ``Veterinario``: número de colegiado y DNI/NIF.

    * En ``Mascota``: número de microchip (si se almacena).

* ``CHECK`` (Validación de dominio/valores):

    * En ``Mascota``: fecha de nacimiento no futura (o menor o igual a la fecha actual) y peso mayor que 0 (peso > 0).

    * En ``Consulta``: importe/precio mayor o igual que 0 (precio >= 0) y fecha de consulta no anterior a la fecha de nacimiento de la mascota (si estuviera en la misma tabla; si está en tablas distintas, requeriría un trigger).

* Claves ajenas (``FOREIGN KEY`` / Integridad referencial):

    * ``Mascota.id_cliente`` debe existir previamente en ``Cliente``.

    * ``Consulta.id_mascota`` debe existir en ``Mascota``.

    * ``Consulta.id_veterinario`` debe existir en ``Veterinario``.

    * *Comportamiento al borrar*: por ejemplo, impedir borrar un cliente si tiene mascotas registradas (``ON DELETE RESTRICT``) o impedir borrar un veterinario si tiene consultas en el historial.

### B. Restricciones que el gestor no puede comprobar (y por qué)

Son reglas de negocio o del mundo real que exceden las capacidades de las restricciones declarativas básicas del SGBD porque dependen de información externa, lógica temporal compleja o verificaciones físicas:

* **Veracidad de los datos en el mundo real**: el gestor no puede saber si el dueño registrado de la mascota es realmente su propietario legal, si el microchip es auténtico o si el número de colegiado del veterinario está vigente en el colegio oficial.

* **Solapamiento de consultas** (disponibilidad real): sin lógica adicional (como triggers o programación en la aplicación), una restricción básica ``UNIQUE`` no impide que un mismo veterinario tenga dos consultas solapadas en el tiempo (por ejemplo, una a las 10:00 y otra a las 10:15 si cada consulta dura 30 minutos).

* **Existencia de consultas en curso o fuera de horario**: validar que una consulta se agende solo dentro del horario de apertura de la clínica o en días laborables no se suele resolver solo con claves y ``UNIQUE``, sino en la capa de aplicación o con lógica procedural.

* **Coherencia clínica**: el gestor no puede comprobar si el tratamiento, la dosis o la vacuna aplicada en una consulta es médicamente adecuada para la especie o el peso de esa mascota.

* **Reglas entre tablas con ``CHECK``**: en la mayoría de los SGBD (como MySQL o PostgreSQL), una cláusula ``CHECK`` solo puede consultar columnas de la misma fila y tabla; por ejemplo, no puede comprobar directamente que ``Consulta.fecha >= Mascota.fecha_nacimiento`` sin recurrir a un trigger o a la aplicación.
## 4. El diccionario de datos

**(teoría 4, apartado 9): una tabla por cada tabla, con columna, tipo, si admite nulos, si es clave y qué significa.**

### Cliente (tabla)

| Columna | Tipo | Nulo | Clave | Significado | Dominio | Ejemplo |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `dni` | `VARCHAR(9)` | No | PK | Documento nacional de identidad del cliente (no se repite) | 8 dígitos y 1 letra (formato DNI/NIE) | `12345678A` |
| `nombre` | `VARCHAR(80)` | No | | Nombre y apellidos del cliente | | `Ana López` |
| `telefono` | `VARCHAR(15)` | No | | Teléfono de contacto | 9 dígitos (puede incluir prefijo) | `612345678` |

---

### Mascota (tabla)

| Columna | Tipo | Nulo | Clave | Significado | Dominio | Ejemplo |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `id_mascota` | `INT` | No | PK | Identificador único de la mascota | Entero positivo | `1` |
| `nombre` | `VARCHAR(50)` | No | | Nombre de la mascota | | `Toby` |
| `especie` | `VARCHAR(10)` | No | | Especie animal | `perro`, `gato`, `conejo`, `ave`, `otro` | `perro` |
| `fecha_nacimiento` | `DATE` | Sí | | Fecha de nacimiento (puede desconocerse) | Año-mes-día | `2021-05-10` |
| `dni_cliente` | `VARCHAR(9)` | No | FK → `cliente` | Dueño de la mascota | Un `dni` que exista en `cliente` | `12345678A` |

---

### Veterinario (tabla)

| Columna | Tipo | Nulo | Clave | Significado | Dominio | Ejemplo |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `num_colegiado` | `VARCHAR(20)` | No | PK | Número de colegiado del veterinario (no se repite) | Código único alfanumérico | `Z-1042` |
| `nombre` | `VARCHAR(80)` | No | | Nombre y apellidos del veterinario | | `Carlos Ruiz` |

---

### Consulta (tabla)

| Columna | Tipo | Nulo | Clave | Significado | Dominio | Ejemplo |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `id_consulta` | `INT` | No | PK | Identificador único de la consulta | Entero positivo | `101` |
| `fecha` | `DATE` | No | | Fecha en la que se realiza la consulta | Año-mes-día | `2026-12-20` |
| `motivo` | `VARCHAR(200)` | No | | Razón o descripción de la visita | Texto descriptivo | `Vacuna anual` |
| `importe` | `DECIMAL(8,2)` | No | | Coste de la consulta en euros | Mayor o igual que 0 (`>= 0`) | `45.50` |
| `id_mascota` | `INT` | No | FK → `mascota` | Mascota atendida | Un `id_mascota` que exista en `mascota` | `1` |
| `num_colegiado` | `VARCHAR(20)` | No | FK → `veterinario` | Veterinario que atiende la consulta | Un `num_colegiado` que exista en `veterinario` | `Z-1042` |

## 5. Dónde ha guardado MariaDB las tablas

**La salida de SHOW TABLE STATUS; y qué motor usan.**
|Name|Engine|Version|Row_format|Rows|Avg_row_length|Data_length|Max_data_length|Index_length|Data_free|Auto_increment|Create_time|Update_time|Check_time|Collation|Checksum|Create_options|Comment|Max_index_length|Temporary|
|----|------|-------|----------|----|--------------|-----------|---------------|------------|---------|--------------|-----------|-----------|----------|---------|--------|--------------|-------|----------------|---------|
|cliente|InnoDB|10|Dynamic|8|2048|16384|0|0|0||2026-12-20 13:49:37.000|2026-12-20 13:53:08.000||utf8mb4_spanish_ci||||0|N|
|consulta|InnoDB|11|Dynamic|20|819|16384|0|32768|0|21|2026-12-20 13:49:37.000|2026-12-20 13:53:08.000||utf8mb4_spanish_ci||||0|N|
|mascota|InnoDB|11|Dynamic|12|1365|16384|0|16384|0|13|2026-12-20 13:49:37.000|2026-12-20 13:53:08.000||utf8mb4_spanish_ci||||0|N|
|veterinario|InnoDB|10|Dynamic|3|5461|16384|0|0|0||2026-12-20 13:49:37.000|2026-12-20 13:53:08.000||utf8mb4_spanish_ci||||0|N|

## 6. Las consultas

**Cada pregunta, la consulta, el resultado (copiado o captura) y una frase que explique cómo funciona.**
### 1. JOIN de dos tablas con un filtro

```sql
select c.nombre as cliente, m.nombre as mascota, m.especie
from cliente c
join mascota m on c.dni = m.dni_cliente
where m.especie = 'gato';
```

![Resultado consulta 1](capturas/consulta1.PNG)

**Cómo funciona:** Une cada cliente con sus mascotas por el DNI y filtra con `where` para mostrar únicamente las filas donde la especie es `'gato'`.

---

### 2. JOIN de tres o más tablas, pasando por la tabla intermedia

```sql
select m.nombre as mascota, c.nombre as cliente, co.fecha, co.motivo, v.nombre as veterinario
from consulta co
join mascota m on co.id_mascota = m.id_mascota
join cliente c on m.dni_cliente = c.dni
join veterinario v on co.num_colegiado = v.num_colegiado;
```

![Resultado consulta 2](capturas/consulta2.PNG)

**Cómo funciona:** Enlaza la tabla `consulta` con `mascota`, `cliente` y `veterinario` mediante sus claves ajenas para mostrar toda la información completa de cada visita en una sola fila.

---

### 3. JOIN con GROUP BY y COUNT

```sql
select v.nombre as veterinario, count(co.id_consulta) as num_consultas
from veterinario v
join consulta co on v.num_colegiado = co.num_colegiado
group by v.num_colegiado, v.nombre;
```

![Resultado consulta 3](capturas/consulta3.PNG)

**Cómo funciona:** Une los veterinarios con sus consultas, los agrupa por número de colegiado y nombre, y cuenta cuántas consultas ha atendido cada uno con `count`.

---

### 4. JOIN con GROUP BY, SUM y HAVING

```sql
select c.nombre as cliente, sum(co.importe) as total_gastado
from cliente c
join mascota m on c.dni = m.dni_cliente
join consulta co on m.id_mascota = co.id_mascota
group by c.dni, c.nombre
having sum(co.importe) > 100;
```

![Resultado consulta 4](capturas/consulta4.PNG)

**Cómo funciona:** Suma el importe de todas las consultas de las mascotas de cada cliente y usa `having` para filtrar y mostrar solo a los que han gastado más de 100 €.

---

### 5. LEFT JOIN: que salgan todos, también los que tienen 0

```sql
select m.nombre as mascota, count(co.id_consulta) as num_consultas
from mascota m
left join consulta co on m.id_mascota = co.id_mascota
group by m.id_mascota, m.nombre;
```

![Resultado consulta 5](capturas/consulta5.PNG)

**Cómo funciona:** Usa `left join` para conservar todas las mascotas aunque no tengan consultas registradas, y al contar `co.id_consulta` (en lugar de `*`) las que nunca han ido aparecen con un `0`.

---

### 6. LEFT JOIN ... IS NULL: los que no tienen ninguno

```sql
select m.nombre as mascota, m.especie
from mascota m
left join consulta co on m.id_mascota = co.id_mascota
where co.id_consulta is null;
```

![Resultado consulta 6](capturas/consulta6.PNG)

**Cómo funciona:** Mantiene todas las mascotas con `left join` y filtra con `where co.id_consulta is null` para quedarse únicamente con las que no tienen ninguna consulta asociada.

---

### 7. JOIN que repite filas y DISTINCT para que cada uno salga una vez

```sql
select distinct c.nombre as cliente
from cliente c
join mascota m on c.dni = m.dni_cliente
where m.especie = 'gato';
```

![Resultado consulta 7](capturas/consulta7.PNG)

**Cómo funciona:** Busca los clientes que tienen gatos y aplica `distinct` para eliminar nombres repetidos en caso de que un mismo cliente tenga más de un gato.

---

### 8. "El que más": ORDER BY ... DESC y LIMIT 1

```sql
select c.nombre as cliente, sum(co.importe) as total_gastado
from cliente c
join mascota m on c.dni = m.dni_cliente
join consulta co on m.id_mascota = co.id_mascota
group by c.dni, c.nombre
order by total_gastado desc
limit 1;
```

![Resultado consulta 8](capturas/consulta8.PNG)

**Cómo funciona:** Calcula el gasto total de cada cliente, ordena los resultados de mayor a menor con `order by ... desc` y toma únicamente la primera fila con `limit 1` (si hay empate, solo muestra uno).

---

### 9. La pregunta 6 otra vez, con GROUP BY ... HAVING COUNT(...) = 0

```sql
select m.nombre as mascota, m.especie
from mascota m
left join consulta co on m.id_mascota = co.id_mascota
group by m.id_mascota, m.nombre, m.especie
having count(co.id_consulta) = 0;
```

![Resultado consulta 9](capturas/consulta9.PNG)

**Cómo funciona:** Agrupa todas las mascotas tras el `left join` y filtra los grupos con `having count(co.id_consulta) = 0` para devolver las mismas mascotas sin consultas que la pregunta 6, aunque la opción del `is null` es más directa y eficiente.
## 7. Quién ha hecho qué.

**Iván**: 2, 3, 4

**Marcos**: 5, 6.1, 6.2, 6.3

**Javier**: 6.4, 6.5, 6.6

**Bruno**: 6.7, 6.8, 6.9

**Moha**: 1