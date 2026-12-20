USE clinica_veterinaria;

INSERT INTO cliente (dni, nombre, telefono)
VALUES ('12345678A', 'Ana López', '611223344'),
       ('23456789B', 'Carlos Ruiz', '622334455'),
       ('34567890C', 'Elena Martín', '633445566'),
       ('45678901D', 'David Sánchez', '644556677'),
       ('56789012E', 'Laura Fernández', '655667788'),
       ('67890123F', 'Javier Gómez', '666778899'),
       ('78901234G', 'Sofía Torres', '677889900'),
       ('89012345H', 'Pablo Navarro', '688990011');

INSERT INTO veterinario (num_colegiado, nombre)
VALUES ('Z-1001', 'Lucía Serrano'),
       ('Z-1002', 'Marcos Vidal'),
       ('Z-1003', 'Marta Domínguez');

INSERT INTO mascota (nombre, especie, fecha_nacimiento, dni_cliente)
VALUES ('Toby', 'perro', '2020-03-15', '12345678A'),
       ('Luna', 'gato', '2021-07-22', '12345678A'),
       ('Kiko', 'ave', '2023-01-10', '12345678A'),
       ('Misi', 'gato', '2019-11-05', '23456789B'),
       ('Bigotes', 'gato', '2022-04-18', '23456789B'),
       ('Max', 'perro', '2018-09-30', '34567890C'),
       ('Tambor', 'conejo', NULL, '45678901D'),
       ('Rocky', 'perro', '2021-12-01', '56789012E'),
       ('Nieve', 'conejo', '2023-06-14', '67890123F'),
       ('Pipo', 'ave', '2024-02-20', '78901234G'),
       ('Rex', 'perro', '2017-08-08', '89012345H'),
       ('Iguana', 'otro', NULL, '89012345H');

INSERT INTO consulta (fecha, motivo, importe, id_mascota, num_colegiado)
VALUES ('2026-01-10', 'Vacuna rabia', 35.00, 1, 'Z-1001'),
       ('2026-01-15', 'Revisión anual', 40.00, 2, 'Z-1002'),
       ('2026-02-03', 'Corte de uñas', 15.50, 3, 'Z-1003'),
       ('2026-02-12', 'Desparasitación', 25.00, 4, 'Z-1001'),
       ('2026-02-20', 'Vacuna trivalente', 38.00, 5, 'Z-1002'),
       ('2026-03-05', 'Cojera pata trasera', 60.00, 6, 'Z-1003'),
       ('2026-03-18', 'Revisión dental', 45.00, 7, 'Z-1001'),
       ('2026-04-02', 'Vacuna anual', 42.00, 8, 'Z-1002'),
       ('2026-04-14', 'Problemas digestivos', 55.00, 9, 'Z-1003'),
       ('2026-05-09', 'Control de peso', 20.00, 1, 'Z-1002'),
       ('2026-05-21', 'Otitis', 48.50, 11, 'Z-1001'),
       ('2026-06-04', 'Desparasitación', 25.00, 2, 'Z-1003'),
       ('2026-06-19', 'Revisión general', 35.00, 4, 'Z-1002'),
       ('2026-07-07', 'Vacuna recordatorio', 35.00, 6, 'Z-1001'),
       ('2026-07-23', 'Herida en oreja', 52.00, 8, 'Z-1003'),
       ('2026-08-11', 'Corte de pelo y uñas', 30.00, 5, 'Z-1001'),
       ('2026-09-02', 'Alergia cutánea', 65.00, 1, 'Z-1003'),
       ('2026-09-18', 'Control de muda', 28.00, 12, 'Z-1002'),
       ('2026-10-05', 'Revisión post-tratamiento', 30.00, 11, 'Z-1002'),
       ('2026-11-12', 'Vacuna gripe canina', 38.00, 6, 'Z-1002');

/*
INSERT INTO mascota (nombre, especie, fecha_nacimiento, dni_cliente)
VALUES ('Nemo', 'pez', '2025-05-01', '12345678A');

ERROR 4025 (23000): CONSTRAINT `ck_mascota_especie` failed for `clinica_veterinaria`.`mascota`
*/

/*
INSERT INTO consulta (fecha, motivo, importe, id_mascota, num_colegiado)
VALUES ('2026-12-01', 'Error en cobro', -15.00, 1, 'Z-1001');

ERROR 4025 (23000): CONSTRAINT `ck_consulta_importe` failed for `clinica_veterinaria`.`consulta`
*/