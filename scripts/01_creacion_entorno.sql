-- ====================================================================================
-- SCRIPT: 01_creacion_entorno.sql
-- DESCRIPCIÓN: Creación de tablas e inserción masiva de datos para auditoría SAP vs SC
-- ====================================================================================

-- 1. CREACIÓN DE ESTRUCTURAS (DDL)

DROP TABLE IF EXISTS public.sap_registro_ventas;
DROP TABLE IF EXISTS public.sistema_comercial;
DROP TABLE IF EXISTS public.clientes;

CREATE TABLE public.clientes (
    id_cliente INT4 NOT NULL,
    nombre VARCHAR(100) NULL,
    plan_servicio VARCHAR(50) NULL,
    CONSTRAINT clientes_pkey PRIMARY KEY (id_cliente)
);

CREATE TABLE public.sistema_comercial (
    id_venta INT4 NOT NULL,
    id_cliente INT4 NULL,
    monto_real NUMERIC(10, 2) NULL,
    fecha_venta DATE NULL,
    CONSTRAINT sistema_comercial_pkey PRIMARY KEY (id_venta),
    CONSTRAINT fk_sc_cliente FOREIGN KEY (id_cliente) REFERENCES public.clientes(id_cliente)
);

CREATE TABLE public.sap_registro_ventas (
    id_sap SERIAL4 NOT NULL,
    id_venta_origen INT4 NULL,
    monto_sap NUMERIC(10, 2) NULL,
    estado_sap VARCHAR(20) NULL,
    CONSTRAINT sap_registro_ventas_pkey PRIMARY KEY (id_sap),
    CONSTRAINT fk_sap_venta FOREIGN KEY (id_venta_origen) REFERENCES public.sistema_comercial(id_venta)
);

-- 2. GENERACIÓN DE REGISTROS MASIVOS DE PRUEBA (DML)
-- Este bloque genera 5.000 clientes y 20.000 ventas simulando discrepancias

DO $$
DECLARE
    i INT;
    v_id_cliente INT;
    v_monto NUMERIC(10,2);
    v_fecha DATE;
    v_estado VARCHAR;
    v_monto_sap NUMERIC(10,2);
    v_error_probabilidad INT;
BEGIN
    -- Insertar 5000 clientes
    FOR i IN 1..5000 LOOP
        INSERT INTO public.clientes (id_cliente, nombre, plan_servicio)
        VALUES (i, 'Cliente_Corporativo_' || i, 
                CASE WHEN random() > 0.5 THEN 'Premium' ELSE 'Standard' END);
    END LOOP;

    -- Insertar 20000 ventas en el Sistema Comercial y su contraparte en SAP
    FOR i IN 1..20000 LOOP
        v_id_cliente := floor(random() * 5000 + 1);
        v_monto := round((random() * 50000 + 1000)::numeric, 2);
        -- Fechas entre Mayo 2025 y Mayo 2026 (Acorde al Dashboard)
        v_fecha := date '2025-05-01' + floor(random() * 365)::integer; 
        
        -- Insertar en Sistema Comercial
        INSERT INTO public.sistema_comercial (id_venta, id_cliente, monto_real, fecha_venta)
        VALUES (i, v_id_cliente, v_monto, v_fecha);

        -- Lógica de simulación de errores en SAP para la auditoría
        v_error_probabilidad := floor(random() * 100);
        
        IF v_error_probabilidad < 15 THEN
            -- 15% de probabilidad: Discrepancia en montos (SAP tiene un monto menor/mayor)
            v_monto_sap := v_monto * (random() * 0.5 + 0.5); 
            v_estado := 'PROCESADO_CON_ERROR';
        ELSIF v_error_probabilidad BETWEEN 15 AND 20 THEN
            -- 5% de probabilidad: Registro huérfano o fallido
            v_monto_sap := 0;
            v_estado := 'RECHAZADO';
        ELSE
            -- 80% de probabilidad: Todo ok
            v_monto_sap := v_monto;
            v_estado := 'CONTABILIZADO';
        END IF;

        -- Insertar en SAP (Simulando que un ~5% de las veces no llega el registro para usar el script de "registros_faltantes")
        IF v_error_probabilidad > 5 THEN
            INSERT INTO public.sap_registro_ventas (id_venta_origen, monto_sap, estado_sap)
            VALUES (i, v_monto_sap, v_estado);
        END IF;

    END LOOP;
END $$;