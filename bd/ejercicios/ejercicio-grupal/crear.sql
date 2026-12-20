DROP DATABASE IF EXISTS clinica_veterinaria;
CREATE DATABASE clinica_veterinaria
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_spanish_ci;
USE clinica_veterinaria;

CREATE TABLE cliente (
  dni      VARCHAR(9)  PRIMARY KEY,
  nombre   VARCHAR(80) NOT NULL,
  telefono VARCHAR(15) NOT NULL
);

CREATE TABLE veterinario (
  num_colegiado VARCHAR(20) PRIMARY KEY,
  nombre        VARCHAR(80) NOT NULL
);

CREATE TABLE mascota (
  id_mascota       INT         AUTO_INCREMENT PRIMARY KEY,
  nombre           VARCHAR(50) NOT NULL,
  especie          VARCHAR(10) NOT NULL,
  fecha_nacimiento DATE,
  dni_cliente      VARCHAR(9)  NOT NULL,
  CONSTRAINT ck_mascota_especie
    CHECK (especie IN ('perro', 'gato', 'conejo', 'ave', 'otro')),
  CONSTRAINT fk_mascota_cliente
    FOREIGN KEY (dni_cliente)
    REFERENCES cliente (dni)
);

CREATE TABLE consulta (
  id_consulta   INT          AUTO_INCREMENT PRIMARY KEY,
  fecha         DATE         NOT NULL,
  motivo        VARCHAR(200) NOT NULL,
  importe       DECIMAL(8,2) NOT NULL,
  id_mascota    INT          NOT NULL,
  num_colegiado VARCHAR(20)  NOT NULL,
  CONSTRAINT ck_consulta_importe
    CHECK (importe >= 0),
  CONSTRAINT fk_consulta_mascota
    FOREIGN KEY (id_mascota)
    REFERENCES mascota (id_mascota),
  CONSTRAINT fk_consulta_veterinario
    FOREIGN KEY (num_colegiado)
    REFERENCES veterinario (num_colegiado)
);