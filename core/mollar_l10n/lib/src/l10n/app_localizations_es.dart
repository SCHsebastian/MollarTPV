// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get applicationTitle => 'Mollar TPV';

  @override
  String get navPos => 'TPV';

  @override
  String get navCatalog => 'Catálogo';

  @override
  String get navHistory => 'Historial';

  @override
  String get navClients => 'Clientes';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get retry => 'Reintentar';

  @override
  String get create => 'Crear';

  @override
  String get edit => 'Editar';

  @override
  String get actionCannotBeUndone => 'Esta acción no se puede deshacer.';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get validationRequired => 'Campo obligatorio';

  @override
  String get validationShortRequired => 'Obligatorio';

  @override
  String get fieldNifCifNie => 'NIF / CIF / NIE *';

  @override
  String get fieldNifCifNieHint => 'Ej: B00000018';

  @override
  String get fieldRazonSocial => 'Razón social *';

  @override
  String get fieldNombreComercial => 'Nombre comercial';

  @override
  String get fieldStreet => 'Calle y número *';

  @override
  String get fieldPostalCode => 'Código postal *';

  @override
  String get fieldCity => 'Ciudad *';

  @override
  String get fieldProvince => 'Provincia *';

  @override
  String get fieldCalle => 'Calle';

  @override
  String get fieldCp => 'C.P.';

  @override
  String get fieldNombre => 'Nombre *';

  @override
  String get sectionFiscalId => 'Identificación fiscal';

  @override
  String get sectionAddress => 'Dirección';

  @override
  String get sectionBilling => 'Facturación';

  @override
  String get fieldInvoiceSeries => 'Serie de factura *';

  @override
  String get fieldInstallationNumber => 'Número de instalación *';

  @override
  String get fieldInstallationNumberHint => 'Ej: 001';

  @override
  String seriesLabel(String letter) {
    return 'Serie $letter';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSaved => 'Configuración guardada';

  @override
  String get settingsBusinessData => 'Datos de empresa';

  @override
  String get settingsBusinessDataSubtitle => 'NIF/CIF y dirección fiscal';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsTheme => 'Apariencia';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get clientsTitle => 'Clientes';

  @override
  String get clientsSearchHint => 'Buscar clientes...';

  @override
  String get clientsEmpty => 'Sin clientes.\\nPulsa + para añadir.';

  @override
  String get clientsEmptyShort => 'Sin clientes.';

  @override
  String get clientNew => 'Nuevo cliente';

  @override
  String get clientEdit => 'Editar cliente';

  @override
  String clientDeleteConfirm(String name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String get clientTooltipEdit => 'Editar';

  @override
  String get clientTooltipDelete => 'Eliminar';

  @override
  String get clientValidationNifRequired => 'NIF/CIF/NIE es requerido';

  @override
  String get clientValidationNameRequired => 'Nombre es requerido';

  @override
  String get clientSelectTitle => 'Seleccionar cliente';

  @override
  String get invoicesTitle => 'Facturas';

  @override
  String get invoiceDetailsTitle => 'Detalles de factura';

  @override
  String get invoicesEmpty => 'No hay facturas aún';

  @override
  String get invoiceCreate => 'Crear factura';

  @override
  String get invoiceSelectPrompt => 'Selecciona una factura';

  @override
  String get invoiceTypeF1 => 'F1';

  @override
  String get invoiceTypeF2 => 'F2';

  @override
  String get invoiceTypeF3 => 'F3';

  @override
  String get invoiceTypeF1Full => 'F1 — Completa';

  @override
  String get invoiceTypeF2Full => 'F2 — Simplificada';

  @override
  String get invoiceTypeF3Full => 'F3 — Sustitutiva';

  @override
  String invoiceDate(String date) {
    return 'Fecha: $date';
  }

  @override
  String get invoiceLineItems => 'Líneas de detalle';

  @override
  String get invoiceTaxBreakdown => 'Desglose de impuestos';

  @override
  String get invoiceTaxHeaderIva => 'IVA';

  @override
  String get invoiceTaxHeaderBase => 'Base';

  @override
  String get invoiceTaxHeaderTax => 'Impuesto';

  @override
  String get invoiceTaxHeaderRate => 'Tipo';

  @override
  String get invoiceBase => 'Base:';

  @override
  String get invoiceTax => 'Impuesto:';

  @override
  String get invoiceTotal => 'Total:';

  @override
  String get invoiceExportPdf => 'Exportar a PDF';

  @override
  String get invoiceVoid => 'Anular factura';

  @override
  String get invoiceVoidConfirmTitle => '¿Anular factura?';

  @override
  String get invoiceVoidConfirmBody =>
      'Esta acción no se puede deshacer. La factura se marcará como anulada.';

  @override
  String get invoiceVoidAction => 'Anular';

  @override
  String get categories => 'Categorías';

  @override
  String get categoryAll => 'Todos';

  @override
  String get categoryNone => 'Sin categoría';

  @override
  String get posNoProducts => 'No hay productos en esta categoría.';

  @override
  String get posInvoiceSuccess => '¡Factura emitida con éxito!';

  @override
  String get posNewOrder => 'Nuevo pedido';

  @override
  String get posDeleteOrder => 'Eliminar pedido';

  @override
  String get posClearOrder => 'Limpiar pedido';

  @override
  String get posEmptyCart => 'Toca un producto para empezar';

  @override
  String get posSubtotal => 'Subtotal';

  @override
  String get posTotal => 'TOTAL';

  @override
  String get posCheckoutF1 => 'Factura completa (F1)';

  @override
  String get posProcessing => 'Procesando...';

  @override
  String posPayAmount(String amount) {
    return 'Cobrar €$amount';
  }

  @override
  String posOrderLabel(String orderId) {
    return 'Pedido #$orderId';
  }

  @override
  String posOrderLabelWithCount(String orderId, String count) {
    return 'Pedido #$orderId ($count)';
  }

  @override
  String get posOrderEmpty => '(vacío)';

  @override
  String get posBackToCategories => 'Volver a categorías';

  @override
  String get ivaGeneral21 => 'IVA 21%';

  @override
  String get ivaReducido10 => 'IVA 10%';

  @override
  String get ivaSuperreducido4 => 'IVA 4%';

  @override
  String get ivaExento => 'Exento';

  @override
  String get catalogTitle => 'Catálogo';

  @override
  String get catalogTabCategories => 'Categorías';

  @override
  String get catalogTabProducts => 'Productos';

  @override
  String get catalogEmpty => 'Sin elementos aún.\\nToca + para añadir.';

  @override
  String get catalogCategoriesEmpty =>
      'Sin categorías aún.\\nToca + para añadir.';

  @override
  String get catalogProductsEmpty => 'Sin productos aún.\\nToca + para añadir.';

  @override
  String get catalogAddCategory => 'Añadir categoría';

  @override
  String get catalogNewCategory => 'Nueva categoría';

  @override
  String get catalogEditCategory => 'Editar categoría';

  @override
  String catalogDeleteCategoryConfirm(String name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String get catalogDeleteCategoryQuestion =>
      '¿Qué hacer con los productos de esta categoría?';

  @override
  String get catalogRemoveCategoryOnly => 'Eliminar solo categoría';

  @override
  String get catalogRemoveCategoryAndProducts =>
      'Eliminar categoría y productos';

  @override
  String get catalogFieldCategoryName => 'Nombre de categoría';

  @override
  String get catalogValidationNameRequired => 'El nombre es obligatorio';

  @override
  String get catalogColor => 'Color';

  @override
  String get catalogPreview => 'Vista previa:';

  @override
  String get catalogAddProduct => 'Añadir producto';

  @override
  String get catalogNewProduct => 'Nuevo producto';

  @override
  String get catalogEditProduct => 'Editar producto';

  @override
  String catalogDeleteProductConfirm(String name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String get catalogFieldProductName => 'Nombre del producto *';

  @override
  String get catalogFieldTicketName => 'Nombre en ticket (opcional)';

  @override
  String get catalogFieldTicketNameHint => 'Por defecto el nombre del producto';

  @override
  String catalogFieldTicketNameHintWithName(String name) {
    return 'Por defecto \"$name\"';
  }

  @override
  String get catalogFieldPvp => 'PVP (precio con IVA) *';

  @override
  String get catalogFieldIvaType => 'Tipo de IVA *';

  @override
  String get catalogFieldCategory => 'Categoría (opcional)';

  @override
  String get catalogFieldBarcode => 'Código de barras (opcional)';

  @override
  String get catalogFilterByCategory => 'Filtrar por categoría';

  @override
  String get catalogAllCategories => 'Todas las categorías';

  @override
  String get catalogNoCategory => 'Sin categoría';

  @override
  String get catalogIvaGeneral => '21% IVA (General)';

  @override
  String get catalogIvaReducido => '10% IVA (Reducido)';

  @override
  String get catalogIvaSuperreducido => '4% IVA (Superreducido)';

  @override
  String get catalogIvaExento => 'Exento (0%)';

  @override
  String get catalogTakePhoto => 'Tomar foto';

  @override
  String get catalogChooseGallery => 'Elegir de galería';

  @override
  String get catalogRemoveImage => 'Eliminar imagen';

  @override
  String catalogTicketLabel(String name) {
    return 'Ticket: $name';
  }

  @override
  String get catalogValidationPriceRequired => 'Precio obligatorio';

  @override
  String get catalogValidationPricePositive => 'Debe ser mayor que 0';

  @override
  String get invoiceVerifactuLabel => 'VERI*FACTU';

  @override
  String invoiceHashFingerprint(String hash) {
    return 'Hash: $hash';
  }

  @override
  String get invoiceVerificationQr => 'Código QR de verificación';

  @override
  String get invoiceTypeR1Full => 'Rectificativa (R1)';

  @override
  String get invoiceTypeR5Full => 'Rectificativa (R5)';

  @override
  String get invoiceVoided => 'Esta factura ha sido anulada';

  @override
  String get invoiceCorrected =>
      'Esta factura ha sido corregida por una rectificativa';

  @override
  String get invoicePayment => 'Pago';

  @override
  String get paymentCash => 'Efectivo';

  @override
  String get paymentCard => 'Tarjeta';

  @override
  String get invoicePrint => 'Imprimir';

  @override
  String get invoiceRectify => 'Rectificar';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentChange => 'Cambio';

  @override
  String paymentConfirmChange(String change) {
    return 'Confirmar — Cambio: $change€';
  }

  @override
  String get paymentEnterAmount => 'Introduce importe';

  @override
  String get paymentCardPayment => 'Pago con tarjeta';

  @override
  String get paymentConfirmCard => 'Confirmar pago con tarjeta';

  @override
  String get paymentRemaining => 'Restante';

  @override
  String get paymentSplit => 'Dividir';

  @override
  String get paymentConfirmSplit => 'Confirmar pago dividido';

  @override
  String get paymentEnterAmountAbove => 'Introduce importe arriba';

  @override
  String paymentAddMethod(String method, String amount) {
    return 'Añadir $method $amount€';
  }

  @override
  String get paymentExact => 'Exacto';

  @override
  String get paymentRest => 'Resto';

  @override
  String get paymentCashTendered => 'Efectivo entregado';

  @override
  String get paymentCashAmount => 'Importe en efectivo';

  @override
  String get paymentCardAmount => 'Importe con tarjeta';

  @override
  String get paymentCardInstruction => 'Presenta la tarjeta al datáfono';

  @override
  String get rectificativaTitle => 'Rectificativa';

  @override
  String get rectificativaCorrectingInvoice => 'Corrigiendo factura';

  @override
  String get rectificativaChooseMethod => 'Elige método de corrección';

  @override
  String get rectificativaChooseMethodDesc =>
      'Selecciona cómo la rectificativa corregirá la factura original.';

  @override
  String get rectificativaSustitution => 'Por Sustitución';

  @override
  String get rectificativaSustitutionDesc =>
      'Reemplaza la factura completa con líneas corregidas. Úsalo cuando necesites actualizar cantidades o precios.';

  @override
  String get rectificativaDiferencias => 'Por Diferencias';

  @override
  String get rectificativaDiferenciasDesc =>
      'Registra solo el importe de ajuste (positivo o negativo). Úsalo para una corrección de precio o recargo.';

  @override
  String get rectificativaSelect => 'Seleccionar';

  @override
  String get rectificativaNewTotal => 'Nuevo total';

  @override
  String get rectificativaContinue => 'Continuar a confirmación';

  @override
  String get rectificativaQty => 'Cant.';

  @override
  String get rectificativaUnitPrice => 'Precio ud. (€)';

  @override
  String get rectificativaIva => 'IVA';

  @override
  String rectificativaLineTotal(String total) {
    return 'Total línea: $total €';
  }

  @override
  String get rectificativaEnterAdjustment => 'Introduce ajuste';

  @override
  String get rectificativaAdjustmentDesc =>
      'Introduce un importe negativo para reembolso, positivo para recargo.';

  @override
  String get rectificativaDescription => 'Descripción (opcional)';

  @override
  String get rectificativaDescriptionHint => 'Ej: Corrección de precio';

  @override
  String get rectificativaAmount => 'Importe (€)';

  @override
  String get rectificativaAmountHint => 'Ej: -5,00 o 3,50';

  @override
  String get rectificativaRefund => 'Reembolso';

  @override
  String get rectificativaSurcharge => 'Recargo';

  @override
  String get rectificativaIvaType => 'Tipo de IVA';

  @override
  String get rectificativaConfirmTitle => 'Confirmar rectificativa';

  @override
  String get rectificativaConfirmDesc => 'Revisa los detalles antes de emitir.';

  @override
  String get rectificativaOriginalInvoice => 'Factura original';

  @override
  String get rectificativaType => 'Tipo';

  @override
  String get rectificativaMethod => 'Método';

  @override
  String get rectificativaSeriesPrefix => 'Prefijo de serie';

  @override
  String get rectificativaLineItems => 'Líneas de detalle';

  @override
  String get rectificativaIssue => 'Emitir Rectificativa';

  @override
  String get invoiceTypeR1Label => 'R1 — Rectificativa';

  @override
  String get invoiceTypeR5Label => 'R5 — Rectificativa simplificada';

  @override
  String get hashChainWarningTitle => 'Alerta de cadena hash';

  @override
  String hashChainWarningBody(String count) {
    return 'Problema de integridad en la cadena de facturas detectado en $count series. Contacta con soporte.';
  }

  @override
  String get ok => 'OK';

  @override
  String get catalogCategoryPreview => 'Categoría';

  @override
  String get posF1ClientRequired =>
      'El total supera 3.000 €. Se requiere un cliente para factura F1.';

  @override
  String get validationInvalidNif => 'NIF/CIF/NIE no válido';

  @override
  String get validationInvalidInvoiceSeries => 'Serie de factura no válida';

  @override
  String get validationInvalidPostalCode => 'Código postal no válido';

  @override
  String get validationPostalCodeProvinceMismatch =>
      'El CP no coincide con la provincia';

  @override
  String validationMaxLength(String max) {
    return 'Máximo $max caracteres';
  }

  @override
  String validationMaxDecimals(String max) {
    return 'Máximo $max decimales';
  }

  @override
  String get validationPositiveAmount => 'Debe ser mayor que 0';

  @override
  String get posComplementsBasePrice => 'Precio base';

  @override
  String get posComplementsExtrasTotal => 'Total extras';

  @override
  String get posComplementsNoExtras => 'Sin extras';

  @override
  String get posComplementsAdd => 'Añadir';

  @override
  String get posAdHocTitle => 'Producto libre';

  @override
  String get posAdHocName => 'Nombre';

  @override
  String get posAdHocPrice => 'Precio (PVP)';

  @override
  String get posAdHocIvaType => 'Tipo de IVA';

  @override
  String get catalogComplementsTitle => 'Complementos';

  @override
  String get catalogComplementsEmpty => 'Sin complementos';

  @override
  String get catalogComplementAdd => 'Añadir complemento';

  @override
  String get catalogComplementNew => 'Nuevo complemento';

  @override
  String get catalogComplementEdit => 'Editar complemento';

  @override
  String get catalogComplementName => 'Nombre';

  @override
  String get catalogComplementTicketName => 'Nombre en ticket';

  @override
  String get catalogComplementPrice => 'Precio';

  @override
  String catalogComplementDeleteConfirm(String name) {
    return 'Eliminar complemento $name?';
  }

  @override
  String get errorGeneric => 'Error inesperado';

  @override
  String get errorClientNameEmpty => 'El nombre es obligatorio';

  @override
  String get errorEmailEmpty => 'El correo es obligatorio';

  @override
  String get errorEmailInvalidFormat => 'Formato de correo no válido';

  @override
  String get errorPhoneEmpty => 'El teléfono es obligatorio';

  @override
  String get errorPhoneInvalidFormat => 'Teléfono español no válido';

  @override
  String get errorTaxIdEmpty => 'El NIF/CIF/NIE es obligatorio';

  @override
  String get errorTaxIdInvalidNif => 'NIF no válido';

  @override
  String get errorTaxIdInvalidNie => 'NIE no válido';

  @override
  String get errorTaxIdInvalidCif => 'CIF no válido';

  @override
  String get posNoProductsGlobal =>
      'No hay productos aún. Ve al Catálogo para crear tu primero.';

  @override
  String get posGoToCatalog => 'Ir al catálogo';

  @override
  String get posConfirmClearOrder => '¿Limpiar todos los productos del pedido?';

  @override
  String get posConfirmDeleteOrder =>
      '¿Eliminar este pedido y todos sus productos?';

  @override
  String get confirm => 'Confirmar';

  @override
  String get catalogCategoryCreated => 'Categoría creada';

  @override
  String get catalogCategoryUpdated => 'Categoría actualizada';

  @override
  String get catalogCategoryDeleted => 'Categoría eliminada';

  @override
  String get catalogProductCreated => 'Producto creado';

  @override
  String get catalogProductUpdated => 'Producto actualizado';

  @override
  String get catalogProductDeleted => 'Producto eliminado';

  @override
  String get clientCreated => 'Cliente creado';

  @override
  String get clientUpdated => 'Cliente actualizado';

  @override
  String get clientDeleted => 'Cliente eliminado';

  @override
  String get hintRazonSocial => 'Ej: Peluquería Laura S.L.';

  @override
  String get hintNombreComercial => 'Ej: Peluquería Laura';

  @override
  String get hintStreet => 'Ej: Calle Mayor 5';

  @override
  String get hintPostalCode => 'Ej: 28001';

  @override
  String get hintCity => 'Ej: Madrid';

  @override
  String get hintClientName => 'Ej: Juan García López';

  @override
  String get hintClientNif => 'Ej: 12345678Z';

  @override
  String get hintClientEmail => 'Ej: correo@ejemplo.com';

  @override
  String get hintClientPhone => 'Ej: 612345678';

  @override
  String get hintCategoryName => 'Ej: Cortes de pelo';

  @override
  String get hintProductName => 'Ej: Corte caballero';

  @override
  String get hintPvp => 'Ej: 15,00';

  @override
  String get hintBarcode => 'Ej: 8423456789012';

  @override
  String get hintComplementName => 'Ej: Tinte';

  @override
  String get hintComplementTicketName => 'Ej: TINTE';

  @override
  String get hintComplementPrice => 'Ej: 5,00';

  @override
  String get hintAdHocName => 'Ej: Servicio especial';

  @override
  String get hintAdHocPrice => 'Ej: 10,00';

  @override
  String get syncAeatTitle => 'Sincronización AEAT';

  @override
  String get syncPending => 'Pendiente';

  @override
  String get syncFailed => 'Fallido';

  @override
  String get syncAllSynced => 'Todas las facturas sincronizadas con AEAT';

  @override
  String syncSubmissionsPending(String count) {
    return '$count envíos pendientes';
  }

  @override
  String syncInvoiceLabel(String id) {
    return 'Factura: $id';
  }

  @override
  String syncRejected(String error) {
    return 'Rechazado: $error';
  }

  @override
  String syncFailedAttempts(String count) {
    return 'Fallido tras $count intentos';
  }

  @override
  String get syncError => 'Error';

  @override
  String get devicesTitle => 'Dispositivos';

  @override
  String get devicesPairingCode => 'Código de emparejamiento';

  @override
  String get devicesGenerateCode => 'Generar nuevo código';

  @override
  String get devicesLastSeenNow => 'ahora';

  @override
  String devicesLastSeenMinutes(String count) {
    return 'hace ${count}m';
  }

  @override
  String devicesLastSeenHours(String count) {
    return 'hace ${count}h';
  }

  @override
  String devicesLastSeenDays(String count) {
    return 'hace ${count}d';
  }

  @override
  String devicesSeenLabel(String time) {
    return 'Visto: $time';
  }

  @override
  String get devicesRoleManager => 'Manager';

  @override
  String get devicesRoleTerminal => 'Terminal';

  @override
  String get devicesRevoke => 'Revocar';

  @override
  String get pairingTitle => 'Unirse a la red';

  @override
  String get pairingSearchingHub => 'Buscando el punto de venta principal...';

  @override
  String pairingHubFound(String host) {
    return 'Encontrado: $host';
  }

  @override
  String get pairingHubNotFound => 'No se encontró ningún TPV activo en la red';

  @override
  String get pairingCodeHint => 'Código (6 dígitos)';

  @override
  String get pairingConnect => 'Conectar';

  @override
  String get pairingRetry => 'Reintentar';

  @override
  String get pairingInvalidCode => 'Código incorrecto o expirado';

  @override
  String get enrollmentTitle => '¿Cómo es este dispositivo?';

  @override
  String get enrollmentHubTitle => 'Este es el TPV principal';

  @override
  String get enrollmentHubSubtitle =>
      'Gestiona el catálogo y la sincronización';

  @override
  String get enrollmentTerminalTitle => 'Conectar a un TPV existente';

  @override
  String get enrollmentTerminalSubtitle => 'Usa los datos del TPV principal';

  @override
  String get initialSyncTitle => 'Sincronizando...';

  @override
  String get initialSyncMessage => 'Descargando datos del TPV principal...';

  @override
  String get initialSyncTimeout => 'No se pudo conectar al TPV principal';

  @override
  String get initialSyncRetry => 'Reintentar';
}
