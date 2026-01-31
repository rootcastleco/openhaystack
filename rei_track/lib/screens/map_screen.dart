import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/tracker_service.dart';
import '../models/tracker.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  Tracker? _selectedTracker;

  @override
  Widget build(BuildContext context) {
    return Consumer<TrackerService>(
      builder: (context, service, _) {
        // Sadece tracker'ları al (telefon hariç) ve konum bilgisi olanları filtrele
        final trackers = service.trackersOnly
            .where((t) => t.latitude != null && t.longitude != null)
            .toList();

        if (trackers.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary.withOpacity(0.2),
                          Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                        ],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_off,
                      size: 60,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Konum Verisi Bulunamadı',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[300],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tracker konumlarını görmek için:\n\n'
                    '1. GoogleFindMyTools klasörüne gidin\n'
                    '2. python3 main.py çalıştırın\n'
                    '3. Tracker\'ı seçin ve konumu alın',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => service.refreshLocations(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Yenile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Harita merkezini hesapla
        final centerLat = trackers.map((t) => t.latitude!).reduce((a, b) => a + b) / trackers.length;
        final centerLng = trackers.map((t) => t.longitude!).reduce((a, b) => a + b) / trackers.length;

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(centerLat, centerLng),
                initialZoom: 14,
                onTap: (_, __) {
                  setState(() => _selectedTracker = null);
                },
              ),
              children: [
                // Koyu tema harita
                TileLayer(
                  urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.rootcastle.reitrack',
                ),
                // Tracker marker'ları
                MarkerLayer(
                  markers: trackers.map((tracker) {
                    final isSelected = _selectedTracker?.id == tracker.id;
                    return Marker(
                      point: LatLng(tracker.latitude!, tracker.longitude!),
                      width: isSelected ? 70 : 55,
                      height: isSelected ? 70 : 55,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedTracker = tracker);
                          _mapController.move(
                            LatLng(tracker.latitude!, tracker.longitude!),
                            15,
                          );
                        },
                        child: _buildMarker(tracker, isSelected),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            // Seçili cihaz bilgi kartı
            if (_selectedTracker != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: _buildInfoCard(_selectedTracker!),
              ),
            // Tüm cihazları gör butonu
            Positioned(
              top: 16,
              right: 16,
              child: Column(
                children: [
                  FloatingActionButton.small(
                    heroTag: 'fitAll',
                    onPressed: () => _fitAllMarkers(trackers),
                    backgroundColor: const Color(0xFF1A2634),
                    child: Icon(
                      Icons.center_focus_strong,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'refresh',
                    onPressed: () {
                      context.read<TrackerService>().refreshLocations();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Konumlar güncelleniyor...'),
                          backgroundColor: Theme.of(context).colorScheme.primary,
                        ),
                      );
                    },
                    backgroundColor: const Color(0xFF1A2634),
                    child: Icon(
                      Icons.refresh,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMarker(Tracker tracker, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tracker.isOnline
              ? [
                  const Color(0xFF00E676),  // Yeşil
                  const Color(0xFF00B0FF),  // Mavi
                ]
              : [
                  Colors.grey[600]!,
                  Colors.grey[700]!,
                ],
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? Colors.white : Colors.transparent,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: tracker.isOnline 
                ? const Color(0xFF00E676).withOpacity(0.5)
                : Colors.black.withOpacity(0.3),
            blurRadius: isSelected ? 20 : 10,
            spreadRadius: isSelected ? 5 : 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          tracker.type.icon,
          style: TextStyle(
            fontSize: isSelected ? 28 : 22,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(Tracker tracker) {
    final timeDiff = tracker.lastSeen != null
        ? DateTime.now().difference(tracker.lastSeen!)
        : null;
    String lastSeenText = 'Bilinmiyor';
    if (timeDiff != null) {
      if (timeDiff.inMinutes < 1) {
        lastSeenText = 'Şimdi';
      } else if (timeDiff.inMinutes < 60) {
        lastSeenText = '${timeDiff.inMinutes} dakika önce';
      } else if (timeDiff.inHours < 24) {
        lastSeenText = '${timeDiff.inHours} saat önce';
      } else {
        lastSeenText = '${timeDiff.inDays} gün önce';
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      tracker.type.icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tracker.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: tracker.isOnline 
                                  ? const Color(0xFF00E676) 
                                  : Colors.red,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tracker.isOnline ? 'Çevrimiçi' : 'Çevrimdışı',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _selectedTracker = null),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoItem(Icons.access_time, 'Son Görülme', lastSeenText),
                  _buildInfoItem(Icons.my_location, 'Konum', 
                    '${tracker.latitude?.toStringAsFixed(4)}, ${tracker.longitude?.toStringAsFixed(4)}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String text) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _fitAllMarkers(List<Tracker> trackers) {
    if (trackers.isEmpty) return;

    final bounds = LatLngBounds.fromPoints(
      trackers.map((t) => LatLng(t.latitude!, t.longitude!)).toList(),
    );

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(50),
      ),
    );
  }
}
