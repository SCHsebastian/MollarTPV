import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_detail_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_detail_page.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/invoice_list_page.dart';

abstract final class InvoiceRoutes {
  static const String basePath = '/history';
  static const String invoiceHistoryName = 'invoice_history';
  static const String invoiceDetailName = 'invoice_detail';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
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
                  create: (_) => GetIt.instance<InvoiceDetailBloc>()
                    ..add(FetchInvoiceEvent(invoiceId)),
                  child: InvoiceDetailPage(invoiceId: invoiceId),
                );
              },
            ),
          ],
        ),
      ];
}
