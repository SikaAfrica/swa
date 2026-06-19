import 'package:shared_preferences/shared_preferences.dart';

/// Clés de préférences SWA
class SwaPrefsKeys {
  // Notifications
  static const String notificationsEnabled = 'swa_notif_enabled';
  static const String notifVisits = 'swa_notif_visits';
  static const String notifMessages = 'swa_notif_messages';
  static const String notifPriceAlerts = 'swa_notif_price_alerts';
  static const String notifNewProperties = 'swa_notif_new_properties';

  // Visites
  static const String visitsEnabled = 'swa_visits_enabled';
  static const String visitsPausedUntil = 'swa_visits_paused_until';

  // Recherche
  static const String searchDefaultType = 'swa_search_default_type';
  static const String searchDefaultTransaction = 'swa_search_default_transaction';
  static const String searchDefaultCity = 'swa_search_default_city';
  static const String searchResultsPerPage = 'swa_search_results_per_page';

  // Affichage
  static const String propertyListView = 'swa_property_list_view';
  static const String currency = 'swa_currency';

  // Confidentialité
  static const String showProfilePublic = 'swa_profile_public';
  static const String allowContactByAgents = 'swa_allow_contact';
}

/// Modèle des préférences SWA
class SwaPreferences {
  // Notifications
  final bool notificationsEnabled;
  final bool notifVisits;
  final bool notifMessages;
  final bool notifPriceAlerts;
  final bool notifNewProperties;

  // Visites
  final bool visitsEnabled;
  final DateTime? visitsPausedUntil;

  // Recherche
  final String? searchDefaultType;
  final String? searchDefaultTransaction;
  final String? searchDefaultCity;
  final int searchResultsPerPage;

  // Affichage
  final bool propertyListView;
  final String currency;

  // Confidentialité
  final bool showProfilePublic;
  final bool allowContactByAgents;

  const SwaPreferences({
    this.notificationsEnabled = true,
    this.notifVisits = true,
    this.notifMessages = true,
    this.notifPriceAlerts = true,
    this.notifNewProperties = true,
    this.visitsEnabled = true,
    this.visitsPausedUntil,
    this.searchDefaultType,
    this.searchDefaultTransaction,
    this.searchDefaultCity,
    this.searchResultsPerPage = 20,
    this.propertyListView = false,
    this.currency = 'XOF',
    this.showProfilePublic = true,
    this.allowContactByAgents = true,
  });

  bool get visitsCurrentlyPaused {
    if (!visitsEnabled) return true;
    if (visitsPausedUntil == null) return false;
    return DateTime.now().isBefore(visitsPausedUntil!);
  }

  SwaPreferences copyWith({
    bool? notificationsEnabled,
    bool? notifVisits,
    bool? notifMessages,
    bool? notifPriceAlerts,
    bool? notifNewProperties,
    bool? visitsEnabled,
    Object? visitsPausedUntil = _sentinel,
    String? searchDefaultType,
    String? searchDefaultTransaction,
    String? searchDefaultCity,
    int? searchResultsPerPage,
    bool? propertyListView,
    String? currency,
    bool? showProfilePublic,
    bool? allowContactByAgents,
  }) {
    return SwaPreferences(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notifVisits: notifVisits ?? this.notifVisits,
      notifMessages: notifMessages ?? this.notifMessages,
      notifPriceAlerts: notifPriceAlerts ?? this.notifPriceAlerts,
      notifNewProperties: notifNewProperties ?? this.notifNewProperties,
      visitsEnabled: visitsEnabled ?? this.visitsEnabled,
      visitsPausedUntil: visitsPausedUntil == _sentinel
          ? this.visitsPausedUntil
          : visitsPausedUntil as DateTime?,
      searchDefaultType: searchDefaultType ?? this.searchDefaultType,
      searchDefaultTransaction:
          searchDefaultTransaction ?? this.searchDefaultTransaction,
      searchDefaultCity: searchDefaultCity ?? this.searchDefaultCity,
      searchResultsPerPage: searchResultsPerPage ?? this.searchResultsPerPage,
      propertyListView: propertyListView ?? this.propertyListView,
      currency: currency ?? this.currency,
      showProfilePublic: showProfilePublic ?? this.showProfilePublic,
      allowContactByAgents: allowContactByAgents ?? this.allowContactByAgents,
    );
  }
}

const _sentinel = Object();

/// Service de persistance des préférences SWA
class SwaPreferencesService {
  static Future<SwaPreferences> load() async {
    final p = await SharedPreferences.getInstance();
    final pausedStr = p.getString(SwaPrefsKeys.visitsPausedUntil);
    DateTime? pausedUntil;
    if (pausedStr != null) {
      pausedUntil = DateTime.tryParse(pausedStr);
      if (pausedUntil != null && DateTime.now().isAfter(pausedUntil)) {
        pausedUntil = null;
        await p.remove(SwaPrefsKeys.visitsPausedUntil);
      }
    }
    return SwaPreferences(
      notificationsEnabled: p.getBool(SwaPrefsKeys.notificationsEnabled) ?? true,
      notifVisits: p.getBool(SwaPrefsKeys.notifVisits) ?? true,
      notifMessages: p.getBool(SwaPrefsKeys.notifMessages) ?? true,
      notifPriceAlerts: p.getBool(SwaPrefsKeys.notifPriceAlerts) ?? true,
      notifNewProperties: p.getBool(SwaPrefsKeys.notifNewProperties) ?? true,
      visitsEnabled: p.getBool(SwaPrefsKeys.visitsEnabled) ?? true,
      visitsPausedUntil: pausedUntil,
      searchDefaultType: p.getString(SwaPrefsKeys.searchDefaultType),
      searchDefaultTransaction: p.getString(SwaPrefsKeys.searchDefaultTransaction),
      searchDefaultCity: p.getString(SwaPrefsKeys.searchDefaultCity),
      searchResultsPerPage: p.getInt(SwaPrefsKeys.searchResultsPerPage) ?? 20,
      propertyListView: p.getBool(SwaPrefsKeys.propertyListView) ?? false,
      currency: p.getString(SwaPrefsKeys.currency) ?? 'XOF',
      showProfilePublic: p.getBool(SwaPrefsKeys.showProfilePublic) ?? true,
      allowContactByAgents: p.getBool(SwaPrefsKeys.allowContactByAgents) ?? true,
    );
  }

  static Future<void> save(SwaPreferences prefs) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(SwaPrefsKeys.notificationsEnabled, prefs.notificationsEnabled);
    await p.setBool(SwaPrefsKeys.notifVisits, prefs.notifVisits);
    await p.setBool(SwaPrefsKeys.notifMessages, prefs.notifMessages);
    await p.setBool(SwaPrefsKeys.notifPriceAlerts, prefs.notifPriceAlerts);
    await p.setBool(SwaPrefsKeys.notifNewProperties, prefs.notifNewProperties);
    await p.setBool(SwaPrefsKeys.visitsEnabled, prefs.visitsEnabled);
    if (prefs.visitsPausedUntil != null) {
      await p.setString(SwaPrefsKeys.visitsPausedUntil, prefs.visitsPausedUntil!.toIso8601String());
    } else {
      await p.remove(SwaPrefsKeys.visitsPausedUntil);
    }
    if (prefs.searchDefaultType != null) {
      await p.setString(SwaPrefsKeys.searchDefaultType, prefs.searchDefaultType!);
    } else {
      await p.remove(SwaPrefsKeys.searchDefaultType);
    }
    if (prefs.searchDefaultTransaction != null) {
      await p.setString(SwaPrefsKeys.searchDefaultTransaction, prefs.searchDefaultTransaction!);
    } else {
      await p.remove(SwaPrefsKeys.searchDefaultTransaction);
    }
    if (prefs.searchDefaultCity != null) {
      await p.setString(SwaPrefsKeys.searchDefaultCity, prefs.searchDefaultCity!);
    } else {
      await p.remove(SwaPrefsKeys.searchDefaultCity);
    }
    await p.setInt(SwaPrefsKeys.searchResultsPerPage, prefs.searchResultsPerPage);
    await p.setBool(SwaPrefsKeys.propertyListView, prefs.propertyListView);
    await p.setString(SwaPrefsKeys.currency, prefs.currency);
    await p.setBool(SwaPrefsKeys.showProfilePublic, prefs.showProfilePublic);
    await p.setBool(SwaPrefsKeys.allowContactByAgents, prefs.allowContactByAgents);
  }

  static Future<void> reset() async {
    final p = await SharedPreferences.getInstance();
    final keys = [
      SwaPrefsKeys.notificationsEnabled, SwaPrefsKeys.notifVisits,
      SwaPrefsKeys.notifMessages, SwaPrefsKeys.notifPriceAlerts,
      SwaPrefsKeys.notifNewProperties, SwaPrefsKeys.visitsEnabled,
      SwaPrefsKeys.visitsPausedUntil, SwaPrefsKeys.searchDefaultType,
      SwaPrefsKeys.searchDefaultTransaction, SwaPrefsKeys.searchDefaultCity,
      SwaPrefsKeys.searchResultsPerPage, SwaPrefsKeys.propertyListView,
      SwaPrefsKeys.currency, SwaPrefsKeys.showProfilePublic,
      SwaPrefsKeys.allowContactByAgents,
    ];
    for (final k in keys) await p.remove(k);
  }
}
