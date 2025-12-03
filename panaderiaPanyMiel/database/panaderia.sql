DROP DATABASE IF EXISTS panaderia;
CREATE DATABASE panaderia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE panaderia;


-- TABLA ADMINISTRADOR

CREATE TABLE ADMINISTRADOR (
    id_admin INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(100) NOT NULL UNIQUE,
    contraseña VARCHAR(100) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- TABLA CATEGORIA

CREATE TABLE CATEGORIA (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- TABLA PRODUCTO

CREATE TABLE PRODUCTO (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    imagen_url TEXT,  -- ✅ CAMBIADO A TEXT PARA SOPORTAR BASE64
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0,
    id_categoria INT,
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('DISPONIBLE', 'AGOTADO', 'INACTIVO') DEFAULT 'DISPONIBLE',
    FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- TABLA CLIENTE

CREATE TABLE CLIENTE (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    usuario VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(100),
    direccion VARCHAR(150),
    password VARCHAR(255) NOT NULL,
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- TABLA PEDIDO

CREATE TABLE PEDIDO (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_admin INT,
    fecha_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega DATETIME,
    subtotal DECIMAL(10,2) DEFAULT 0.00,
    igv DECIMAL(10,2) DEFAULT 0.00,
    total DECIMAL(10,2) DEFAULT 0.00,
    estado ENUM('PENDIENTE', 'CONFIRMADO', 'EN_PREPARACION', 'LISTO_RECOJO', 'ENTREGADO', 'CANCELADO') DEFAULT 'PENDIENTE',
    tipo_entrega ENUM('RECOJO_TIENDA', 'DELIVERY') DEFAULT 'RECOJO_TIENDA',
    direccion_entrega TEXT,
    observaciones TEXT,
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (id_admin) REFERENCES ADMINISTRADOR(id_admin)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- TABLA DETALLE_PEDIDO

CREATE TABLE DETALLE_PEDIDO (
    id_detalle_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_producto INT,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- TABLA VENTA

CREATE TABLE VENTA (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT UNIQUE NOT NULL,
    id_admin INT,
    fecha_venta DATETIME DEFAULT CURRENT_TIMESTAMP,
    monto_pagado DECIMAL(10,2) NOT NULL,
    metodo_pago ENUM('EFECTIVO', 'TARJETA', 'YAPE', 'PLIN') DEFAULT 'EFECTIVO',
    tipo_comprobante ENUM('BOLETA', 'FACTURA', 'NINGUNO') DEFAULT 'BOLETA',
    estado ENUM('PAGADO', 'PENDIENTE', 'ANULADO') DEFAULT 'PAGADO',
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (id_admin) REFERENCES ADMINISTRADOR(id_admin)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- TABLA ESTADO_PEDIDO (HISTORIAL)

CREATE TABLE ESTADO_PEDIDO (
    id_estado INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    estado ENUM('PENDIENTE', 'CONFIRMADO', 'EN_PREPARACION', 'LISTO_RECOJO', 'ENTREGADO', 'CANCELADO') NOT NULL,
    fecha_cambio DATETIME DEFAULT CURRENT_TIMESTAMP,
    observaciones TEXT,
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- INSERTAR DATOS INICIALES



-- ADMINISTRADORES

INSERT INTO ADMINISTRADOR (usuario, contraseña, nombre, apellido, estado) VALUES
('admin', '1234', 'Juan', 'Pérez', 'ACTIVO'),
('wasa', '1234', 'Diego', 'Cuchito', 'ACTIVO');


-- CATEGORÍAS

INSERT INTO CATEGORIA (nombre, estado) VALUES
('Pan', 'ACTIVO'),
('Pastel', 'ACTIVO'),
('Bebidas', 'ACTIVO');

-- PRODUCTOS


-- PANES (Categoría 1)
INSERT INTO PRODUCTO (nombre, descripcion, precio, stock, imagen_url, estado, id_categoria) VALUES
('Pan Francés', 'Pan crocante, ligero y recién horneado todas las mañanas.', 0.50, 200, 'https://images.unsplash.com/photo-1568471173242-461f0a730452?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8cGFuJTIwZnJhbmNlc3xlbnwwfHwwfHx8MA%3D%3D', 'DISPONIBLE', 1),
('Pan Integral', 'Pan saludable elaborado con harina integral 100% natural.', 1.20, 150, 'https://images.unsplash.com/photo-1629273519276-b633fce56989?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTB8fHBhbiUyMGludGVncmFsfGVufDB8fDB8fHww', 'DISPONIBLE', 1),
('Pan de Yema', 'Suave, dulce y tradicional, perfecto para desayunos.', 1.00, 180, 'https://plus.unsplash.com/premium_photo-1726804856260-de05c52bf57d?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8cGFuJTIwZGUlMjB5ZW1hfGVufDB8fDB8fHww', 'DISPONIBLE', 1),
('Ciabatta', 'Pan italiano con corteza crujiente y miga esponjosa.', 3.50, 80, 'https://images.unsplash.com/photo-1667386773920-c73f3b02a3d6?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8Y2lhYmF0dGF8ZW58MHx8MHx8fDA%3D', 'DISPONIBLE', 1),
('Pan de Ajo', 'Pan aromático con mantequilla de ajo y hierbas.', 4.00, 60, 'https://plus.unsplash.com/premium_photo-1711752902734-a36167479983?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8cGFuJTIwZGUlMjBham98ZW58MHx8MHx8fDA%3D', 'DISPONIBLE', 1);

-- PASTELES (Categoría 2)
INSERT INTO PRODUCTO (nombre, descripcion, precio, stock, imagen_url, estado, id_categoria) VALUES
('Torta de Chocolate', 'Torta húmeda de chocolate con cobertura cremosa.', 25.00, 10, 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400', 'DISPONIBLE', 2),
('Torta Tres Leches', 'Postre tradicional empapado en tres variedades de leche.', 28.00, 8, 'https://images.unsplash.com/photo-1673974798330-23e8f4c9ae05?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'DISPONIBLE', 2),
('Torta de Vainilla', 'Bizcocho suave con esencia natural de vainilla.', 22.00, 12, 'https://plus.unsplash.com/premium_photo-1663839331564-2a43583cea49?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NXx8dG9ydGElMjBkZSUyMHZhaW5pbGxhfGVufDB8fDB8fHww', 'DISPONIBLE', 2),
('Cheesecake de Fresa', 'Suave cheesecake con salsa de fresas frescas.', 30.00, 6, 'https://images.unsplash.com/photo-1553882299-9601a48ebe6a?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', 'DISPONIBLE', 2),
('Torta Red Velvet', 'Elegante torta de terciopelo rojo con crema de queso.', 32.00, 5, 'https://plus.unsplash.com/premium_photo-1713920189815-876dbdf5f56e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8VG9ydGElMjBSZWQlMjBWZWx2ZXR8ZW58MHx8MHx8fDA%3D', 'DISPONIBLE', 2);

-- BEBIDAS (Categoría 3)
INSERT INTO PRODUCTO (nombre, descripcion, precio, stock, imagen_url, estado, id_categoria) VALUES
('Café Pasado', 'Café pasado al estilo tradicional, intenso y aromático.', 3.00, 100, 'https://images.unsplash.com/photo-1511920170033-f8396924c348?w=400', 'DISPONIBLE', 3),
('Jugo de Naranja', 'Jugo 100% natural recién exprimido.', 4.50, 80, 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400', 'DISPONIBLE', 3),
('Chocolate Caliente', 'Bebida caliente espesa, perfecta para días fríos.', 5.00, 60, 'https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?w=400', 'DISPONIBLE', 3),
('Limonada Frozen', 'Refrescante limonada helada con hierbabuena.', 4.00, 70, 'https://images.unsplash.com/photo-1523677011781-c91d1bbe2f9e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OHx8TGltb25hZGElMjBGcm96ZW58ZW58MHx8MHx8fDA%3D', 'DISPONIBLE', 3);
-- ================================
-- CLIENTES
-- ================================
INSERT INTO CLIENTE (nombres, apellidos, usuario, email, direccion, password, fecha_registro) VALUES
('Carlos', 'Rodríguez', 'carlos123', 'carlos@email.com', 'Av. Los Próceres 456, Huancayo', '1234', NOW()),
('María', 'González', 'maria456', 'maria@email.com', 'Jr. Lima 789, Huancayo', '1234', NOW()),
('Luis', 'Martínez', 'luis789', 'luis@email.com', 'Calle Real 321, Huancayo', '1234', NOW()),
('Ana', 'Torres', 'ana321', 'ana@email.com', 'Av. Ferrocarril 654, Huancayo', '1234', NOW()),
('Pedro', 'Sánchez', 'pedro555', 'pedro@email.com', 'Jr. Huancas 987, Huancayo', '1234', NOW()),
('Diego', 'Cucho', 'dany','diegocucho9@gmail.com', 'Jr. Sucre 242, Jauja', '1234', NOW());

-- PEDIDOS


-- Pedido 1 - Hace 7 días (ENTREGADO) - CON DELIVERY
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, fecha_entrega, subtotal, igv, total, estado, tipo_entrega, direccion_entrega, observaciones)
VALUES (1, 1, DATE_SUB(NOW(), INTERVAL 7 DAY), DATE_SUB(NOW(), INTERVAL 7 DAY), 45.50, 0.00, 45.50, 'ENTREGADO', 'DELIVERY', 'Av. Los Próceres 456, Huancayo', 'Entregar antes de las 2pm');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(1, 1, 20, 0.50, 10.00),
(1, 6, 1, 25.00, 25.00),
(1, 12, 2, 5.00, 10.00),
(1, 13, 1, 0.50, 0.50);

-- Pedido 2 - Hace 6 días (ENTREGADO) - RECOJO EN TIENDA (sin direccion_entrega ni observaciones)
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, fecha_entrega, subtotal, igv, total, estado, tipo_entrega)
VALUES (2, 1, DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 6 DAY), 62.00, 0.00, 62.00, 'ENTREGADO', 'RECOJO_TIENDA');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(2, 7, 2, 28.00, 56.00),
(2, 13, 2, 3.00, 6.00);

-- Pedido 3 - Hace 5 días (ENTREGADO) - CON DELIVERY
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, fecha_entrega, subtotal, igv, total, estado, tipo_entrega, direccion_entrega)
VALUES (3, 2, DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), 88.50, 0.00, 88.50, 'ENTREGADO', 'DELIVERY', 'Calle Real 321, Huancayo');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(3, 10, 1, 32.00, 32.00),
(3, 2, 30, 1.20, 36.00),
(3, 14, 5, 4.00, 20.00),
(3, 13, 1, 0.50, 0.50);

-- Pedido 4 - Hace 4 días (ENTREGADO) - RECOJO EN TIENDA
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, fecha_entrega, subtotal, igv, total, estado, tipo_entrega)
VALUES (4, 1, DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY), 74.00, 0.00, 74.00, 'ENTREGADO', 'RECOJO_TIENDA');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(4, 8, 2, 22.00, 44.00),
(4, 12, 6, 5.00, 30.00);

-- Pedido 5 - Hace 3 días (ENTREGADO) - CON DELIVERY
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, fecha_entrega, subtotal, igv, total, estado, tipo_entrega, direccion_entrega)
VALUES (5, 2, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY), 105.50, 0.00, 105.50, 'ENTREGADO', 'DELIVERY', 'Jr. Huancas 987, Huancayo');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(5, 9, 2, 30.00, 60.00),
(5, 4, 10, 3.50, 35.00),
(5, 13, 3, 3.00, 9.00),
(5, 3, 1, 1.00, 1.00),
(5, 1, 1, 0.50, 0.50);

-- Pedido 6 - Hace 2 días (ENTREGADO) - RECOJO EN TIENDA
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, fecha_entrega, subtotal, igv, total, estado, tipo_entrega)
VALUES (1, 1, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY), 53.00, 0.00, 53.00, 'ENTREGADO', 'RECOJO_TIENDA');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(6, 6, 1, 25.00, 25.00),
(6, 1, 40, 0.50, 20.00),
(6, 14, 2, 4.00, 8.00);

-- Pedido 7 - Ayer (LISTO_RECOJO) - RECOJO EN TIENDA
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, subtotal, igv, total, estado, tipo_entrega)
VALUES (2, 2, DATE_SUB(NOW(), INTERVAL 1 DAY), 96.00, 0.00, 96.00, 'LISTO_RECOJO', 'RECOJO_TIENDA');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(7, 10, 3, 32.00, 96.00);

-- Pedido 8 - Hoy (EN_PREPARACION) - CON DELIVERY
INSERT INTO PEDIDO (id_cliente, id_admin, fecha_pedido, subtotal, igv, total, estado, tipo_entrega, direccion_entrega)
VALUES (3, 1, NOW(), 67.50, 0.00, 67.50, 'EN_PREPARACION', 'DELIVERY', 'Calle Real 321, Huancayo');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(8, 7, 1, 28.00, 28.00),
(8, 5, 5, 2.00, 10.00),
(8, 14, 4, 4.50, 18.00),
(8, 11, 3, 3.50, 10.50),
(8, 3, 1, 1.00, 1.00);

-- Pedido 9 - Hoy (CONFIRMADO) - RECOJO EN TIENDA
INSERT INTO PEDIDO (id_cliente, fecha_pedido, subtotal, igv, total, estado, tipo_entrega)
VALUES (4, NOW(), 45.00, 0.00, 45.00, 'CONFIRMADO', 'RECOJO_TIENDA');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(9, 6, 2, 18.00, 36.00),
(9, 13, 3, 3.00, 9.00);

-- Pedido 10 - Hoy (PENDIENTE) - CON DELIVERY
INSERT INTO PEDIDO (id_cliente, fecha_pedido, subtotal, igv, total, estado, tipo_entrega, direccion_entrega, observaciones)
VALUES (5, NOW(), 82.00, 0.00, 82.00, 'PENDIENTE', 'DELIVERY', 'Jr. Huancas 987, Huancayo', 'Tocar timbre 2 veces');

INSERT INTO DETALLE_PEDIDO (id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(10, 9, 2, 30.00, 60.00),
(10, 5, 5, 4.00, 20.00),
(10, 1, 4, 0.50, 2.00);

-- VENTAS (SOLO PARA PEDIDOS ENTREGADOS)

INSERT INTO VENTA (id_pedido, id_admin, fecha_venta, monto_pagado, metodo_pago, tipo_comprobante, estado) VALUES
(1, 1, DATE_SUB(NOW(), INTERVAL 7 DAY), 45.50, 'EFECTIVO', 'BOLETA', 'PAGADO'),
(2, 1, DATE_SUB(NOW(), INTERVAL 6 DAY), 62.00, 'YAPE', 'BOLETA', 'PAGADO'),
(3, 2, DATE_SUB(NOW(), INTERVAL 5 DAY), 88.50, 'PLIN', 'BOLETA', 'PAGADO'),
(4, 1, DATE_SUB(NOW(), INTERVAL 4 DAY), 74.00, 'TARJETA', 'FACTURA', 'PAGADO'),
(5, 2, DATE_SUB(NOW(), INTERVAL 3 DAY), 105.50, 'EFECTIVO', 'BOLETA', 'PAGADO'),
(6, 1, DATE_SUB(NOW(), INTERVAL 2 DAY), 53.00, 'YAPE', 'BOLETA', 'PAGADO');

-- HISTORIAL DE ESTADOS

INSERT INTO ESTADO_PEDIDO (id_pedido, estado, fecha_cambio, observaciones) VALUES
-- Pedido 1
(1, 'PENDIENTE', DATE_SUB(NOW(), INTERVAL 7 DAY), 'Pedido recibido'),
(1, 'CONFIRMADO', DATE_SUB(NOW(), INTERVAL 7 DAY), 'Confirmado por el cliente'),
(1, 'EN_PREPARACION', DATE_SUB(NOW(), INTERVAL 7 DAY), 'En preparación'),
(1, 'LISTO_RECOJO', DATE_SUB(NOW(), INTERVAL 7 DAY), 'Listo para entregar'),
(1, 'ENTREGADO', DATE_SUB(NOW(), INTERVAL 7 DAY), 'Entregado con éxito'),

-- Pedido 2
(2, 'PENDIENTE', DATE_SUB(NOW(), INTERVAL 6 DAY), 'Pedido recibido'),
(2, 'CONFIRMADO', DATE_SUB(NOW(), INTERVAL 6 DAY), 'Confirmado'),
(2, 'EN_PREPARACION', DATE_SUB(NOW(), INTERVAL 6 DAY), 'Preparando pedido'),
(2, 'LISTO_RECOJO', DATE_SUB(NOW(), INTERVAL 6 DAY), 'Listo para recoger'),
(2, 'ENTREGADO', DATE_SUB(NOW(), INTERVAL 6 DAY), 'Cliente recogió pedido'),

-- Pedido 7
(7, 'PENDIENTE', DATE_SUB(NOW(), INTERVAL 1 DAY), 'Pedido recibido'),
(7, 'CONFIRMADO', DATE_SUB(NOW(), INTERVAL 1 DAY), 'Confirmado'),
(7, 'EN_PREPARACION', DATE_SUB(NOW(), INTERVAL 1 DAY), 'En preparación'),
(7, 'LISTO_RECOJO', DATE_SUB(NOW(), INTERVAL 1 DAY), 'Esperando que cliente recoja'),

-- Pedido 8
(8, 'PENDIENTE', NOW(), 'Pedido recibido'),
(8, 'CONFIRMADO', NOW(), 'Confirmado'),
(8, 'EN_PREPARACION', NOW(), 'Actualmente en preparación'),

-- Pedido 9
(9, 'PENDIENTE', NOW(), 'Pedido recibido'),
(9, 'CONFIRMADO', NOW(), 'Esperando preparación'),

-- Pedido 10
(10, 'PENDIENTE', NOW(), 'Pedido reciente');