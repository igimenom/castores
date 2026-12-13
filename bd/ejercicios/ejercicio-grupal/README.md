# Caso 2 · Clínica veterinaria (castores)
## 1. El caso

**El caso, en tres o cuatro líneas con vuestras palabras.**

Una clínica veterinaria almacena los datos de los clientes. Los clientes pueden tener varias mascotas. Las mascotas son atendidas en consultas. En cada consulta hay un veterinario.

## 2. El diseño

**El diagrama y, para cada relación, por qué es 1:N o N:M y dónde ha quedado la clave ajena. Las decisiones que habéis tomado y el enunciado no decía.**
![diseno](diseno.png)

En este caso, todas las relaciones son 1:N. Revisemos:
* Relacion `tiene`: un cliente puede tener ninguna o muchas mascotas (0:N) y una mascota *es tenida* o *poseída* por un cliente (1:1).  
* Relación `acude`: una mascota acude a ninguna o muchas consultas (0:N) y una consulta la acude una mascota (1:1).
* Relación `atiende`: un veterinario atiende ninguna o muchas consultas (0:N) y una consulta es atendida por un veterinario (1:1).

## 3. Las restricciones

**Cuáles pone el gestor (NOT NULL, UNIQUE, CHECK, claves ajenas) y cuáles no puede comprobar y por qué (teoría 4, apartado 4.6).**

## 4. El diccionario de datos

**(teoría 4, apartado 9): una tabla por cada tabla, con columna, tipo, si admite nulos, si es clave y qué significa.**

## 5. Dónde ha guardado MariaDB las tablas

**La salida de SHOW TABLE STATUS; y qué motor usan.**

## 6. Las consultas

**Cada pregunta, la consulta, el resultado (copiado o captura) y una frase que explique cómo funciona.**

## 7. Quién ha hecho qué.