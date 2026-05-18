import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @applicationTitle.
  ///
  /// In es, this message translates to:
  /// **'Mollar TPV'**
  String get applicationTitle;

  /// No description provided for @navPos.
  ///
  /// In es, this message translates to:
  /// **'TPV'**
  String get navPos;

  /// No description provided for @navCatalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get navCatalog;

  /// No description provided for @navHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get navHistory;

  /// No description provided for @navClients.
  ///
  /// In es, this message translates to:
  /// **'Clientes'**
  String get navClients;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @create.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get create;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @actionCannotBeUndone.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer.'**
  String get actionCannotBeUndone;

  /// No description provided for @errorWithMessage.
  ///
  /// In es, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @validationRequired.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get validationRequired;

  /// No description provided for @validationShortRequired.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get validationShortRequired;

  /// No description provided for @fieldNifCifNie.
  ///
  /// In es, this message translates to:
  /// **'NIF / CIF / NIE *'**
  String get fieldNifCifNie;

  /// No description provided for @fieldNifCifNieHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: B00000018'**
  String get fieldNifCifNieHint;

  /// No description provided for @fieldRazonSocial.
  ///
  /// In es, this message translates to:
  /// **'Razón social *'**
  String get fieldRazonSocial;

  /// No description provided for @fieldNombreComercial.
  ///
  /// In es, this message translates to:
  /// **'Nombre comercial'**
  String get fieldNombreComercial;

  /// No description provided for @fieldStreet.
  ///
  /// In es, this message translates to:
  /// **'Calle y número *'**
  String get fieldStreet;

  /// No description provided for @fieldPostalCode.
  ///
  /// In es, this message translates to:
  /// **'Código postal *'**
  String get fieldPostalCode;

  /// No description provided for @fieldCity.
  ///
  /// In es, this message translates to:
  /// **'Ciudad *'**
  String get fieldCity;

  /// No description provided for @fieldProvince.
  ///
  /// In es, this message translates to:
  /// **'Provincia *'**
  String get fieldProvince;

  /// No description provided for @fieldCalle.
  ///
  /// In es, this message translates to:
  /// **'Calle'**
  String get fieldCalle;

  /// No description provided for @fieldCp.
  ///
  /// In es, this message translates to:
  /// **'C.P.'**
  String get fieldCp;

  /// No description provided for @fieldNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre *'**
  String get fieldNombre;

  /// No description provided for @sectionFiscalId.
  ///
  /// In es, this message translates to:
  /// **'Identificación fiscal'**
  String get sectionFiscalId;

  /// No description provided for @sectionAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get sectionAddress;

  /// No description provided for @sectionBilling.
  ///
  /// In es, this message translates to:
  /// **'Facturación'**
  String get sectionBilling;

  /// No description provided for @fieldInvoiceSeries.
  ///
  /// In es, this message translates to:
  /// **'Serie de factura *'**
  String get fieldInvoiceSeries;

  /// No description provided for @fieldInstallationNumber.
  ///
  /// In es, this message translates to:
  /// **'Número de instalación *'**
  String get fieldInstallationNumber;

  /// No description provided for @fieldInstallationNumberHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: 001'**
  String get fieldInstallationNumberHint;

  /// No description provided for @seriesLabel.
  ///
  /// In es, this message translates to:
  /// **'Serie {letter}'**
  String seriesLabel(String letter);

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsSaved.
  ///
  /// In es, this message translates to:
  /// **'Configuración guardada'**
  String get settingsSaved;

  /// No description provided for @settingsBusinessData.
  ///
  /// In es, this message translates to:
  /// **'Datos de empresa'**
  String get settingsBusinessData;

  /// No description provided for @settingsBusinessDataSubtitle.
  ///
  /// In es, this message translates to:
  /// **'NIF/CIF y dirección fiscal'**
  String get settingsBusinessDataSubtitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get settingsThemeSystem;

  /// No description provided for @clientsTitle.
  ///
  /// In es, this message translates to:
  /// **'Clientes'**
  String get clientsTitle;

  /// No description provided for @clientsSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar clientes...'**
  String get clientsSearchHint;

  /// No description provided for @clientsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin clientes.\\nPulsa + para añadir.'**
  String get clientsEmpty;

  /// No description provided for @clientsEmptyShort.
  ///
  /// In es, this message translates to:
  /// **'Sin clientes.'**
  String get clientsEmptyShort;

  /// No description provided for @clientNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo cliente'**
  String get clientNew;

  /// No description provided for @clientEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar cliente'**
  String get clientEdit;

  /// No description provided for @clientDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"?'**
  String clientDeleteConfirm(String name);

  /// No description provided for @clientTooltipEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get clientTooltipEdit;

  /// No description provided for @clientTooltipDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get clientTooltipDelete;

  /// No description provided for @clientValidationNifRequired.
  ///
  /// In es, this message translates to:
  /// **'NIF/CIF/NIE es requerido'**
  String get clientValidationNifRequired;

  /// No description provided for @clientValidationNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Nombre es requerido'**
  String get clientValidationNameRequired;

  /// No description provided for @clientSelectTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar cliente'**
  String get clientSelectTitle;

  /// No description provided for @invoicesTitle.
  ///
  /// In es, this message translates to:
  /// **'Facturas'**
  String get invoicesTitle;

  /// No description provided for @invoiceDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalles de factura'**
  String get invoiceDetailsTitle;

  /// No description provided for @invoicesEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay facturas aún'**
  String get invoicesEmpty;

  /// No description provided for @invoiceCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear factura'**
  String get invoiceCreate;

  /// No description provided for @invoiceSelectPrompt.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una factura'**
  String get invoiceSelectPrompt;

  /// No description provided for @invoiceTypeF1.
  ///
  /// In es, this message translates to:
  /// **'F1'**
  String get invoiceTypeF1;

  /// No description provided for @invoiceTypeF2.
  ///
  /// In es, this message translates to:
  /// **'F2'**
  String get invoiceTypeF2;

  /// No description provided for @invoiceTypeF3.
  ///
  /// In es, this message translates to:
  /// **'F3'**
  String get invoiceTypeF3;

  /// No description provided for @invoiceTypeF1Full.
  ///
  /// In es, this message translates to:
  /// **'F1 — Completa'**
  String get invoiceTypeF1Full;

  /// No description provided for @invoiceTypeF2Full.
  ///
  /// In es, this message translates to:
  /// **'F2 — Simplificada'**
  String get invoiceTypeF2Full;

  /// No description provided for @invoiceTypeF3Full.
  ///
  /// In es, this message translates to:
  /// **'F3 — Sustitutiva'**
  String get invoiceTypeF3Full;

  /// No description provided for @invoiceDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha: {date}'**
  String invoiceDate(String date);

  /// No description provided for @invoiceLineItems.
  ///
  /// In es, this message translates to:
  /// **'Líneas de detalle'**
  String get invoiceLineItems;

  /// No description provided for @invoiceTaxBreakdown.
  ///
  /// In es, this message translates to:
  /// **'Desglose de impuestos'**
  String get invoiceTaxBreakdown;

  /// No description provided for @invoiceTaxHeaderIva.
  ///
  /// In es, this message translates to:
  /// **'IVA'**
  String get invoiceTaxHeaderIva;

  /// No description provided for @invoiceTaxHeaderBase.
  ///
  /// In es, this message translates to:
  /// **'Base'**
  String get invoiceTaxHeaderBase;

  /// No description provided for @invoiceTaxHeaderTax.
  ///
  /// In es, this message translates to:
  /// **'Impuesto'**
  String get invoiceTaxHeaderTax;

  /// No description provided for @invoiceTaxHeaderRate.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get invoiceTaxHeaderRate;

  /// No description provided for @invoiceBase.
  ///
  /// In es, this message translates to:
  /// **'Base:'**
  String get invoiceBase;

  /// No description provided for @invoiceTax.
  ///
  /// In es, this message translates to:
  /// **'Impuesto:'**
  String get invoiceTax;

  /// No description provided for @invoiceTotal.
  ///
  /// In es, this message translates to:
  /// **'Total:'**
  String get invoiceTotal;

  /// No description provided for @invoiceExportPdf.
  ///
  /// In es, this message translates to:
  /// **'Exportar a PDF'**
  String get invoiceExportPdf;

  /// No description provided for @invoiceVoid.
  ///
  /// In es, this message translates to:
  /// **'Anular factura'**
  String get invoiceVoid;

  /// No description provided for @invoiceVoidConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Anular factura?'**
  String get invoiceVoidConfirmTitle;

  /// No description provided for @invoiceVoidConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer. La factura se marcará como anulada.'**
  String get invoiceVoidConfirmBody;

  /// No description provided for @invoiceVoidAction.
  ///
  /// In es, this message translates to:
  /// **'Anular'**
  String get invoiceVoidAction;

  /// No description provided for @categories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categories;

  /// No description provided for @categoryAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get categoryAll;

  /// No description provided for @categoryNone.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get categoryNone;

  /// No description provided for @posNoProducts.
  ///
  /// In es, this message translates to:
  /// **'No hay productos en esta categoría.'**
  String get posNoProducts;

  /// No description provided for @posInvoiceSuccess.
  ///
  /// In es, this message translates to:
  /// **'¡Factura emitida con éxito!'**
  String get posInvoiceSuccess;

  /// No description provided for @posNewOrder.
  ///
  /// In es, this message translates to:
  /// **'Nuevo pedido'**
  String get posNewOrder;

  /// No description provided for @posDeleteOrder.
  ///
  /// In es, this message translates to:
  /// **'Eliminar pedido'**
  String get posDeleteOrder;

  /// No description provided for @posClearOrder.
  ///
  /// In es, this message translates to:
  /// **'Limpiar pedido'**
  String get posClearOrder;

  /// No description provided for @posEmptyCart.
  ///
  /// In es, this message translates to:
  /// **'Toca un producto para empezar'**
  String get posEmptyCart;

  /// No description provided for @posSubtotal.
  ///
  /// In es, this message translates to:
  /// **'Subtotal'**
  String get posSubtotal;

  /// No description provided for @posTotal.
  ///
  /// In es, this message translates to:
  /// **'TOTAL'**
  String get posTotal;

  /// No description provided for @posCheckoutF1.
  ///
  /// In es, this message translates to:
  /// **'Factura completa (F1)'**
  String get posCheckoutF1;

  /// No description provided for @posProcessing.
  ///
  /// In es, this message translates to:
  /// **'Procesando...'**
  String get posProcessing;

  /// No description provided for @posPayAmount.
  ///
  /// In es, this message translates to:
  /// **'Cobrar €{amount}'**
  String posPayAmount(String amount);

  /// No description provided for @posOrderLabel.
  ///
  /// In es, this message translates to:
  /// **'Pedido #{orderId}'**
  String posOrderLabel(String orderId);

  /// No description provided for @posOrderLabelWithCount.
  ///
  /// In es, this message translates to:
  /// **'Pedido #{orderId} ({count})'**
  String posOrderLabelWithCount(String orderId, String count);

  /// No description provided for @posOrderEmpty.
  ///
  /// In es, this message translates to:
  /// **'(vacío)'**
  String get posOrderEmpty;

  /// No description provided for @posBackToCategories.
  ///
  /// In es, this message translates to:
  /// **'Volver a categorías'**
  String get posBackToCategories;

  /// No description provided for @ivaGeneral21.
  ///
  /// In es, this message translates to:
  /// **'IVA 21%'**
  String get ivaGeneral21;

  /// No description provided for @ivaReducido10.
  ///
  /// In es, this message translates to:
  /// **'IVA 10%'**
  String get ivaReducido10;

  /// No description provided for @ivaSuperreducido4.
  ///
  /// In es, this message translates to:
  /// **'IVA 4%'**
  String get ivaSuperreducido4;

  /// No description provided for @ivaExento.
  ///
  /// In es, this message translates to:
  /// **'Exento'**
  String get ivaExento;

  /// No description provided for @catalogTitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get catalogTitle;

  /// No description provided for @catalogTabCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get catalogTabCategories;

  /// No description provided for @catalogTabProducts.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get catalogTabProducts;

  /// No description provided for @catalogEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin elementos aún.\\nToca + para añadir.'**
  String get catalogEmpty;

  /// No description provided for @catalogCategoriesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin categorías aún.\\nToca + para añadir.'**
  String get catalogCategoriesEmpty;

  /// No description provided for @catalogProductsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin productos aún.\\nToca + para añadir.'**
  String get catalogProductsEmpty;

  /// No description provided for @catalogAddCategory.
  ///
  /// In es, this message translates to:
  /// **'Añadir categoría'**
  String get catalogAddCategory;

  /// No description provided for @catalogNewCategory.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get catalogNewCategory;

  /// No description provided for @catalogEditCategory.
  ///
  /// In es, this message translates to:
  /// **'Editar categoría'**
  String get catalogEditCategory;

  /// No description provided for @catalogDeleteCategoryConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"?'**
  String catalogDeleteCategoryConfirm(String name);

  /// No description provided for @catalogDeleteCategoryQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Qué hacer con los productos de esta categoría?'**
  String get catalogDeleteCategoryQuestion;

  /// No description provided for @catalogRemoveCategoryOnly.
  ///
  /// In es, this message translates to:
  /// **'Eliminar solo categoría'**
  String get catalogRemoveCategoryOnly;

  /// No description provided for @catalogRemoveCategoryAndProducts.
  ///
  /// In es, this message translates to:
  /// **'Eliminar categoría y productos'**
  String get catalogRemoveCategoryAndProducts;

  /// No description provided for @catalogFieldCategoryName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de categoría'**
  String get catalogFieldCategoryName;

  /// No description provided for @catalogValidationNameRequired.
  ///
  /// In es, this message translates to:
  /// **'El nombre es obligatorio'**
  String get catalogValidationNameRequired;

  /// No description provided for @catalogColor.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get catalogColor;

  /// No description provided for @catalogPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa:'**
  String get catalogPreview;

  /// No description provided for @catalogAddProduct.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get catalogAddProduct;

  /// No description provided for @catalogNewProduct.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get catalogNewProduct;

  /// No description provided for @catalogEditProduct.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get catalogEditProduct;

  /// No description provided for @catalogDeleteProductConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"?'**
  String catalogDeleteProductConfirm(String name);

  /// No description provided for @catalogFieldProductName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del producto *'**
  String get catalogFieldProductName;

  /// No description provided for @catalogFieldTicketName.
  ///
  /// In es, this message translates to:
  /// **'Nombre en ticket (opcional)'**
  String get catalogFieldTicketName;

  /// No description provided for @catalogFieldTicketNameHint.
  ///
  /// In es, this message translates to:
  /// **'Por defecto el nombre del producto'**
  String get catalogFieldTicketNameHint;

  /// No description provided for @catalogFieldTicketNameHintWithName.
  ///
  /// In es, this message translates to:
  /// **'Por defecto \"{name}\"'**
  String catalogFieldTicketNameHintWithName(String name);

  /// No description provided for @catalogFieldPvp.
  ///
  /// In es, this message translates to:
  /// **'PVP (precio con IVA) *'**
  String get catalogFieldPvp;

  /// No description provided for @catalogFieldIvaType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de IVA *'**
  String get catalogFieldIvaType;

  /// No description provided for @catalogFieldCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría (opcional)'**
  String get catalogFieldCategory;

  /// No description provided for @catalogFieldBarcode.
  ///
  /// In es, this message translates to:
  /// **'Código de barras (opcional)'**
  String get catalogFieldBarcode;

  /// No description provided for @catalogFilterByCategory.
  ///
  /// In es, this message translates to:
  /// **'Filtrar por categoría'**
  String get catalogFilterByCategory;

  /// No description provided for @catalogAllCategories.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías'**
  String get catalogAllCategories;

  /// No description provided for @catalogNoCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get catalogNoCategory;

  /// No description provided for @catalogIvaGeneral.
  ///
  /// In es, this message translates to:
  /// **'21% IVA (General)'**
  String get catalogIvaGeneral;

  /// No description provided for @catalogIvaReducido.
  ///
  /// In es, this message translates to:
  /// **'10% IVA (Reducido)'**
  String get catalogIvaReducido;

  /// No description provided for @catalogIvaSuperreducido.
  ///
  /// In es, this message translates to:
  /// **'4% IVA (Superreducido)'**
  String get catalogIvaSuperreducido;

  /// No description provided for @catalogIvaExento.
  ///
  /// In es, this message translates to:
  /// **'Exento (0%)'**
  String get catalogIvaExento;

  /// No description provided for @catalogTakePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get catalogTakePhoto;

  /// No description provided for @catalogChooseGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de galería'**
  String get catalogChooseGallery;

  /// No description provided for @catalogRemoveImage.
  ///
  /// In es, this message translates to:
  /// **'Eliminar imagen'**
  String get catalogRemoveImage;

  /// No description provided for @catalogTicketLabel.
  ///
  /// In es, this message translates to:
  /// **'Ticket: {name}'**
  String catalogTicketLabel(String name);

  /// No description provided for @catalogValidationPriceRequired.
  ///
  /// In es, this message translates to:
  /// **'Precio obligatorio'**
  String get catalogValidationPriceRequired;

  /// No description provided for @catalogValidationPricePositive.
  ///
  /// In es, this message translates to:
  /// **'Debe ser mayor que 0'**
  String get catalogValidationPricePositive;

  /// No description provided for @invoiceVerifactuLabel.
  ///
  /// In es, this message translates to:
  /// **'VERI*FACTU'**
  String get invoiceVerifactuLabel;

  /// No description provided for @invoiceHashFingerprint.
  ///
  /// In es, this message translates to:
  /// **'Hash: {hash}'**
  String invoiceHashFingerprint(String hash);

  /// No description provided for @invoiceVerificationQr.
  ///
  /// In es, this message translates to:
  /// **'Código QR de verificación'**
  String get invoiceVerificationQr;

  /// No description provided for @invoiceTypeR1Full.
  ///
  /// In es, this message translates to:
  /// **'Rectificativa (R1)'**
  String get invoiceTypeR1Full;

  /// No description provided for @invoiceTypeR5Full.
  ///
  /// In es, this message translates to:
  /// **'Rectificativa (R5)'**
  String get invoiceTypeR5Full;

  /// No description provided for @invoiceVoided.
  ///
  /// In es, this message translates to:
  /// **'Esta factura ha sido anulada'**
  String get invoiceVoided;

  /// No description provided for @invoiceCorrected.
  ///
  /// In es, this message translates to:
  /// **'Esta factura ha sido corregida por una rectificativa'**
  String get invoiceCorrected;

  /// No description provided for @invoicePayment.
  ///
  /// In es, this message translates to:
  /// **'Pago'**
  String get invoicePayment;

  /// No description provided for @paymentCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get paymentCash;

  /// No description provided for @paymentCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get paymentCard;

  /// No description provided for @invoicePrint.
  ///
  /// In es, this message translates to:
  /// **'Imprimir'**
  String get invoicePrint;

  /// No description provided for @invoiceRectify.
  ///
  /// In es, this message translates to:
  /// **'Rectificar'**
  String get invoiceRectify;

  /// No description provided for @paymentTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get paymentTotal;

  /// No description provided for @paymentChange.
  ///
  /// In es, this message translates to:
  /// **'Cambio'**
  String get paymentChange;

  /// No description provided for @paymentConfirmChange.
  ///
  /// In es, this message translates to:
  /// **'Confirmar — Cambio: {change}€'**
  String paymentConfirmChange(String change);

  /// No description provided for @paymentEnterAmount.
  ///
  /// In es, this message translates to:
  /// **'Introduce importe'**
  String get paymentEnterAmount;

  /// No description provided for @paymentCardPayment.
  ///
  /// In es, this message translates to:
  /// **'Pago con tarjeta'**
  String get paymentCardPayment;

  /// No description provided for @paymentConfirmCard.
  ///
  /// In es, this message translates to:
  /// **'Confirmar pago con tarjeta'**
  String get paymentConfirmCard;

  /// No description provided for @paymentRemaining.
  ///
  /// In es, this message translates to:
  /// **'Restante'**
  String get paymentRemaining;

  /// No description provided for @paymentSplit.
  ///
  /// In es, this message translates to:
  /// **'Dividir'**
  String get paymentSplit;

  /// No description provided for @paymentConfirmSplit.
  ///
  /// In es, this message translates to:
  /// **'Confirmar pago dividido'**
  String get paymentConfirmSplit;

  /// No description provided for @paymentEnterAmountAbove.
  ///
  /// In es, this message translates to:
  /// **'Introduce importe arriba'**
  String get paymentEnterAmountAbove;

  /// No description provided for @paymentAddMethod.
  ///
  /// In es, this message translates to:
  /// **'Añadir {method} {amount}€'**
  String paymentAddMethod(String method, String amount);

  /// No description provided for @paymentExact.
  ///
  /// In es, this message translates to:
  /// **'Exacto'**
  String get paymentExact;

  /// No description provided for @paymentRest.
  ///
  /// In es, this message translates to:
  /// **'Resto'**
  String get paymentRest;

  /// No description provided for @paymentCashTendered.
  ///
  /// In es, this message translates to:
  /// **'Efectivo entregado'**
  String get paymentCashTendered;

  /// No description provided for @paymentCashAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe en efectivo'**
  String get paymentCashAmount;

  /// No description provided for @paymentCardAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe con tarjeta'**
  String get paymentCardAmount;

  /// No description provided for @paymentCardInstruction.
  ///
  /// In es, this message translates to:
  /// **'Presenta la tarjeta al datáfono'**
  String get paymentCardInstruction;

  /// No description provided for @rectificativaTitle.
  ///
  /// In es, this message translates to:
  /// **'Rectificativa'**
  String get rectificativaTitle;

  /// No description provided for @rectificativaCorrectingInvoice.
  ///
  /// In es, this message translates to:
  /// **'Corrigiendo factura'**
  String get rectificativaCorrectingInvoice;

  /// No description provided for @rectificativaChooseMethod.
  ///
  /// In es, this message translates to:
  /// **'Elige método de corrección'**
  String get rectificativaChooseMethod;

  /// No description provided for @rectificativaChooseMethodDesc.
  ///
  /// In es, this message translates to:
  /// **'Selecciona cómo la rectificativa corregirá la factura original.'**
  String get rectificativaChooseMethodDesc;

  /// No description provided for @rectificativaSustitution.
  ///
  /// In es, this message translates to:
  /// **'Por Sustitución'**
  String get rectificativaSustitution;

  /// No description provided for @rectificativaSustitutionDesc.
  ///
  /// In es, this message translates to:
  /// **'Reemplaza la factura completa con líneas corregidas. Úsalo cuando necesites actualizar cantidades o precios.'**
  String get rectificativaSustitutionDesc;

  /// No description provided for @rectificativaDiferencias.
  ///
  /// In es, this message translates to:
  /// **'Por Diferencias'**
  String get rectificativaDiferencias;

  /// No description provided for @rectificativaDiferenciasDesc.
  ///
  /// In es, this message translates to:
  /// **'Registra solo el importe de ajuste (positivo o negativo). Úsalo para una corrección de precio o recargo.'**
  String get rectificativaDiferenciasDesc;

  /// No description provided for @rectificativaSelect.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar'**
  String get rectificativaSelect;

  /// No description provided for @rectificativaNewTotal.
  ///
  /// In es, this message translates to:
  /// **'Nuevo total'**
  String get rectificativaNewTotal;

  /// No description provided for @rectificativaContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar a confirmación'**
  String get rectificativaContinue;

  /// No description provided for @rectificativaQty.
  ///
  /// In es, this message translates to:
  /// **'Cant.'**
  String get rectificativaQty;

  /// No description provided for @rectificativaUnitPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio ud. (€)'**
  String get rectificativaUnitPrice;

  /// No description provided for @rectificativaIva.
  ///
  /// In es, this message translates to:
  /// **'IVA'**
  String get rectificativaIva;

  /// No description provided for @rectificativaLineTotal.
  ///
  /// In es, this message translates to:
  /// **'Total línea: {total} €'**
  String rectificativaLineTotal(String total);

  /// No description provided for @rectificativaEnterAdjustment.
  ///
  /// In es, this message translates to:
  /// **'Introduce ajuste'**
  String get rectificativaEnterAdjustment;

  /// No description provided for @rectificativaAdjustmentDesc.
  ///
  /// In es, this message translates to:
  /// **'Introduce un importe negativo para reembolso, positivo para recargo.'**
  String get rectificativaAdjustmentDesc;

  /// No description provided for @rectificativaDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción (opcional)'**
  String get rectificativaDescription;

  /// No description provided for @rectificativaDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Corrección de precio'**
  String get rectificativaDescriptionHint;

  /// No description provided for @rectificativaAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe (€)'**
  String get rectificativaAmount;

  /// No description provided for @rectificativaAmountHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: -5,00 o 3,50'**
  String get rectificativaAmountHint;

  /// No description provided for @rectificativaRefund.
  ///
  /// In es, this message translates to:
  /// **'Reembolso'**
  String get rectificativaRefund;

  /// No description provided for @rectificativaSurcharge.
  ///
  /// In es, this message translates to:
  /// **'Recargo'**
  String get rectificativaSurcharge;

  /// No description provided for @rectificativaIvaType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de IVA'**
  String get rectificativaIvaType;

  /// No description provided for @rectificativaConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmar rectificativa'**
  String get rectificativaConfirmTitle;

  /// No description provided for @rectificativaConfirmDesc.
  ///
  /// In es, this message translates to:
  /// **'Revisa los detalles antes de emitir.'**
  String get rectificativaConfirmDesc;

  /// No description provided for @rectificativaOriginalInvoice.
  ///
  /// In es, this message translates to:
  /// **'Factura original'**
  String get rectificativaOriginalInvoice;

  /// No description provided for @rectificativaType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get rectificativaType;

  /// No description provided for @rectificativaMethod.
  ///
  /// In es, this message translates to:
  /// **'Método'**
  String get rectificativaMethod;

  /// No description provided for @rectificativaSeriesPrefix.
  ///
  /// In es, this message translates to:
  /// **'Prefijo de serie'**
  String get rectificativaSeriesPrefix;

  /// No description provided for @rectificativaLineItems.
  ///
  /// In es, this message translates to:
  /// **'Líneas de detalle'**
  String get rectificativaLineItems;

  /// No description provided for @rectificativaIssue.
  ///
  /// In es, this message translates to:
  /// **'Emitir Rectificativa'**
  String get rectificativaIssue;

  /// No description provided for @invoiceTypeR1Label.
  ///
  /// In es, this message translates to:
  /// **'R1 — Rectificativa'**
  String get invoiceTypeR1Label;

  /// No description provided for @invoiceTypeR5Label.
  ///
  /// In es, this message translates to:
  /// **'R5 — Rectificativa simplificada'**
  String get invoiceTypeR5Label;

  /// No description provided for @hashChainWarningTitle.
  ///
  /// In es, this message translates to:
  /// **'Alerta de cadena hash'**
  String get hashChainWarningTitle;

  /// No description provided for @hashChainWarningBody.
  ///
  /// In es, this message translates to:
  /// **'Problema de integridad en la cadena de facturas detectado en {count} series. Contacta con soporte.'**
  String hashChainWarningBody(String count);

  /// No description provided for @ok.
  ///
  /// In es, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @catalogCategoryPreview.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get catalogCategoryPreview;

  /// No description provided for @posF1ClientRequired.
  ///
  /// In es, this message translates to:
  /// **'El total supera 3.000 €. Se requiere un cliente para factura F1.'**
  String get posF1ClientRequired;

  /// No description provided for @validationInvalidNif.
  ///
  /// In es, this message translates to:
  /// **'NIF/CIF/NIE no válido'**
  String get validationInvalidNif;

  /// No description provided for @validationInvalidInvoiceSeries.
  ///
  /// In es, this message translates to:
  /// **'Serie de factura no válida'**
  String get validationInvalidInvoiceSeries;

  /// No description provided for @validationInvalidPostalCode.
  ///
  /// In es, this message translates to:
  /// **'Código postal no válido'**
  String get validationInvalidPostalCode;

  /// No description provided for @validationPostalCodeProvinceMismatch.
  ///
  /// In es, this message translates to:
  /// **'El CP no coincide con la provincia'**
  String get validationPostalCodeProvinceMismatch;

  /// No description provided for @validationMaxLength.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} caracteres'**
  String validationMaxLength(String max);

  /// No description provided for @validationMaxDecimals.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} decimales'**
  String validationMaxDecimals(String max);

  /// No description provided for @validationPositiveAmount.
  ///
  /// In es, this message translates to:
  /// **'Debe ser mayor que 0'**
  String get validationPositiveAmount;

  /// No description provided for @posComplementsBasePrice.
  ///
  /// In es, this message translates to:
  /// **'Precio base'**
  String get posComplementsBasePrice;

  /// No description provided for @posComplementsExtrasTotal.
  ///
  /// In es, this message translates to:
  /// **'Total extras'**
  String get posComplementsExtrasTotal;

  /// No description provided for @posComplementsNoExtras.
  ///
  /// In es, this message translates to:
  /// **'Sin extras'**
  String get posComplementsNoExtras;

  /// No description provided for @posComplementsAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get posComplementsAdd;

  /// No description provided for @posAdHocTitle.
  ///
  /// In es, this message translates to:
  /// **'Producto libre'**
  String get posAdHocTitle;

  /// No description provided for @posAdHocName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get posAdHocName;

  /// No description provided for @posAdHocPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio (PVP)'**
  String get posAdHocPrice;

  /// No description provided for @posAdHocIvaType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de IVA'**
  String get posAdHocIvaType;

  /// No description provided for @catalogComplementsTitle.
  ///
  /// In es, this message translates to:
  /// **'Complementos'**
  String get catalogComplementsTitle;

  /// No description provided for @catalogComplementsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin complementos'**
  String get catalogComplementsEmpty;

  /// No description provided for @catalogComplementAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir complemento'**
  String get catalogComplementAdd;

  /// No description provided for @catalogComplementNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo complemento'**
  String get catalogComplementNew;

  /// No description provided for @catalogComplementEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar complemento'**
  String get catalogComplementEdit;

  /// No description provided for @catalogComplementName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get catalogComplementName;

  /// No description provided for @catalogComplementTicketName.
  ///
  /// In es, this message translates to:
  /// **'Nombre en ticket'**
  String get catalogComplementTicketName;

  /// No description provided for @catalogComplementPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get catalogComplementPrice;

  /// No description provided for @catalogComplementDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Eliminar complemento {name}?'**
  String catalogComplementDeleteConfirm(String name);

  /// No description provided for @errorGeneric.
  ///
  /// In es, this message translates to:
  /// **'Error inesperado'**
  String get errorGeneric;

  /// No description provided for @errorClientNameEmpty.
  ///
  /// In es, this message translates to:
  /// **'El nombre es obligatorio'**
  String get errorClientNameEmpty;

  /// No description provided for @errorEmailEmpty.
  ///
  /// In es, this message translates to:
  /// **'El correo es obligatorio'**
  String get errorEmailEmpty;

  /// No description provided for @errorEmailInvalidFormat.
  ///
  /// In es, this message translates to:
  /// **'Formato de correo no válido'**
  String get errorEmailInvalidFormat;

  /// No description provided for @errorPhoneEmpty.
  ///
  /// In es, this message translates to:
  /// **'El teléfono es obligatorio'**
  String get errorPhoneEmpty;

  /// No description provided for @errorPhoneInvalidFormat.
  ///
  /// In es, this message translates to:
  /// **'Teléfono español no válido'**
  String get errorPhoneInvalidFormat;

  /// No description provided for @errorTaxIdEmpty.
  ///
  /// In es, this message translates to:
  /// **'El NIF/CIF/NIE es obligatorio'**
  String get errorTaxIdEmpty;

  /// No description provided for @errorTaxIdInvalidNif.
  ///
  /// In es, this message translates to:
  /// **'NIF no válido'**
  String get errorTaxIdInvalidNif;

  /// No description provided for @errorTaxIdInvalidNie.
  ///
  /// In es, this message translates to:
  /// **'NIE no válido'**
  String get errorTaxIdInvalidNie;

  /// No description provided for @errorTaxIdInvalidCif.
  ///
  /// In es, this message translates to:
  /// **'CIF no válido'**
  String get errorTaxIdInvalidCif;

  /// No description provided for @posNoProductsGlobal.
  ///
  /// In es, this message translates to:
  /// **'No hay productos aún. Ve al Catálogo para crear tu primero.'**
  String get posNoProductsGlobal;

  /// No description provided for @posGoToCatalog.
  ///
  /// In es, this message translates to:
  /// **'Ir al catálogo'**
  String get posGoToCatalog;

  /// No description provided for @posConfirmClearOrder.
  ///
  /// In es, this message translates to:
  /// **'¿Limpiar todos los productos del pedido?'**
  String get posConfirmClearOrder;

  /// No description provided for @posConfirmDeleteOrder.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este pedido y todos sus productos?'**
  String get posConfirmDeleteOrder;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @catalogCategoryCreated.
  ///
  /// In es, this message translates to:
  /// **'Categoría creada'**
  String get catalogCategoryCreated;

  /// No description provided for @catalogCategoryUpdated.
  ///
  /// In es, this message translates to:
  /// **'Categoría actualizada'**
  String get catalogCategoryUpdated;

  /// No description provided for @catalogCategoryDeleted.
  ///
  /// In es, this message translates to:
  /// **'Categoría eliminada'**
  String get catalogCategoryDeleted;

  /// No description provided for @catalogProductCreated.
  ///
  /// In es, this message translates to:
  /// **'Producto creado'**
  String get catalogProductCreated;

  /// No description provided for @catalogProductUpdated.
  ///
  /// In es, this message translates to:
  /// **'Producto actualizado'**
  String get catalogProductUpdated;

  /// No description provided for @catalogProductDeleted.
  ///
  /// In es, this message translates to:
  /// **'Producto eliminado'**
  String get catalogProductDeleted;

  /// No description provided for @clientCreated.
  ///
  /// In es, this message translates to:
  /// **'Cliente creado'**
  String get clientCreated;

  /// No description provided for @clientUpdated.
  ///
  /// In es, this message translates to:
  /// **'Cliente actualizado'**
  String get clientUpdated;

  /// No description provided for @clientDeleted.
  ///
  /// In es, this message translates to:
  /// **'Cliente eliminado'**
  String get clientDeleted;

  /// No description provided for @hintRazonSocial.
  ///
  /// In es, this message translates to:
  /// **'Ej: Peluquería Laura S.L.'**
  String get hintRazonSocial;

  /// No description provided for @hintNombreComercial.
  ///
  /// In es, this message translates to:
  /// **'Ej: Peluquería Laura'**
  String get hintNombreComercial;

  /// No description provided for @hintStreet.
  ///
  /// In es, this message translates to:
  /// **'Ej: Calle Mayor 5'**
  String get hintStreet;

  /// No description provided for @hintPostalCode.
  ///
  /// In es, this message translates to:
  /// **'Ej: 28001'**
  String get hintPostalCode;

  /// No description provided for @hintCity.
  ///
  /// In es, this message translates to:
  /// **'Ej: Madrid'**
  String get hintCity;

  /// No description provided for @hintClientName.
  ///
  /// In es, this message translates to:
  /// **'Ej: Juan García López'**
  String get hintClientName;

  /// No description provided for @hintClientNif.
  ///
  /// In es, this message translates to:
  /// **'Ej: 12345678Z'**
  String get hintClientNif;

  /// No description provided for @hintClientEmail.
  ///
  /// In es, this message translates to:
  /// **'Ej: correo@ejemplo.com'**
  String get hintClientEmail;

  /// No description provided for @hintClientPhone.
  ///
  /// In es, this message translates to:
  /// **'Ej: 612345678'**
  String get hintClientPhone;

  /// No description provided for @hintCategoryName.
  ///
  /// In es, this message translates to:
  /// **'Ej: Cortes de pelo'**
  String get hintCategoryName;

  /// No description provided for @hintProductName.
  ///
  /// In es, this message translates to:
  /// **'Ej: Corte caballero'**
  String get hintProductName;

  /// No description provided for @hintPvp.
  ///
  /// In es, this message translates to:
  /// **'Ej: 15,00'**
  String get hintPvp;

  /// No description provided for @hintBarcode.
  ///
  /// In es, this message translates to:
  /// **'Ej: 8423456789012'**
  String get hintBarcode;

  /// No description provided for @hintComplementName.
  ///
  /// In es, this message translates to:
  /// **'Ej: Tinte'**
  String get hintComplementName;

  /// No description provided for @hintComplementTicketName.
  ///
  /// In es, this message translates to:
  /// **'Ej: TINTE'**
  String get hintComplementTicketName;

  /// No description provided for @hintComplementPrice.
  ///
  /// In es, this message translates to:
  /// **'Ej: 5,00'**
  String get hintComplementPrice;

  /// No description provided for @hintAdHocName.
  ///
  /// In es, this message translates to:
  /// **'Ej: Servicio especial'**
  String get hintAdHocName;

  /// No description provided for @hintAdHocPrice.
  ///
  /// In es, this message translates to:
  /// **'Ej: 10,00'**
  String get hintAdHocPrice;

  /// No description provided for @syncAeatTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronización AEAT'**
  String get syncAeatTitle;

  /// No description provided for @syncPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get syncPending;

  /// No description provided for @syncFailed.
  ///
  /// In es, this message translates to:
  /// **'Fallido'**
  String get syncFailed;

  /// No description provided for @syncAllSynced.
  ///
  /// In es, this message translates to:
  /// **'Todas las facturas sincronizadas con AEAT'**
  String get syncAllSynced;

  /// No description provided for @syncSubmissionsPending.
  ///
  /// In es, this message translates to:
  /// **'{count} envíos pendientes'**
  String syncSubmissionsPending(String count);

  /// No description provided for @syncInvoiceLabel.
  ///
  /// In es, this message translates to:
  /// **'Factura: {id}'**
  String syncInvoiceLabel(String id);

  /// No description provided for @syncRejected.
  ///
  /// In es, this message translates to:
  /// **'Rechazado: {error}'**
  String syncRejected(String error);

  /// No description provided for @syncFailedAttempts.
  ///
  /// In es, this message translates to:
  /// **'Fallido tras {count} intentos'**
  String syncFailedAttempts(String count);

  /// No description provided for @syncError.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get syncError;

  /// No description provided for @devicesTitle.
  ///
  /// In es, this message translates to:
  /// **'Dispositivos'**
  String get devicesTitle;

  /// No description provided for @devicesPairingCode.
  ///
  /// In es, this message translates to:
  /// **'Código de emparejamiento'**
  String get devicesPairingCode;

  /// No description provided for @devicesGenerateCode.
  ///
  /// In es, this message translates to:
  /// **'Generar nuevo código'**
  String get devicesGenerateCode;

  /// No description provided for @devicesLastSeenNow.
  ///
  /// In es, this message translates to:
  /// **'ahora'**
  String get devicesLastSeenNow;

  /// No description provided for @devicesLastSeenMinutes.
  ///
  /// In es, this message translates to:
  /// **'hace {count}m'**
  String devicesLastSeenMinutes(String count);

  /// No description provided for @devicesLastSeenHours.
  ///
  /// In es, this message translates to:
  /// **'hace {count}h'**
  String devicesLastSeenHours(String count);

  /// No description provided for @devicesLastSeenDays.
  ///
  /// In es, this message translates to:
  /// **'hace {count}d'**
  String devicesLastSeenDays(String count);

  /// No description provided for @devicesSeenLabel.
  ///
  /// In es, this message translates to:
  /// **'Visto: {time}'**
  String devicesSeenLabel(String time);

  /// No description provided for @devicesRoleManager.
  ///
  /// In es, this message translates to:
  /// **'Manager'**
  String get devicesRoleManager;

  /// No description provided for @devicesRoleTerminal.
  ///
  /// In es, this message translates to:
  /// **'Terminal'**
  String get devicesRoleTerminal;

  /// No description provided for @devicesRevoke.
  ///
  /// In es, this message translates to:
  /// **'Revocar'**
  String get devicesRevoke;

  /// No description provided for @pairingTitle.
  ///
  /// In es, this message translates to:
  /// **'Unirse a la red'**
  String get pairingTitle;

  /// No description provided for @pairingSearchingHub.
  ///
  /// In es, this message translates to:
  /// **'Buscando el punto de venta principal...'**
  String get pairingSearchingHub;

  /// No description provided for @pairingHubFound.
  ///
  /// In es, this message translates to:
  /// **'Encontrado: {host}'**
  String pairingHubFound(String host);

  /// No description provided for @pairingHubNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró ningún TPV activo en la red'**
  String get pairingHubNotFound;

  /// No description provided for @pairingCodeHint.
  ///
  /// In es, this message translates to:
  /// **'Código (6 dígitos)'**
  String get pairingCodeHint;

  /// No description provided for @pairingConnect.
  ///
  /// In es, this message translates to:
  /// **'Conectar'**
  String get pairingConnect;

  /// No description provided for @pairingRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get pairingRetry;

  /// No description provided for @pairingInvalidCode.
  ///
  /// In es, this message translates to:
  /// **'Código incorrecto o expirado'**
  String get pairingInvalidCode;

  /// No description provided for @enrollmentTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo es este dispositivo?'**
  String get enrollmentTitle;

  /// No description provided for @enrollmentHubTitle.
  ///
  /// In es, this message translates to:
  /// **'Este es el TPV principal'**
  String get enrollmentHubTitle;

  /// No description provided for @enrollmentHubSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Gestiona el catálogo y la sincronización'**
  String get enrollmentHubSubtitle;

  /// No description provided for @enrollmentTerminalTitle.
  ///
  /// In es, this message translates to:
  /// **'Conectar a un TPV existente'**
  String get enrollmentTerminalTitle;

  /// No description provided for @enrollmentTerminalSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Usa los datos del TPV principal'**
  String get enrollmentTerminalSubtitle;

  /// No description provided for @initialSyncTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando...'**
  String get initialSyncTitle;

  /// No description provided for @initialSyncMessage.
  ///
  /// In es, this message translates to:
  /// **'Descargando datos del TPV principal...'**
  String get initialSyncMessage;

  /// No description provided for @initialSyncTimeout.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar al TPV principal'**
  String get initialSyncTimeout;

  /// No description provided for @initialSyncRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get initialSyncRetry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ca', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
