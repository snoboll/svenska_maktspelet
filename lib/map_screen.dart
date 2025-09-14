import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:svenska_maktspelet/audio_manager.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_maps/maps.dart';
import 'dart:convert';

import 'package:svenska_maktspelet/game_state.dart';
import 'package:svenska_maktspelet/party_selection_screen.dart';

class MapScreen extends StatefulWidget {
  final PartyLeader playerLeader;

  const MapScreen({super.key, required this.playerLeader});

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with SingleTickerProviderStateMixin {
  late MapShapeSource _shapeSource;
  late List<Province> _provinces;
  int? _selectedIndex;
  final AudioManager _audioManager = AudioManager();
  final GameState _gameState = GameState();
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _provinces = [];
    _shapeSource = const MapShapeSource.asset(
      'maps/sweden-provinces.geojson',
      shapeDataField: 'name',
    );
    _loadJson();
    _gameState.setPlayerParty(widget.playerLeader.party);

    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadJson() async {
    final String geoJsonString = await rootBundle.loadString(
      'maps/sweden-provinces.geojson',
    );
    final geoJson = json.decode(geoJsonString);
    final features = geoJson['features'] as List;

    final String dataJsonString = await rootBundle.loadString(
      'data/province_data.json',
    );
    final dataJson = json.decode(dataJsonString);
    final provinceData = dataJson['provinces'] as List;

    setState(() {
      _provinces =
          features.map((feature) {
            final provinceName = feature['properties']['name'];
            final data = provinceData.firstWhere(
              (p) => p['name'] == provinceName,
              orElse: () => null,
            );
            return Province.fromJson(feature['properties'], data);
          }).toList();

      _shapeSource = MapShapeSource.asset(
        'maps/sweden-provinces.geojson',
        shapeDataField: 'name',
        dataCount: _provinces.length,
        primaryValueMapper: (int index) => _provinces[index].name,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Välj ett landskap'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              _audioManager.isMuted ? Icons.volume_off : Icons.volume_up,
            ),
            onPressed: () {
              setState(() {
                _audioManager.toggleMute();
              });
            },
          ),
          Builder(
            builder:
                (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(context).openEndDrawer();
                  },
                ),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundImage: AssetImage(widget.playerLeader.imagePath),
                    radius: 30,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.playerLeader.name,
                    style: const TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ],
              ),
            ),
            ListTile(title: const Text('Opinionsläge')),
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return SfCircularChart(
                  series: <CircularSeries>[
                    DoughnutSeries<Party, String>(
                      dataSource: _gameState.parties,
                      xValueMapper: (Party data, _) => data.abbreviation,
                      yValueMapper:
                          (Party data, _) => data.mandates * _animation.value,
                      pointColorMapper: (Party data, _) => data.color,
                      dataLabelMapper:
                          (Party data, _) =>
                              '${data.abbreviation}\n${(data.mandates * _animation.value).toStringAsFixed(0)}',
                      dataLabelSettings: const DataLabelSettings(
                        isVisible: true,
                        labelPosition: ChartDataLabelPosition.outside,
                        connectorLineSettings: ConnectorLineSettings(
                          type: ConnectorType.curve,
                          length: '25%',
                        ),
                      ),
                      startAngle: 270,
                      endAngle: 90,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      body:
          _provinces.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(8.0),
                child: SfMaps(
                  layers: <MapLayer>[
                    MapShapeLayer(
                      source: _shapeSource,
                      selectedIndex: _selectedIndex ?? -1,
                      selectionSettings: const MapSelectionSettings(
                        color: Color(0xFFFFCD00), // Swedish Yellow
                        strokeColor: Color(0xFF006AA7), // Swedish Blue
                        strokeWidth: 2,
                      ),
                      onSelectionChanged: (int index) {
                        setState(() {
                          _selectedIndex = index;
                          _showProvinceDetails(_provinces[index]);
                        });
                      },
                    ),
                  ],
                ),
              ),
    );
  }

  void _showProvinceDetails(Province province) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                province.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text('Folkmängd: ${province.population}'),
              const SizedBox(height: 4),
              Text('Mandatvärde: ${province.mandates}'),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  final result = _gameState.campaignInProvince(province.name);
                  Navigator.pop(context); // Close the bottom sheet
                  _showCampaignResult(result);
                },
                child: const Text('Kampanj!'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCampaignResult(String result) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Kampanjresultat'),
          content: Text(result),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

class Province {
  final String name;
  final int population;
  final int mandates;

  Province({
    required this.name,
    required this.population,
    required this.mandates,
  });

  factory Province.fromJson(
    Map<String, dynamic> geoJson,
    Map<String, dynamic>? dataJson,
  ) {
    return Province(
      name: geoJson['name'] as String,
      population: dataJson?['population'] as int? ?? 0,
      mandates: dataJson?['mandates'] as int? ?? 0,
    );
  }
}
