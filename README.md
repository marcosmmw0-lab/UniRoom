# UniRoom · App móvil de renta estudiantil

## 📲 Instalar la app en Android

1. Desde tu celular Android, descarga el APK más reciente:
   **[⬇️ Descargar UniRoom.apk](https://github.com/marcosmmw0-lab/UniRoom/releases/latest/download/UniRoom.apk)**
   (o entra a la sección **[Releases](https://github.com/marcosmmw0-lab/UniRoom/releases)** del repositorio).
2. Abre el archivo descargado. Si Android lo pide, activa **"Permitir de esta fuente"** para tu navegador y regresa.
3. Toca **Instalar**. Si Play Protect avisa que es una app desconocida, elige **"Instalar de todas formas"** (sale porque la app no viene de la Play Store).
4. Abre **UniRoom** y en *Iniciar sesión* toca **"Usar"** para entrar con la cuenta de prueba:

   | Correo | Contraseña |
   |---|---|
   | `ana.garcia@uanl.edu.mx` | `123456` |

   También puedes entrar con **"Saltar por ahora"** o crear una cuenta nueva.

> Requisito: Android 7.0 o superior. Cada vez que se sube un cambio a la rama `main`, GitHub Actions compila un APK nuevo y lo publica en Releases.

---

Proyecto completo: **app Flutter (Android)** + **base de datos MySQL**.
Mantiene el mismo diseño de la Tarea 7 (morado `#5B3FC4`, fondo lila, botones redondeados, ilustración de la ciudad) y desarrolla el flujo del *Diseño conceptual* de la presentación:

**Bienvenida → Crear cuenta / Iniciar sesión → Explorar → Búsqueda → Detalle de propiedad → Contactar (chat) → Pago → Resultado**, más **Guardados, Mensajes y Perfil**.

```
UniRoom/
├── LEEME.md                ← este archivo
├── app_flutter/            ← proyecto Flutter (nombre del paquete: universidad_ti)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── tema.dart                  colores y estilos (los de la Tarea 7)
│   │   ├── utilidades.dart            formato de precios, distancia, etc.
│   │   ├── datos/
│   │   │   ├── modelos.dart           clases = tablas de la BD
│   │   │   ├── datos_ejemplo.dart     mismos registros que la BD
│   │   │   └── estado_app.dart        ★ aquí se conectará la BD
│   │   ├── widgets/                   logo, botones, tarjetas, ilustraciones
│   │   └── pantallas/                 todas las pantallas
│   ├── test/widget_test.dart
│   ├── pubspec.yaml
│   └── preparar_proyecto.bat / .sh
└── base_de_datos/
    ├── 01_esquema_uniroom.sql                 tablas, llaves, índices
    ├── 02_datos_ejemplo.sql                   datos de prueba
    ├── 03_vistas_funciones_procedimientos.sql vistas, triggers y procedimientos
    ├── 04_consultas_app.sql                   las consultas de cada pantalla
    └── diagrama_er.md                         diagrama entidad-relación
```

---

## 1. Abrir y correr la app

Requisitos: **Flutter 3.16 o más nuevo** y Android Studio (o VS Code) con un emulador o tu celular con *Depuración USB*.

### Opción A — Proyecto nuevo (la más fácil)
1. Descomprime el .zip.
2. Entra a `app_flutter` y da **doble clic en `preparar_proyecto.bat`** (en Mac/Linux: `bash preparar_proyecto.sh`).
   Esto crea las carpetas `android/`, `ios/` y `web/` y descarga las dependencias.
3. Abre la carpeta `app_flutter` en Android Studio o VS Code y presiona **Run ▶** (o `flutter run`).

### Opción B — Usar tu proyecto actual `universidad_ti`
Copia y **reemplaza** en tu proyecto:
- la carpeta `lib/` completa,
- `test/widget_test.dart`,
- `pubspec.yaml` (agrega `flutter_localizations`, para tener el calendario en español).

Luego `flutter pub get` y `flutter run`.

### Cuenta de prueba
| Usuario | Correo | Contraseña |
|---|---|---|
| Ana (estudiante UANL, tiene chats, pagos y renta compartida) | `ana.garcia@uanl.edu.mx` | `123456` |
| Luis (rentador, ve sus publicaciones) | `luis.martinez@gmail.com` | `123456` |

En la pantalla de inicio de sesión hay un botón **"Usar"** que llena la cuenta de Ana.
También puedes entrar con **"Saltar por ahora"** (modo invitado) o crear una cuenta nueva.

---

## 2. Pantallas y propuestas de la presentación

| Pantalla | Qué hace | Propuesta |
|---|---|---|
| Bienvenida | Diseño original de la Tarea 7, ahora con navegación | — |
| Crear cuenta / Iniciar sesión | Estudiante o rentador, universidad, validaciones | Seguridad |
| Explorar (inicio) | Encabezado morado, buscador, categorías, *Recomendados para ti*, *Publicaciones nuevas* | — |
| Búsqueda | Filtros por **distancia a tu universidad**, precio, amueblado, compartida; ordenar | **01** |
| Detalle de propiedad | Galería, distancia a universidades, servicios, rentador verificado, agendar visita | **01** |
| Recorrido virtual | Recorre sala, recámara, cocina, baño… antes de visitar | **04** |
| Chat | Igual al diseño: propiedad arriba, burbujas, respuestas rápidas | **03** |
| Mensajes | Lista de chats con no leídos | **03** |
| Pago seguro → Pago realizado | Tarjeta, SPEI u OXXO; dinero protegido; comprobante | **02** |
| Renta compartida | Calculadora por roomie + gastos compartidos y "quién le debe a quién" | **05** |
| Guardados | Favoritos con el corazón | — |
| Publicar propiedad (botón +) | Formulario completo para rentadores | — |
| Perfil | Datos, historial de pagos, métodos de pago, mis publicaciones, cerrar sesión | — |

> Las fotos de las propiedades son ilustraciones dibujadas con código (mismo estilo que la ciudad de la bienvenida), así la app funciona sin internet. Al conectar la BD se pueden cambiar por fotos reales (`fotos_propiedad.url`).

---

## 3. Base de datos (MySQL)

1. Instala **MySQL 8** (o XAMPP/MariaDB) y abre **MySQL Workbench**.
2. Ejecuta en orden: `01_esquema_uniroom.sql` → `02_datos_ejemplo.sql` → `03_vistas_funciones_procedimientos.sql`.
3. Opcional: `04_consultas_app.sql` tiene una consulta de prueba por cada pantalla (por ejemplo `CALL sp_buscar_propiedades(1, NULL, NULL, 5, NULL, FALSE, FALSE, 'distancia');`).

**18 tablas**, 4 vistas, 1 función, 7 procedimientos y 2 triggers. El diagrama está en `diagrama_er.md`.

### ¿Cómo la conectamos después?
La app ya está preparada: todas las pantallas leen y escriben **solo** a través de `lib/datos/estado_app.dart`, y cada método tiene anotada la consulta (Q01…Q15) que le corresponde en `04_consultas_app.sql`.
Una app Android no se conecta directo a MySQL de forma segura, así que el siguiente paso es una pequeña **API** (por ejemplo PHP o Node.js) que ejecute esas consultas; luego en `estado_app.dart` se cambian las listas de ejemplo por llamadas a la API. Las pantallas no se tienen que tocar.
