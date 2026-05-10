import 'package:flutter/material.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';

class ChargingStation {
  final String id;
  final String name;
  final String type;
  final String status;
  final String distance;
  final LatLng position;

  ChargingStation({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.distance,
    required this.position,
  });
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  KakaoMapController? mapController;
  final TextEditingController searchController = TextEditingController();

  final LatLng center = LatLng(36.1195, 128.3446);

  bool showFast = true;
  bool showSlow = true;
  bool showAvailableOnly = false;

  String searchText = '';

  late ChargingStation selectedStation;

  final List<ChargingStation> stations = [
    ChargingStation(
      id: '1',
      name: '구미시청 전기차 충전소',
      type: '급속',
      status: '사용 가능',
      distance: '현재 위치에서 약 1.2km',
      position: LatLng(36.1195, 128.3446),
    ),
    ChargingStation(
      id: '2',
      name: '구미역 공영주차장 충전소',
      type: '완속',
      status: '사용 중',
      distance: '현재 위치에서 약 2.1km',
      position: LatLng(36.1284, 128.3316),
    ),
    ChargingStation(
      id: '3',
      name: '금오산 주차장 충전소',
      type: '급속',
      status: '사용 가능',
      distance: '현재 위치에서 약 3.5km',
      position: LatLng(36.1086, 128.3189),
    ),
    ChargingStation(
      id: '4',
      name: '구미종합터미널 충전소',
      type: '완속',
      status: '사용 가능',
      distance: '현재 위치에서 약 2.7km',
      position: LatLng(36.1143, 128.3435),
    ),
  ];

  List<ChargingStation> get filteredStations {
    return stations.where((station) {
      final typeMatch =
          (showFast && station.type == '급속') ||
          (showSlow && station.type == '완속');

      final statusMatch =
          !showAvailableOnly || station.status == '사용 가능';

      final searchMatch =
          searchText.isEmpty || station.name.contains(searchText);

      return typeMatch && statusMatch && searchMatch;
    }).toList();
  }

  List<Marker> get markers {
    return filteredStations.map((station) {
      return Marker(
        markerId: station.id,
        latLng: station.position,
      );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    selectedStation = stations.first;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void updateSelectedStation() {
    final list = filteredStations;

    if (list.isEmpty) return;

    final stillVisible = list.any((item) => item.id == selectedStation.id);

    if (!stillVisible) {
      selectedStation = list.first;
    }
  }

  void selectStationByMarkerId(String markerId) {
    final station = stations.firstWhere(
      (item) => item.id == markerId,
      orElse: () => selectedStation,
    );

    setState(() {
      selectedStation = station;
    });
  }

  void clearSearch() {
    setState(() {
      searchText = '';
      searchController.clear();
      updateSelectedStation();
    });
  }

  @override
  Widget build(BuildContext context) {
    updateSelectedStation();

    final visibleStations = filteredStations;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F2),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchText = value.trim();
                    updateSelectedStation();
                  });
                },
                decoration: InputDecoration(
                  hintText: '충전소 또는 목적지 검색',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchText.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: clearSearch,
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('급속'),
                    selected: showFast,
                    onSelected: (value) {
                      setState(() {
                        showFast = value;
                        updateSelectedStation();
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('완속'),
                    selected: showSlow,
                    onSelected: (value) {
                      setState(() {
                        showSlow = value;
                        updateSelectedStation();
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('사용 가능'),
                    selected: showAvailableOnly,
                    onSelected: (value) {
                      setState(() {
                        showAvailableOnly = value;
                        updateSelectedStation();
                      });
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                margin: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: KakaoMap(
                    center: center,
                    currentLevel: 7,
                    markers: markers,
                    onMapCreated: (controller) {
                      mapController = controller;
                    },
                    onMarkerTap: (markerId, latLng, zoomLevel) {
                      selectStationByMarkerId(markerId);
                    },
                  ),
                ),
              ),
            ),

            if (visibleStations.isEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Text('조건에 맞는 충전소가 없습니다.'),
              )
            else
              Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedStation.name,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${selectedStation.type} 충전기 · ${selectedStation.status}',
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      selectedStation.distance,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}