update sap_registro_ventas sap
set monto_sap = sc.monto_real
from sistema_comercial sc
where sap.id_venta_origen = sc.id_venta and sap.monto_sap != sc.monto_real