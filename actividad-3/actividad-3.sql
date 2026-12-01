-- =====================================================================
-- ACTIVIDAD 3 · EL TERRITORIO EN DATOS
-- Grupo 10
-- Integrantes: De La Ossa Cali Santiago 

-- Motor: MySQL 8.0.16 o superior (necesario para que CHECK se aplique)

-- ANTES DE EJECUTAR: importar data_geografia.sql (crea la base geografia).
-- El orden de este script sigue el "Orden de trabajo" de la guía:
--   P1, P2 -> C1 (check-in) -> P3, P4 -> C2..C9 -> P5, P6 -> P7, P8
-- =====================================================================

USE geografia;

-- =====================================================================
-- CONSULTAS SOBRE LA CARGA ORIGINAL
-- =====================================================================

-- ---------------------------------------------------------------------
-- Pregunta 1
-- Las diez primeras ciudades en orden alfabético inverso (Z -> A).
-- Resultado esperado: Yopal, Villavicencio, Valledupar, Tunja, Tuluá,
--   Soledad, Sogamoso, Soacha, Sincelejo, Santa Marta.
-- ---------------------------------------------------------------------
SELECT c.id_ciudad, c.codigo_divipola, c.nombre AS ciudad
FROM ciudad c
ORDER BY c.nombre DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Pregunta 2
-- Directorio de ciudades cuyos departamentos tienen código local
-- registrado, con todos los niveles: ciudad, departamento, país y
-- continente. Se usan INNER JOIN porque cada ciudad debe tener todos
-- sus niveles; el filtro descarta códigos locales nulos o vacíos.
-- Resultado esperado: 48 filas (todas las ciudades son de Colombia y
-- todos los departamentos colombianos tienen código local).
-- ---------------------------------------------------------------------
SELECT co.nombre            AS continente,
       p.nombre             AS pais,
       d.codigo_iso3166_2   AS codigo_division,
       d.codigo_local       AS codigo_local,
       d.nombre             AS departamento,
       c.codigo_divipola    AS codigo_divipola,
       c.nombre             AS ciudad
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais = d.id_pais
JOIN continente co  ON co.id_continente = p.id_continente
WHERE d.codigo_local IS NOT NULL
  AND d.codigo_local <> ''
ORDER BY d.nombre, c.nombre;

-- =====================================================================
-- Paso común C1  (se realiza durante el check-in)
-- Población estimada: entero >= 0 y que admita NULL si se desconoce.
-- INT UNSIGNED impide negativos; NULL permite el dato desconocido.
-- =====================================================================
ALTER TABLE ciudad
  ADD COLUMN poblacion INT UNSIGNED NULL DEFAULT NULL
  COMMENT 'Población estimada en habitantes';

-- Comprobación C1
SHOW COLUMNS FROM ciudad LIKE 'poblacion';

SELECT id_ciudad, nombre, poblacion FROM ciudad LIMIT 5;


-- Nota: las preguntas 3 y 4 se evalúan sobre la carga original. C1 solo
-- agregó una columna a ciudad y estas consultas usan continente, pais y
-- departamento, por lo que su resultado es idéntico al de la carga original.

-- ---------------------------------------------------------------------
-- Pregunta 3
-- Dos versiones independientes del directorio de países y territorios
-- con sus divisiones administrativas, conservando los que no tienen
-- divisiones. Se intercambia el orden de las tablas de origen.
-- Resultado esperado en cada versión: 328 filas
--   (246 países sin divisiones + 82 divisiones de CO, PE y EC).
--
-- POR QUÉ AMBAS CONSERVAN LOS MISMOS PAÍSES:
-- Un JOIN externo conserva todas las filas de la tabla "preservada".
-- En LEFT JOIN la preservada es la que va a la IZQUIERDA y en RIGHT JOIN
-- es la que va a la DERECHA. En la versión A pais está a la izquierda de
-- un LEFT JOIN; en la versión B pais está a la derecha de un RIGHT JOIN.
-- En los dos casos la tabla preservada es pais, por eso aparecen los 249
-- países y territorios; los que no tienen divisiones salen con NULL en
-- las columnas de departamento. La condición ON es la misma, así que las
-- filas resultantes son las mismas aunque cambie el orden de escritura.
-- (Si en la versión B se usara LEFT JOIN, la preservada sería
-- departamento y se perderían los 246 países sin divisiones.)
-- ---------------------------------------------------------------------

-- Pregunta 3 · Versión A: pais primero (LEFT JOIN)
SELECT p.nombre            AS pais,
       p.codigo_iso2       AS codigo_iso2,
       d.codigo_iso3166_2  AS codigo_division,
       d.nombre            AS division_administrativa,
       d.tipo              AS tipo
FROM pais p
LEFT JOIN departamento d ON d.id_pais = p.id_pais
ORDER BY p.nombre, d.nombre;

-- Pregunta 3 · Versión B: departamento primero (RIGHT JOIN)
SELECT p.nombre            AS pais,
       p.codigo_iso2       AS codigo_iso2,
       d.codigo_iso3166_2  AS codigo_division,
       d.nombre            AS division_administrativa,
       d.tipo              AS tipo
FROM departamento d
RIGHT JOIN pais p ON d.id_pais = p.id_pais
ORDER BY p.nombre, d.nombre;

-- Pregunta 3 · Comprobación: misma cantidad de filas y de países
-- Esperado: 328 filas y 249 países en ambas versiones
SELECT 'Versión A (pais LEFT JOIN departamento)' AS version,
       COUNT(*) AS filas, COUNT(DISTINCT p.id_pais) AS paises
FROM pais p
LEFT JOIN departamento d ON d.id_pais = p.id_pais
UNION ALL
SELECT 'Versión B (departamento RIGHT JOIN pais)',
       COUNT(*), COUNT(DISTINCT p.id_pais)
FROM departamento d
RIGHT JOIN pais p ON d.id_pais = p.id_pais;

-- Pregunta 3 · Comprobación: filas de A que no están en B (esperado: 0)
SELECT COUNT(*) AS filas_de_a_que_faltan_en_b
FROM (SELECT p.id_pais, d.id_departamento
        FROM pais p LEFT JOIN departamento d ON d.id_pais = p.id_pais) a
WHERE NOT EXISTS (
        SELECT 1
          FROM (SELECT p.id_pais, d.id_departamento
                  FROM departamento d RIGHT JOIN pais p ON d.id_pais = p.id_pais) b
         WHERE b.id_pais = a.id_pais
           AND b.id_departamento <=> a.id_departamento);

-- ---------------------------------------------------------------------
-- Pregunta 4
-- Continentes con al menos veinte países o territorios registrados.
-- LEFT JOIN desde continente para evaluar todos los continentes.
-- Resultado esperado: África 58, América 55, Asia 53, Europa 52,
--   Oceanía 26 (Antártida queda fuera con 5).
-- ---------------------------------------------------------------------
SELECT co.nombre          AS continente,
       COUNT(p.id_pais)   AS cantidad_paises_territorios
FROM continente co
LEFT JOIN pais p ON p.id_continente = co.id_continente
GROUP BY co.id_continente, co.nombre
HAVING COUNT(p.id_pais) >= 20
ORDER BY cantidad_paises_territorios DESC, co.nombre;

-- =====================================================================
-- PREPARACIÓN COMÚN (C2 a C9)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Paso común C2
-- Superficie en km² con dos decimales; > 0 si se conoce, NULL si no.
-- ---------------------------------------------------------------------
ALTER TABLE ciudad
  ADD COLUMN superficie_km2 DECIMAL(10,2) NULL DEFAULT NULL
    COMMENT 'Superficie en kilómetros cuadrados',
  ADD CONSTRAINT chk_ciudad_superficie
    CHECK (superficie_km2 IS NULL OR superficie_km2 > 0);

-- Comprobación C2
SHOW COLUMNS FROM ciudad LIKE 'superficie_km2';
SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'geografia' AND CONSTRAINT_NAME = 'chk_ciudad_superficie';

-- ---------------------------------------------------------------------
-- Paso común C3
-- Indicador activo/inactivo. NOT NULL DEFAULT 1 hace que los registros
-- existentes queden activos y que los nuevos queden activos por defecto.
-- ---------------------------------------------------------------------
ALTER TABLE ciudad
  ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE
  COMMENT '1 = activo, 0 = inactivo';

-- Comprobación C3 (todas las ciudades deben quedar con activo = 1)
SHOW COLUMNS FROM ciudad LIKE 'activo';
SELECT activo, COUNT(*) AS cantidad FROM ciudad GROUP BY activo;

-- ---------------------------------------------------------------------
-- Paso común C4
-- Año de referencia de las estimaciones; NULL si se desconoce.
-- ---------------------------------------------------------------------
ALTER TABLE ciudad
  ADD COLUMN anio_referencia YEAR NULL DEFAULT NULL
  COMMENT 'Año de referencia de las estimaciones';

-- Comprobación C4
SHOW COLUMNS FROM ciudad LIKE 'anio_referencia';

-- ---------------------------------------------------------------------
-- Paso común C5
-- Nombre de ciudad a 200 caracteres conservando sus restricciones:
-- sigue siendo NOT NULL y el índice único uk_ciudad_depto_nombre se
-- conserva porque MODIFY no elimina índices.
-- ---------------------------------------------------------------------
-- Antes
SHOW COLUMNS FROM ciudad LIKE 'nombre';

ALTER TABLE ciudad
  MODIFY COLUMN nombre VARCHAR(200) NOT NULL;

-- Comprobación C5
SHOW COLUMNS FROM ciudad LIKE 'nombre';
SHOW INDEX FROM ciudad WHERE Key_name = 'uk_ciudad_depto_nombre';

-- ---------------------------------------------------------------------
-- Paso común C6
-- Atributo temporal de observaciones en departamento: crear, comprobar
-- y eliminar sin perder los demás datos.
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS divisiones_antes FROM departamento;

ALTER TABLE departamento
  ADD COLUMN observaciones VARCHAR(250) NULL DEFAULT NULL;

-- Comprobación: el atributo existe
SHOW COLUMNS FROM departamento LIKE 'observaciones';

ALTER TABLE departamento
  DROP COLUMN observaciones;

-- Comprobación: el atributo ya no existe y los datos siguen completos (82)
SHOW COLUMNS FROM departamento;
SELECT COUNT(*) AS divisiones_despues FROM departamento;

-- ---------------------------------------------------------------------
-- Paso común C7
-- Población y superficie de las diez ciudades de la tabla de práctica,
-- año de referencia 2026. El WHERE limita el cambio a esas diez.
-- ---------------------------------------------------------------------
-- Antes
SELECT codigo_divipola, nombre, poblacion, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520',
                          '76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

UPDATE ciudad
SET poblacion = CASE codigo_divipola
        WHEN '05001' THEN 2500000
        WHEN '05088' THEN 550000
        WHEN '76001' THEN 2200000
        WHEN '76109' THEN 310000
        WHEN '76520' THEN 350000
        WHEN '76834' THEN 210000
        WHEN '27001' THEN 130000
        WHEN '19001' THEN 320000
        WHEN '52001' THEN 400000
        WHEN '52356' THEN 115000
    END,
    superficie_km2 = CASE codigo_divipola
        WHEN '05001' THEN 380.00
        WHEN '05088' THEN 150.00
        WHEN '76001' THEN 560.00
        WHEN '76109' THEN 6078.00
        WHEN '76520' THEN 1160.00
        WHEN '76834' THEN 910.00
        WHEN '27001' THEN 3300.00
        WHEN '19001' THEN 512.00
        WHEN '52001' THEN 1100.00
        WHEN '52356' THEN 1700.00
    END,
    anio_referencia = 2026
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520',
                          '76834','27001','19001','52001','52356');
-- Filas afectadas esperadas: 10

-- Después
SELECT codigo_divipola, nombre, poblacion, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520',
                          '76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

-- Comprobación: las demás ciudades siguen sin estimaciones (esperado: 38)
SELECT COUNT(*) AS ciudades_sin_estimacion
FROM ciudad
WHERE poblacion IS NULL AND superficie_km2 IS NULL AND anio_referencia IS NULL;

-- ---------------------------------------------------------------------
-- Paso común C8
-- División ficticia «Zona de Pruebas» en Colombia.
-- ---------------------------------------------------------------------
-- Antes (esperado: 0 filas)
SELECT * FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR';

INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'),
        'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');

-- Después
SELECT d.*, p.nombre AS pais
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE d.codigo_iso3166_2 = 'CO-ZPR';

-- ---------------------------------------------------------------------
-- Paso común C9
-- Dos ciudades ficticias en la Zona de Pruebas, sin DIVIPOLA y año 2026.
-- ---------------------------------------------------------------------
INSERT INTO ciudad (id_departamento, codigo_divipola, nombre,
                    poblacion, superficie_km2, anio_referencia)
VALUES
  ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
   NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
  ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
   NULL, 'Villa Ensayo',        8000, 25.00, 2026);

-- Comprobación C9 (activo debe quedar en 1 por defecto)
SELECT c.id_ciudad, c.nombre, c.codigo_divipola, c.poblacion,
       c.superficie_km2, c.anio_referencia, c.activo, d.nombre AS division
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ZPR';


-- =====================================================================
-- CONSULTAS DE ANÁLISIS DESPUÉS DE LA PREPARACIÓN COMÚN
-- =====================================================================

-- ---------------------------------------------------------------------
-- Pregunta 5
-- Población acumulada de las ciudades con estimaciones conocidas en cada
-- departamento colombiano, distinguiendo los que no tienen estimaciones.
-- LEFT JOIN conserva los departamentos sin ciudades. SUM() ignora NULL y
-- devuelve NULL cuando no hay ningún dato, así no se confunde
-- "desconocido" con un cero real; la columna estado lo hace explícito.
-- Resultado esperado: 34 departamentos (incluye Zona de Pruebas).
--   6 con población conocida: Valle del Cauca 3070000,
--   Antioquia 3050000, Nariño 515000, Cauca 320000, Chocó 130000,
--   Zona de Pruebas 20000. Los otros 28 quedan "Sin estimaciones".
-- ---------------------------------------------------------------------
SELECT d.codigo_iso3166_2                 AS codigo,
       d.nombre                           AS departamento,
       COUNT(c.id_ciudad)                 AS ciudades_registradas,
       COUNT(c.poblacion)                 AS ciudades_con_estimacion,
       SUM(c.poblacion)                   AS poblacion_acumulada,
       CASE WHEN COUNT(c.poblacion) = 0 THEN 'Sin estimaciones'
            ELSE 'Con población conocida'
       END                                AS estado
FROM departamento d
JOIN pais p        ON p.id_pais = d.id_pais
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
GROUP BY d.id_departamento, d.codigo_iso3166_2, d.nombre
ORDER BY (COUNT(c.poblacion) = 0), poblacion_acumulada DESC, d.nombre;

-- ---------------------------------------------------------------------
-- Pregunta 6
-- Departamentos con cobertura de población inferior al 50 %, excluyendo
-- los que no tienen ciudades registradas.
-- Cobertura = ciudades con población conocida / ciudades registradas.
-- El INNER JOIN con ciudad excluye los departamentos sin ciudades (y
-- evita dividir por cero).
-- Resultado esperado: 28 departamentos, todos con 0 % de cobertura.
--   Antioquia (2 de 4 = 50 %) NO aparece porque 50 % no es inferior a 50 %.
-- ---------------------------------------------------------------------
SELECT p.nombre                                        AS pais,
       d.nombre                                        AS departamento,
       COUNT(c.id_ciudad)                              AS ciudades_registradas,
       COUNT(c.poblacion)                              AS ciudades_con_poblacion,
       ROUND(COUNT(c.poblacion) * 100 / COUNT(c.id_ciudad), 2) AS cobertura_pct
FROM departamento d
JOIN pais p   ON p.id_pais = d.id_pais
JOIN ciudad c ON c.id_departamento = d.id_departamento
GROUP BY p.nombre, d.id_departamento, d.nombre
HAVING COUNT(c.poblacion) * 100 / COUNT(c.id_ciudad) < 50
ORDER BY cobertura_pct, d.nombre;

-- Pregunta 6 · Apoyo: cobertura de todos los departamentos con ciudades,
-- para mostrar cuáles quedan por encima o en el límite (Antioquia 50 %).
SELECT d.nombre                                        AS departamento,
       COUNT(c.id_ciudad)                              AS ciudades_registradas,
       COUNT(c.poblacion)                              AS ciudades_con_poblacion,
       ROUND(COUNT(c.poblacion) * 100 / COUNT(c.id_ciudad), 2) AS cobertura_pct
FROM departamento d
JOIN ciudad c ON c.id_departamento = d.id_departamento
GROUP BY d.id_departamento, d.nombre
HAVING COUNT(c.poblacion) > 0
ORDER BY cobertura_pct, d.nombre;

-- =====================================================================
-- OPERACIONES DE MANTENIMIENTO
-- =====================================================================

-- MySQL Workbench trae activado el "safe update mode", que rechaza
-- UPDATE/DELETE cuyo WHERE no filtra por la clave primaria (error 1175).
-- Esto es una opción del cliente, no una restricción de integridad.
SET SQL_SAFE_UPDATES = 0;


-- ---------------------------------------------------------------------
-- Pregunta 7
-- Población de Buenaventura a 320000, conservando superficie y año.
-- Solo se toca la columna poblacion y se filtra por su código DIVIPOLA
-- (único), así que superficie_km2 (6078.00) y anio_referencia (2026)
-- quedan iguales.
-- ---------------------------------------------------------------------
-- Antes (esperado: 310000 · 6078.00 · 2026)
SELECT id_ciudad, codigo_divipola, nombre, poblacion, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola = '76109';

UPDATE ciudad
SET poblacion = 320000
WHERE codigo_divipola = '76109';
-- Filas afectadas esperadas: 1

-- Después (esperado: 320000 · 6078.00 · 2026)
SELECT id_ciudad, codigo_divipola, nombre, poblacion, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola = '76109';

-- ---------------------------------------------------------------------
-- Pregunta 8
-- En una COPIA DESECHABLE: retirar las divisiones administrativas de
-- Ecuador que no tengan ciudades asociadas, conservando el país y las
-- divisiones de los demás países. Comprobar y restaurar la copia.
-- Afectadas esperadas: las 24 provincias de Ecuador (ninguna tiene
-- ciudades registradas).
-- ---------------------------------------------------------------------

-- 8.1 Crear la copia desechable de la base
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_copia.continente   LIKE geografia.continente;
CREATE TABLE geografia_copia.pais         LIKE geografia.pais;
CREATE TABLE geografia_copia.departamento LIKE geografia.departamento;
CREATE TABLE geografia_copia.ciudad       LIKE geografia.ciudad;

INSERT INTO geografia_copia.continente   SELECT * FROM geografia.continente;
INSERT INTO geografia_copia.pais         SELECT * FROM geografia.pais;
INSERT INTO geografia_copia.departamento SELECT * FROM geografia.departamento;
INSERT INTO geografia_copia.ciudad       SELECT * FROM geografia.ciudad;

-- A partir de aquí se trabaja SOLO en la copia
USE geografia_copia;

-- 8.2 Estado inicial: divisiones por país (esperado: CO 34, EC 24, PE 25)
SELECT p.codigo_iso2, p.nombre AS pais, COUNT(d.id_departamento) AS divisiones
FROM pais p
JOIN departamento d ON d.id_pais = p.id_pais
GROUP BY p.id_pais, p.codigo_iso2, p.nombre
ORDER BY p.codigo_iso2;

-- 8.3 Documentar los registros que se van a afectar (esperado: 24 filas)
SELECT d.id_departamento, d.codigo_iso3166_2, d.nombre AS division, d.tipo
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'EC'
  AND NOT EXISTS (SELECT 1 FROM ciudad c
                   WHERE c.id_departamento = d.id_departamento)
ORDER BY d.codigo_iso3166_2;

-- 8.4 Respaldar esos registros antes de borrarlos
DROP TABLE IF EXISTS respaldo_divisiones_ec;
CREATE TABLE respaldo_divisiones_ec AS
SELECT d.*
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'EC'
  AND NOT EXISTS (SELECT 1 FROM ciudad c
                   WHERE c.id_departamento = d.id_departamento);

SELECT COUNT(*) AS filas_respaldadas FROM respaldo_divisiones_ec;   -- esperado: 24

-- 8.5 Retirar las divisiones (filas afectadas esperadas: 24)
DELETE d
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'EC'
  AND NOT EXISTS (SELECT 1 FROM ciudad c
                   WHERE c.id_departamento = d.id_departamento);

-- 8.6 Comprobación después del retiro
-- Ecuador sigue en la tabla de países (esperado: 1 fila)
SELECT id_pais, codigo_iso2, codigo_iso3, nombre FROM pais WHERE codigo_iso2 = 'EC';

-- Divisiones por país (esperado: CO 34, EC 0, PE 25)
SELECT p.codigo_iso2, p.nombre AS pais, COUNT(d.id_departamento) AS divisiones
FROM pais p
LEFT JOIN departamento d ON d.id_pais = p.id_pais
WHERE p.codigo_iso2 IN ('CO','EC','PE')
GROUP BY p.id_pais, p.codigo_iso2, p.nombre
ORDER BY p.codigo_iso2;

-- Total de divisiones en la copia (esperado: 83 - 24 = 59)
SELECT COUNT(*) AS divisiones_despues_retiro FROM departamento;

-- 8.7 Restaurar la copia a su estado anterior (se conservan los mismos id)
INSERT INTO departamento SELECT * FROM respaldo_divisiones_ec;

-- Comprobación después de restaurar (esperado: CO 34, EC 24, PE 25 y total 83)
SELECT p.codigo_iso2, p.nombre AS pais, COUNT(d.id_departamento) AS divisiones
FROM pais p
LEFT JOIN departamento d ON d.id_pais = p.id_pais
WHERE p.codigo_iso2 IN ('CO','EC','PE')
GROUP BY p.id_pais, p.codigo_iso2, p.nombre
ORDER BY p.codigo_iso2;

SELECT COUNT(*) AS divisiones_despues_restaurar FROM departamento;

-- La copia y la base original vuelven a coincidir (esperado: 0 diferencias)
SELECT COUNT(*) AS diferencias
FROM geografia.departamento o
LEFT JOIN geografia_copia.departamento k ON k.id_departamento = o.id_departamento
WHERE k.id_departamento IS NULL
   OR k.codigo_iso3166_2 <> o.codigo_iso3166_2
   OR k.nombre <> o.nombre;

-- 8.8 Limpieza del respaldo y regreso a la base principal
DROP TABLE respaldo_divisiones_ec;
USE geografia;

-- DROP DATABASE geografia_copia;

SET SQL_SAFE_UPDATES = 1;

-- Fin del script
