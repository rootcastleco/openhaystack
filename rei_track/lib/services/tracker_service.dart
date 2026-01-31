import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import '../models/tracker.dart';

class TrackerService extends ChangeNotifier {
  List<Tracker> _trackers = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Tracker> get trackers => _trackers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Sadece ESP32/Tag tracker'ları göster (telefon hariç)
  List<Tracker> get trackersOnly => _trackers.where((t) => t.type != TrackerType.phone).toList();

  TrackerService() {
    _initializeTrackers();
  }

  Future<void> _initializeTrackers() async {
    final prefs = await SharedPreferences.getInstance();
    final trackersJson = prefs.getString('trackers');

    if (trackersJson != null) {
      final List<dynamic> decoded = jsonDecode(trackersJson);
      _trackers = decoded.map((e) => Tracker.fromJson(e)).toList();
    } else {
      // Sadece ESP32 tracker (telefon yok)
      _trackers = [
        Tracker(
          id: const Uuid().v4(),
          name: 'ESP32 Tracker',
          deviceId: '697c2464-0000-2600-90ad-9898fbc32935',
          type: TrackerType.esp32,
          latitude: null,  // Gerçek veri için null
          longitude: null,
          lastSeen: null,
          batteryLevel: null,
          isOnline: false,
        ),
      ];
      await _saveTrackers();
    }

    _isLoading = false;
    notifyListeners();
    
    // Başlangıçta konum güncelle
    await refreshLocations();
  }

  Future<void> _saveTrackers() async {
    final prefs = await SharedPreferences.getInstance();
    final trackersJson = jsonEncode(_trackers.map((e) => e.toJson()).toList());
    await prefs.setString('trackers', trackersJson);
  }

  Future<void> addTracker(Tracker tracker) async {
    _trackers.add(tracker);
    await _saveTrackers();
    notifyListeners();
  }

  Future<void> updateTracker(Tracker tracker) async {
    final index = _trackers.indexWhere((t) => t.id == tracker.id);
    if (index != -1) {
      _trackers[index] = tracker;
      await _saveTrackers();
      notifyListeners();
    }
  }

  Future<void> deleteTracker(String id) async {
    _trackers.removeWhere((t) => t.id == id);
    await _saveTrackers();
    notifyListeners();
  }

  Tracker? getTrackerById(String id) {
    try {
      return _trackers.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> refreshLocations() async {
    _errorMessage = null;
    
    // GoogleFindMyTools API'den konum verisi al
    // Not: Bu backend sunucu gerektirir veya lokal Python script çalıştırılmalı
    try {
      // Lokal API endpoint'i dene (Python script çalışıyorsa)
      final response = await http.get(
        Uri.parse('http://localhost:5000/api/trackers'),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        for (var item in data) {
          final deviceId = item['device_id'];
          final index = _trackers.indexWhere((t) => t.deviceId == deviceId);
          if (index != -1) {
            _trackers[index] = _trackers[index].copyWith(
              latitude: item['latitude']?.toDouble(),
              longitude: item['longitude']?.toDouble(),
              lastSeen: item['last_seen'] != null 
                  ? DateTime.parse(item['last_seen']) 
                  : null,
              isOnline: item['is_online'] ?? false,
            );
          }
        }
        await _saveTrackers();
      }
    } catch (e) {
      // API erişilemiyorsa, kayıtlı verileri kullan
      debugPrint('API bağlantısı başarısız: $e');
      _errorMessage = 'Konum güncellemesi için Python script çalıştırın';
    }
    
    notifyListeners();
  }
}
