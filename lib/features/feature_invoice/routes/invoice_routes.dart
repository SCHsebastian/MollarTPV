import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_detail_page.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_list_page.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/issue_invoice_page.dart';

/// Route definitions for the invoice feature.
///
/// Each feature exposes its routes as a static list of [RouteBase].
/// The app shell collects these and registers them in the root [GoRouter].
/// Features NEVER import other features — cross-feature navigation
/// is done exclusively via named routes / path URIs.
abstract final class InvoiceRoutes {
  /// Base path for all invoice-related screens.
  static const String basePath = '/invoice';

  /// Named route for the "Issue Invoice" screen.
  static const String issueInvoiceName = 'issue_invoice';

  /// Named route for the "Invoice History" screen.
  static const String invoiceHistoryName = 'invoice_history';

  /// Named route for the "Invoice Detail" screen.
  static const String invoiceDetailName = 'invoice_detail';

  /// Route definitions to be registered by the app router.
  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: issueInvoiceName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) => GetIt.instance<InvoiceBloc>(),
              child: const IssueInvoicePage(),
            );
          },
          routes: [
            GoRoute(
              path: 'history',
              name: invoiceHistoryName,
              builder: (context, state) {
                return BlocProvider(
                  create: (_) => GetIt.instance<InvoiceListBloc>()
                    ..add(const FetchInvoicesEvent()),
                  child: const InvoiceListPage(),
                );
              },
              routes: [
                GoRoute(
                  path: ':id',
                  name: invoiceDetailName,
                  builder: (context, state) {
                    final invoiceId = state.pathParameters['id']!;
                    return BlocProvider(
                      create: (_) =>
                          GetIt.instance<InvoiceDetailBloc>()
                            ..add(FetchInvoiceEvent(invoiceId)),
                      child: InvoiceDetailPage(
                        invoiceId: invoiceId,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ];
}
