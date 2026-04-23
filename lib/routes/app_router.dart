import 'package:go_router/go_router.dart';
import '../views/dashboard_view.dart';
import '../views/estadisticas_view.dart';
import '../views/establecimientos_list_view.dart';
import '../views/establecimiento_detail_view.dart';
import '../views/establecimiento_form_view.dart';

/// Configuración de rutas con go_router
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'dashboard',
      builder: (context, state) => const DashboardView(),
    ),
    GoRoute(
      path: '/estadisticas',
      name: 'estadisticas',
      builder: (context, state) => const EstadisticasView(),
    ),
    GoRoute(
      path: '/establecimientos',
      name: 'establecimientos',
      builder: (context, state) => const EstablecimientosListView(),
    ),
    GoRoute(
      path: '/establecimientos/crear',
      name: 'establecimiento-crear',
      builder: (context, state) => const EstablecimientoFormView(),
    ),
    GoRoute(
      path: '/establecimientos/:id',
      name: 'establecimiento-detalle',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EstablecimientoDetailView(id: id);
      },
    ),
    GoRoute(
      path: '/establecimientos/:id/editar',
      name: 'establecimiento-editar',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EstablecimientoFormView(id: id);
      },
    ),
  ],
);
