// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get applicationTitle => 'Mollar POS';

  @override
  String get navPos => 'POS';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navHistory => 'History';

  @override
  String get navClients => 'Clients';

  @override
  String get navSettings => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Retry';

  @override
  String get create => 'Create';

  @override
  String get edit => 'Edit';

  @override
  String get actionCannotBeUndone => 'This action cannot be undone.';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get validationRequired => 'Required field';

  @override
  String get validationShortRequired => 'Required';

  @override
  String get fieldNifCifNie => 'NIF / CIF / NIE *';

  @override
  String get fieldNifCifNieHint => 'e.g. B12345678';

  @override
  String get fieldRazonSocial => 'Legal name *';

  @override
  String get fieldNombreComercial => 'Trade name';

  @override
  String get fieldStreet => 'Street and number *';

  @override
  String get fieldPostalCode => 'Postal code *';

  @override
  String get fieldCity => 'City *';

  @override
  String get fieldProvince => 'Province *';

  @override
  String get fieldCalle => 'Street';

  @override
  String get fieldCp => 'Postcode';

  @override
  String get fieldNombre => 'Name *';

  @override
  String get sectionFiscalId => 'Tax identification';

  @override
  String get sectionAddress => 'Address';

  @override
  String get sectionBilling => 'Billing';

  @override
  String get fieldInvoiceSeries => 'Invoice series *';

  @override
  String get fieldInstallationNumber => 'Installation number *';

  @override
  String get fieldInstallationNumberHint => 'e.g. 001';

  @override
  String seriesLabel(String letter) {
    return 'Series $letter';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get settingsBusinessData => 'Business data';

  @override
  String get settingsBusinessDataSubtitle => 'NIF/CIF and tax address';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get clientsSearchHint => 'Search clients...';

  @override
  String get clientsEmpty => 'No clients.\\nTap + to add.';

  @override
  String get clientsEmptyShort => 'No clients.';

  @override
  String get clientNew => 'New client';

  @override
  String get clientEdit => 'Edit client';

  @override
  String clientDeleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get clientTooltipEdit => 'Edit';

  @override
  String get clientTooltipDelete => 'Delete';

  @override
  String get clientValidationNifRequired => 'NIF/CIF/NIE is required';

  @override
  String get clientValidationNameRequired => 'Name is required';

  @override
  String get clientSelectTitle => 'Select client';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get invoiceDetailsTitle => 'Invoice details';

  @override
  String get invoicesEmpty => 'No invoices yet';

  @override
  String get invoiceCreate => 'Create invoice';

  @override
  String get invoiceSelectPrompt => 'Select an invoice';

  @override
  String get invoiceTypeF1 => 'F1';

  @override
  String get invoiceTypeF2 => 'F2';

  @override
  String get invoiceTypeF3 => 'F3';

  @override
  String get invoiceTypeF1Full => 'F1 — Full';

  @override
  String get invoiceTypeF2Full => 'F2 — Simplified';

  @override
  String get invoiceTypeF3Full => 'F3 — Replacement';

  @override
  String invoiceDate(String date) {
    return 'Date: $date';
  }

  @override
  String get invoiceLineItems => 'Line items';

  @override
  String get invoiceTaxBreakdown => 'Tax breakdown';

  @override
  String get invoiceTaxHeaderIva => 'VAT';

  @override
  String get invoiceTaxHeaderBase => 'Base';

  @override
  String get invoiceTaxHeaderTax => 'Tax';

  @override
  String get invoiceTaxHeaderRate => 'Rate';

  @override
  String get invoiceBase => 'Base:';

  @override
  String get invoiceTax => 'Tax:';

  @override
  String get invoiceTotal => 'Total:';

  @override
  String get invoiceExportPdf => 'Export to PDF';

  @override
  String get invoiceVoid => 'Void invoice';

  @override
  String get invoiceVoidConfirmTitle => 'Void invoice?';

  @override
  String get invoiceVoidConfirmBody =>
      'This action cannot be undone. The invoice will be marked as voided.';

  @override
  String get invoiceVoidAction => 'Void';

  @override
  String get categories => 'Categories';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryNone => 'No category';

  @override
  String get posNoProducts => 'No products in this category.';

  @override
  String get posInvoiceSuccess => 'Invoice issued successfully!';

  @override
  String get posNewOrder => 'New order';

  @override
  String get posDeleteOrder => 'Delete order';

  @override
  String get posClearOrder => 'Clear order';

  @override
  String get posEmptyCart => 'Tap a product to start';

  @override
  String get posSubtotal => 'Subtotal';

  @override
  String get posTotal => 'TOTAL';

  @override
  String get posCheckoutF1 => 'Full invoice (F1)';

  @override
  String get posProcessing => 'Processing...';

  @override
  String posPayAmount(String amount) {
    return 'Charge €$amount';
  }

  @override
  String posOrderLabel(String orderId) {
    return 'Order #$orderId';
  }

  @override
  String posOrderLabelWithCount(String orderId, String count) {
    return 'Order #$orderId ($count)';
  }

  @override
  String get posOrderEmpty => '(empty)';

  @override
  String get posBackToCategories => 'Back to categories';

  @override
  String get ivaGeneral21 => 'VAT 21%';

  @override
  String get ivaReducido10 => 'VAT 10%';

  @override
  String get ivaSuperreducido4 => 'VAT 4%';

  @override
  String get ivaExento => 'Exempt';

  @override
  String get catalogTitle => 'Catalog';

  @override
  String get catalogTabCategories => 'Categories';

  @override
  String get catalogTabProducts => 'Products';

  @override
  String get catalogEmpty => 'No items yet.\\nTap + to add.';

  @override
  String get catalogCategoriesEmpty => 'No categories yet.\\nTap + to add.';

  @override
  String get catalogProductsEmpty => 'No products yet.\\nTap + to add.';

  @override
  String get catalogAddCategory => 'Add category';

  @override
  String get catalogNewCategory => 'New category';

  @override
  String get catalogEditCategory => 'Edit category';

  @override
  String catalogDeleteCategoryConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get catalogDeleteCategoryQuestion =>
      'What to do with products in this category?';

  @override
  String get catalogRemoveCategoryOnly => 'Remove category only';

  @override
  String get catalogRemoveCategoryAndProducts => 'Remove category and products';

  @override
  String get catalogFieldCategoryName => 'Category name';

  @override
  String get catalogValidationNameRequired => 'Name is required';

  @override
  String get catalogColor => 'Colour';

  @override
  String get catalogPreview => 'Preview:';

  @override
  String get catalogAddProduct => 'Add product';

  @override
  String get catalogNewProduct => 'New product';

  @override
  String get catalogEditProduct => 'Edit product';

  @override
  String catalogDeleteProductConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get catalogFieldProductName => 'Product name *';

  @override
  String get catalogFieldTicketName => 'Ticket name (optional)';

  @override
  String get catalogFieldTicketNameHint => 'Defaults to product name';

  @override
  String catalogFieldTicketNameHintWithName(String name) {
    return 'Defaults to \"$name\"';
  }

  @override
  String get catalogFieldPvp => 'RRP (price incl. VAT) *';

  @override
  String get catalogFieldIvaType => 'VAT type *';

  @override
  String get catalogFieldCategory => 'Category (optional)';

  @override
  String get catalogFieldBarcode => 'Barcode (optional)';

  @override
  String get catalogFilterByCategory => 'Filter by category';

  @override
  String get catalogAllCategories => 'All categories';

  @override
  String get catalogNoCategory => 'No category';

  @override
  String get catalogIvaGeneral => '21% VAT (General)';

  @override
  String get catalogIvaReducido => '10% VAT (Reduced)';

  @override
  String get catalogIvaSuperreducido => '4% VAT (Super-reduced)';

  @override
  String get catalogIvaExento => 'Exempt (0%)';

  @override
  String get catalogTakePhoto => 'Take photo';

  @override
  String get catalogChooseGallery => 'Choose from gallery';

  @override
  String get catalogRemoveImage => 'Remove image';

  @override
  String catalogTicketLabel(String name) {
    return 'Ticket: $name';
  }

  @override
  String get catalogValidationPriceRequired => 'Price required';

  @override
  String get catalogValidationPricePositive => 'Must be greater than 0';

  @override
  String get invoiceVerifactuLabel => 'VERI*FACTU';

  @override
  String invoiceHashFingerprint(String hash) {
    return 'Hash: $hash';
  }

  @override
  String get invoiceVerificationQr => 'Verification QR code';

  @override
  String get invoiceTypeR1Full => 'Corrective (R1)';

  @override
  String get invoiceTypeR5Full => 'Corrective (R5)';

  @override
  String get invoiceVoided => 'This invoice has been voided';

  @override
  String get invoiceCorrected =>
      'This invoice has been corrected by a rectificativa';

  @override
  String get invoicePayment => 'Payment';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentCard => 'Card';

  @override
  String get invoicePrint => 'Print';

  @override
  String get invoiceRectify => 'Rectify';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentChange => 'Change';

  @override
  String paymentConfirmChange(String change) {
    return 'Confirm — Change: $change€';
  }

  @override
  String get paymentEnterAmount => 'Enter amount';

  @override
  String get paymentCardPayment => 'Card payment';

  @override
  String get paymentConfirmCard => 'Confirm card payment';

  @override
  String get paymentRemaining => 'Remaining';

  @override
  String get paymentSplit => 'Split';

  @override
  String get paymentConfirmSplit => 'Confirm split payment';

  @override
  String get paymentEnterAmountAbove => 'Enter amount above';

  @override
  String paymentAddMethod(String method, String amount) {
    return 'Add $method $amount€';
  }

  @override
  String get paymentExact => 'Exact';

  @override
  String get paymentRest => 'Rest';

  @override
  String get paymentCashTendered => 'Cash tendered';

  @override
  String get paymentCashAmount => 'Cash amount';

  @override
  String get paymentCardAmount => 'Card amount';

  @override
  String get paymentCardInstruction => 'Present the card to the terminal';

  @override
  String get rectificativaTitle => 'Rectificativa';

  @override
  String get rectificativaCorrectingInvoice => 'Correcting invoice';

  @override
  String get rectificativaChooseMethod => 'Choose correction method';

  @override
  String get rectificativaChooseMethodDesc =>
      'Select how the rectificativa will correct the original invoice.';

  @override
  String get rectificativaSustitution => 'By Replacement';

  @override
  String get rectificativaSustitutionDesc =>
      'Replace the entire invoice with corrected line items. Use this when quantities or prices need to be updated.';

  @override
  String get rectificativaDiferencias => 'By Differences';

  @override
  String get rectificativaDiferenciasDesc =>
      'Record only the adjustment amount (positive or negative). Use this for a price correction or surcharge.';

  @override
  String get rectificativaSelect => 'Select';

  @override
  String get rectificativaNewTotal => 'New total';

  @override
  String get rectificativaContinue => 'Continue to confirmation';

  @override
  String get rectificativaQty => 'Qty';

  @override
  String get rectificativaUnitPrice => 'Unit price (€)';

  @override
  String get rectificativaIva => 'VAT';

  @override
  String rectificativaLineTotal(String total) {
    return 'Line total: $total €';
  }

  @override
  String get rectificativaEnterAdjustment => 'Enter adjustment';

  @override
  String get rectificativaAdjustmentDesc =>
      'Enter a negative amount for a refund, positive for a surcharge.';

  @override
  String get rectificativaDescription => 'Description (optional)';

  @override
  String get rectificativaDescriptionHint => 'e.g. Price correction';

  @override
  String get rectificativaAmount => 'Amount (€)';

  @override
  String get rectificativaAmountHint => 'e.g. -5.00 or 3.50';

  @override
  String get rectificativaRefund => 'Refund';

  @override
  String get rectificativaSurcharge => 'Surcharge';

  @override
  String get rectificativaIvaType => 'VAT type';

  @override
  String get rectificativaConfirmTitle => 'Confirm rectificativa';

  @override
  String get rectificativaConfirmDesc => 'Review the details before issuing.';

  @override
  String get rectificativaOriginalInvoice => 'Original invoice';

  @override
  String get rectificativaType => 'Type';

  @override
  String get rectificativaMethod => 'Method';

  @override
  String get rectificativaSeriesPrefix => 'Series prefix';

  @override
  String get rectificativaLineItems => 'Line items';

  @override
  String get rectificativaIssue => 'Issue Rectificativa';

  @override
  String get invoiceTypeR1Label => 'R1 — Corrective';

  @override
  String get invoiceTypeR5Label => 'R5 — Simplified corrective';

  @override
  String get hashChainWarningTitle => 'Hash Chain Warning';

  @override
  String hashChainWarningBody(String count) {
    return 'Invoice chain integrity issue detected in $count series. Please contact support.';
  }

  @override
  String get ok => 'OK';

  @override
  String get catalogCategoryPreview => 'Category';

  @override
  String get posF1ClientRequired =>
      'Total exceeds €3,000. A client is required for F1 invoice.';

  @override
  String get validationInvalidNif => 'Invalid NIF/CIF/NIE';

  @override
  String get validationInvalidInvoiceSeries => 'Invalid invoice series';

  @override
  String get validationInvalidPostalCode => 'Invalid postal code';

  @override
  String get validationPostalCodeProvinceMismatch =>
      'Postal code doesn\'t match province';

  @override
  String validationMaxLength(String max) {
    return 'Maximum $max characters';
  }

  @override
  String validationMaxDecimals(String max) {
    return 'Maximum $max decimals';
  }

  @override
  String get validationPositiveAmount => 'Must be greater than 0';

  @override
  String get posComplementsBasePrice => 'Base price';

  @override
  String get posComplementsExtrasTotal => 'Extras total';

  @override
  String get posComplementsNoExtras => 'No extras';

  @override
  String get posComplementsAdd => 'Add';

  @override
  String get posAdHocTitle => 'Custom item';

  @override
  String get posAdHocName => 'Name';

  @override
  String get posAdHocPrice => 'Price (PVP)';

  @override
  String get posAdHocIvaType => 'IVA type';

  @override
  String get catalogComplementsTitle => 'Complements';

  @override
  String get catalogComplementsEmpty => 'No complements';

  @override
  String get catalogComplementAdd => 'Add complement';

  @override
  String get catalogComplementNew => 'New complement';

  @override
  String get catalogComplementEdit => 'Edit complement';

  @override
  String get catalogComplementName => 'Name';

  @override
  String get catalogComplementTicketName => 'Ticket name';

  @override
  String get catalogComplementPrice => 'Price';

  @override
  String catalogComplementDeleteConfirm(String name) {
    return 'Delete complement $name?';
  }

  @override
  String get errorGeneric => 'Unexpected error';

  @override
  String get errorClientNameEmpty => 'Name is required';

  @override
  String get errorEmailEmpty => 'Email is required';

  @override
  String get errorEmailInvalidFormat => 'Invalid email format';

  @override
  String get errorPhoneEmpty => 'Phone is required';

  @override
  String get errorPhoneInvalidFormat => 'Invalid Spanish phone';

  @override
  String get errorTaxIdEmpty => 'Tax ID is required';

  @override
  String get errorTaxIdInvalidNif => 'Invalid NIF';

  @override
  String get errorTaxIdInvalidNie => 'Invalid NIE';

  @override
  String get errorTaxIdInvalidCif => 'Invalid CIF';

  @override
  String get posNoProductsGlobal =>
      'No products yet. Go to Catalog to create your first one.';

  @override
  String get posGoToCatalog => 'Go to Catalog';

  @override
  String get posConfirmClearOrder => 'Clear all items from this order?';

  @override
  String get posConfirmDeleteOrder => 'Delete this order and all its items?';

  @override
  String get confirm => 'Confirm';

  @override
  String get catalogCategoryCreated => 'Category created';

  @override
  String get catalogCategoryUpdated => 'Category updated';

  @override
  String get catalogCategoryDeleted => 'Category deleted';

  @override
  String get catalogProductCreated => 'Product created';

  @override
  String get catalogProductUpdated => 'Product updated';

  @override
  String get catalogProductDeleted => 'Product deleted';

  @override
  String get clientCreated => 'Client created';

  @override
  String get clientUpdated => 'Client updated';

  @override
  String get clientDeleted => 'Client deleted';

  @override
  String get hintRazonSocial => 'e.g. Laura\'s Salon Ltd';

  @override
  String get hintNombreComercial => 'e.g. Laura\'s Salon';

  @override
  String get hintStreet => 'e.g. 5 Main Street';

  @override
  String get hintPostalCode => 'e.g. 28001';

  @override
  String get hintCity => 'e.g. Madrid';

  @override
  String get hintClientName => 'e.g. John Smith';

  @override
  String get hintClientNif => 'e.g. 12345678Z';

  @override
  String get hintClientEmail => 'e.g. email@example.com';

  @override
  String get hintClientPhone => 'e.g. 612345678';

  @override
  String get hintCategoryName => 'e.g. Haircuts';

  @override
  String get hintProductName => 'e.g. Men\'s haircut';

  @override
  String get hintPvp => 'e.g. 15.00';

  @override
  String get hintBarcode => 'e.g. 8423456789012';

  @override
  String get hintComplementName => 'e.g. Hair dye';

  @override
  String get hintComplementTicketName => 'e.g. DYE';

  @override
  String get hintComplementPrice => 'e.g. 5.00';

  @override
  String get hintAdHocName => 'e.g. Special service';

  @override
  String get hintAdHocPrice => 'e.g. 10.00';

  @override
  String get syncAeatTitle => 'AEAT Sync';

  @override
  String get syncPending => 'Pending';

  @override
  String get syncFailed => 'Failed';

  @override
  String get syncAllSynced => 'All invoices synced with AEAT';

  @override
  String syncSubmissionsPending(String count) {
    return '$count submissions pending';
  }

  @override
  String syncInvoiceLabel(String id) {
    return 'Invoice: $id';
  }

  @override
  String syncRejected(String error) {
    return 'Rejected: $error';
  }

  @override
  String syncFailedAttempts(String count) {
    return 'Failed after $count attempts';
  }

  @override
  String get syncError => 'Error';

  @override
  String get devicesTitle => 'Devices';

  @override
  String get devicesPairingCode => 'Pairing code';

  @override
  String get devicesGenerateCode => 'Generate new code';

  @override
  String get devicesLastSeenNow => 'now';

  @override
  String devicesLastSeenMinutes(String count) {
    return '${count}m ago';
  }

  @override
  String devicesLastSeenHours(String count) {
    return '${count}h ago';
  }

  @override
  String devicesLastSeenDays(String count) {
    return '${count}d ago';
  }

  @override
  String devicesSeenLabel(String time) {
    return 'Seen: $time';
  }

  @override
  String get devicesRoleManager => 'Manager';

  @override
  String get devicesRoleTerminal => 'Terminal';

  @override
  String get devicesRevoke => 'Revoke';

  @override
  String get pairingTitle => 'Join network';

  @override
  String get pairingSearchingHub => 'Searching for main terminal...';

  @override
  String pairingHubFound(String host) {
    return 'Found: $host';
  }

  @override
  String get pairingHubNotFound => 'No active POS found on the network';

  @override
  String get pairingCodeHint => 'Code (6 digits)';

  @override
  String get pairingConnect => 'Connect';

  @override
  String get pairingRetry => 'Retry';

  @override
  String get pairingInvalidCode => 'Invalid or expired code';

  @override
  String get enrollmentTitle => 'How is this device?';

  @override
  String get enrollmentHubTitle => 'This is the main POS';

  @override
  String get enrollmentHubSubtitle => 'Manages catalog and sync';

  @override
  String get enrollmentTerminalTitle => 'Connect to an existing POS';

  @override
  String get enrollmentTerminalSubtitle => 'Uses data from the main POS';

  @override
  String get initialSyncTitle => 'Syncing...';

  @override
  String get initialSyncMessage => 'Downloading data from main POS...';

  @override
  String get initialSyncTimeout => 'Could not connect to main POS';

  @override
  String get initialSyncRetry => 'Retry';
}
