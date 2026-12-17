-- BASE DE DATOS DE LA TIENDA (relacion 10)
-- Se ejecuta sola la primera vez que se levanta el contenedor de mysql.
-- Si quieres volver a crearla: docker compose -f docker-compose-bd.yml down -v

CREATE DATABASE IF NOT EXISTS tienda CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE tienda;

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- TABLAS DE LA ACL (roles y usuarios con su contraseña)
-- ------------------------------------------------------------

CREATE TABLE acl_roles (
    cod_acl_role INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(30) NOT NULL,
    perm1        TINYINT(1) NOT NULL DEFAULT 0,
    perm2        TINYINT(1) NOT NULL DEFAULT 0,
    perm3        TINYINT(1) NOT NULL DEFAULT 0,
    perm4        TINYINT(1) NOT NULL DEFAULT 0,
    perm5        TINYINT(1) NOT NULL DEFAULT 0,
    perm6        TINYINT(1) NOT NULL DEFAULT 0,
    perm7        TINYINT(1) NOT NULL DEFAULT 0,
    perm8        TINYINT(1) NOT NULL DEFAULT 0,
    perm9        TINYINT(1) NOT NULL DEFAULT 0,
    perm10       TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE acl_usuarios (
    cod_acl_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nick            VARCHAR(50) NOT NULL,
    nombre          VARCHAR(50) NOT NULL,
    contrasenia     VARCHAR(64) NOT NULL,
    cod_acl_role    INT NOT NULL,
    borrado         TINYINT(1) NOT NULL DEFAULT 0,
    FOREIGN KEY (cod_acl_role) REFERENCES acl_roles (cod_acl_role)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- TABLAS DE LA TIENDA
-- ------------------------------------------------------------

-- datos del usuario que no van en la ACL (la direccion)
CREATE TABLE usuarios (
    cod_usuario     INT AUTO_INCREMENT PRIMARY KEY,
    cod_acl_usuario INT NOT NULL,
    nick            VARCHAR(50) NOT NULL,
    direccion       VARCHAR(100) NOT NULL DEFAULT '',
    FOREIGN KEY (cod_acl_usuario) REFERENCES acl_usuarios (cod_acl_usuario)
) ENGINE=InnoDB;

CREATE TABLE categorias (
    cod_categoria INT AUTO_INCREMENT PRIMARY KEY,
    descripcion   VARCHAR(50) NOT NULL,
    borrado       TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE productos (
    cod_producto  INT AUTO_INCREMENT PRIMARY KEY,
    cod_categoria INT NOT NULL,
    nombre        VARCHAR(100) NOT NULL,
    fabricante    VARCHAR(100) NOT NULL,
    fecha_alta    DATE NOT NULL,
    unidades      INT NOT NULL DEFAULT 0,
    precio_base   DECIMAL(10,2) NOT NULL DEFAULT 0,
    iva           DECIMAL(5,2) NOT NULL DEFAULT 21,
    precio_iva    DECIMAL(10,2) NOT NULL DEFAULT 0,
    precio_venta  DECIMAL(10,2) NOT NULL DEFAULT 0,
    foto          VARCHAR(100) NOT NULL DEFAULT '',
    borrado       TINYINT(1) NOT NULL DEFAULT 0,
    FOREIGN KEY (cod_categoria) REFERENCES categorias (cod_categoria)
) ENGINE=InnoDB;

CREATE TABLE compras (
    cod_compra    INT AUTO_INCREMENT PRIMARY KEY,
    cod_usuario   INT NOT NULL,
    fecha         DATETIME NOT NULL,
    importe_base  DECIMAL(10,2) NOT NULL DEFAULT 0,
    importe_iva   DECIMAL(10,2) NOT NULL DEFAULT 0,
    importe_total DECIMAL(10,2) NOT NULL DEFAULT 0,
    modo_pago     VARCHAR(20) NOT NULL,
    datos_pago    VARCHAR(50) NOT NULL DEFAULT '',
    FOREIGN KEY (cod_usuario) REFERENCES usuarios (cod_usuario)
) ENGINE=InnoDB;

CREATE TABLE compra_lineas (
    cod_compra_linea INT AUTO_INCREMENT PRIMARY KEY,
    cod_compra       INT NOT NULL,
    cod_producto     INT NOT NULL,
    orden            INT NOT NULL,
    unidades         INT NOT NULL,
    precio_unidad    DECIMAL(10,2) NOT NULL,
    iva              DECIMAL(5,2) NOT NULL,
    importe_base     DECIMAL(10,2) NOT NULL,
    importe_iva      DECIMAL(10,2) NOT NULL,
    importe_total    DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (cod_compra) REFERENCES compras (cod_compra),
    FOREIGN KEY (cod_producto) REFERENCES productos (cod_producto)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- VISTAS (para los select)
-- ------------------------------------------------------------

-- productos y el nombre de su categoria
CREATE VIEW cons_productos AS
SELECT p.cod_producto, p.cod_categoria, c.descripcion AS nombre_categoria,
       p.nombre, p.fabricante, p.fecha_alta, p.unidades,
       p.precio_base, p.iva, p.precio_iva, p.precio_venta,
       p.foto, p.borrado
FROM productos p
JOIN categorias c ON c.cod_categoria = p.cod_categoria;

-- compras con el nick y el nombre del usuario
CREATE VIEW cons_compras AS
SELECT c.cod_compra, c.cod_usuario, u.nick, a.nombre AS nombre_usuario,
       c.fecha, c.importe_base, c.importe_iva, c.importe_total,
       c.modo_pago, c.datos_pago
FROM compras c
JOIN usuarios u ON u.cod_usuario = c.cod_usuario
JOIN acl_usuarios a ON a.cod_acl_usuario = u.cod_acl_usuario;

-- lineas de compra con el nombre del producto
CREATE VIEW cons_compra_lineas AS
SELECT l.cod_compra_linea, l.cod_compra, l.cod_producto, p.nombre AS nombre_producto,
       l.orden, l.unidades, l.precio_unidad, l.iva,
       l.importe_base, l.importe_iva, l.importe_total
FROM compra_lineas l
JOIN productos p ON p.cod_producto = l.cod_producto;

-- usuarios con los datos de la ACL (nombre, role, borrado)
CREATE VIEW cons_usuarios AS
SELECT u.cod_usuario, u.cod_acl_usuario, u.nick, a.nombre, u.direccion,
       a.borrado, a.cod_acl_role, r.nombre AS nombre_role
FROM usuarios u
JOIN acl_usuarios a ON a.cod_acl_usuario = u.cod_acl_usuario
JOIN acl_roles r ON r.cod_acl_role = a.cod_acl_role;

-- ------------------------------------------------------------
-- DATOS DE PRUEBA
-- ------------------------------------------------------------

-- permiso 8: comprar, permiso 9: configurar elementos, permiso 10: usuarios
INSERT INTO acl_roles (nombre, perm8, perm9, perm10) VALUES
    ('comprador',     1, 0, 0),
    ('administrativo', 1, 1, 0),
    ('administrador',  0, 1, 1);

-- contraseñas: comprador -> compra, administrativo -> admin, administrador -> super
INSERT INTO acl_usuarios (nick, nombre, contrasenia, cod_acl_role, borrado) VALUES
    ('comprador',     'Carlos Comprador',     '$2y$10$jnqiiMMVAuekLa/6M2guoOMnfj2NJQnD9DL.pIQq0icGo1gkeV.3O', 1, 0),
    ('administrativo', 'Ana Administrativa',  '$2y$10$.bZyin0pTdMW2QeFngYoue71pqb6p9pAUjPMq4tuU1jz5.2kbHZhm', 2, 0),
    ('administrador',  'Jose Administrador',  '$2y$10$fYKVY.YnPoQewwdwHSThkeJBoKhl0tJ/df5FP/aHpRQURScklvJ.C', 3, 0);

INSERT INTO usuarios (cod_acl_usuario, nick, direccion) VALUES
    (1, 'comprador',     'Calle Mayor 12, Sevilla'),
    (2, 'administrativo', 'Avenida de la Constitución 5, Sevilla'),
    (3, 'administrador',  'Plaza Nueva 1, Sevilla');

INSERT INTO categorias (descripcion) VALUES
    ('Ordenadores'),
    ('Móviles'),
    ('Accesorios'),
    ('Audio');

INSERT INTO productos (cod_categoria, nombre, fabricante, fecha_alta, unidades, precio_base, iva, precio_iva, precio_venta) VALUES
    (1, 'Portátil Zenbook 14',      'Asus',     '2023-09-12', 10, 700.00, 21, 147.00, 847.00),
    (1, 'Ordenador de sobremesa X1', 'HP',       '2022-03-05',  5, 500.00, 21, 105.00, 605.00),
    (2, 'Galaxy S21',               'Samsung',  '2021-02-20', 20, 400.00, 21,  84.00, 484.00),
    (2, 'iPhone 13',                'Apple',    '2021-10-01',  8, 650.00, 21, 136.50, 786.50),
    (3, 'Ratón inalámbrico M185',   'Logitech', '2020-06-15', 50,  12.00, 21,   2.52,  14.52),
    (3, 'Teclado mecánico K2',      'Keychron', '2022-11-30', 15,  70.00, 21,  14.70,  84.70),
    (4, 'Auriculares WH-1000',      'Sony',     '2023-01-18', 12, 250.00, 21,  52.50, 302.50),
    (4, 'Altavoz Bluetooth Flip 6', 'JBL',      '2022-07-07',  0,  90.00, 21,  18.90, 108.90);
