CREATE DATABASE YaCanchaDB;
GO

USE YaCanchaDB;
GO

CREATE TABLE Rol (
    id_rol INT IDENTITY(1,1) PRIMARY KEY,
    nombre_rol VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(255) NULL
);

CREATE TABLE Usuario (
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,
    id_rol INT NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    telefono VARCHAR(20) NOT NULL,
    clave_hash VARCHAR(255) NOT NULL,
    fecha_registro DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Usuario_Rol FOREIGN KEY (id_rol) REFERENCES Rol(id_rol)
);

CREATE TABLE ComplejoDeportivo (
    id_complejo INT IDENTITY(1,1) PRIMARY KEY,
    id_administrador INT NOT NULL,
    nombre_comercial VARCHAR(150) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    direccion VARCHAR(255) NOT NULL,
    latitud DECIMAL(10,8) NULL,
    longitud DECIMAL(11,8) NULL,
    telefono_contacto VARCHAR(20) NULL,
    CONSTRAINT FK_Complejo_Admin FOREIGN KEY (id_administrador) REFERENCES Usuario(id_usuario)
);

CREATE TABLE Cancha (
    id_cancha INT IDENTITY(1,1) PRIMARY KEY,
    id_complejo INT NOT NULL,
    nombre_numero VARCHAR(100) NOT NULL,
    tipo_superficie VARCHAR(50) NOT NULL,
    tipo_formato VARCHAR(50) NOT NULL,
    tarifa_hora_base DECIMAL(10,2) NOT NULL CHECK (tarifa_hora_base > 0),
    estado_operativo VARCHAR(50) NOT NULL,
    CONSTRAINT FK_Cancha_Complejo FOREIGN KEY (id_complejo) REFERENCES ComplejoDeportivo(id_complejo)
);

CREATE TABLE Reserva (
    id_reserva INT IDENTITY(1,1) PRIMARY KEY,
    codigo_reserva VARCHAR(20) NOT NULL UNIQUE,
    id_usuario INT NOT NULL,
    id_cancha INT NOT NULL,
    fecha_partido DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    monto_total DECIMAL(10,2) NOT NULL CHECK (monto_total >= 0),
    monto_adelantado DECIMAL(10,2) NOT NULL DEFAULT 0,
    saldo_pendiente DECIMAL(10,2) NOT NULL CHECK (saldo_pendiente >= 0),
    estado_reserva VARCHAR(50) NOT NULL CHECK (estado_reserva IN ('En_Proceso', 'Confirmada', 'Cancelada', 'Finalizada')),
    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_expiracion_bloqueo DATETIME NULL,
    CONSTRAINT CHK_Reserva_Horas CHECK (hora_fin > hora_inicio),
    CONSTRAINT FK_Reserva_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario),
    CONSTRAINT FK_Reserva_Cancha FOREIGN KEY (id_cancha) REFERENCES Cancha(id_cancha)
);

CREATE TABLE Pago (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    id_reserva INT NOT NULL,
    metodo_pago VARCHAR(50) NOT NULL CHECK (metodo_pago IN ('Yape', 'Plin', 'Efectivo', 'Transferencia')),
    monto DECIMAL(10,2) NOT NULL CHECK (monto > 0),
    codigo_operacion VARCHAR(100) NOT NULL,
    fecha_pago DATETIME NOT NULL DEFAULT GETDATE(),
    url_comprobante VARCHAR(255) NULL,
    estado_pago VARCHAR(50) NOT NULL CHECK (estado_pago IN ('Validado', 'Pendiente', 'Rechazado')),
    CONSTRAINT FK_Pago_Reserva FOREIGN KEY (id_reserva) REFERENCES Reserva(id_reserva)
);

CREATE TABLE ServicioAdicional (
    id_servicio INT IDENTITY(1,1) PRIMARY KEY,
    nombre_servicio VARCHAR(150) NOT NULL,
    tarifa DECIMAL(10,2) NOT NULL CHECK (tarifa >= 0)
);

CREATE TABLE DetalleReservaServicio (
    id_detalle INT IDENTITY(1,1) PRIMARY KEY,
    id_reserva INT NOT NULL,
    id_servicio INT NOT NULL,
    cantidad_servicio INT NOT NULL CHECK (cantidad_servicio > 0),
    subtotal DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),
    CONSTRAINT FK_Detalle_Reserva FOREIGN KEY (id_reserva) REFERENCES Reserva(id_reserva),
    CONSTRAINT FK_Detalle_Servicio FOREIGN KEY (id_servicio) REFERENCES ServicioAdicional(id_servicio)
);

CREATE TABLE Torneo (
    id_torneo INT IDENTITY(1,1) PRIMARY KEY,
    id_complejo INT NOT NULL,
    nombre_torneo VARCHAR(150) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    costo_inscripcion DECIMAL(10,2) NOT NULL CHECK (costo_inscripcion >= 0),
    max_equipos INT NOT NULL CHECK (max_equipos >= 2),
    estado VARCHAR(50) NOT NULL CHECK (estado IN ('Abierto', 'En_Curso', 'Finalizado', 'Cancelado')),
    CONSTRAINT FK_Torneo_Complejo FOREIGN KEY (id_complejo) REFERENCES ComplejoDeportivo(id_complejo)
);

CREATE TABLE Equipo (
    id_equipo INT IDENTITY(1,1) PRIMARY KEY,
    id_torneo INT NOT NULL,
    id_capitan INT NOT NULL,
    nombre_equipo VARCHAR(100) NOT NULL,
    puntos_acumulados INT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Equipo_Torneo FOREIGN KEY (id_torneo) REFERENCES Torneo(id_torneo),
    CONSTRAINT FK_Equipo_Capitan FOREIGN KEY (id_capitan) REFERENCES Usuario(id_usuario)
);

CREATE TABLE Jugador (
    id_jugador INT IDENTITY(1,1) PRIMARY KEY,
    id_equipo INT NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    numero_camiseta INT NULL,
    posicion VARCHAR(50) NULL,
    goles_anotados INT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Jugador_Equipo FOREIGN KEY (id_equipo) REFERENCES Equipo(id_equipo)
);

CREATE TABLE Partido (
    id_partido INT IDENTITY(1,1) PRIMARY KEY,
    id_cancha INT NOT NULL,
    id_equipo_local INT NOT NULL,
    id_equipo_visitante INT NOT NULL,
    fecha_partido DATE NOT NULL,
    hora_partido TIME NOT NULL,
    goles_local INT NULL DEFAULT 0,
    goles_visitante INT NULL DEFAULT 0,
    estado_partido VARCHAR(50) NOT NULL CHECK (estado_partido IN ('Programado', 'En_Juego', 'Finalizado', 'Suspendido')),
    CONSTRAINT CHK_Equipos_Distintos CHECK (id_equipo_local <> id_equipo_visitante),
    CONSTRAINT FK_Partido_Cancha FOREIGN KEY (id_cancha) REFERENCES Cancha(id_cancha),
    CONSTRAINT FK_Partido_Local FOREIGN KEY (id_equipo_local) REFERENCES Equipo(id_equipo),
    CONSTRAINT FK_Partido_Visitante FOREIGN KEY (id_equipo_visitante) REFERENCES Equipo(id_equipo)
);
GO