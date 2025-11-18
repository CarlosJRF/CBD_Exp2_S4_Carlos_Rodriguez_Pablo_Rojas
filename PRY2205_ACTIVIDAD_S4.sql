-- Caso 1: Listado de trabajadores --
SELECT 
    t.nombre || ' ' || t.appaterno || ' ' ||  t.apmaterno AS "Nombre completo trabajador",
    TO_CHAR(t.numrut, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') || '-' || t.dvrut AS "Rut trabajador",
    cat.desc_categoria AS "Tipo de trabajador",
    ciu.nombre_CIUDAD AS "Ciudad trabajador",
    TO_CHAR(t.sueldo_base, 'FM$99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') AS "Sueldo Base"
FROM 
    TRABAJADOR t
JOIN
    TIPO_TRABAJADOR cat ON t.id_categoria_t = cat.id_categoria
JOIN
    COMUNA_CIUDAD ciu ON t.id_ciudad = ciu.id_CIUDAD
WHERE 
    t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY
    ciu.nombre_CIUDAD DESC,
    t.sueldo_base ASC;
    
-- Caso 2: Listado de cajeros --

SELECT
    TO_CHAR(t.numrut, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') || '-' || t.dvrut AS "Rut trabajador",
    t.nombre || ' ' || t.appaterno || ' ' ||  t.apmaterno AS "Nombre trabajador",
    COUNT(tick.nro_ticket) AS "Total tickets",
    TO_CHAR(SUM(tick.monto_ticket), 'FM$99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') AS "Total vendido",
    TO_CHAR(SUM(com.valor_comision), 'FM$99G999G999','NLS_NUMERIC_CHARACTERS='',.''') AS "Comision total",
    cat.desc_categoria AS "Tipo trabajador",
    ciu.nombre_CIUDAD AS "Ciudad trabajador"
FROM 
    TRABAJADOR t
JOIN
    TICKETS_CONCIERTO tick ON t.numrut = tick.numrut_t
JOIN
    TIPO_TRABAJADOR cat ON t.id_categoria_t = cat.id_categoria
JOIN
    COMUNA_CIUDAD ciu ON t.id_ciudad = ciu.id_CIUDAD
JOIN
    COMISIONES_TICKET com ON tick.nro_ticket = com.nro_ticket
WHERE 
    cat.desc_categoria = 'CAJERO'
GROUP BY
    t.numrut, 
    t.dvrut, 
    t.nombre, 
    t.appaterno, 
    t.apmaterno,
    cat.desc_categoria,
    ciu.nombre_CIUDAD
HAVING
    SUM(tick.monto_ticket) > 50000
ORDER BY
    SUM(tick.monto_ticket) DESC;

-- Caso 3: Listado de bonificaciones --

SELECT
     TO_CHAR(t.numrut, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') || '-' || t.dvrut AS "Rut trabajador",
     t.nombre || ' ' || t.appaterno  AS "Trabajador nombre",
     TO_CHAR(t.fecing, 'YYYY') AS "Año Ingreso",
     ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) AS "Años antiguedad",
     COUNT(asig.numrut_carga) AS "Num. Cargas familiares",
     isap.nombre_ISAPRE AS "Nombre Isapre",
     TO_CHAR(t.sueldo_base, 'FM$99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') AS "Sueldo Base",
     TO_CHAR(
        CASE
            WHEN isap.nombre_ISAPRE = 'FONASA' THEN t.sueldo_base * 0.01
            ELSE NULL
        END,
        'FM$999G999G999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS "Bono Fonasa",
    TO_CHAR(
        CASE
            WHEN ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) <= 10 THEN t.sueldo_base * 0.10
            ELSE t.sueldo_base * 0.15
        END,
        'FM$999G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') AS "Bono Antiguedad",
        
        afp.nombre_afp AS "Nombre AFP",
        esc.desc_Estcivil AS "Estado Civil"
FROM 
    TRABAJADOR t
LEFT JOIN
    ASIGNACION_FAMILIAR asig ON t.numrut = asig.numrut_t
JOIN
    ISAPRE isap ON t.cod_isapre = isap.cod_isapre
JOIN
    AFP afp ON t.cod_afp = afp.cod_afp
JOIN
    EST_CIVIL ec ON t.numrut = ec.numrut_t
JOIN
    ESTADO_CIVIL esc ON ec.id_estcivil_est = esc.id_estcivil
    
WHERE
    ec.fecter_estcivil IS NULL OR ec.fecter_estcivil > SYSDATE
GROUP BY
    t.numrut, t.dvrut, 
    t.nombre, t.appaterno, t.apmaterno,
    t.fecing, 
    isap.nombre_ISAPRE,
    t.sueldo_base,
    afp.nombre_afp,
    esc.desc_Estcivil
ORDER BY
    t.numrut ASC;
    

