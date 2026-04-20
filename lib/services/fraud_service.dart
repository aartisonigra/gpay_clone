import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class FraudService {
  // 1. Unusual Amount Check (e.g., > 50,000)
  static bool isHighAmount(double amount) {
    return amount > 50000; 
  }

  // 2. Location Mismatch Logic
  static Future<bool> isLocationSuspicious(String lastKnownCity) async {
    try {
      // Current position melvo
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      
      // Position ne City name ma convert karo
      List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      
      String currentCity = placemarks[0].locality ?? "";

      // Jo city match na thay to suspicious
      return currentCity.toLowerCase() != lastKnownCity.toLowerCase();
    } catch (e) {
      return false; // Error aave to safely false rakho
    }
  }
}