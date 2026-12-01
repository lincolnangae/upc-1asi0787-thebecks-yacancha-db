USE YaCanchaDB;
GO

/* =========================================================
   INTEGRANTE 1: ARANDA EUGENIO, LINCOLN ANGEL
   ========================================================= */

-- Consulta 1.1 (Procedimiento Almacenado - HU-02): Bloqueo atómico de turno
CREATE PROCEDURE sp_RegistrarBloqueoReserva
    @codigo_reserva VARCHAR(20),
    @id_usuario INT,
    @id_cancha INT,
    @fecha DATE,
    @hora_inicio TIME,
    @hora_fin TIME,
    @monto_total DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM Reserva
        WHERE id_cancha = @id_cancha
          AND fecha_partido = @fecha
          AND estado_reserva IN ('En_Proceso', 'Confirmada')
          AND (@hora_inicio < hora_fin AND @hora_fin > hora_inicio)
    )
    BEGIN
        RAISERROR('El horario seleccionado ya se encuentra ocupado o en proceso de pago.', 16, 1);
        RETURN;
    END;

    INSERT INTO Reserva (
        codigo_reserva, id_usuario, id_cancha, fecha_partido, hora_inicio, hora_fin,
        monto_total, monto_adelantado, saldo_pendiente, estado_reserva, fecha_expiracion_bloqueo
    )
    VALUES (
        @codigo_reserva, @id_usuario, @id_cancha, @fecha, @hora_inicio, @hora_fin,
        @monto_total, 0, @monto_total, 'En_Proceso', DATEADD(MINUTE, 15, GETDATE())
    );
END;
GO

-- Consulta 1.2 (HU-10): Arqueo y recaudación diaria por complejo y método de pago
SELECT cd.nombre_comercial,
       p.metodo_pago,
       COUNT(DISTINCT r.id_reserva) AS total_reservas,
       SUM(p.monto) AS total_recaudado,
       SUM(r.saldo_pendiente) AS total_por_cobrar
FROM Pago p
INNER JOIN Reserva r ON p.id_reserva = r.id_reserva
INNER JOIN Cancha c ON r.id_cancha = c.id_cancha
INNER JOIN ComplejoDeportivo cd ON c.id_complejo = cd.id_complejo
WHERE p.estado_pago = 'Validado'
  AND CAST(p.fecha_pago AS DATE) = CAST(GETDATE() AS DATE)
GROUP BY cd.nombre_comercial, p.metodo_pago
ORDER BY total_recaudado DESC;
GO

-- Consulta 1.3 (Función de tabla en línea - HU-01): Canchas libres por distrito y fecha
CREATE FUNCTION fn_CanchasDisponiblesPorDistrito (
    @distrito VARCHAR(100),
    @fecha DATE,
    @inicio TIME,
    @fin TIME
)
RETURNS TABLE
AS
RETURN (
    SELECT cd.nombre_comercial,
           c.nombre_numero,
           c.tipo_formato,
           c.tarifa_hora_base
    FROM Cancha c
    INNER JOIN ComplejoDeportivo cd ON c.id_complejo = cd.id_complejo
    WHERE cd.distrito = @distrito
      AND c.estado_operativo = 'Disponible'
      AND NOT EXISTS (
          SELECT 1
          FROM Reserva r
          WHERE r.id_cancha = c.id_cancha
            AND r.fecha_partido = @fecha
            AND r.estado_reserva IN ('En_Proceso', 'Confirmada')
            AND (@inicio < r.hora_fin AND @fin > r.hora_inicio)
      )
);
GO

/* =========================================================
   INTEGRANTE 2: CAMPANA ROJAS, ALEJANDRO
   ========================================================= */

-- Consulta 2.1 (HU-04): Constancia digital de reserva con desglose de servicios y saldo
SELECT r.codigo_reserva,
       CONCAT(u.nombres, ' ', u.apellidos) AS cliente,
       cd.nombre_comercial,
       c.nombre_numero,
       r.fecha_partido,
       r.hora_inicio,
       r.hora_fin,
       ISNULL(SUM(drs.subtotal), 0) AS total_servicios,
       r.monto_total,
       r.monto_adelantado,
       r.saldo_pendiente,
       r.estado_reserva
FROM Reserva r
INNER JOIN Usuario u ON r.id_usuario = u.id_usuario
INNER JOIN Cancha c ON r.id_cancha = c.id_cancha
INNER JOIN ComplejoDeportivo cd ON c.id_complejo = cd.id_complejo
LEFT JOIN DetalleReservaServicio drs ON r.id_reserva = drs.id_reserva
WHERE r.estado_reserva = 'Confirmada'
GROUP BY r.codigo_reserva, u.nombres, u.apellidos, cd.nombre_comercial, c.nombre_numero,
         r.fecha_partido, r.hora_inicio, r.hora_fin, r.monto_total, r.monto_adelantado,
         r.saldo_pendiente, r.estado_reserva;

-- Consulta 2.2 (HU-05): Ranking de servicios adicionales más solicitados e ingresos generados
SELECT sa.nombre_servicio,
       SUM(drs.cantidad_servicio) AS veces_solicitado,
       SUM(drs.subtotal) AS ingreso_total
FROM ServicioAdicional sa
INNER JOIN DetalleReservaServicio drs ON sa.id_servicio = drs.id_servicio
GROUP BY sa.nombre_servicio
HAVING SUM(drs.subtotal) > 0
ORDER BY ingreso_total DESC;

-- Consulta 2.3 (HU-06): Reservas elegibles para cancelación o reprogramación (>24 horas)
SELECT r.codigo_reserva,
       u.correo,
       r.fecha_partido,
       r.hora_inicio,
       r.monto_adelantado
FROM Reserva r
INNER JOIN Usuario u ON r.id_usuario = u.id_usuario
WHERE r.estado_reserva = 'Confirmada'
  AND DATEDIFF(HOUR, GETDATE(), CAST(r.fecha_partido AS DATETIME) + CAST(r.hora_inicio AS DATETIME)) >= 24;

/* =========================================================
   INTEGRANTE 3: HERVIAS MUEDAS, LUIS AUGUSTO
   ========================================================= */

-- Consulta 3.1 (HU-09): Tabla de posiciones actualizada por torneo
SELECT t.nombre_torneo,
       e.nombre_equipo,
       CONCAT(u.nombres, ' ', u.apellidos) AS capitan,
       e.puntos_acumulados,
       COUNT(j.id_jugador) AS total_jugadores
FROM Torneo t
INNER JOIN Equipo e ON t.id_torneo = e.id_torneo
INNER JOIN Usuario u ON e.id_capitan = u.id_usuario
LEFT JOIN Jugador j ON e.id_equipo = j.id_equipo
GROUP BY t.nombre_torneo, e.nombre_equipo, u.nombres, u.apellidos, e.puntos_acumulados
ORDER BY t.nombre_torneo, e.puntos_acumulados DESC;

-- Consulta 3.2 (HU-09): Top goleadores del campeonato (con empates incluidos)
SELECT TOP 5 WITH TIES
       j.nombres,
       j.apellidos,
       j.posicion,
       e.nombre_equipo,
       j.goles_anotados
FROM Jugador j
INNER JOIN Equipo e ON j.id_equipo = e.id_equipo
ORDER BY j.goles_anotados DESC;

-- Consulta 3.3 (HU-07): Control de cupos disponibles en torneos activos
SELECT t.nombre_torneo,
       cd.nombre_comercial,
       t.max_equipos,
       COUNT(e.id_equipo) AS equipos_inscritos,
       (t.max_equipos - COUNT(e.id_equipo)) AS cupos_disponibles
FROM Torneo t
INNER JOIN ComplejoDeportivo cd ON t.id_complejo = cd.id_complejo
LEFT JOIN Equipo e ON t.id_torneo = e.id_torneo
WHERE t.estado IN ('Abierto', 'En_Curso')
GROUP BY t.nombre_torneo, cd.nombre_comercial, t.max_equipos;

/* =========================================================
   INTEGRANTE 4: ORTIZ SAAVEDRA, SEBASTIAN OSVALDO
   ========================================================= */

-- Consulta 4.1 (HU-08): Fixture oficial de partidos con sede, cancha y marcadores
SELECT p.fecha_partido,
       p.hora_partido,
       c.nombre_numero AS cancha,
       el.nombre_equipo AS equipo_local,
       p.goles_local,
       ev.nombre_equipo AS equipo_visitante,
       p.goles_visitante,
       p.estado_partido
FROM Partido p
INNER JOIN Cancha c ON p.id_cancha = c.id_cancha
INNER JOIN Equipo el ON p.id_equipo_local = el.id_equipo
INNER JOIN Equipo ev ON p.id_equipo_visitante = ev.id_equipo
ORDER BY p.fecha_partido ASC, p.hora_partido ASC;
GO

-- Consulta 4.2 (Procedimiento Almacenado - HU-03): Confirmación de pago y actualización de saldo
CREATE PROCEDURE sp_ValidarPagoYConfirmar
    @id_reserva INT,
    @metodo VARCHAR(50),
    @monto DECIMAL(10,2),
    @cod_op VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    INSERT INTO Pago (id_reserva, metodo_pago, monto, codigo_operacion, estado_pago)
    VALUES (@id_reserva, @metodo, @monto, @cod_op, 'Validado');

    UPDATE Reserva
    SET monto_adelantado = monto_adelantado + @monto,
        saldo_pendiente = CASE
            WHEN monto_total - (monto_adelantado + @monto) < 0 THEN 0
            ELSE monto_total - (monto_adelantado + @monto)
        END,
        estado_reserva = 'Confirmada',
        fecha_expiracion_bloqueo = NULL
    WHERE id_reserva = @id_reserva;
    COMMIT TRANSACTION;
END;
GO

-- Consulta 4.3: Tasa de ocupación y facturación acumulada por cancha
SELECT cd.nombre_comercial,
       c.nombre_numero,
       COUNT(r.id_reserva) AS reservas_totales,
       ISNULL(SUM(r.monto_total), 0) AS facturacion_total
FROM Cancha c
INNER JOIN ComplejoDeportivo cd ON c.id_complejo = cd.id_complejo
LEFT JOIN Reserva r ON c.id_cancha = r.id_cancha
                   AND r.estado_reserva IN ('Confirmada', 'Finalizada')
GROUP BY cd.nombre_comercial, c.nombre_numero
ORDER BY facturacion_total DESC;

/* =========================================================
   INTEGRANTE 5: TRUJILLO CUYA, HANDERSON ISMAEL
   ========================================================= */

-- Consulta 5.1: Detección de bloqueos temporales vencidos pendientes de liberación
SELECT id_reserva,
       codigo_reserva,
       id_cancha,
       fecha_partido,
       hora_inicio,
       fecha_expiracion_bloqueo
FROM Reserva
WHERE estado_reserva = 'En_Proceso'
  AND fecha_expiracion_bloqueo < GETDATE();

-- Consulta 5.2: Clientes recurrentes con mayor gasto histórico en reservas confirmadas
SELECT CONCAT(u.nombres, ' ', u.apellidos) AS deportista,
       u.correo,
       COUNT(r.id_reserva) AS cantidad_reservas,
       SUM(r.monto_total) AS gasto_acumulado
FROM Usuario u
INNER JOIN Reserva r ON u.id_usuario = r.id_usuario
WHERE r.estado_reserva IN ('Confirmada', 'Finalizada')
GROUP BY u.nombres, u.apellidos, u.correo
HAVING COUNT(r.id_reserva) >= 1
ORDER BY gasto_acumulado DESC;

-- Consulta 5.3: Canchas sin reservas registradas en la semana en curso
SELECT cd.distrito,
       cd.nombre_comercial,
       c.nombre_numero,
       c.tarifa_hora_base
FROM Cancha c
INNER JOIN ComplejoDeportivo cd ON c.id_complejo = cd.id_complejo
WHERE NOT EXISTS (
    SELECT 1
    FROM Reserva r
    WHERE r.id_cancha = c.id_cancha
      AND r.fecha_partido BETWEEN CAST(GETDATE() AS DATE)
                              AND DATEADD(DAY, 7, CAST(GETDATE() AS DATE))
);
GO