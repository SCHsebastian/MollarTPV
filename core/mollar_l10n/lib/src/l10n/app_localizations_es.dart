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
  String get fieldNifCifNieHint => 'Ej: B12345678';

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
  String get clientsEmpty => 'Sin clientes.\nPulsa + para añadir.';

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
  String get invoiceTypeF1Full => 'F1 — Completa';

  @override
  String get invoiceTypeF2Full => 'F2 — Simplificada';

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
  String get catalogEmpty => 'Sin elementos aún.\nToca + para añadir.';

  @override
  String get catalogCategoriesEmpty =>
      'Sin categorías aún.\nToca + para añadir.';

  @override
  String get catalogProductsEmpty => 'Sin productos aún.\nToca + para añadir.';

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
}
