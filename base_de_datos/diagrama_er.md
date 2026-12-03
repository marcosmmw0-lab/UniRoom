# Diagrama entidad-relación · Base de datos UniRoom

> Se ve como diagrama en GitHub, en VS Code (extensión *Markdown Preview Mermaid*) o pegándolo en https://mermaid.live
> En MySQL Workbench también puedes generarlo solo: **Database › Reverse Engineer…** sobre la base `uniroom`.

```mermaid
erDiagram
    UNIVERSIDADES ||--o{ USUARIOS : "estudian en"
    USUARIOS ||--o{ PROPIEDADES : "publica (rentador)"
    CATEGORIAS ||--o{ PROPIEDADES : clasifica
    PROPIEDADES ||--o{ FOTOS_PROPIEDAD : tiene
    PROPIEDADES ||--o{ RECORRIDOS_VIRTUALES : "recorrido 360"
    PROPIEDADES ||--o{ PROPIEDAD_SERVICIO : incluye
    SERVICIOS ||--o{ PROPIEDAD_SERVICIO : ""
    PROPIEDADES ||--o{ RESENAS : recibe
    USUARIOS ||--o{ RESENAS : escribe
    USUARIOS ||--o{ FAVORITOS : guarda
    PROPIEDADES ||--o{ FAVORITOS : ""
    PROPIEDADES ||--o{ CONVERSACIONES : "se habla de"
    USUARIOS ||--o{ CONVERSACIONES : participa
    CONVERSACIONES ||--o{ MENSAJES : contiene
    USUARIOS ||--o{ MENSAJES : envia
    PROPIEDADES ||--o{ VISITAS : agenda
    PROPIEDADES ||--o{ RENTAS : "se renta en"
    RENTAS ||--|{ RENTA_PARTICIPANTES : "roomies"
    USUARIOS ||--o{ RENTA_PARTICIPANTES : ""
    RENTAS ||--o{ GASTOS_COMPARTIDOS : divide
    USUARIOS ||--o{ METODOS_PAGO : registra
    USUARIOS ||--o{ PAGOS : realiza
    RENTAS ||--o{ PAGOS : ""
    METODOS_PAGO ||--o{ PAGOS : "se paga con"

    UNIVERSIDADES {
        int id PK
        varchar nombre
        varchar siglas
        varchar campus
        decimal latitud
        decimal longitud
    }
    USUARIOS {
        int id PK
        varchar correo UK
        varchar contrasena_hash
        enum tipo "estudiante | rentador"
        int universidad_id FK
        bool verificado
    }
    PROPIEDADES {
        int id PK
        int rentador_id FK
        int categoria_id FK
        varchar titulo
        decimal latitud
        decimal longitud
        decimal precio_mensual
        bool acepta_compartida
        int max_roomies
        decimal calificacion
    }
    CONVERSACIONES {
        int id PK
        int propiedad_id FK
        int estudiante_id FK
        int rentador_id FK
    }
    MENSAJES {
        bigint id PK
        int conversacion_id FK
        int remitente_id FK
        varchar contenido
        bool leido
    }
    RENTAS {
        int id PK
        int propiedad_id FK
        decimal monto_mensual
        bool es_compartida
        enum estado
    }
    GASTOS_COMPARTIDOS {
        int id PK
        int renta_id FK
        decimal monto
        int pagado_por_id FK
        int para_usuario_id FK
    }
    PAGOS {
        int id PK
        int propiedad_id FK
        int usuario_id FK
        int metodo_pago_id FK
        decimal monto
        varchar referencia UK
        enum estado
    }
```

## Tablas y para qué sirven

| Tabla | Propuesta / pantalla de la app |
|---|---|
| `universidades` | **01 Búsqueda por distancia** (coordenadas del plantel) |
| `categorias` | Botones Departamentos · Habitaciones · Casas · Roomies |
| `usuarios` | Crear cuenta / Iniciar sesión / Perfil |
| `propiedades`, `fotos_propiedad`, `servicios`, `propiedad_servicio` | Explorar, Búsqueda, Detalle, Publicar |
| `recorridos_virtuales` | **04 Recorridos virtuales** |
| `resenas` | Estrellas de cada propiedad (triggers actualizan el promedio) |
| `favoritos` | Guardados (corazón) |
| `conversaciones`, `mensajes` | **03 Chat integrado** |
| `visitas` | Agendar visita |
| `rentas`, `renta_participantes`, `gastos_compartidos` | **05 Renta compartida** |
| `metodos_pago`, `pagos` | **02 Pagos digitales seguros** |

## Objetos extra (script 03)

- `fn_distancia_km()` · distancia Haversine (igual que en la app).
- Vistas: `v_propiedades_distancia`, `v_tarjetas_propiedad`, `v_conversaciones`, `v_balance_roomies`.
- Procedimientos: `sp_registrar_usuario`, `sp_iniciar_sesion`, `sp_buscar_propiedades`, `sp_alternar_favorito`, `sp_abrir_conversacion`, `sp_enviar_mensaje`, `sp_registrar_pago`.
- Triggers: `trg_resena_insert`, `trg_resena_delete`.
