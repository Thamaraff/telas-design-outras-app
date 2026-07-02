import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/utils/region_utils.dart';

class FFAppState extends ChangeNotifier {
  static FFAppState _instance = FFAppState._internal();

  factory FFAppState() {
    return _instance;
  }

  FFAppState._internal();

  static void reset() {
    _instance = FFAppState._internal();
  }

  static const _selectedRegionKey = 'ff_selected_region';
  static const _selectedLanguageKey = '__locale_key__';
  bool _hasPersistedRegionSelection = false;
  bool _hasPersistedLanguageSelection = false;

  static String normalizeLanguageCode(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.startsWith('en')) return 'en';
    return 'pt';
  }

  Future initializePersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    _hasPersistedRegionSelection = prefs.containsKey(_selectedRegionKey);
    _hasPersistedLanguageSelection = prefs.containsKey(_selectedLanguageKey);
    final stored = (prefs.getString(_selectedRegionKey) ?? '').trim();
    _selectedRegion = stored.isEmpty ? '' : normalizeRegionSlug(stored);
    final storedLanguage = (prefs.getString(_selectedLanguageKey) ?? '').trim();
    _selectedLanguage =
        storedLanguage.isEmpty ? 'pt' : normalizeLanguageCode(storedLanguage);
  }

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  bool _searchActive = false;
  bool get searchActive => _searchActive;
  set searchActive(bool value) {
    _searchActive = value;
  }

  bool _aceitartermos = false;
  bool get aceitartermos => _aceitartermos;
  set aceitartermos(bool value) {
    _aceitartermos = value;
  }

  String _selectedRegion = '';
  String get selectedRegion => _selectedRegion;
  set selectedRegion(String value) {
    _selectedRegion = value;
  }

  String _selectedLanguage = 'pt';
  String get selectedLanguage => _selectedLanguage;
  set selectedLanguage(String value) {
    _selectedLanguage = normalizeLanguageCode(value);
  }

  int _myListingsAttentionCount = -1;
  int get myListingsAttentionCount => _myListingsAttentionCount;
  set myListingsAttentionCount(int value) {
    _myListingsAttentionCount = value;
  }

  int _favoritesAttentionCount = -1;
  int get favoritesAttentionCount => _favoritesAttentionCount;
  set favoritesAttentionCount(int value) {
    _favoritesAttentionCount = value;
  }

  bool get hasPersistedRegionSelection => _hasPersistedRegionSelection;
  bool get hasPersistedLanguageSelection => _hasPersistedLanguageSelection;

  bool get hasCompletedInitialSelection =>
      _hasPersistedRegionSelection &&
      _hasPersistedLanguageSelection &&
      _selectedRegion.trim().isNotEmpty;

  Future<void> setSelectedRegion(
    String value, {
    bool persistRemote = true,
  }) async {
    final next = normalizeRegionSlug(value);
    _selectedRegion = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedRegionKey, next);
    _hasPersistedRegionSelection = true;

    if (persistRemote && currentUserReference != null) {
      await currentUserReference!.set({
        'selectedRegion': next,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    notifyListeners();
  }

  Future<void> syncSelectedRegionFromUser() async {
    if (currentUserReference == null) return;
    final snap = await currentUserReference!.get();
    final data = snap.data() as Map<String, dynamic>?;
    final remoteRegion = (data?['selectedRegion'] ?? '').toString().trim();
    if (remoteRegion.isEmpty) return;
    await setSelectedRegion(remoteRegion, persistRemote: false);
  }

  Future<void> setSelectedLanguage(
    String value, {
    bool persistRemote = true,
  }) async {
    final next = normalizeLanguageCode(value);
    _selectedLanguage = next;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedLanguageKey, next);
    _hasPersistedLanguageSelection = true;

    if (persistRemote && currentUserReference != null) {
      await currentUserReference!.set({
        'selectedLanguage': next,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    notifyListeners();
  }

  Future<String?> syncSelectedLanguageFromUser() async {
    if (currentUserReference == null) return null;
    final snap = await currentUserReference!.get();
    final data = snap.data() as Map<String, dynamic>?;
    final rawRemote = (data?['selectedLanguage'] ?? '').toString().trim();
    if (rawRemote.isEmpty) return null;
    final remoteLanguage = normalizeLanguageCode(rawRemote);
    await setSelectedLanguage(remoteLanguage, persistRemote: false);
    return remoteLanguage;
  }
}
