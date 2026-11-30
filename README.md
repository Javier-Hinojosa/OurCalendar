# Calendario online (Flutter + Firebase)

Calendario con vista mensual conectado a Firestore del proyecto **calendar-8adc2**.

Cada evento tiene:

- **Nombre del evento**
- **Lugar**
- **Vestimenta** (catálogo): Informal, Formal u Otro (con descripción libre)
- **Fecha y hora**

Los días con eventos muestran puntos de color según la vestimenta. Toca un día para
ver sus eventos; toca un evento para editarlo o el icono de papelera para eliminarlo.
Los cambios se sincronizan en tiempo real entre dispositivos.

### Recordatorios (sólo Android)

El día de cada evento, a las **8:00 am** (hora local del teléfono), llega una
notificación con el nombre, la hora, el lugar y la vestimenta.

- Al abrir la app por primera vez se piden los permisos de **notificaciones**
  (Android 13+) y de **alarmas exactas** (Android 12+). Sin el de alarmas exactas
  el aviso puede llegar con algunos minutos de retraso.
- Los avisos se programan en el propio teléfono y se resincronizan con cada cambio
  en Firestore, así que cubren también los eventos creados desde otro dispositivo
  (basta con haber abierto la app en ese teléfono). Sobreviven a reinicios.
- Si un evento se crea después de las 8:00 del mismo día, ese día ya no se avisa.

### Fechas pasadas

No se pueden guardar eventos en días anteriores a hoy: el selector de fecha los
deshabilita, el formulario y el servicio los rechazan, y las reglas de Firestore
también los bloquean.

## Puesta en marcha

1. Conecta la app a Firebase (genera `lib/firebase_options.dart` con las claves reales):

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --project=calendar-8adc2
   ```

2. En la consola de Firebase, crea la base de datos **Cloud Firestore** si aún no existe.

3. Publica las reglas de seguridad:

   ```bash
   firebase deploy --only firestore:rules
   ```

4. Ejecuta la app:

   ```bash
   flutter run            # Android / iOS
   flutter run -d chrome  # Web
   ```

## Estructura

```
lib/
  main.dart                     # Inicializa Firebase, idioma español y tema
  firebase_options.dart         # Generado por flutterfire configure
  models/evento.dart            # Modelo Evento + enum Vestimenta
  services/eventos_service.dart # CRUD y consulta por mes en Firestore
  services/notificaciones_service.dart # Avisos locales 8:00 am (Android)
  screens/calendario_screen.dart# Vista mensual (table_calendar) + lista del día
  widgets/evento_form.dart      # Formulario crear/editar
firestore.rules                 # Reglas de la colección "eventos"
```

## Modelo en Firestore

Colección `eventos`:

| Campo              | Tipo      | Notas                                 |
|--------------------|-----------|---------------------------------------|
| nombre             | string    |                                       |
| lugar              | string    |                                       |
| vestimenta         | string    | `informal` \| `formal` \| `otro`      |
| vestimentaDetalle  | string?   | Sólo cuando vestimenta = `otro`       |
| fecha              | timestamp | Fecha y hora del evento               |
| creadoEn           | timestamp | Servidor                              |

> Las reglas incluidas permiten leer/escribir sin autenticación (útil para desarrollo).
> Antes de producción añade Firebase Authentication y restringe las reglas.
