# Auditoría y Conciliación de Datos: Sistema Comercial vs. SAP

## 📌 Objetivo del Proyecto
Este proyecto simula un escenario crítico de conciliación financiera entre dos sistemas core de una empresa: un **Sistema Comercial (Front-end de ventas)** y **SAP (Back-end contable)**. El objetivo es identificar, clasificar y resolver inconsistencias masivas en los registros mediante auditorías con SQL y visualización de datos estratégica.

## 🛠️ Herramientas Utilizadas
* **Base de Datos:** PostgreSQL (Gestionada vía DBeaver).
* **Lenguaje:** SQL Avanzado (DDL, DML, JOINs, UPDATEs, Scripting en PL/pgSQL).
* **Visualización:** Google Sheets / Excel para la generación de dashboards de impacto operativo.

## 🔍 Metodología de Análisis (Detección de Incidencias)
El análisis del dataset se estructuró para detectar tres tipos de anomalías comunes en la integración de sistemas:

### 1. Discrepancias de Integridad (Registros Faltantes)
Ventas presentes en el Sistema Comercial que no impactaron en SAP, generando una brecha en la contabilidad.
* **Lógica SQL:** `LEFT JOIN` filtrando por valores nulos en la tabla de destino para aislar transacciones no procesadas.

### 2. Discrepancias de Montos (Data Mismatch)
Registros que existen en ambos sistemas pero presentan diferencias en el monto facturado vs. el monto contabilizado.
* **Lógica SQL:** `INNER JOIN` con filtros de desigualdad (`monto_real <> monto_sap`) y cálculo de desvío monetario.

### 3. Registros Huérfanos
Transacciones en SAP sin un origen válido en el Sistema Comercial (posibles duplicados o errores de carga manual).
* **Lógica SQL:** Inversión de tablas en el proceso de unión para detectar incoherencias de origen.

## ⚙️ Resolución y Fixes (Data Cleaning)
Para la corrección de la base de datos se aplicaron reglas de negocio que preservan la trazabilidad y la integridad referencial:

* **Sincronización de Montos:** Ejecución de sentencias `UPDATE` para alinear SAP con la fuente de verdad (Sistema Comercial) y actualización masiva de estados a 'PROCESADO'.
* **Tratamiento de Huérfanos (Soft Delete):** En lugar de eliminación física (`DELETE`), se aplicó una anulación lógica mediante la modificación del estado a `ANULADO`, permitiendo futuras auditorías históricas.

## 📊 Impacto y Resultados
![Dashboard de Resultados](assets/dashboard_resultados.png)

El proceso permitió identificar y categorizar una diferencia total de **$2,304,603.00**, afectando a más de 2,600 clientes. Este análisis provee una hoja de ruta clara para la remediación de datos en sistemas de producción.
