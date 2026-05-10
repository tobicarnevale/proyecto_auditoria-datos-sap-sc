select
	sc.id_venta,
	sc.id_cliente,
	sc.monto_real,
	sc.fecha_venta
from sistema_comercial sc
left join sap_registro_ventas sap
	on sc.id_venta = sap.id_venta_origen
where sap.id_sap is null