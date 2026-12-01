USE YaCanchaDB;
GO

-- Carga inicial de Roles y Usuarios
INSERT INTO Rol (nombre_rol, descripcion) VALUES
('Administrador', 'Propietario o encargado de gestionar complejos deportivos y torneos'),
('Deportista', 'Usuario cliente o capitán que reserva canchas e inscribe equipos');

INSERT INTO Usuario (id_rol, nombres, apellidos, correo, telefono, clave_hash) VALUES
(1, 'Jonathan', 'Bedoya', 'j.bedoya@complejoves.pe', '987654321', 'hash_admin_01'),
(1, 'Carlos', 'Mendoza', 'c.mendoza@arenasur.pe', '987654322', 'hash_admin_02'),
(2, 'Aarón', 'Barrientos', 'aaron.b@gmail.com', '912345678', 'hash_user_01'),
(2, 'Jhared', 'Salhuana', 'jhared.s@gmail.com', '912345679', 'hash_user_02'),
(2, 'José', 'Quispe', 'jose.q@gmail.com', '912345680', 'hash_user_03'),
(2, 'David', 'Paredes', 'david.p@gmail.com', '912345681', 'hash_user_04');

-- Complejos Deportivos y Canchas
INSERT INTO ComplejoDeportivo (id_administrador, nombre_comercial, distrito, direccion, latitud, longitud, telefono_contacto) VALUES
(1, 'Complejo Deportivo El Golazo VES', 'Villa El Salvador', 'Av. Revolución Sector 2 Grupo 15', -12.21345000, -76.93782000, '987654321'),
(2, 'Arena Fútbol San Miguel', 'San Miguel', 'Av. La Marina 2450', -12.07765000, -77.08941000, '987654322');

INSERT INTO Cancha (id_complejo, nombre_numero, tipo_superficie, tipo_formato, tarifa_hora_base, estado_operativo) VALUES
(1, 'Cancha 1 Principal', 'Grass Sintético', 'Fútbol 6', 15.00, 'Disponible'),
(1, 'Cancha 2 Norte', 'Grass Sintético', 'Fútbol 5', 15.00, 'Disponible'),
(2, 'Campo A Estelar', 'Grass Sintético', 'Fútbol 7', 90.00, 'Disponible');

-- Servicios Adicionales
INSERT INTO ServicioAdicional (nombre_servicio, tarifa) VALUES
('Préstamo de balón y kit de chalecos lavados', 3.00),
('Servicio de arbitraje amateur por hora', 25.00),
('Paquete de hidratación (12 botellas)', 18.00);

-- Reservas, Detalles y Pagos
INSERT INTO Reserva (codigo_reserva, id_usuario, id_cancha, fecha_partido, hora_inicio, hora_fin, monto_total, monto_adelantado, saldo_pendiente, estado_reserva) VALUES
('YC-100001', 3, 1, '2026-11-28', '19:00', '21:00', 33.00, 33.00, 0.00, 'Confirmada'),
('YC-100002', 4, 2, '2026-11-28', '20:00', '21:00', 18.00, 10.00, 8.00, 'Confirmada'),
('YC-100003', 5, 3, '2026-11-29', '18:00', '20:00', 180.00, 90.00, 90.00, 'Confirmada');

INSERT INTO DetalleReservaServicio (id_reserva, id_servicio, cantidad_servicio, subtotal) VALUES
(1, 1, 1, 3.00),
(2, 1, 1, 3.00);

INSERT INTO Pago (id_reserva, metodo_pago, monto, codigo_operacion, url_comprobante, estado_pago) VALUES
(1, 'Yape', 33.00, 'YAP-9928371', 'https://yacancha.pe/vouchers/YC-100001.jpg', 'Validado'),
(2, 'Yape', 10.00, 'YAP-9928399', 'https://yacancha.pe/vouchers/YC-100002.jpg', 'Validado'),
(3, 'Yape', 90.00, 'YAP-9928450', 'https://yacancha.pe/vouchers/YC-100003.jpg', 'Validado');

-- Torneos, Equipos, Jugadores y Partidos
INSERT INTO Torneo (id_complejo, nombre_torneo, fecha_inicio, fecha_fin, costo_inscripcion, max_equipos, estado) VALUES
(1, 'Copa Relámpago Villa El Salvador 2026', '2026-11-15', '2026-12-20', 120.00, 12, 'En_Curso');

INSERT INTO Equipo (id_torneo, id_capitan, nombre_equipo, puntos_acumulados) VALUES
(1, 3, 'Los Halcones FC', 6),
(1, 4, 'Real Lima Sur', 3);

INSERT INTO Jugador (id_equipo, nombres, apellidos, numero_camiseta, posicion, goles_anotados) VALUES
(1, 'Aarón', 'Barrientos', 10, 'Mediocampista', 4),
(1, 'Luis', 'Vargas', 9, 'Delantero', 5),
(2, 'Jhared', 'Salhuana', 7, 'Extremo', 3),
(2, 'Diego', 'Ramos', 1, 'Arquero', 0);

INSERT INTO Partido (id_cancha, id_equipo_local, id_equipo_visitante, fecha_partido, hora_partido, goles_local, goles_visitante, estado_partido) VALUES
(1, 1, 2, '2026-11-22', '20:00', 3, 1, 'Finalizado');
GO