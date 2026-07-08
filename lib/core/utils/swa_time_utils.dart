// Utilitaires de formatage de temps pour SWA
String formatSmartDuration(DateTime? dateTime, {DateTime? now}) {
  if (dateTime == null) return '';

  final reference = now ?? DateTime.now();
  final difference = reference.difference(dateTime);

  if (difference.inDays >= 365) {
    final years = difference.inDays ~/ 365;
    return years == 1 ? 'Il y a 1 an' : 'Il y a $years ans';
  } else if (difference.inDays >= 30) {
    final months = difference.inDays ~/ 30;
    return months == 1 ? 'Il y a 1 mois' : 'Il y a $months mois';
  } else if (difference.inDays >= 7) {
    final weeks = difference.inDays ~/ 7;
    return weeks == 1 ? 'Il y a 1 semaine' : 'Il y a $weeks semaines';
  } else if (difference.inDays >= 2) {
    return 'Il y a ${difference.inDays} jours';
  } else if (difference.inDays == 1) {
    return 'Hier';
  } else if (difference.inHours >= 1) {
    return difference.inHours == 1 ? 'Il y a 1 heure' : 'Il y a ${difference.inHours} heures';
  } else if (difference.inMinutes >= 1) {
    return difference.inMinutes == 1 ? 'Il y a 1 minute' : 'Il y a ${difference.inMinutes} minutes';
  } else {
    return 'À l\'instant';
  }
}

/// Format court sans "Il y a", adapté aux espaces réduits
String formatShortDuration(DateTime? dateTime, {DateTime? now}) {
  if (dateTime == null) return '';

  final reference = now ?? DateTime.now();
  final difference = reference.difference(dateTime);

  if (difference.inDays >= 365) {
    final years = difference.inDays ~/ 365;
    return years == 1 ? '1 an' : '$years ans';
  } else if (difference.inDays >= 30) {
    final months = difference.inDays ~/ 30;
    return '$months mois';
  } else if (difference.inDays >= 7) {
    final weeks = difference.inDays ~/ 7;
    return weeks == 1 ? '1 sem' : '$weeks sem';
  } else if (difference.inDays >= 2) {
    return '${difference.inDays} j';
  } else if (difference.inDays == 1) {
    return 'Hier';
  } else if (difference.inHours >= 1) {
    return '${difference.inHours} h';
  } else if (difference.inMinutes >= 1) {
    return '${difference.inMinutes} min';
  } else {
    return 'Maintenant';
  }
}
