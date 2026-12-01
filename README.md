# Ya Cancha! — Base de Datos

Repositorio de artefactos y scripts de base de datos (SQL Server y MongoDB) del proyecto **Ya Cancha!**, desarrollado por el startup **The Becks** para el curso **1ASI0787 - Base de Datos** en la **Universidad Peruana de Ciencias Aplicadas (UPC)**.

## Información Académica

| Campo | Detalle |
| :--- | :--- |
| **Universidad** | Universidad Peruana de Ciencias Aplicadas (UPC) |
| **Curso** | 1ASI0787 - Base de Datos |
| **Período** | 2026-20 |
| **NRC** | 7929 |
| **Docente** | Diego Rojas Sihuay |
| **Startup** | The Becks |
| **Producto** | Ya Cancha! |

## Integrantes del Equipo

| Código | Apellidos y Nombres | Carrera |
| :--- | :--- | :--- |
| `U20251G186` | Aranda Eugenio, Lincoln Angel | Ingeniería de Software |
| `U202511712` | Campana Rojas, Alejandro | Ingeniería de Software |
| `U202511777` | Hervias Muedas, Luis Augusto | Ingeniería de Software |
| `U20251G510` | Ortiz Saavedra, Sebastian Osvaldo | Ingeniería de Software |
| `U20251G609` | Trujillo Cuya, Handerson Ismael | Ingeniería de Software |

## Estructura de Carpetas

```text
upc-1asi0787-thebecks-yacancha-db/
├── diagrams/
│   ├── ERD.jpg                              # Diagrama Entidad-Relación exportado
│   └── YaCanchaErd.vuerd.json               # Modelo ERD editable (VUERD / ERD Editor)
├── sql-server/
│   ├── 01_ddl_creacion_tablas.sql           # Creación de la BD relacional, tablas y restricciones
│   ├── 02_dml_carga_datos.sql               # Carga inicial de datos de prueba
│   ├── 03_consultas_sp_funciones.sql        # Consultas, procedimientos almacenados y funciones
│   └── 04_pruebas_ssms.sql                  # Pruebas rápidas de validación en SSMS
├── mongodb/
│   ├── 01_colecciones_json_schema.js        # Creación de colecciones y validación JSON Schema
│   └── 02_indices_carga_datos.js            # Creación de índices e inserción de documentos iniciales
├── .gitignore
└── README.md
```

## Orden de Ejecución

### 1. Base de Datos Relacional (SQL Server / SSMS)

Ejecutar los scripts en **SQL Server Management Studio (SSMS)** siguiendo el orden numérico:

1. [`sql-server/01_ddl_creacion_tablas.sql`](sql-server/01_ddl_creacion_tablas.sql) — Crea la base de datos, tablas, llaves primarias, foráneas y restricciones.
2. [`sql-server/02_dml_carga_datos.sql`](sql-server/02_dml_carga_datos.sql) — Inserta los registros iniciales.
3. [`sql-server/03_consultas_sp_funciones.sql`](sql-server/03_consultas_sp_funciones.sql) — Crea procedimientos almacenados, funciones y consultas analíticas.
4. [`sql-server/04_pruebas_ssms.sql`](sql-server/04_pruebas_ssms.sql) — Ejecuta pruebas rápidas de verificación.

### 2. Base de Datos No Relacional (MongoDB / mongosh)

Ejecutar los scripts en **MongoDB Shell (`mongosh`)** siguiendo el orden numérico:

1. [`mongodb/01_colecciones_json_schema.js`](mongodb/01_colecciones_json_schema.js) — Selecciona la base de datos `ya_cancha_nosql` y crea las colecciones con sus reglas `$jsonSchema`.
2. [`mongodb/02_indices_carga_datos.js`](mongodb/02_indices_carga_datos.js) — Crea los índices (incluyendo índices geoespaciales/compuestos) e inserta los documentos iniciales.
