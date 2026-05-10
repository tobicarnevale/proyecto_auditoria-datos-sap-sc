SELECT 
    sap.id_sap,
    sap.id_venta_origen,
    sap.monto_sap,
    sap.estado_sap
from sap_registro_ventas sap
inner join sistema_comercial sc
	on sap.id_venta_origen = sc.id_venta 
where sc.id_venta is null