use ya_cancha_nosql

db.createCollection("complejos_catalogo", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["id_complejo_sql", "nombre_comercial", "distrito", "ubicacion", "canchas"],
      properties: {
        id_complejo_sql: { bsonType: "int", minimum: 1 },
        nombre_comercial: { bsonType: "string", minLength: 3, maxLength: 150 },
        distrito: { bsonType: "string", minLength: 2, maxLength: 100 },
        ubicacion: {
          bsonType: "object",
          required: ["type", "coordinates"],
          properties: {
            type: { enum: ["Point"] },
            coordinates: {
              bsonType: "array",
              minItems: 2,
              maxItems: 2,
              items: { bsonType: "double" }
            }
          }
        },
        canchas: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["id_cancha_sql", "nombre_numero", "tipo_superficie", "tarifa_hora_base"],
            properties: {
              id_cancha_sql: { bsonType: "int" },
              nombre_numero: { bsonType: "string" },
              tipo_superficie: { enum: ["Grass Sintético", "Losa Deportiva"] },
              tipo_formato: { enum: ["Fútbol 5", "Fútbol 6", "Fútbol 7"] },
              tarifa_hora_base: { bsonType: ["double", "decimal", "int"], minimum: 10 },
              estado_operativo: { enum: ["Disponible", "Mantenimiento", "Inactiva"] }
            }
          }
        },
        calificacion_promedio: { bsonType: ["double", "int"], minimum: 0, maximum: 5 }
      }
    }
  }
});

db.createCollection("torneos_fixtures", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["id_torneo_sql", "nombre_torneo", "complejo_resumen", "estado", "equipos_inscritos"],
      properties: {
        id_torneo_sql: { bsonType: "int", minimum: 1 },
        nombre_torneo: { bsonType: "string", minLength: 3, maxLength: 150 },
        estado: { enum: ["Abierto", "En_Curso", "Finalizado", "Cancelado"] },
        costo_inscripcion: { bsonType: ["double", "decimal", "int"], minimum: 0 },
        equipos_inscritos: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["nombre_equipo", "capitan_nombre", "puntos_acumulados"],
            properties: {
              nombre_equipo: { bsonType: "string" },
              capitan_nombre: { bsonType: "string" },
              puntos_acumulados: { bsonType: "int", minimum: 0 },
              plantilla: { bsonType: "array" }
            }
          }
        },
        partidos_fixture: { bsonType: "array" }
      }
    }
  }
});

db.createCollection("comprobantes_reservas", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["codigo_reserva", "id_reserva_sql", "cliente", "detalle_turno", "resumen_economico", "estado_reserva"],
      properties: {
        codigo_reserva: { bsonType: "string", pattern: "^YC-[0-9]{6}$" },
        id_reserva_sql: { bsonType: "int", minimum: 1 },
        estado_reserva: { enum: ["En_Proceso", "Confirmada", "Cancelada", "Finalizada"] },
        resumen_economico: {
          bsonType: "object",
          required: ["monto_total", "monto_adelantado", "saldo_pendiente"],
          properties: {
            monto_total: { bsonType: ["double", "decimal", "int"], minimum: 0 },
            monto_adelantado: { bsonType: ["double", "decimal", "int"], minimum: 0 },
            saldo_pendiente: { bsonType: ["double", "decimal", "int"], minimum: 0 }
          }
        }
      }
    }
  }
});