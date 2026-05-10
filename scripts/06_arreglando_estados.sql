update sap_registro_ventas
set estado_sap = 'PROCESADO' 
where estado_sap = 'ERROR_SISTEMA';

update sap_registro_ventas sap
set estado_sap = 'PARA_REVISIÓN'
from (
select s.id_sap from sap_registro_ventas s
left join sistema_comercial c on s.id_venta_origen = c.id_venta
where c.id_venta is null
) as  huerfanos
where sap.id_sap = huerfanos.id_sap;


