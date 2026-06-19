// Modèle utilisateur SIKA centralisé
class SikaUser {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final List<String> spaces; // ATTA, SWA, DIWLÊ, LOTO
  final String role;
  final bool isOnline;
  final DateTime lastSeen;
  final DateTime createdAt;
  final Map<String, dynamic> preferences;
  final Map<String, dynamic> swaProfile; // Données spécifiques SWA

  SikaUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    required this.spaces,
    required this.role,
    required this.isOnline,
    required this.lastSeen,
    required this.createdAt,
    this.preferences = const {},
    this.swaProfile = const {},
  });

  // Conversion depuis JSON
  factory SikaUser.fromJson(Map<String, dynamic> json) {
    return SikaUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      spaces: List<String>.from(json['spaces'] ?? []),
      role: json['role'] ?? 'user',
      isOnline: json['isOnline'] ?? false,
      lastSeen: DateTime.parse(json['lastSeen'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      preferences: Map<String, dynamic>.from(json['preferences'] ?? {}),
      swaProfile: Map<String, dynamic>.from(json['swaProfile'] ?? {}),
    );
  }

  // Conversion vers JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'spaces': spaces,
      'role': role,
      'isOnline': isOnline,
      'lastSeen': lastSeen.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'preferences': preferences,
      'swaProfile': swaProfile,
    };
  }

  // Vérifier si l'utilisateur a accès à SWA
  bool get hasSwaAccess => spaces.contains('swa');

  // Vérifier si l'utilisateur est un agent immobilier
  bool get isRealEstateAgent => swaProfile['isAgent'] == true;

  // Récupérer les spécialisations de l'agent
  List<String> get agentSpecializations => 
      List<String>.from(swaProfile['specializations'] ?? []);

  // Récupérer l'expérience de l'agent
  int get agentExperienceYears => swaProfile['experienceYears'] ?? 0;

  // Récupérer le numéro de licence de l'agent
  String get agentLicenseNumber => swaProfile['licenseNumber'] ?? '';

  // Récupérer les préférences de recherche immobilière
  Map<String, dynamic> get realEstatePreferences => 
      Map<String, dynamic>.from(preferences['realEstate'] ?? {});

  // Récupérer les villes préférées
  List<String> get preferredCities => 
      List<String>.from(realEstatePreferences['cities'] ?? []);

  // Récupérer les types de propriétés préférées
  List<String> get preferredPropertyTypes => 
      List<String>.from(realEstatePreferences['propertyTypes'] ?? []);

  // Récupérer la fourchette de prix préférée
  Map<String, double> get preferredPriceRange => {
    'min': (realEstatePreferences['minPrice'] ?? 0).toDouble(),
    'max': (realEstatePreferences['maxPrice'] ?? double.infinity).toDouble(),
  };

  // Copie avec modifications
  SikaUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    List<String>? spaces,
    String? role,
    bool? isOnline,
    DateTime? lastSeen,
    DateTime? createdAt,
    Map<String, dynamic>? preferences,
    Map<String, dynamic>? swaProfile,
  }) {
    return SikaUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      spaces: spaces ?? this.spaces,
      role: role ?? this.role,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
      preferences: preferences ?? this.preferences,
      swaProfile: swaProfile ?? this.swaProfile,
    );
  }

  @override
  String toString() {
    return 'SikaUser(id: $id, name: $name, email: $email, spaces: $spaces, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SikaUser && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
