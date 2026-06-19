import 'package:flutter_riverpod/flutter_riverpod.dart';

// Service immobilier pour SWA
class RealEstateService {
  final List<Property> _properties = [];
  final List<Visit> _visits = [];
  final List<Contract> _contracts = [];

  // Gestion des biens immobiliers
  Future<List<Property>> getProperties({String? type, String? filter}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    List<Property> filteredProperties = List.from(_properties);
    
    if (type != null) {
      filteredProperties = filteredProperties.where((p) => p.type == type).toList();
    }
    
    if (filter == 'new') {
      filteredProperties = filteredProperties.where((p) => p.isNew).toList();
    } else if (filter == 'sale') {
      filteredProperties = filteredProperties.where((p) => p.isOnSale).toList();
    }
    
    return filteredProperties;
  }

  Future<Property> addProperty(Property property) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _properties.add(property);
    return property;
  }

  // Gestion des visites
  Future<Visit> scheduleVisit(String propertyId, String clientId, DateTime dateTime) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final visit = Visit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      propertyId: propertyId,
      clientId: clientId,
      scheduledDateTime: dateTime,
      status: 'scheduled',
      createdAt: DateTime.now(),
    );
    
    _visits.add(visit);
    return visit;
  }

  Future<List<Visit>> getVisits(String clientId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _visits.where((visit) => visit.clientId == clientId).toList();
  }

  // Gestion des contrats
  Future<Contract> createContract(String propertyId, String clientId, Map<String, dynamic> terms) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final contract = Contract(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      propertyId: propertyId,
      clientId: clientId,
      terms: terms,
      status: 'draft',
      createdAt: DateTime.now(),
    );
    
    _contracts.add(contract);
    return contract;
  }

  Future<List<Contract>> getContracts(String clientId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _contracts.where((contract) => contract.clientId == clientId).toList();
  }

  // Initialiser avec des données de test
  void initializeWithTestData() {
    _properties.addAll([
      Property(
        id: '1',
        title: 'Villa moderne 4 chambres',
        description: 'Belle villa moderne avec jardin et piscine',
        price: 45000000,
        type: 'Villa',
        location: 'Cocody, Abidjan',
        bedrooms: 4,
        bathrooms: 3,
        area: 250,
        imageUrl: 'https://via.placeholder.com/400',
        isNew: true,
        isOnSale: false,
      ),
      Property(
        id: '2',
        title: 'Appartement 3 pièces',
        description: 'Appartement moderne au Plateau',
        price: 25000000,
        type: 'Appartement',
        location: 'Plateau, Abidjan',
        bedrooms: 3,
        bathrooms: 2,
        area: 120,
        imageUrl: 'https://via.placeholder.com/400',
        isNew: false,
        isOnSale: true,
      ),
      Property(
        id: '3',
        title: 'Studio meublé',
        description: 'Studio entièrement meublé',
        price: 8000000,
        type: 'Studio',
        location: 'Marcory, Abidjan',
        bedrooms: 1,
        bathrooms: 1,
        area: 35,
        imageUrl: 'https://via.placeholder.com/400',
        isNew: true,
        isOnSale: false,
      ),
    ]);
  }
}

// Modèles de données
class Property {
  final String id;
  final String title;
  final String description;
  final double price;
  final String type;
  final String location;
  final int bedrooms;
  final int bathrooms;
  final double area;
  final String imageUrl;
  final bool isNew;
  final bool isOnSale;

  Property({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.type,
    required this.location,
    required this.bedrooms,
    required this.bathrooms,
    required this.area,
    required this.imageUrl,
    required this.isNew,
    required this.isOnSale,
  });
}

class Visit {
  final String id;
  final String propertyId;
  final String clientId;
  final DateTime scheduledDateTime;
  final String status;
  final DateTime createdAt;

  Visit({
    required this.id,
    required this.propertyId,
    required this.clientId,
    required this.scheduledDateTime,
    required this.status,
    required this.createdAt,
  });
}

class Contract {
  final String id;
  final String propertyId;
  final String clientId;
  final Map<String, dynamic> terms;
  final String status;
  final DateTime createdAt;

  Contract({
    required this.id,
    required this.propertyId,
    required this.clientId,
    required this.terms,
    required this.status,
    required this.createdAt,
  });
}

// Provider
final realEstateServiceProvider = Provider<RealEstateService>((ref) {
  final service = RealEstateService();
  service.initializeWithTestData();
  return service;
});
