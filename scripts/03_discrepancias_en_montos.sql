SELECT
    sc.id_venta,
    sc.id_cliente,
    sc.fecha_venta,
    sc.monto_real,
    sap.monto_sap,
    (sap.monto_sap - sc.monto_real) AS diferencia_pesos
FROM sistema_comercial sc
INNER JOIN sap_registro_ventas sap
    ON sc.id_venta = sap.id_venta_origen
WHERE sc.monto_real != sap.monto_sap;