## RELACION 10: TIENDA VIRTUAL ##
Proyecto de la relación 10 de DWES. Es una tienda web donde se pueden ver productos,
comprarlos (con una cesta de la compra) y gestionar productos, categorías y usuarios.

### PUESTA EN MARCHA ###
1. Copiar `.env-copia` y llamarlo `.env`
2. ```docker compose -f docker-compose-bd.yml up```
3. Abrir http://localhost:8085 (la tienda) y http://localhost:8086 (phpMyAdmin)

La primera vez se crean solas las tablas y los datos de prueba (`bd/tienda.sql`).
Si ya existía el volumen de otra práctica hay que borrarlo antes con
```docker compose -f docker-compose-bd.yml down -v```

### PERMISOS ###
| Permiso | Para qué sirve |
|---|---|
| 8 | Puede realizar compras |
| 9 | Puede configurar productos y categorías |
| 10 | Puede ver y configurar los usuarios |

### USUARIOS DE PRUEBA ###
| Nick | Contraseña | Role |
|---|---|---|
| comprador | compra | comprador (permiso 8) |
| administrativo | admin | administrativo (permisos 8 y 9) |
| administrador | super | administrador (permisos 9 y 10, no puede comprar) |

### FICHERO PARA CARGAR PRODUCTOS ###
Fichero de texto (.csv) con un producto por línea y los campos separados por `;`:
```nombre;fabricante;fecha_alta;unidades;precio_base;iva;cod_categoria```
La fecha va como dd/mm/aaaa. El botón de descargar genera un fichero con este mismo formato.
