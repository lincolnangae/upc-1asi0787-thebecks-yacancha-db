db.complejos_catalogo.createIndex({ ubicacion: "2dsphere" });
db.comprobantes_reservas.createIndex({ codigo_reserva: 1 }, { unique: true });

db.complejos_catalogo.insertMany([
  {
    id_complejo_sql: NumberInt(1),
    nombre_comercial: "Complejo Deportivo El Golazo VES",
    distrito: "Villa El Salvador",
    ubicacion: { type: "Point", coordinates: [-76.93782, -12.21345] },
    canchas: [
      {
        id_cancha_sql: NumberInt(1),
        nombre_numero: "Cancha 1 Principal",
        tipo_superficie: "Grass Sintético",
        tipo_formato: "Fútbol 6",
        tarifa_hora_base: 15.0,
        estado_operativo: "Disponible"
      },
      {
        id_cancha_sql: NumberInt(2),
        nombre_numero: "Cancha 2 Norte",
        tipo_superficie: "Grass Sintético",
        tipo_formato: "Fútbol 5",
        tarifa_hora_base: 15.0,
        estado_operativo: "Disponible"
      }
    ],
    servicios_disponibles: [
      { nombre_servicio: "Préstamo de balón y kit de chalecos lavados", tarifa: 3.0 }
    ],
    resenas_recientes: [
      {
        usuario: "Aarón Barrientos",
        calificacion: NumberInt(5),
        comentario: "Excelente iluminación nocturna y puntualidad.",
        fecha: new Date("2026-11-20T21:00:00Z")
      },
      {
        usuario: "Jhared Salhuana",
        calificacion: NumberInt(4),
        comentario: "Buen grass sintético y pago rápido con Yape.",
        fecha: new Date("2026-11-24T22:00:00Z")
      }
    ],
    calificacion_promedio: 4.5
  },
  {
    id_complejo_sql: NumberInt(2),
    nombre_comercial: "Arena Fútbol San Miguel",
    distrito: "San Miguel",
    ubicacion: { type: "Point", coordinates: [-77.08941, -12.07765] },
    canchas: [
      {
        id_cancha_sql: NumberInt(3),
        nombre_numero: "Campo A Estelar",
        tipo_superficie: "Grass Sintético",
        tipo_formato: "Fútbol 7",
        tarifa_hora_base: 90.0,
        estado_operativo: "Disponible"
      }
    ],
    servicios_disponibles: [
      { nombre_servicio: "Servicio de arbitraje amateur por hora", tarifa: 25.0 }
    ],
    resenas_recientes: [
      {
        usuario: "José Quispe",
        calificacion: NumberInt(5),
        comentario: "Cancha amplia y vestuarios limpios.",
        fecha: new Date("2026-11-25T14:00:00Z")
      }
    ],
    calificacion_promedio: 5.0
  }
]);

db.torneos_fixtures.insertOne({
  id_torneo_sql: NumberInt(1),
  nombre_torneo: "Copa Relámpago Villa El Salvador 2026",
  complejo_resumen: {
    id_complejo: NumberInt(1),
    nombre: "Complejo Deportivo El Golazo VES",
    distrito: "Villa El Salvador"
  },
  fecha_inicio: new Date("2026-11-15"),
  fecha_fin: new Date("2026-12-20"),
  costo_inscripcion: 120.0,
  estado: "En_Curso",
  equipos_inscritos: [
    {
      nombre_equipo: "Los Halcones FC",
      capitan_nombre: "Aarón Barrientos",
      puntos_acumulados: NumberInt(6),
      plantilla: [
        { jugador: "Aarón Barrientos", dorsal: NumberInt(10), goles: NumberInt(4) },
        { jugador: "Luis Vargas", dorsal: NumberInt(9), goles: NumberInt(5) }
      ]
    },
    {
      nombre_equipo: "Real Lima Sur",
      capitan_nombre: "Jhared Salhuana",
      puntos_acumulados: NumberInt(3),
      plantilla: [
        { jugador: "Jhared Salhuana", dorsal: NumberInt(7), goles: NumberInt(3) }
      ]
    }
  ],
  partidos_fixture: [
    {
      local: "Los Halcones FC",
      visitante: "Real Lima Sur",
      goles_local: NumberInt(3),
      goles_visitante: NumberInt(1),
      fecha: new Date("2026-11-22T20:00:00Z"),
      estado: "Finalizado"
    }
  ]
});

db.comprobantes_reservas.insertMany([
  {
    codigo_reserva: "YC-100001",
    id_reserva_sql: NumberInt(1),
    cliente: {
      nombre_completo: "Aarón Barrientos",
      correo: "aaron.b@gmail.com",
      telefono: "912345678"
    },
    detalle_turno: {
      complejo: "Complejo Deportivo El Golazo VES",
      cancha: "Cancha 1 Principal",
      fecha: new Date("2026-11-28"),
      horario: "19:00 - 21:00"
    },
    servicios_extra: [
      {
        nombre: "Préstamo de balón y kit de chalecos lavados",
        cantidad: NumberInt(1),
        subtotal: 3.0
      }
    ],
    resumen_economico: {
      monto_total: 33.0,
      monto_adelantado: 33.0,
      saldo_pendiente: 0.0
    },
    pagos_registrados: [
      {
        metodo: "Yape",
        cod_operacion: "YAP-9928371",
        monto: 33.0,
        estado: "Validado"
      }
    ],
    estado_reserva: "Confirmada",
    emitido_en: new Date("2026-11-28T10:15:00Z")
  },
  {
    codigo_reserva: "YC-100002",
    id_reserva_sql: NumberInt(2),
    cliente: {
      nombre_completo: "Jhared Salhuana",
      correo: "jhared.s@gmail.com",
      telefono: "912345679"
    },
    detalle_turno: {
      complejo: "Complejo Deportivo El Golazo VES",
      cancha: "Cancha 2 Norte",
      fecha: new Date("2026-11-28"),
      horario: "20:00 - 21:00"
    },
    servicios_extra: [
      {
        nombre: "Préstamo de balón y kit de chalecos lavados",
        cantidad: NumberInt(1),
        subtotal: 3.0
      }
    ],
    resumen_economico: {
      monto_total: 18.0,
      monto_adelantado: 10.0,
      saldo_pendiente: 8.0
    },
    pagos_registrados: [
      {
        metodo: "Yape",
        cod_operacion: "YAP-9928399",
        monto: 10.0,
        estado: "Validado"
      }
    ],
    estado_reserva: "Confirmada",
    emitido_en: new Date("2026-11-28T11:30:00Z")
  }
]);