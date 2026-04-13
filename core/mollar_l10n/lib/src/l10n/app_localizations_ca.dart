// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get applicationTitle => 'Mollar TPV';

  @override
  String get navPos => 'TPV';

  @override
  String get navCatalog => 'Catàleg';

  @override
  String get navHistory => 'Historial';

  @override
  String get navClients => 'Clients';

  @override
  String get navSettings => 'Ajustos';

  @override
  String get cancel => 'Cancel·lar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Desar';

  @override
  String get retry => 'Reintentar';

  @override
  String get create => 'Crear';

  @override
  String get edit => 'Editar';

  @override
  String get actionCannotBeUndone => 'Aquesta acció no es pot desfer.';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get validationRequired => 'Camp obligatori';

  @override
  String get validationShortRequired => 'Obligatori';

  @override
  String get fieldNifCifNie => 'NIF / CIF / NIE *';

  @override
  String get fieldNifCifNieHint => 'Ex: B12345678';

  @override
  String get fieldRazonSocial => 'Raó social *';

  @override
  String get fieldNombreComercial => 'Nom comercial';

  @override
  String get fieldStreet => 'Carrer i número *';

  @override
  String get fieldPostalCode => 'Codi postal *';

  @override
  String get fieldCity => 'Ciutat *';

  @override
  String get fieldProvince => 'Província *';

  @override
  String get fieldCalle => 'Carrer';

  @override
  String get fieldCp => 'C.P.';

  @override
  String get fieldNombre => 'Nom *';

  @override
  String get sectionFiscalId => 'Identificació fiscal';

  @override
  String get sectionAddress => 'Adreça';

  @override
  String get sectionBilling => 'Facturació';

  @override
  String get fieldInvoiceSeries => 'Sèrie de factura *';

  @override
  String get fieldInstallationNumber => 'Número d\'instal·lació *';

  @override
  String get fieldInstallationNumberHint => 'Ex: 001';

  @override
  String seriesLabel(String letter) {
    return 'Sèrie $letter';
  }

  @override
  String get settingsTitle => 'Ajustos';

  @override
  String get settingsSaved => 'Configuració desada';

  @override
  String get settingsBusinessData => 'Dades d\'empresa';

  @override
  String get settingsBusinessDataSubtitle => 'NIF/CIF i adreça fiscal';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsTheme => 'Aparença';

  @override
  String get settingsThemeLight => 'Clar';

  @override
  String get settingsThemeDark => 'Fosc';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get clientsSearchHint => 'Cercar clients...';

  @override
  String get clientsEmpty => 'Sense clients.\\nPrem + per afegir.';

  @override
  String get clientsEmptyShort => 'Sense clients.';

  @override
  String get clientNew => 'Nou client';

  @override
  String get clientEdit => 'Editar client';

  @override
  String clientDeleteConfirm(String name) {
    return 'Eliminar \"$name\"?';
  }

  @override
  String get clientTooltipEdit => 'Editar';

  @override
  String get clientTooltipDelete => 'Eliminar';

  @override
  String get clientValidationNifRequired => 'NIF/CIF/NIE és obligatori';

  @override
  String get clientValidationNameRequired => 'El nom és obligatori';

  @override
  String get clientSelectTitle => 'Seleccionar client';

  @override
  String get invoicesTitle => 'Factures';

  @override
  String get invoiceDetailsTitle => 'Detalls de factura';

  @override
  String get invoicesEmpty => 'Encara no hi ha factures';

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
  String get invoiceTypeF3Full => 'F3 — Substitutiva';

  @override
  String invoiceDate(String date) {
    return 'Data: $date';
  }

  @override
  String get invoiceLineItems => 'Línies de detall';

  @override
  String get invoiceTaxBreakdown => 'Desglossament d\'impostos';

  @override
  String get invoiceTaxHeaderIva => 'IVA';

  @override
  String get invoiceTaxHeaderBase => 'Base';

  @override
  String get invoiceTaxHeaderTax => 'Impost';

  @override
  String get invoiceTaxHeaderRate => 'Tipus';

  @override
  String get invoiceBase => 'Base:';

  @override
  String get invoiceTax => 'Impost:';

  @override
  String get invoiceTotal => 'Total:';

  @override
  String get invoiceExportPdf => 'Exportar a PDF';

  @override
  String get invoiceVoid => 'Anul·lar factura';

  @override
  String get invoiceVoidConfirmTitle => 'Anul·lar factura?';

  @override
  String get invoiceVoidConfirmBody =>
      'Aquesta acció no es pot desfer. La factura es marcarà com a anul·lada.';

  @override
  String get invoiceVoidAction => 'Anul·lar';

  @override
  String get categories => 'Categories';

  @override
  String get categoryAll => 'Tots';

  @override
  String get categoryNone => 'Sense categoria';

  @override
  String get posNoProducts => 'No hi ha productes en aquesta categoria.';

  @override
  String get posInvoiceSuccess => 'Factura emesa amb èxit!';

  @override
  String get posNewOrder => 'Nova comanda';

  @override
  String get posDeleteOrder => 'Eliminar comanda';

  @override
  String get posClearOrder => 'Netejar comanda';

  @override
  String get posEmptyCart => 'Toca un producte per començar';

  @override
  String get posSubtotal => 'Subtotal';

  @override
  String get posTotal => 'TOTAL';

  @override
  String get posCheckoutF1 => 'Factura completa (F1)';

  @override
  String get posProcessing => 'Processant...';

  @override
  String posPayAmount(String amount) {
    return 'Cobrar €$amount';
  }

  @override
  String posOrderLabel(String orderId) {
    return 'Comanda #$orderId';
  }

  @override
  String posOrderLabelWithCount(String orderId, String count) {
    return 'Comanda #$orderId ($count)';
  }

  @override
  String get posOrderEmpty => '(buit)';

  @override
  String get posBackToCategories => 'Tornar a categories';

  @override
  String get ivaGeneral21 => 'IVA 21%';

  @override
  String get ivaReducido10 => 'IVA 10%';

  @override
  String get ivaSuperreducido4 => 'IVA 4%';

  @override
  String get ivaExento => 'Exempt';

  @override
  String get catalogTitle => 'Catàleg';

  @override
  String get catalogTabCategories => 'Categories';

  @override
  String get catalogTabProducts => 'Productes';

  @override
  String get catalogEmpty => 'Sense elements encara.\\nPrem + per afegir.';

  @override
  String get catalogCategoriesEmpty =>
      'Sense categories encara.\\nPrem + per afegir.';

  @override
  String get catalogProductsEmpty =>
      'Sense productes encara.\\nPrem + per afegir.';

  @override
  String get catalogAddCategory => 'Afegir categoria';

  @override
  String get catalogNewCategory => 'Nova categoria';

  @override
  String get catalogEditCategory => 'Editar categoria';

  @override
  String catalogDeleteCategoryConfirm(String name) {
    return 'Eliminar \"$name\"?';
  }

  @override
  String get catalogDeleteCategoryQuestion =>
      'Què fer amb els productes d\'aquesta categoria?';

  @override
  String get catalogRemoveCategoryOnly => 'Eliminar només categoria';

  @override
  String get catalogRemoveCategoryAndProducts =>
      'Eliminar categoria i productes';

  @override
  String get catalogFieldCategoryName => 'Nom de categoria';

  @override
  String get catalogValidationNameRequired => 'El nom és obligatori';

  @override
  String get catalogColor => 'Color';

  @override
  String get catalogPreview => 'Vista prèvia:';

  @override
  String get catalogAddProduct => 'Afegir producte';

  @override
  String get catalogNewProduct => 'Nou producte';

  @override
  String get catalogEditProduct => 'Editar producte';

  @override
  String catalogDeleteProductConfirm(String name) {
    return 'Eliminar \"$name\"?';
  }

  @override
  String get catalogFieldProductName => 'Nom del producte *';

  @override
  String get catalogFieldTicketName => 'Nom al tiquet (opcional)';

  @override
  String get catalogFieldTicketNameHint => 'Per defecte el nom del producte';

  @override
  String catalogFieldTicketNameHintWithName(String name) {
    return 'Per defecte \"$name\"';
  }

  @override
  String get catalogFieldPvp => 'PVP (preu amb IVA) *';

  @override
  String get catalogFieldIvaType => 'Tipus d\'IVA *';

  @override
  String get catalogFieldCategory => 'Categoria (opcional)';

  @override
  String get catalogFieldBarcode => 'Codi de barres (opcional)';

  @override
  String get catalogFilterByCategory => 'Filtrar per categoria';

  @override
  String get catalogAllCategories => 'Totes les categories';

  @override
  String get catalogNoCategory => 'Sense categoria';

  @override
  String get catalogIvaGeneral => '21% IVA (General)';

  @override
  String get catalogIvaReducido => '10% IVA (Reduït)';

  @override
  String get catalogIvaSuperreducido => '4% IVA (Superreduït)';

  @override
  String get catalogIvaExento => 'Exempt (0%)';

  @override
  String get catalogTakePhoto => 'Fer foto';

  @override
  String get catalogChooseGallery => 'Triar de galeria';

  @override
  String get catalogRemoveImage => 'Eliminar imatge';

  @override
  String catalogTicketLabel(String name) {
    return 'Tiquet: $name';
  }

  @override
  String get catalogValidationPriceRequired => 'Preu obligatori';

  @override
  String get catalogValidationPricePositive => 'Ha de ser més gran que 0';

  @override
  String get invoiceVerifactuLabel => 'VERI*FACTU';

  @override
  String invoiceHashFingerprint(String hash) {
    return 'Hash: $hash';
  }

  @override
  String get invoiceVerificationQr => 'Codi QR de verificació';

  @override
  String get invoiceTypeR1Full => 'Rectificativa (R1)';

  @override
  String get invoiceTypeR5Full => 'Rectificativa (R5)';

  @override
  String get invoiceVoided => 'Aquesta factura ha estat anul·lada';

  @override
  String get invoiceCorrected =>
      'Aquesta factura ha estat corregida per una rectificativa';

  @override
  String get invoicePayment => 'Pagament';

  @override
  String get paymentCash => 'Efectiu';

  @override
  String get paymentCard => 'Targeta';

  @override
  String get invoicePrint => 'Imprimir';

  @override
  String get invoiceRectify => 'Rectificar';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentChange => 'Canvi';

  @override
  String paymentConfirmChange(String change) {
    return 'Confirmar — Canvi: $change€';
  }

  @override
  String get paymentEnterAmount => 'Introdueix import';

  @override
  String get paymentCardPayment => 'Pagament amb targeta';

  @override
  String get paymentConfirmCard => 'Confirmar pagament amb targeta';

  @override
  String get paymentRemaining => 'Restant';

  @override
  String get paymentSplit => 'Dividir';

  @override
  String get paymentConfirmSplit => 'Confirmar pagament dividit';

  @override
  String get paymentEnterAmountAbove => 'Introdueix import a dalt';

  @override
  String paymentAddMethod(String method, String amount) {
    return 'Afegir $method $amount€';
  }

  @override
  String get paymentExact => 'Exacte';

  @override
  String get paymentRest => 'Resta';

  @override
  String get paymentCashTendered => 'Efectiu lliurat';

  @override
  String get paymentCashAmount => 'Import en efectiu';

  @override
  String get paymentCardAmount => 'Import amb targeta';

  @override
  String get paymentCardInstruction => 'Presenta la targeta al datàfon';

  @override
  String get rectificativaTitle => 'Rectificativa';

  @override
  String get rectificativaCorrectingInvoice => 'Corregint factura';

  @override
  String get rectificativaChooseMethod => 'Tria mètode de correcció';

  @override
  String get rectificativaChooseMethodDesc =>
      'Selecciona com la rectificativa corregirà la factura original.';

  @override
  String get rectificativaSustitution => 'Per Substitució';

  @override
  String get rectificativaSustitutionDesc =>
      'Reemplaça la factura completa amb línies corregides. Usa-ho quan necessitis actualitzar quantitats o preus.';

  @override
  String get rectificativaDiferencias => 'Per Diferències';

  @override
  String get rectificativaDiferenciasDesc =>
      'Registra només l\'import d\'ajust (positiu o negatiu). Usa-ho per a una correcció de preu o recàrrec.';

  @override
  String get rectificativaSelect => 'Seleccionar';

  @override
  String get rectificativaNewTotal => 'Nou total';

  @override
  String get rectificativaContinue => 'Continuar a confirmació';

  @override
  String get rectificativaQty => 'Quant.';

  @override
  String get rectificativaUnitPrice => 'Preu ud. (€)';

  @override
  String get rectificativaIva => 'IVA';

  @override
  String rectificativaLineTotal(String total) {
    return 'Total línia: $total €';
  }

  @override
  String get rectificativaEnterAdjustment => 'Introdueix ajust';

  @override
  String get rectificativaAdjustmentDesc =>
      'Introdueix un import negatiu per reemborsament, positiu per recàrrec.';

  @override
  String get rectificativaDescription => 'Descripció (opcional)';

  @override
  String get rectificativaDescriptionHint => 'Ex: Correcció de preu';

  @override
  String get rectificativaAmount => 'Import (€)';

  @override
  String get rectificativaAmountHint => 'Ex: -5,00 o 3,50';

  @override
  String get rectificativaRefund => 'Reemborsament';

  @override
  String get rectificativaSurcharge => 'Recàrrec';

  @override
  String get rectificativaIvaType => 'Tipus d\'IVA';

  @override
  String get rectificativaConfirmTitle => 'Confirmar rectificativa';

  @override
  String get rectificativaConfirmDesc => 'Revisa els detalls abans d\'emetre.';

  @override
  String get rectificativaOriginalInvoice => 'Factura original';

  @override
  String get rectificativaType => 'Tipus';

  @override
  String get rectificativaMethod => 'Mètode';

  @override
  String get rectificativaSeriesPrefix => 'Prefix de sèrie';

  @override
  String get rectificativaLineItems => 'Línies de detall';

  @override
  String get rectificativaIssue => 'Emetre Rectificativa';

  @override
  String get invoiceTypeR1Label => 'R1 — Rectificativa';

  @override
  String get invoiceTypeR5Label => 'R5 — Rectificativa simplificada';

  @override
  String get hashChainWarningTitle => 'Alerta de cadena hash';

  @override
  String hashChainWarningBody(String count) {
    return 'Problema d\'integritat en la cadena de factures detectat en $count sèries. Contacta amb suport.';
  }

  @override
  String get ok => 'OK';

  @override
  String get catalogCategoryPreview => 'Categoria';

  @override
  String get posF1ClientRequired =>
      'El total supera 3.000 €. Es requereix un client per a factura F1.';

  @override
  String get validationInvalidNif => 'NIF/CIF/NIE no vàlid';

  @override
  String get validationInvalidInvoiceSeries => 'Sèrie de factura no vàlida';

  @override
  String get validationInvalidPostalCode => 'Codi postal no vàlid';

  @override
  String get validationPostalCodeProvinceMismatch =>
      'El CP no coincideix amb la província';

  @override
  String validationMaxLength(String max) {
    return 'Màxim $max caràcters';
  }

  @override
  String validationMaxDecimals(String max) {
    return 'Màxim $max decimals';
  }

  @override
  String get validationPositiveAmount => 'Ha de ser més gran que 0';

  @override
  String get posComplementsBasePrice => 'Preu base';

  @override
  String get posComplementsExtrasTotal => 'Total extres';

  @override
  String get posComplementsNoExtras => 'Sense extres';

  @override
  String get posComplementsAdd => 'Afegir';

  @override
  String get posAdHocTitle => 'Producte lliure';

  @override
  String get posAdHocName => 'Nom';

  @override
  String get posAdHocPrice => 'Preu (PVP)';

  @override
  String get posAdHocIvaType => 'Tipus d\'IVA';

  @override
  String get catalogComplementsTitle => 'Complements';

  @override
  String get catalogComplementsEmpty => 'Sense complements';

  @override
  String get catalogComplementAdd => 'Afegir complement';

  @override
  String get catalogComplementNew => 'Nou complement';

  @override
  String get catalogComplementEdit => 'Editar complement';

  @override
  String get catalogComplementName => 'Nom';

  @override
  String get catalogComplementTicketName => 'Nom al tiquet';

  @override
  String get catalogComplementPrice => 'Preu';

  @override
  String catalogComplementDeleteConfirm(String name) {
    return 'Eliminar complement $name?';
  }

  @override
  String get errorGeneric => 'Error inesperat';

  @override
  String get errorClientNameEmpty => 'El nom és obligatori';

  @override
  String get errorEmailEmpty => 'El correu és obligatori';

  @override
  String get errorEmailInvalidFormat => 'Format de correu no vàlid';

  @override
  String get errorPhoneEmpty => 'El telèfon és obligatori';

  @override
  String get errorPhoneInvalidFormat => 'Telèfon espanyol no vàlid';

  @override
  String get errorTaxIdEmpty => 'El NIF/CIF/NIE és obligatori';

  @override
  String get errorTaxIdInvalidNif => 'NIF no vàlid';

  @override
  String get errorTaxIdInvalidNie => 'NIE no vàlid';

  @override
  String get errorTaxIdInvalidCif => 'CIF no vàlid';

  @override
  String get posNoProductsGlobal =>
      'No hi ha productes encara. Ves al Catàleg per crear el primer.';

  @override
  String get posGoToCatalog => 'Anar al catàleg';

  @override
  String get posConfirmClearOrder =>
      'Netejar tots els productes de la comanda?';

  @override
  String get posConfirmDeleteOrder =>
      'Eliminar aquesta comanda i tots els seus productes?';

  @override
  String get confirm => 'Confirmar';

  @override
  String get catalogCategoryCreated => 'Categoria creada';

  @override
  String get catalogCategoryUpdated => 'Categoria actualitzada';

  @override
  String get catalogCategoryDeleted => 'Categoria eliminada';

  @override
  String get catalogProductCreated => 'Producte creat';

  @override
  String get catalogProductUpdated => 'Producte actualitzat';

  @override
  String get catalogProductDeleted => 'Producte eliminat';

  @override
  String get clientCreated => 'Client creat';

  @override
  String get clientUpdated => 'Client actualitzat';

  @override
  String get clientDeleted => 'Client eliminat';

  @override
  String get hintRazonSocial => 'Ex: Perruqueria Laura S.L.';

  @override
  String get hintNombreComercial => 'Ex: Perruqueria Laura';

  @override
  String get hintStreet => 'Ex: Carrer Major 5';

  @override
  String get hintPostalCode => 'Ex: 08001';

  @override
  String get hintCity => 'Ex: Barcelona';

  @override
  String get hintClientName => 'Ex: Joan Garcia López';

  @override
  String get hintClientNif => 'Ex: 12345678Z';

  @override
  String get hintClientEmail => 'Ex: correu@exemple.com';

  @override
  String get hintClientPhone => 'Ex: 612345678';

  @override
  String get hintCategoryName => 'Ex: Talls de cabell';

  @override
  String get hintProductName => 'Ex: Tall home';

  @override
  String get hintPvp => 'Ex: 15,00';

  @override
  String get hintBarcode => 'Ex: 8423456789012';

  @override
  String get hintComplementName => 'Ex: Tint';

  @override
  String get hintComplementTicketName => 'Ex: TINT';

  @override
  String get hintComplementPrice => 'Ex: 5,00';

  @override
  String get hintAdHocName => 'Ex: Servei especial';

  @override
  String get hintAdHocPrice => 'Ex: 10,00';

  @override
  String get syncAeatTitle => 'Sincronització AEAT';

  @override
  String get syncPending => 'Pendent';

  @override
  String get syncFailed => 'Fallat';

  @override
  String get syncAllSynced => 'Totes les factures sincronitzades amb AEAT';

  @override
  String syncSubmissionsPending(String count) {
    return '$count enviaments pendents';
  }

  @override
  String syncInvoiceLabel(String id) {
    return 'Factura: $id';
  }

  @override
  String syncRejected(String error) {
    return 'Rebutjat: $error';
  }

  @override
  String syncFailedAttempts(String count) {
    return 'Fallat després de $count intents';
  }

  @override
  String get syncError => 'Error';

  @override
  String get devicesTitle => 'Dispositius';

  @override
  String get devicesPairingCode => 'Codi d\'aparellament';

  @override
  String get devicesGenerateCode => 'Generar nou codi';

  @override
  String get devicesLastSeenNow => 'ara';

  @override
  String devicesLastSeenMinutes(String count) {
    return 'fa ${count}m';
  }

  @override
  String devicesLastSeenHours(String count) {
    return 'fa ${count}h';
  }

  @override
  String devicesLastSeenDays(String count) {
    return 'fa ${count}d';
  }

  @override
  String devicesSeenLabel(String time) {
    return 'Vist: $time';
  }

  @override
  String get devicesRoleManager => 'Manager';

  @override
  String get devicesRoleTerminal => 'Terminal';

  @override
  String get devicesRevoke => 'Revocar';

  @override
  String get pairingTitle => 'Unir-se a la xarxa';

  @override
  String get pairingSearchingHub => 'Cercant el terminal principal...';

  @override
  String pairingHubFound(String host) {
    return 'Trobat: $host';
  }

  @override
  String get pairingHubNotFound => 'No s\'ha trobat cap TPV actiu a la xarxa';

  @override
  String get pairingCodeHint => 'Codi (6 dígits)';

  @override
  String get pairingConnect => 'Connectar';

  @override
  String get pairingRetry => 'Tornar a intentar';

  @override
  String get pairingInvalidCode => 'Codi incorrecte o expirat';

  @override
  String get enrollmentTitle => 'Com és aquest dispositiu?';

  @override
  String get enrollmentHubTitle => 'Aquest és el TPV principal';

  @override
  String get enrollmentHubSubtitle => 'Gestiona el catàleg i la sincronització';

  @override
  String get enrollmentTerminalTitle => 'Connectar a un TPV existent';

  @override
  String get enrollmentTerminalSubtitle =>
      'Utilitza les dades del TPV principal';

  @override
  String get initialSyncTitle => 'Sincronitzant...';

  @override
  String get initialSyncMessage => 'Descarregant dades del TPV principal...';

  @override
  String get initialSyncTimeout => 'No s\'ha pogut connectar al TPV principal';

  @override
  String get initialSyncRetry => 'Tornar a intentar';
}
