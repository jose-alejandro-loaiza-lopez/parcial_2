import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../services/accidente_service.dart';
import '../models/estadisticas_model.dart';
import '../isolates/accidentes_isolate.dart';

/// Vista de estadísticas con 4 gráficas generadas con fl_chart
class EstadisticasView extends StatefulWidget {
  const EstadisticasView({super.key});

  @override
  State<EstadisticasView> createState() => _EstadisticasViewState();
}

class _EstadisticasViewState extends State<EstadisticasView> {
  final AccidenteService _service = AccidenteService();

  bool _isLoading = true;
  EstadisticasAccidentes? _estadisticas;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // 1. Cargar datos con Dio
      final registros = await _service.fetchAccidentes();

      // 2. Procesar con Isolate
      final resultado = await computarEstadisticas(registros);

      if (mounted) {
        setState(() {
          _estadisticas = EstadisticasAccidentes.fromMap(resultado);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // Colores para las gráficas
  static const _chartColors = [
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF10B981),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF06B6D4),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas de Accidentes'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: _error != null
          ? _buildErrorState(theme)
          : _isLoading
              ? _buildLoadingSkeleton()
              : _buildContent(theme),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(Icons.error_outline, size: 48, color: Color(0xFFDC2626)),
            ),
            const SizedBox(height: 20),
            Text(
              'Error al cargar datos',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Skeletonizer(
      enabled: true,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildChartContainer(
            title: 'Distribución por Clase',
            child: const SizedBox(height: 220),
          ),
          const SizedBox(height: 20),
          _buildChartContainer(
            title: 'Distribución por Gravedad',
            child: const SizedBox(height: 220),
          ),
          const SizedBox(height: 20),
          _buildChartContainer(
            title: 'Top 5 Barrios',
            child: const SizedBox(height: 220),
          ),
          const SizedBox(height: 20),
          _buildChartContainer(
            title: 'Distribución por Día',
            child: const SizedBox(height: 220),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    final stats = _estadisticas!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Total badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.analytics_rounded, color: theme.colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                '${stats.totalRegistros} registros procesados con Isolate',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 1. PieChart — Clase de accidente
        _buildChartContainer(
          title: 'Distribución por Clase de Accidente',
          child: SizedBox(
            height: 240,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 45,
                sections: _buildPieSections(stats.porClaseAccidente),
              ),
            ),
          ),
          legend: stats.porClaseAccidente,
        ),
        const SizedBox(height: 20),

        // 2. BarChart — Gravedad
        _buildChartContainer(
          title: 'Distribución por Gravedad',
          child: SizedBox(
            height: 240,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxValue(stats.porGravedad) * 1.2,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final key = stats.porGravedad.keys.elementAt(group.x.toInt());
                      return BarTooltipItem(
                        '$key\n${rod.toY.toInt()}',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        final keys = stats.porGravedad.keys.toList();
                        if (value.toInt() < keys.length) {
                          return SideTitleWidget(
                            meta: meta,
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: Text(
                                keys[value.toInt()],
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox.shrink();
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            _formatNumber(value.toInt()),
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(color: Colors.grey.shade200, strokeWidth: 1);
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: _buildBarGroups(stats.porGravedad),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 3. BarChart — Top 5 Barrios
        _buildChartContainer(
          title: 'Top 5 Barrios con más Accidentes',
          child: SizedBox(
            height: 260,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxValue(stats.topBarrios) * 1.2,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final key = stats.topBarrios.keys.elementAt(group.x.toInt());
                      return BarTooltipItem(
                        '$key\n${rod.toY.toInt()}',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 80,
                      getTitlesWidget: (value, meta) {
                        final keys = stats.topBarrios.keys.toList();
                        if (value.toInt() < keys.length) {
                          return SideTitleWidget(
                            meta: meta,
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: Text(
                                keys[value.toInt()].length > 15
                                    ? '${keys[value.toInt()].substring(0, 15)}…'
                                    : keys[value.toInt()],
                                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w500),
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox.shrink();
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            _formatNumber(value.toInt()),
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(color: Colors.grey.shade200, strokeWidth: 1);
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: _buildBarGroups(stats.topBarrios),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 4. PieChart — Día de la semana
        _buildChartContainer(
          title: 'Distribución por Día de la Semana',
          child: SizedBox(
            height: 240,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 45,
                sections: _buildPieSections(stats.porDiaSemana),
              ),
            ),
          ),
          legend: stats.porDiaSemana,
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildChartContainer({
    required String title,
    required Widget child,
    Map<String, int>? legend,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          child,
          if (legend != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: legend.entries.toList().asMap().entries.map((entry) {
                final colorIdx = entry.key % _chartColors.length;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _chartColors[colorIdx],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${entry.value.key} (${entry.value.value})',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(Map<String, int> data) {
    final total = data.values.fold(0, (a, b) => a + b);
    return data.entries.toList().asMap().entries.map((entry) {
      final colorIdx = entry.key % _chartColors.length;
      final percentage = (entry.value.value / total * 100);
      return PieChartSectionData(
        color: _chartColors[colorIdx],
        value: entry.value.value.toDouble(),
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 55,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<BarChartGroupData> _buildBarGroups(Map<String, int> data) {
    return data.entries.toList().asMap().entries.map((entry) {
      final colorIdx = entry.key % _chartColors.length;
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value.value.toDouble(),
            color: _chartColors[colorIdx],
            width: 28,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
        ],
      );
    }).toList();
  }

  double _getMaxValue(Map<String, int> data) {
    if (data.isEmpty) return 100;
    return data.values.fold(0, (a, b) => a > b ? a : b).toDouble();
  }

  String _formatNumber(int value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    }
    return value.toString();
  }
}
