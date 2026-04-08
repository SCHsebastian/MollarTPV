import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:feature_client/src/presentation/pages/client_list_page.dart';
import 'package:feature_client/src/presentation/pages/client_picker_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// Route constants and builders for the client feature.
abstract final class ClientRoutes {
  static const String basePath = '/clients';
  static const String baseName = 'clients';

  static const String selectPath = '/clients/select';
  static const String selectName = 'client_select';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: baseName,
          pageBuilder: (context, state) => NoTransitionPage<void>(
            key: state.pageKey,
            child: BlocProvider(
              create: (_) => GetIt.instance<ClientBloc>()
                ..add(const ClientsLoadRequested()),
              child: const ClientListPage(),
            ),
          ),
        ),
        GoRoute(
          path: selectPath,
          name: selectName,
          pageBuilder: (context, state) => NoTransitionPage<void>(
            key: state.pageKey,
            child: BlocProvider(
              create: (_) => GetIt.instance<ClientBloc>()
                ..add(const ClientsLoadRequested()),
              child: const ClientPickerPage(),
            ),
          ),
        ),
      ];
}
