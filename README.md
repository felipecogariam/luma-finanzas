# Luma Finanzas — App Multiplataforma (iOS, Android y Web)

**Luma Finanzas** es una aplicación de finanzas personales creada con **Flutter** para **iOS, Android y Web**, diseñada para ser extraordinariamente amigable y competir al nivel de las mejores apps financieras del mundo (Monarch, Copilot, YNAB, Fintonic y Wallet).

## Características principales

- **Escáner Inteligente de Capturas de Pantalla (IA Vision + Analizador Local)**
  - Sube una captura de pantalla de **Nequi, Bancolombia, Daviplata, Nu Colombia, RappiPay, PSE, Davivienda, BBVA** o toma foto de un recibo físico.
  - Detecta automáticamente si el movimiento es **Ingreso** o **Gasto**, el **monto**, la **moneda** (`COP`, `USD`, `EUR`, `MXN`), el **comercio**, la **categoría**, la **cuenta sugerida**, nivel de confianza y alertas de duplicados.
  - **Modo Dual**:
    - **Gemini Vision IA (`gemini-helium`)** usando la API oficial de Gemini Interactions cuando configuras tu `GEMINI_API_KEY` en **Ajustes** (o con `--dart-define=GEMINI_API_KEY=...`). Soporta incluso múltiples movimientos en una sola captura de historial bancario.
    - **Analizador Local Offline** de respaldo para pegar SMS/notificaciones bancarias y probar con 4 capturas interactivas realistas incluidas.
- **Panel Principal Ultra-Amigable**
  - Tarjeta de **Patrimonio Neto Total**, ingresos/gastos del mes y tasa de ahorro.
  - **Modo Privacidad** (1 toque para ocultar saldos como `$ ••••••`) y **Modo Oscuro / Claro**.
  - **Puntaje de Salud Financiera (0–100)** con diagnóstico accionable.
  - Carrusel de cuentas y billeteras (Bancolombia, Nequi, Nu Cajitas, Daviplata, Tarjeta de Crédito, Efectivo).
  - Alertas de presupuestos cerca del límite y próximos pagos recurrentes.
- **Historial Completo de Movimientos**
  - Búsqueda instantánea, filtros por tipo, cuenta o movimientos escaneados con IA, agrupación por fecha, deslizar para eliminar con **Deshacer**, y registro manual rápido con chips de montos y transferencias entre cuentas.
- **Presupuestos, Metas (Bolsillos) y Suscripciones**
  - Regla **50 / 30 / 20** visual y presupuesto diario seguro por categoría.
  - **Metas de ahorro / Bolsillos** con barra de progreso, cuota mensual sugerida y botón **+ Abonar** conectado a tus cuentas.
  - Gestor de **pagos recurrentes y suscripciones** con registro en 1 toque.
- **Análisis Interactivo y Luma Coach IA**
  - Gráfica de flujo de caja (Ingresos vs Gastos), gráfica de dona interactiva por categorías, top comercios y asistente financiero **Luma Coach**.
- **Multi-moneda, Exportación y Privacidad**
  - Moneda principal `COP` + conversión instantánea a `USD`, `EUR` y `MXN`.
  - Almacenamiento local inmediato sin registro obligatorio (`SharedPreferences`), exportación a **CSV (Excel/Sheets)** y copia de seguridad **JSON**, con capa `FinanceRepository` lista para conectar sincronización en la nube (Firebase).

## Cómo compilar e instalar en iOS y Android

### Requisitos
- Flutter SDK `>= 3.24` (probado en Flutter `3.50.0` / Dart `3.14.0`).
- Para **Android**: Android Studio / Android SDK.
- Para **iOS**: macOS con Xcode y cuenta de Apple Developer (gratuita para instalar en tu iPhone personal, de pago para App Store / TestFlight).

### 1. Instalar dependencias
```bash
flutter pub get
```

### 2. Compilar para Android (APK instalable o App Bundle para Google Play)
```bash
# APK listo para instalar directo en cualquier teléfono Android
flutter build apk --release

# App Bundle (.aab) listo para subir a Google Play Store
flutter build appbundle --release
```
Opcionalmente, inyecta tu clave de Gemini en compilación:
```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=TU_API_KEY
```

### 3. Compilar para iOS (iPhone / App Store / TestFlight)
En macOS:
```bash
cd ios && pod install && cd ..
flutter build ipa --release
```
Luego abre `ios/Runner.xcworkspace` en Xcode para firmar con tu equipo y subir a TestFlight / App Store o instalar directo en tu iPhone por cable.

### 4. Ejecutar en Web
```bash
flutter run -d chrome
```

### 5. Ejecutar pruebas y análisis estático
```bash
dart analyze
flutter test
```
