import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_event.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_event.dart';
import 'package:feature_invoice/src/presentation/pages/invoice_detail_page.dart';
import 'package:feature_invoice/src/presentation/pages/invoice_list_page.dart';
import 'package:feature_invoice/src/presentation/pages/rectificativa_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

abstract final class InvoiceRoutes {
  static const String basePath = '/history';
  static const String invoiceHistoryName = 'invoice_history';
  static const String invoiceDetailName = 'invoice_detail';
  static const String rectificativaName = 'invoice_rectificativa';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: invoiceHistoryName,
          pageBuilder: (context, state) => NoTransitionPage<void>(
            key: state.pageKey,
            child: BlocProvider(
              create: (_) => GetIt.instance<InvoiceListBloc>()
                ..add(const FetchInvoicesEvent()),
              child: const InvoiceListPage(),
            ),
          ),
          routes: [
            GoRoute(
              path: ':id',
              name: invoiceDetailName,
              pageBuilder: (context, state) {
                final invoiceId = state.pathParameters['id']!;
                return NoTransitionPage<void>(
                  key: state.pageKey,
                  child: BlocProvider(
                    create: (_) => GetIt.instance<InvoiceDetailBloc>()
                      ..add(FetchInvoiceEvent(invoiceId)),
                    child: InvoiceDetailPage(invoiceId: invoiceId),
                  ),
                );
              },
              routes: [
                GoRoute(
                  path: 'rectificativa',
                  name: rectificativaName,
                  builder: (context, state) {
                    final invoiceId = state.pathParameters['id']!;
                    return BlocProvider(
                      create: (_) => GetIt.instance<RectificativaBloc>()
                        ..add(RectificativaEvent.loadOriginal(invoiceId)),
                      child: RectificativaPage(invoiceId: invoiceId),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ];
}
