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
|---|---|---|---|---|---|---|
| `id_jugador` | `INT` | No | PK | Identificador del jugador en la liga | Entero positivo | `32` |
| `nombre` | `VARCHAR(80)` | No | | Nombre y apellidos | | `Víctor Gil` |
| `posicion` | `VARCHAR(10)` | No | | Posición en el campo | `portero`, `cierre`, `ala`, `pívot` | `pívot` |
| `dorsal` | `TINYINT UNSIGNED` | No | UK con `id_equipo` | Número de la camiseta. No se repite dentro de un equipo | 1 a 99 | `3` |
| `fecha_nacimiento` | `DATE` | No | | | Año-mes-día | `1995-12-14` |
| `id_equipo` | `INT` | No | FK → `equipo` | Equipo en el que juega | Un `id_equipo` que exista | `4` |

## 5. Dónde ha guardado MariaDB las tablas

**La salida de SHOW TABLE STATUS; y qué motor usan.**

## 6. Las consultas

**Cada pregunta, la consulta, el resultado (copiado o captura) y una frase que explique cómo funciona.**

## 7. Quién ha hecho qué.