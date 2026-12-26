import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatHeure(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  static String jourActuel() {
    const jours = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche',
    ];
    return jours[DateTime.now().weekday - 1];
  }

  static int jourIndex(String jour) {
    const jours = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
    ];
    return jours.indexOf(jour);
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
