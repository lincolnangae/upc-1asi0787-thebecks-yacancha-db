-- Probar la función de canchas disponibles (Consulta 1.3)
SELECT * FROM dbo.fn_CanchasDisponiblesPorDistrito('Villa El Salvador', '2026-11-30', '19:00', '20:00');

-- Probar el bloqueo atómico de reserva (Consulta 1.1)
EXEC sp_RegistrarBloqueoReserva
    @codigo_reserva = 'YC-100004',
    @id_usuario = 6,
    @id_cancha = 1,
    @fecha = '2026-11-30',
    @hora_inicio = '19:00',
    @hora_fin = '20:00',
    @monto_total = 15.00;

-- Probar la validación de pago sobre la reserva recién creada (id_reserva = 4) (Consulta 4.2)
EXEC sp_ValidarPagoYConfirmar
    @id_reserva = 4,
    @metodo = 'Yape',
    @monto = 15.00,
    @cod_op = 'YAP-9928999';