# Plan de Desarrollo: App de Control de Ventas y Deudas

Aplicación móvil Flutter, offline-first, para vender pescado por peso o unidad y gestionar clientes, créditos, abonos, inventario y caja. El MVP debe permitir operar sin conexión y recuperarse ante cierres inesperados.

## Alcance del MVP

**Incluido:** inventario decimal, clientes, venta con uno o varios productos, pagos completos/parciales/fiados, abonos, deudores, resumen diario y respaldo local.

**Fuera del MVP:** usuarios, sincronización en nube, facturación fiscal, proveedores, analítica avanzada e impresión térmica obligatoria.

**Criterio principal:** toda operación crítica debe ser transaccional y ningún cálculo financiero puede usar `double`.

## Estado actual de implementación

| Área | Estado |
|---|---|
| Fundación, Isar y navegación | Implementada |
| Inventario y clientes | Implementada con lb, kg, g y unidades; cantidades decimales y edición directa de stock soportadas |
| Ventas, abonos y cancelación | Implementada con búsqueda/alta rápida de clientes, pagos, cantidades editables y pruebas básicas |
| Dashboard, gastos y Caja | Implementada |
| Estado de cuenta del cliente | Implementada |
| Respaldo JSON y restauración | Implementada; falta prueba física del ciclo completo |
| Recibos compartibles | Implementada en texto |
| USD, pagos mixtos y tasa histórica | Implementado con tasa manual e identificación histórica en ventas y pagos |
| Merma, ajustes de stock y lotes | Implementado como ajustes de entrada, merma y corrección |
| Filtros avanzados e historial por venta | Implementado por fecha, estado y detalle por venta |
| WhatsApp y alertas de deuda antigua | Implementado, con alerta en inicio para deudas antiguas |
| CSV | Implementado |
| Android, PDF/imagen, impresión y sincronización | Pendiente |

---

## 1. Decisiones técnicas

- **Frontend:** Flutter y Dart.
- **Estado:** Riverpod. Añadir code generation solo después de estabilizar los repositorios.
- **Persistencia:** Isar como base local.
- **Arquitectura:** `domain -> application -> data -> presentation`, con repositorios desacoplados de la UI.
- **Monedas:** CUP y USD.
- **Dinero:** almacenar y calcular importes en enteros de centavos. No usar `double` para dinero.
- **Cantidades:** representar lb, kg y g en centésimas de unidad como enteros. Ejemplo: 1.25 kg = 125 centésimas. Las unidades individuales siguen siendo enteras.
- **Tasa:** guardar fecha, origen y valor; una tasa histórica no debe cambiar al actualizar la tasa actual.
- **Respaldo:** JSON versionado con validación previa, copia de seguridad y restauración transaccional.
- **Paquetes iniciales:** `flutter_riverpod`, `isar`, `isar_flutter_libs`, `intl`, `uuid`, `share_plus`, `file_picker` y `url_launcher`.

### Estructura propuesta

```text
lib/
  app/
  core/
    errors/
    formatters/
  features/
    products/
      data/
      domain/
      presentation/
    customers/
    sales/
    payments/
    expenses/
    reports/
    settings/
  main.dart
```

---

## 2. Modelo de datos

Usar entidades propias de Isar y operaciones transaccionales. El saldo no debe existir como dato editable aislado: debe derivarse del libro de movimientos.

### `Product`
`id`, `name`, `sku?`, `measureUnit`, `costAmountMinor`, `salePriceMinor`, `active`, `createdAt`, `updatedAt`.

### `StockLot`
`id`, `productId`, `receivedAt`, `initialQuantityMinor`, `remainingQuantityMinor`, `costAmountMinor`, `currency`, `active`.

Permite trazabilidad de entradas, costo y merma sin mezclar el valor histórico con cambios posteriores de precio.

### `Customer`
`id`, `name`, `nickname?`, `phone?`, `address?`, `creditLimitMinor?`, `active`, `createdAt`, `updatedAt`.

### `Sale`
`id`, `number`, `createdAt`, `customerId?`, `status`, `currency`, `exchangeRateId?`, `subtotalMinor`, `discountMinor`, `totalMinor`, `paidMinor`, `paymentStatus`, `notes?`, `cancelledAt?`.

Estados: `active/cancelled` y `paid/partial/pending`. Una venta al contado puede tener `customerId = null`.

### `SaleItem`
`id`, `saleId`, `productId`, `productNameSnapshot`, `quantityMinor`, `unitPriceMinor`, `subtotalMinor`, `costAmountMinor`, `lotId?`.

Los nombres y precios se congelan en la venta para conservar el historial aunque el producto cambie.

### `Payment`
`id`, `createdAt`, `customerId`, `saleId?`, `amountMinor`, `currency`, `method`, `exchangeRateId?`, `note?`.

Un abono sin `saleId` entra al crédito general del cliente. Un abono dirigido a una venta no puede superar su saldo pendiente.

### `AccountMovement`
`id`, `customerId`, `saleId?`, `paymentId?`, `createdAt`, `kind`, `amountMinor`, `currency`, `balanceAfterMinor`, `description`.

Tipos: `saleCharge`, `payment`, `adjustment`, `saleCancellation`. Es la fuente de verdad del estado de cuenta.

### Entidades adicionales
- `Expense`: fecha, categoría, concepto, importe, moneda y tasa aplicada.
- `StockAdjustment`: lote, cantidad, tipo, motivo y fecha.
- `ExchangeRate`: moneda base, moneda cotizada, tasa, fecha efectiva, origen y fecha de creación.
- `AppSetting`: clave, valor y fecha de actualización.

### Invariantes financieras

1. Una venta y sus movimientos de stock deben crearse o fallar juntos.
2. El abono no puede superar la deuda elegible.
3. Cancelar una venta debe revertir stock y cargo dentro de la misma transacción.
4. El total, pagado y pendiente deben reconciliarse.
5. Ningún importe puede ser negativo y ninguna cantidad puede ser cero o exceder los límites definidos.
6. Toda operación financiera debe conservar moneda, importe y fecha.
7. No permitir dos confirmaciones rápidas que dupliquen la venta.

---

## 3. Plan de Desarrollo por Fases

### Fase 0: Fundación
- [x] Configurar Riverpod, Isar y estructura por funcionalidades.
- [x] Crear tema, navegación, modelos y utilidades de dinero/cantidad.
- [x] Configurar formato CUP/USD y zona horaria local.
- [x] Crear datos de prueba y versión inicial de esquema.

**Criterio de salida:** una operación financiera de prueba persiste y se lee sin usar `double`; la app inicia en debug y release.

### Fase 1: Inventario y clientes
- [x] CRUD de productos activos e inactivos, incluyendo edición directa del stock inicial.
- [x] Entradas de inventario y lotes con cantidades decimales para lb, kg y g.
- [x] Edición directa del stock inicial desde la ficha del producto.
- [x] Correcciones positivas y negativas de stock.
- [x] Ajustes de merma, rotura y corrección mediante `StockAdjustment`.
- [x] Alta y búsqueda de clientes.
- [x] Validación de nombre, teléfono y límite de crédito.

**Criterio de salida:** no se puede dejar stock negativo ni guardar un producto sin unidad y precios válidos.

### Fase 2: Ventas y cobros
- [x] Nueva venta con varios productos y edición directa decimal de la cantidad.
- [x] Creación rápida de cliente solo con nombre desde Venta.
- [x] Búsqueda rápida de cliente por nombre desde Venta.
- [x] Campos numéricos restringidos para evitar letras y negativos fuera de correcciones.
- [x] Cliente opcional y pago en efectivo/transferencia básico.
- [x] Pagos mixtos y soporte CUP/USD usando la tasa activa.
- [x] Asociar cada venta y pago con la tasa histórica utilizada.
- [x] Pago completo, parcial y fiado.
- [x] Validación previa de stock y crédito.
- [x] Descuento de lote dentro de la venta transaccional.
- [x] Ajustar lotes mediante entradas, merma y correcciones auditables.
- [x] Abono por cliente y abono específico por venta.
- [x] Cancelación controlada con reversión de stock y deuda.

**Criterio de salida:** vender, cobrar y cancelar pasa pruebas unitarias e integración local sin dejar estado parcial.

### Fase 3: Seguimiento diario
- [x] Lista de deudores por saldo, antigüedad y último abono.
- [x] Detalle de cliente con estado de cuenta y movimientos.
- [x] Historial de ventas con filtros por fecha y estado en Caja.
- [x] Dashboard: venta, cobro, fiado y por cobrar.
- [x] Gastos y utilidad básica.

**Criterio de salida:** el saldo mostrado coincide con los movimientos y los totales pueden reconstruirse desde registros persistidos.

### Fase 4: Respaldo y distribución
- [x] Exportar JSON versionado y compartir el archivo.
- [x] Importar con copia de seguridad y validación previa.
- [x] Mantener CSV como exportación informativa de ventas.
- [x] Registrar versión de formato de respaldo.
- [x] Registrar la versión de esquema al abrir la base.
- [ ] Implementar migraciones incrementales complejas entre versiones futuras.
- [ ] Preparar nombre, icono, permisos mínimos y build Android.
- [ ] Probar exportar/restaurar en un dispositivo real.

**Criterio de salida:** exportar, desinstalar, reinstalar e importar conserva datos sin duplicados ni referencias rotas.

---

## 4. Complementos posteriores al MVP

- [x] Recordatorio por WhatsApp/SMS con mensaje y monto calculados.
- [x] Recibo compartible en texto por WhatsApp u otros canales.
- [x] Alertas locales automáticas de deudas antiguas.
- [ ] Impresión térmica.
- [ ] Sincronización en nube, solo después de estabilizar el modelo offline.
- [ ] Historial de lotes como origen de margen y merma.
- [ ] Recibo PDF o imagen.

## 5. Flujo principal de nueva venta

1. Seleccionar cliente o dejar la venta al contado.
2. Buscar producto y cantidad.
3. Revisar precio, disponibilidad y total.
4. Elegir moneda y método de pago.
5. Registrar el monto pagado y validar que no exceda el total.
6. Confirmar dentro de una transacción local.
7. Mostrar recibo y actualizar stock y cuenta del cliente.

Si falta stock, supera el crédito o falla una validación, no se debe cerrar la venta ni alterar inventario.

## 6. Seguridad y recuperación

- No borrar ventas históricas: cancelar o revertir mediante movimientos.
- Mantener una versión de esquema y ejecutar migraciones incrementales.
- Serializar confirmaciones críticas para evitar operaciones concurrentes.
- Crear una copia manual antes de importar.
- Registrar errores sin datos personales innecesarios.
- Probar reinicio, cierre forzado y pérdida de energía durante una operación.

## 7. Estrategia de pruebas

- **Unitarias:** totales, estados, conversiones y aplicación de abonos.
- **Repositorios:** persistencia Isar, movimientos y migraciones.
- **Integración:** venta completa, parcial, fiada, abono, cancelación y restauración.
- **Widget:** nueva venta, deudores, historial y validaciones visibles.
- **Manual:** operar con 20 productos y 10 clientes en un dispositivo real.

Casos obligatorios:

- Venta exacta sin deuda.
- Venta parcial con abono posterior.
- Venta fiada sin pago inicial.
- Abono mayor que la deuda.
- Dos confirmaciones rápidas que no duplican la venta.
- Cancelación después de abonos parciales.
- Cambio de precio o nombre después de realizada una venta.
- Cambio de tasa entre dos ventas del mismo producto.

## Próximo incremento recomendado

Implementar en este orden:

1. `ExchangeRate` y configuración activa CUP/USD.
2. Pagos mixtos y conversión segura al valor histórico de la venta.
3. `StockAdjustment` y acciones visibles de merma/corrección.
4. Filtros de Caja por fecha y estado.
5. Abono dirigido desde el detalle de una venta.
6. CSV, migraciones Isar y prueba Android/restauración física.
7. Recordatorios WhatsApp/SMS, alertas y complementos gráficos.

## Validación actual conocida

- `flutter analyze`: sin errores.
- Pruebas Flutter: aprobadas.
- Suite de pruebas: aprobada.
- Respaldo/restauración: implementación presente; requiere prueba física de exportar, desinstalar, reinstalar e importar.
- Android: no validado todavía.
