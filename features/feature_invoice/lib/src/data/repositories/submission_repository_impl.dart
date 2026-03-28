import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/data/services/submission_queue_manager.dart';
import 'package:feature_invoice/src/data/services/xml_generation_service.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:uuid/uuid.dart';

enum SubmissionValidationError { businessConfigRequired }

class SubmissionRepositoryImpl implements SubmissionRepository {
  SubmissionRepositoryImpl({
    required InvoiceDao invoiceDao,
    required XmlGenerationService xmlService,
    required BusinessConfigRepository configRepository,
    required ClientRepository clientRepository,
    required SubmissionQueueManager queueManager,
  })  : _invoiceDao = invoiceDao,
        _xmlService = xmlService,
        _configRepository = configRepository,
        _clientRepository = clientRepository,
        _queueManager = queueManager;

  final InvoiceDao _invoiceDao;
  final XmlGenerationService _xmlService;
  final BusinessConfigRepository _configRepository;
  final ClientRepository _clientRepository;
  final SubmissionQueueManager _queueManager;
  static const _uuid = Uuid();

  @override
  Future<Either<Failure, void>> queueInvoiceForSubmission(
    String invoiceId,
  ) async {
    try {
      // 1. Fetch invoice
      final invoiceRecord = await _invoiceDao.getInvoiceById(invoiceId);
      if (invoiceRecord == null) {
        return const Left(CacheFailure('Invoice not found'));
      }

      // 2. Fetch tax breakdowns
      final breakdowns =
          await _invoiceDao.getTaxBreakdownsByInvoiceId(invoiceId);

      // 3. Fetch hash data
      final hashRecord = await _invoiceDao.getHashByInvoiceId(invoiceId);
      if (hashRecord == null) {
        return const Left(CacheFailure('Invoice hash not found'));
      }

      // 4. Fetch business config
      final configResult = await _configRepository.getConfig();
      final config = configResult.fold(
        (f) => null,
        (c) => c,
      );
      if (config == null) {
        return const Left(
          ValidationFailure(SubmissionValidationError.businessConfigRequired),
        );
      }

      // 5. Fetch client if F1/R1
      String? clientNif;
      String? clientName;
      if (invoiceRecord.clientId != null) {
        final clientResult =
            await _clientRepository.getClientById(invoiceRecord.clientId!);
        clientResult.fold((_) {}, (client) {
          clientNif = client.nif.value;
          clientName = client.name.value;
        });
      }

      // 6. Fetch previous invoice data for Encadenamiento
      String? prevNif;
      String? prevSeries;
      DateTime? prevIssuedAt;
      if (hashRecord.previousHash != null) {
        final chain =
            await _invoiceDao.getFullChain(invoiceRecord.seriesPrefix);
        final prevIdx = chain
            .indexWhere((h) => h.currentHash == hashRecord.previousHash);
        if (prevIdx >= 0) {
          final prevHash = chain[prevIdx];
          prevNif = prevHash.nif;
          prevSeries = prevHash.seriesPrefix;
          final prevInvoice =
              await _invoiceDao.getInvoiceById(prevHash.invoiceId);
          prevIssuedAt = prevInvoice?.issuedAt;
        }
      }

      // 7. Build XML data and generate XML
      final xmlData = XmlInvoiceData(
        invoiceId: invoiceId,
        seriesPrefix: invoiceRecord.seriesPrefix,
        sequentialNumber: invoiceRecord.sequentialNumber,
        invoiceType: invoiceRecord.invoiceType.toUpperCase(),
        issuedAt: invoiceRecord.issuedAt,
        generatedAtIso: hashRecord.generatedAtIso,
        totalAmount: invoiceRecord.totalAmount,
        totalTax: invoiceRecord.totalTax,
        taxBreakdowns: breakdowns
            .map(
              (b) => XmlTaxBreakdown(
                ivaType: b.ivaType,
                tipoImpositivo: b.tipoImpositivo,
                baseImponible: b.baseImponible,
                cuotaRepercutida: b.cuotaIva,
              ),
            )
            .toList(),
        currentHash: hashRecord.currentHash,
        previousHash: hashRecord.previousHash,
        nif: config.nif.value,
        businessName: config.nombreRazon,
        softwareName: config.softwareName,
        softwareId: config.softwareId,
        softwareVersion: config.softwareVersion,
        installationNumber: config.installationNumber,
        clientNif: clientNif,
        clientName: clientName,
        prevInvoiceNif: prevNif,
        prevInvoiceSeriesPrefix: prevSeries,
        prevInvoiceIssuedAt: prevIssuedAt,
        rectifiedInvoiceId: invoiceRecord.rectifiedInvoiceId,
        correctionMethod: invoiceRecord.correctionMethod,
      );

      final xml = _xmlService.generateAlta(xmlData);

      // 8. Insert into pending_submissions
      await _invoiceDao.insertPendingSubmission(
        PendingSubmissionRecord(
          id: _uuid.v4(),
          invoiceId: invoiceId,
          xmlContent: xml,
          status: 'pending',
          attempts: 0,
          createdAt: DateTime.now(),
        ),
      );

      // 9. Trigger immediate queue processing
      await _queueManager.processNow();

      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to queue submission: $e'));
    }
  }

  @override
  Future<Either<Failure, SubmissionQueueStatus>> getQueueStatus() async {
    try {
      final counts = await _invoiceDao.getSubmissionCountsByStatus();
      return Right(SubmissionQueueStatus(
        pendingCount: (counts['pending'] ?? 0) + (counts['sent'] ?? 0),
        failedCount: counts['failed'] ?? 0,
        rejectedCount: counts['rejected'] ?? 0,
      ));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get queue status: $e'));
    }
  }

  @override
  Future<Either<Failure, List<SubmissionEntry>>> getSubmissions(
    List<SubmissionStatus> statuses,
  ) async {
    try {
      final statusStrings = statuses.map((s) => s.name).toList();
      final records =
          await _invoiceDao.getSubmissionsByStatus(statusStrings);
      return Right(
        records
            .map(
              (r) => SubmissionEntry(
                id: r.id,
                invoiceId: r.invoiceId,
                status: SubmissionStatus.values.byName(r.status),
                attempts: r.attempts,
                createdAt: r.createdAt,
                lastAttemptAt: r.lastAttemptAt,
                errorCode: r.errorCode,
                aeatCsv: r.aeatCsv,
              ),
            )
            .toList(),
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get submissions: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> retrySubmission(String submissionId) async {
    try {
      await _invoiceDao.updateSubmissionStatus(
        submissionId,
        status: 'pending',
      );
      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to retry submission: $e'));
    }
  }

  @override
  Stream<SubmissionQueueStatus> watchQueueStatus() async* {
    // Poll every 5 seconds for status changes
    while (true) {
      await Future<void>.delayed(const Duration(seconds: 5));
      final result = await getQueueStatus();
      final status = result.fold(
        (_) => const SubmissionQueueStatus(
          pendingCount: 0,
          failedCount: 0,
          rejectedCount: 0,
        ),
        (s) => s,
      );
      yield status;
    }
  }
}
