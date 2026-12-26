USE Ventas_Tech_DB;
GO

-- ==========================================
-- MÓDULO 5: CONSULTAS CON JOINS
-- Proyecto RetailPro
-- ==========================================


-- ==========================================
-- DATOS ADICIONALES
-- Clientes y productos sin ventas
-- ==========================================

INSERT INTO clientes
(nombre, email, ciudad, fecha_registro)
VALUES
('Julián Ortiz', 'julian@mail.com', 'Salta', '2024-03-20'),
('Sofía Paz', 'sofia@mail.com', 'Neuquén', '2024-03-22');

INSERT INTO productos
(nombre_producto, id_categoria, precio, stock, activo)
VALUES
('Webcam HD', 2, 65.00, 25, 1);

-- ==========================================
-- CONSULTA 1: VISTA BASE DEL PROYECTO
-- Operador: INNER JOIN
-- Propósito: integrar la información de ventas, clientes, productos y categorías para Power BI.
-- ==========================================
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria;

-- Hallazgo: Se obtuvieron 10 ventas por un total de $6.444, integrando información de clientes, productos, categorías y ciudades para su análisis.

-- ==========================================
-- CONSULTA 2: CLIENTES SIN VENTAS
-- Operador: LEFT JOIN
-- Propósito: identificar clientes registrados que nunca realizaron una compra, para que el área de CRM pueda contactarlos.
-- ==========================================
SELECT
    c.id_cliente,
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Hallazgo: 2 de los 7 clientes registrados nunca realizaron una compra: Julián Ortiz y Sofía Paz.
-- CRM podría implementar acciones para incentivar su primera compra.

-- ==========================================
-- CONSULTA 3: PRODUCTOS SIN VENTAS
-- Operador: LEFT JOIN
-- Propósito: identificar productos del catálogo
-- que no registran ventas.
-- ==========================================

SELECT
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v
    ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;

-- Hallazgo: 1 de los 7 productos del catálogo no registra ventas: Webcam HD, de Accesorios.
-- El área de producto podría evaluar promociones o estrategias comerciales para impulsar su venta.

-- ==========================================
-- CONSULTA 4: CONSOLIDADO POR PERÍODO
-- Operador: UNION ALL
-- Propósito: comparar la facturación de dos períodos de ventas del mes de marzo de 2024.
-- ==========================================

SELECT
    periodo,
    SUM(total) AS total_periodo
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Primera quincena' AS periodo
    FROM ventas
    WHERE fecha_venta >= '2024-03-01'
      AND fecha_venta < '2024-03-16'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Segunda quincena' AS periodo
    FROM ventas
    WHERE fecha_venta >= '2024-03-16'
      AND fecha_venta < '2024-04-01'

) AS consolidado
GROUP BY periodo;

-- Hallazgo: La primera quincena registró una facturación de $6.444, mientras que la segunda no presentó ventas registradas en la base.
