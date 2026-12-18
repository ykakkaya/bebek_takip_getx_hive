import 'dart:io';
import 'dart:ui' as ui;
import 'package:bebek_takip/data/who_data.dart';
import 'package:bebek_takip/models/baby_models.dart';
import 'package:bebek_takip/providers/baby_datetime_provider.dart';
import 'package:bebek_takip/providers/baby_provider.dart';
import 'package:bebek_takip/providers/gender_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:bebek_takip/providers/theme_provider.dart';

class _ChartData {
  final double x;
  final double y;
  _ChartData(this.x, this.y);
}

class GrafikPage extends StatefulWidget {
  const GrafikPage({super.key});

  @override
  State<GrafikPage> createState() => _GrafikPageState();
}

class _GrafikPageState extends State<GrafikPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<GlobalKey> _chartKeys = [GlobalKey(), GlobalKey(), GlobalKey()];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _shareChart(int index, String title) async {
    try {
      final boundary = _chartKeys[index].currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/chart_$index.png').create();
      await file.writeAsBytes(bytes);

      final box = _chartKeys[index].currentContext?.findRenderObject() as RenderBox?;

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: '👶 Bebeğimin $title Grafiği #BebekTakip',
          sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
        ),
      );
    } catch (e) {
      if (kDebugMode) print('Share error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final babyList = ref.watch(babyProvider);
        final birthDate = ref.watch(babyDateTimeProvider);
        final isBoy = ref.watch(genderProvider);

        final themeColor = ref.watch(themeProvider);

        return Column(
          children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('WHO Referans Değerleri',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                    _GenderToggle(isBoy: isBoy),
                  ],
                ),
              ),
              Container(
                color: themeColor.withAlpha(25),
                child: TabBar(
                  controller: _tabController,
                  labelColor: themeColor,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: themeColor,
                  tabs: const [
                    Tab(icon: Icon(Icons.monitor_weight_outlined), text: 'Kilo'),
                    Tab(icon: Icon(Icons.height_outlined), text: 'Boy'),
                    Tab(icon: Icon(Icons.circle_outlined), text: 'Baş'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _PercentileChart(
                      chartKey: _chartKeys[0],
                      title: 'Kilo (gr)',
                      babyList: babyList,
                      birthDate: birthDate,
                      getValue: (b) => b.weight,
                      whoData: WhoData.weight(isBoy),
                      lineColor: Colors.blue,
                      onShare: () => _shareChart(0, 'Kilo Gelişimi'),
                    ),
                    _PercentileChart(
                      chartKey: _chartKeys[1],
                      title: 'Boy (cm)',
                      babyList: babyList,
                      birthDate: birthDate,
                      getValue: (b) => b.height,
                      whoData: WhoData.height(isBoy),
                      lineColor: Colors.green,
                      onShare: () => _shareChart(1, 'Boy Gelişimi'),
                    ),
                    _PercentileChart(
                      chartKey: _chartKeys[2],
                      title: 'Baş Çevresi (cm)',
                      babyList: babyList,
                      birthDate: birthDate,
                      getValue: (b) => b.head,
                      whoData: WhoData.head(isBoy),
                      lineColor: Colors.orange,
                      onShare: () => _shareChart(2, 'Baş Çevresi Gelişimi'),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _GenderToggle extends ConsumerWidget {
  final bool isBoy;
  const _GenderToggle({required this.isBoy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => ref.read(genderProvider.notifier).toggle(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isBoy ? Colors.blue.shade100 : Colors.pink.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isBoy ? Colors.blue : Colors.pink,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isBoy ? Icons.male : Icons.female,
                size: 16, color: isBoy ? Colors.blue : Colors.pink),
            const SizedBox(width: 4),
            Text(
              isBoy ? 'Erkek' : 'Kız',
              style: TextStyle(
                color: isBoy ? Colors.blue : Colors.pink,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PercentileChart extends StatelessWidget {
  final GlobalKey chartKey;
  final String title;
  final List<Baby> babyList;
  final DateTime? birthDate;
  final double Function(Baby) getValue;
  final List<WhoPoint> whoData;
  final Color lineColor;
  final VoidCallback onShare;

  const _PercentileChart({
    required this.chartKey,
    required this.title,
    required this.babyList,
    required this.birthDate,
    required this.getValue,
    required this.whoData,
    required this.lineColor,
    required this.onShare,
  });

  List<_ChartData> get _babyPoints {
    if (birthDate == null) return [];
    return babyList.map((b) {
      final age = WhoData.ageInMonths(birthDate!, b.time);
      return _ChartData(age, getValue(b));
    }).toList();
  }

  List<_ChartData> _whoLine(double Function(WhoPoint) pick) {
    return whoData.map((p) {
      double value = pick(p);
      if (title.contains('Kilo')) {
        value *= 1000;
      }
      return _ChartData(p.month, value);
    }).toList();
  }

  double get _maxX {
    final babyMaxAge = _babyPoints.isEmpty
        ? 0.0
        : _babyPoints.map((p) => p.x).reduce((a, b) => a > b ? a : b);
    return (babyMaxAge + 3).clamp(12.0, 60.0);
  }

  @override
  Widget build(BuildContext context) {
    final babyPoints = _babyPoints;
    final maxX = _maxX;

    return Stack(
      children: [
        RepaintBoundary(
          key: chartKey,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(4, 30, 8, 8),
            child: SfCartesianChart(
              title: ChartTitle(
                  text: title,
                  textStyle:
                      const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              legend: const Legend(
                isVisible: true,
                position: LegendPosition.bottom,
                overflowMode: LegendItemOverflowMode.scroll,
                textStyle: TextStyle(fontSize: 11),
              ),
              tooltipBehavior: TooltipBehavior(enable: true),
              primaryXAxis: NumericAxis(
                title: const AxisTitle(text: 'Yaş (ay)'),
                minimum: 0,
                maximum: maxX,
                interval: maxX <= 12 ? 1 : (maxX <= 24 ? 3 : 6),
              ),
              primaryYAxis: NumericAxis(
                title: AxisTitle(text: title),
              ),
              series: <CartesianSeries>[
                SplineSeries<_ChartData, double>(
                  name: 'WHO %3',
                  dataSource: _whoLine((p) => p.p3),
                  xValueMapper: (d, _) => d.x,
                  yValueMapper: (d, _) => d.y,
                  color: Colors.red.shade300,
                  dashArray: const [6, 4],
                  width: 1.2,
                  legendIconType: LegendIconType.horizontalLine,
                ),
                SplineSeries<_ChartData, double>(
                  name: 'WHO %50',
                  dataSource: _whoLine((p) => p.p50),
                  xValueMapper: (d, _) => d.x,
                  yValueMapper: (d, _) => d.y,
                  color: Colors.green.shade400,
                  dashArray: const [6, 4],
                  width: 1.5,
                  legendIconType: LegendIconType.horizontalLine,
                ),
                SplineSeries<_ChartData, double>(
                  name: 'WHO %97',
                  dataSource: _whoLine((p) => p.p97),
                  xValueMapper: (d, _) => d.x,
                  yValueMapper: (d, _) => d.y,
                  color: Colors.blue.shade300,
                  dashArray: const [6, 4],
                  width: 1.2,
                  legendIconType: LegendIconType.horizontalLine,
                ),
                if (babyPoints.isNotEmpty)
                  LineSeries<_ChartData, double>(
                    name: 'Bebek',
                    dataSource: babyPoints,
                    xValueMapper: (d, _) => d.x,
                    yValueMapper: (d, _) => d.y,
                    color: lineColor,
                    width: 2.5,
                    markerSettings: const MarkerSettings(
                      isVisible: true,
                      height: 8,
                      width: 8,
                    ),
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(fontSize: 10),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 16,
          child: IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.blue, size: 22),
            onPressed: onShare,
            tooltip: 'Grafiği Paylaş',
          ),
        ),
      ],
    );
  }
}
