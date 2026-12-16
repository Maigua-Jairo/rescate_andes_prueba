# Verificación del taller: Rescate Andes

## 1. Información general

| Elemento | Detalle |
|---|---|
| Proyecto | `rescate_andes` |
| Framework | Flutter [versión: completar con `flutter --version`] |
| Lenguaje | Dart 3 [versión: completar] |
| Backend y Realtime | Supabase (base de datos y Realtime), sin Auth |
| Mapa | `flutter_map` con OpenStreetMap |
| Clima | Open-Meteo (sin clave de acceso) |
| Sensor | `sensors_plus` |
| Ubicación | `geolocator` |
| Arquitectura | Clean Architecture (dominio, datos y presentación) |
| Dispositivos de prueba | Emulador Android (Android Studio) y teléfono físico [modelo, sistema operativo y versión] |
| Fecha de las pruebas | [completar] |
| Sesión de prueba | Una pareja andinista-rescatista |

## 2. Resultados de la verificación

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Gestión de roles y sesión | Entrar con un rol | Emulador Android (Android Studio). Presioné "Entrar como andinista" y "Entrar como rescatista" y verifiqué la pantalla de cada rol. | Cumple | evidencias/roles-entrar.png |
| Gestión de roles y sesión | Salir del rol | Emulador Android. Presioné "Salir" desde cada rol, verifiqué el regreso al inicio y que no se registraron filas nuevas en `posiciones`. | Cumple | evidencias/roles-salir.png |
| Detección de caídas | Lectura del sensor | Teléfono físico (sensor real): moví el teléfono y comprobé la lectura. Luego activé el simulador y comprobé el cambio a LECTURA SIMULADA. | Cumple | evidencias/lectura-sensor.png |
| Detección de caídas | Posible caída | Simulador: deslizante en 30 m/s² y botón "Simular caída". Con el deslizante en 9.8 no se inició la cuenta regresiva. | Cumple | evidencias/caida.png |
| Detección de caídas | Estoy bien | Simulador: "Simular caída" y luego "Estoy bien" durante la cuenta. Verifiqué que la tarjeta desapareció, el mensaje del sistema en el chat y la fila `estoy_bien` en `eventos`. | Cumple | evidencias/estoy-bien.png |
| Detección de caídas | Alerta confirmada | Simulador: dejé agotar la cuenta de 20 s. Verifiqué el aviso en el rescatista, el mensaje "ALERTA" y la fila `alerta_confirmada` con coordenadas. | Cumple | evidencias/alerta-confirmada.png |
| Posición en el mapa | Seguimiento | Dos dispositivos: teléfono físico como andinista y emulador como rescatista. Verifiqué filas cada 15 s y el marcador moviéndose sin recargar. | Cumple | evidencias/seguimiento-mapa.png |
| Posición en el mapa | Permiso denegado | Teléfono físico: negué el permiso y después marqué "No volver a preguntar". Verifiqué el mensaje y el botón "Abrir ajustes". | Cumple | evidencias/permiso-denegado.png |
| Clima | Consulta del clima | Rescatista con una posición registrada: abrí la pantalla y presioné "Actualizar". Verifiqué temperatura en °C y viento en m/s. | Cumple | evidencias/clima.png |
| Clima | Falla de la API | Rescatista con modo avión. Verifiqué el mensaje "No se pudo obtener el clima", el botón "Reintentar" y que la app no se cerró. | Cumple | evidencias/clima-error.png |
| Chat | Mensajes en tiempo real | Dos dispositivos con el chat abierto (andinista y rescatista). Envié mensajes desde cada lado y verifiqué que aparecían sin recargar. | Cumple | evidencias/chat-tiempo-real.png |
| Chat | Historial y mensajes del sistema | Cerré y volví a abrir la app y comprobé el orden de los mensajes. Inserté a mano una fila con `emisor` = `sistema` y verifiqué su estilo diferenciado. | Cumple | evidencias/chat-historial.png |

## 3. Umbrales de detección

| Parámetro | Valor inicial | Valor final | Observación |
|---|---|---|---|
| Umbral de caída libre | 3.0 m/s² | [completar] | Debajo de este valor se considera caída libre. |
| Duración mínima de caída libre | 150 ms | [completar] | Evita que un movimiento breve se interprete como caída. |
| Umbral de impacto | 25.0 m/s² | [completar] | Por encima de este valor se considera impacto. |
| Ventana de impacto | 500 ms | [completar] | Tiempo máximo entre el final de la caída libre y el impacto. |
| Tiempo de confirmación | 20 s | 20 s | Tiempo que tiene el andinista para responder. |

Los umbrales se obtuvieron de forma aproximada y se ajustaron con pruebas. No se validaron con caídas reales de un andinista: las pruebas se hicieron con el simulador y con movimientos controlados del teléfono.

## 4. Limitaciones conocidas

1. **Sin autenticación.** Supabase Auth no se usa, por lo que las políticas RLS solo limitan operaciones por tabla. Cualquiera con la clave pública puede leer las posiciones y los mensajes de todas las sesiones. Este riesgo es aceptable únicamente para la prueba académica y no debe usarse con personas reales sin una gestión de usuarios.
2. **Seguimiento en segundo plano.** El envío de posiciones con la app minimizada depende del sistema operativo y del permiso concedido. En Android, el permiso debe ser "Permitir siempre". [Completar el resultado obtenido en cada plataforma.]
3. **Conectividad.** Si se pierde la conexión con Starlink, las posiciones, los mensajes y las alertas no se almacenan localmente, por lo que se pierden. No se implementó una cola de sincronización, porque no estaba en los escenarios.
4. **Precisión de la posición.** Si el GPS no responde, la alerta se guarda sin coordenadas.
5. **Caídas reales.** Los umbrales no se validaron con caídas reales. Pueden producirse falsos positivos (por ejemplo, al dejar caer el teléfono) o falsos negativos (en caídas con impactos suaves).
6. **Sesión única.** Las pruebas se hicieron con una sola pareja. El sistema no ha sido probado con varias sesiones simultáneas.
7. **Teselas del mapa.** OpenStreetMap requiere conexión a Internet. No hay mapa sin conexión.
8. **Valores de referencia.** Las unidades son °C y m/s. Open-Meteo puede cambiar sus términos de uso; antes de un despliegue real deben revisarse.
9. **Sensores en el emulador.** El acelerómetro y la ubicación del emulador son virtuales. La validación de la detección de caídas con movimiento real requiere un teléfono físico.

## 5. Conclusión

Los doce escenarios de aceptación se cumplieron en las pruebas realizadas. Las limitaciones de la sección 4, en particular la ausencia de autenticación y la dependencia del sistema operativo para el seguimiento en segundo plano, deben tenerse en cuenta antes de cualquier uso fuera del entorno académico.
