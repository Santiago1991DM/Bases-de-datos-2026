# Actividad 3 · El territorio en datos

**Estudiante:** De La Ossa Cali Santiago 
**Grupo:** Grupo 10

**Integrantes del grupo**

- De La Ossa Cali Santiago 

## Script

- [actividad-3.sql](./actividad-3.sql): solución completa en el orden de la guía (P1, P2, C1, P3, P4, C2–C9, P5–P8). Cada bloque está identificado con un comentario (`-- Pregunta 1`, `-- Paso común C1`, …).

Herramienta usada: DBeaver con MySQL 8 en `localhost:3306`.

## Evidencias

Las capturas están en [`evidencias/`](./evidencias) y van numeradas en el orden en que se ejecutaron.

### Preparación: importación de la base

| Captura | Qué muestra |
| --- | --- |
| [01-importacion-script-abierto.png](./evidencias/01-importacion-script-abierto.png) | `data_geografia.sql` abierto en DBeaver |
| [02-importacion-conexion-localhost.png](./evidencias/02-importacion-conexion-localhost.png) | Script asociado a la conexión `localhost` |
| [03-importacion-carga-verificada.png](./evidencias/03-importacion-carga-verificada.png) | Importación ejecutada y consulta de comprobación del script original |
| [04-importacion-diagrama-er.png](./evidencias/04-importacion-diagrama-er.png) | Diagrama de la base `geografia` con sus cuatro tablas y relaciones |

### Consultas sobre la carga original

| Bloque | Captura | Qué muestra |
| --- | --- | --- |
| Pregunta 1 | [05-p1-resultado.png](./evidencias/05-p1-resultado.png) | Diez primeras ciudades en orden alfabético inverso (de Yopal a Santa Marta) |
| Pregunta 2 | [06-p2-resultado.png](./evidencias/06-p2-resultado.png) | Directorio de ciudades con continente, país, departamento y código local (48 filas) |
| Paso común C1 | [07-c1-alter-table.png](./evidencias/07-c1-alter-table.png) | `ALTER TABLE` que agrega `poblacion` |
| Paso común C1 | [08-c1-show-columns.png](./evidencias/08-c1-show-columns.png) | `poblacion` es `int unsigned` y admite NULL |
| Paso común C1 | [09-c1-comprobacion-datos.png](./evidencias/09-c1-comprobacion-datos.png) | Las ciudades existentes quedan con población NULL |
| Pregunta 3 | [10-p3-version-a.png](./evidencias/10-p3-version-a.png) | Versión A: `pais LEFT JOIN departamento` (328 filas) |
| Pregunta 3 | [11-p3-version-b.png](./evidencias/11-p3-version-b.png) | Versión B: `departamento RIGHT JOIN pais` (328 filas) |
| Pregunta 3 | [12-p3-comparacion.png](./evidencias/12-p3-comparacion.png) | Ambas versiones tienen 328 filas y 249 países |
| Pregunta 3 | [13-p3-sin-diferencias.png](./evidencias/13-p3-sin-diferencias.png) | No hay filas de A que falten en B (0) |
| Pregunta 4 | [14-p4-resultado.png](./evidencias/14-p4-resultado.png) | Continentes con al menos 20 países o territorios (5 filas) |

**Por qué las dos versiones de la pregunta 3 conservan los mismos países.** Un JOIN externo conserva todas las filas de una de sus tablas, la "preservada": en `LEFT JOIN` es la de la izquierda y en `RIGHT JOIN` es la de la derecha. En la versión A, `pais` está a la izquierda de un `LEFT JOIN`, y en la versión B está a la derecha de un `RIGHT JOIN`, así que en las dos la tabla preservada es `pais`. Por eso aparecen los 249 países y territorios, y los 246 que no tienen divisiones salen con `NULL` en las columnas de división. La condición `ON` es la misma en ambas, de modo que producen las mismas 328 filas aunque las tablas estén escritas en distinto orden. Si la versión B usara `LEFT JOIN`, la preservada sería `departamento` y se perderían los países sin divisiones.

### Preparación común (C2 a C9)

| Bloque | Captura | Qué muestra |
| --- | --- | --- |
| Paso común C2 | [15-c2-alter-table.png](./evidencias/15-c2-alter-table.png) | `ALTER TABLE` con `superficie_km2` y la restricción `CHECK` |
| Paso común C2 | [16-c2-show-columns.png](./evidencias/16-c2-show-columns.png) | `decimal(10,2)` que admite NULL |
| Paso común C2 | [17-c2-check-constraint.png](./evidencias/17-c2-check-constraint.png) | Restricción `chk_ciudad_superficie` registrada |
| Paso común C3 | [18-c3-alter-table.png](./evidencias/18-c3-alter-table.png) | `ALTER TABLE` que agrega `activo` |
| Paso común C3 | [19-c3-show-columns.png](./evidencias/19-c3-show-columns.png) | `activo` NOT NULL con valor por defecto 1 |
| Paso común C3 | [20-c3-todas-activas.png](./evidencias/20-c3-todas-activas.png) | Las 48 ciudades quedan activas |
| Paso común C4 | [21-c4-alter-table.png](./evidencias/21-c4-alter-table.png) | `ALTER TABLE` que agrega `anio_referencia` |
| Paso común C4 | [22-c4-show-columns.png](./evidencias/22-c4-show-columns.png) | `anio_referencia` de tipo `year` que admite NULL |
| Paso común C5 | [23-c5-antes.png](./evidencias/23-c5-antes.png) | Antes: `nombre` es `varchar(160)` NOT NULL |
| Paso común C5 | [24-c5-alter-table.png](./evidencias/24-c5-alter-table.png) | `MODIFY COLUMN` a 200 caracteres |
| Paso común C5 | [25-c5-despues.png](./evidencias/25-c5-despues.png) | Después: `varchar(200)` NOT NULL |
| Paso común C5 | [26-c5-indice-unico.png](./evidencias/26-c5-indice-unico.png) | El índice único `uk_ciudad_depto_nombre` se conserva |
| Paso común C6 | [27-c6-conteo-antes.png](./evidencias/27-c6-conteo-antes.png) | 82 divisiones antes del cambio |
| Paso común C6 | [28-c6-add-column.png](./evidencias/28-c6-add-column.png) | Se agrega `observaciones` |
| Paso común C6 | [29-c6-columna-creada.png](./evidencias/29-c6-columna-creada.png) | `observaciones` existe como `varchar(250)` |
| Paso común C6 | [30-c6-drop-column.png](./evidencias/30-c6-drop-column.png) | Se elimina `observaciones` |
| Paso común C6 | [31-c6-columnas-finales.png](./evidencias/31-c6-columnas-finales.png) | La tabla vuelve a sus 6 columnas originales |
| Paso común C6 | [32-c6-conteo-despues.png](./evidencias/32-c6-conteo-despues.png) | Siguen las 82 divisiones |
| Paso común C7 | [33-c7-antes.png](./evidencias/33-c7-antes.png) | Las diez ciudades antes de la actualización (sin datos) |
| Paso común C7 | [34-c7-update.png](./evidencias/34-c7-update.png) | `UPDATE` con 10 filas afectadas |
| Paso común C7 | [35-c7-despues.png](./evidencias/35-c7-despues.png) | Las diez ciudades con población, superficie y año 2026 |
| Paso común C7 | [36-c7-demas-sin-estimacion.png](./evidencias/36-c7-demas-sin-estimacion.png) | Las otras 38 ciudades no cambiaron |
| Paso común C8 | [37-c8-antes.png](./evidencias/37-c8-antes.png) | Antes: CO-ZPR no existe (0 filas) |
| Paso común C8 | [38-c8-insert.png](./evidencias/38-c8-insert.png) | `INSERT` de la Zona de Pruebas (1 fila) |
| Paso común C8 | [39-c8-despues.png](./evidencias/39-c8-despues.png) | Zona de Pruebas en Colombia, sin código local y de tipo «Zona experimental» |
| Paso común C9 | [40-c9-insert.png](./evidencias/40-c9-insert.png) | `INSERT` de las dos ciudades ficticias (2 filas) |
| Paso común C9 | [41-c9-comprobacion.png](./evidencias/41-c9-comprobacion.png) | Puerto Laboratorio y Villa Ensayo sin DIVIPOLA, año 2026 y activas |

### Consultas de análisis

| Bloque | Captura | Qué muestra |
| --- | --- | --- |
| Pregunta 5 | [42-p5-resultado.png](./evidencias/42-p5-resultado.png) | Población acumulada de los 34 departamentos colombianos: 6 con población conocida y 28 «Sin estimaciones» (suma NULL, no cero) |
| Pregunta 6 | [43-p6-resultado.png](./evidencias/43-p6-resultado.png) | 28 departamentos con cobertura inferior al 50 % |
| Pregunta 6 | [44-p6-apoyo-cobertura.png](./evidencias/44-p6-apoyo-cobertura.png) | Departamentos con algún dato: Antioquia está justo en 50 % y por eso no entra |

### Operaciones de mantenimiento

| Bloque | Captura | Qué muestra |
| --- | --- | --- |
| Pregunta 7 | [45-p7-antes.png](./evidencias/45-p7-antes.png) | Buenaventura: 310000 habitantes, 6078.00 km², año 2026 |
| Pregunta 7 | [46-p7-update.png](./evidencias/46-p7-update.png) | `UPDATE` con 1 fila afectada |
| Pregunta 7 | [47-p7-despues.png](./evidencias/47-p7-despues.png) | Buenaventura: 320000 habitantes, misma superficie y mismo año |
| Pregunta 8 | [48-p8-crear-copia.png](./evidencias/48-p8-crear-copia.png) | Creación de `geografia_copia` y de sus tablas |
| Pregunta 8 | [49-p8-copiar-datos.png](./evidencias/49-p8-copiar-datos.png) | Datos copiados a la copia desechable |
| Pregunta 8 | [50-p8-use-copia.png](./evidencias/50-p8-use-copia.png) | `USE geografia_copia`: desde aquí todo se hace en la copia |
| Pregunta 8 | [51-p8-estado-inicial.png](./evidencias/51-p8-estado-inicial.png) | Divisiones por país: CO 34, EC 24, PE 25 |
| Pregunta 8 | [52-p8-registros-afectados.png](./evidencias/52-p8-registros-afectados.png) | Las 24 provincias de Ecuador sin ciudades |
| Pregunta 8 | [53-p8-respaldo.png](./evidencias/53-p8-respaldo.png) | Respaldo creado con las 24 filas |
| Pregunta 8 | [54-p8-delete.png](./evidencias/54-p8-delete.png) | `DELETE` con 24 filas afectadas |
| Pregunta 8 | [55-p8-pais-conservado.png](./evidencias/55-p8-pais-conservado.png) | Ecuador sigue en la tabla de países |
| Pregunta 8 | [56-p8-despues-retiro.png](./evidencias/56-p8-despues-retiro.png) | CO 34, EC 0, PE 25 y total de 59 divisiones |
| Pregunta 8 | [57-p8-restaurar.png](./evidencias/57-p8-restaurar.png) | Restauración desde el respaldo (24 filas) |
| Pregunta 8 | [58-p8-despues-restaurar.png](./evidencias/58-p8-despues-restaurar.png) | CO 34, EC 24, PE 25 y total de 83 divisiones |
| Pregunta 8 | [59-p8-sin-diferencias.png](./evidencias/59-p8-sin-diferencias.png) | La copia coincide de nuevo con la base original (0 diferencias) |
| Pregunta 8 | [60-p8-limpieza.png](./evidencias/60-p8-limpieza.png) | Se elimina el respaldo y se vuelve a `geografia` |

## Notas

- **Preguntas 3 y 4:** se ejecutaron después de C1. Ese paso solo agrega una columna a `ciudad`, así que el resultado es el mismo que con la carga original.
- **Pregunta 6:** la cobertura se calcula como ciudades con población conocida sobre ciudades registradas. El `JOIN` con `ciudad` deja por fuera los departamentos sin ciudades. Antioquia tiene 2 de 4 ciudades con dato (50 %), y como 50 % no es *inferior* al 50 %, no aparece.
- **Pregunta 8:** el retiro se hizo solo en `geografia_copia`. La copia se restauró desde una tabla de respaldo con los mismos `id_departamento`.
- Los triángulos de advertencia que DBeaver muestra junto a algunas líneas son avisos de su analizador y no errores de MySQL.
- El script desactiva `SQL_SAFE_UPDATES` para que corran los `UPDATE` y `DELETE`, y la vuelve a activar al final. No se desactivó ninguna restricción de integridad.
