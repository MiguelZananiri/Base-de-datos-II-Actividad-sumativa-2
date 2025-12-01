-- [CASO 1]
SELECT 
p.id_profesional AS "ID",
INITCAP(p.appaterno) || ' ' || INITCAP(p.apmaterno) || ' ' || INITCAP(p.nombre) AS "PROFESIONAL",
(SELECT COUNT(*) -- Subconsultas
    FROM ASESORIA a
    JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
    JOIN SECTOR s ON e.cod_sector = s.cod_sector
    WHERE a.id_profesional = p.id_profesional
    AND s.cod_sector = 3
    ) AS "NRO ASESORIA BANCA",
(SELECT TO_CHAR(SUM(a.honorario), '$999G999G999')
    FROM ASESORIA a
    JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
    JOIN SECTOR s ON e.cod_sector = s.cod_sector
    WHERE a.id_profesional = p.id_profesional
    AND s.cod_sector = 3
    ) AS "MONTO_TOTAL_BANCA",
(SELECT COUNT(*) 
    FROM ASESORIA a
    JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
    JOIN SECTOR s ON e.cod_sector = s.cod_sector
    WHERE a.id_profesional = p.id_profesional
    AND s.cod_sector = 4
    ) AS "NRO ASESORIA RETAIL",
(SELECT TO_CHAR(SUM(a.honorario), '$999G999G999')
    FROM ASESORIA a
    JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
    JOIN SECTOR s ON e.cod_sector = s.cod_sector
    WHERE a.id_profesional = p.id_profesional
    AND s.cod_sector = 4
    ) AS "MONTO_TOTAL_RETAIL",
    (SELECT COUNT(*)
     FROM ASESORIA a
     JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
     JOIN SECTOR s ON e.cod_sector = s.cod_sector
     WHERE a.id_profesional = p.id_profesional 
       AND s.cod_sector IN (3, 4)
    ) AS "TOTAL ASESORIAS",

    (SELECT TO_CHAR(SUM(a.honorario), '$999G999G999')
     FROM ASESORIA a
     JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
     JOIN SECTOR s ON e.cod_sector = s.cod_sector
     WHERE a.id_profesional = p.id_profesional 
       AND s.cod_sector IN (3, 4)
    ) AS "TOTAL HONORARIOS" 
FROM profesional p
WHERE p.id_profesional IN (
    SELECT a.id_profesional -- SELECT con operador SET
    FROM ASESORIA a
    JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
    WHERE e.cod_sector = 3 

    INTERSECT

    SELECT a.id_profesional 
    FROM ASESORIA a
    JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
    WHERE e.cod_sector = 4
) 
ORDER BY id_profesional ASC;

--[CASO 2]
DROP TABLE REPORTE_MES;
CREATE TABLE REPORTE_MES AS -- Creación de tabla
SELECT 
p.id_profesional AS "ID_PROF",
INITCAP(p.appaterno) || ' ' || INITCAP(p.apmaterno) || ' ' || INITCAP(p.nombre) AS "NOMBRE_COMPLETO",
INITCAP(np.nombre_profesion) AS "NOMBRE_PROFESION",
INITCAP(c.nom_comuna) AS "NOM_COMUNA",
COUNT(*) AS "NRO_ASESORIAS",
ROUND(SUM(a.honorario)) AS "MONTO_TOTAL_HONORARIOS",
ROUND(AVG(a.honorario)) AS "PROMEDIO_HONORARIO",
ROUND(MIN(a.honorario)) AS "HONORARIO_MINIMO",
ROUND(MAX(a.honorario)) AS "HONORARIO_MAXIMO"
FROM PROFESIONAL p
JOIN PROFESION np ON p.cod_profesion = np.cod_profesion
JOIN COMUNA c ON p.cod_comuna = c.cod_comuna
JOIN ASESORIA a ON p.id_profesional = a.id_profesional
WHERE EXTRACT(MONTH FROM a.inicio_asesoria) = 4 AND EXTRACT(YEAR FROM a.inicio_asesoria) = EXTRACT(YEAR FROM SYSDATE) -1
GROUP BY p.id_profesional, p.appaterno, p.apmaterno, p.nombre, np.nombre_profesion, c.nom_comuna
ORDER BY p.id_profesional ASC;

SELECT * FROM REPORTE_MES; -- Consultar tabla


--[CASO 3]
DROP TABLE RESUMEN_COMPRA_AVANCE_PUNTOS;
CREATE TABLE RESUMEN_COMPRA_AVANCE_PUNTOS AS
SELECT 
SUM(a.honorario) AS "HONORARIO",
p.id_profesional AS "ID_PROFESIONAL",
p.numrun_prof AS "NUMRUN_PROF",
p.sueldo AS "SUELDO"
FROM PROFESIONAL p
JOIN ASESORIA a ON p.id_profesional = a.id_profesional
WHERE EXTRACT(MONTH FROM a.fin_asesoria) = 3 AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) -1
GROUP BY 
    p.id_profesional, 
    p.numrun_prof, 
    p.sueldo
ORDER BY p.id_profesional ASC;

UPDATE RESUMEN_COMPRA_AVANCE_PUNTOS r -- Actualizar tabla
SET r.sueldo = CASE
    WHEN r.honorario < 1000000 THEN ROUND(r.sueldo * 1.10)
    WHEN r.honorario >= 1000000 THEN ROUND(r.sueldo * 1.15)
END
WHERE EXISTS (
    SELECT 1
    FROM ASESORIA a
    WHERE a.id_profesional = r.id_profesional
    AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
    AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) -1
);

COMMIT; -- Confirmar cambios

SELECT * FROM RESUMEN_COMPRA_AVANCE_PUNTOS -- Consultar tabla
ORDER BY id_profesional ASC;


