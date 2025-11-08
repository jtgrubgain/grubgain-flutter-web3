import 'package:app/datasource/remote/dio/dio_client.dart';
import 'package:app/models/city_list_model.dart';
import 'package:app/models/common_model.dart';
import 'package:app/models/profile_model.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class LocationServiceProvider extends ChangeNotifier {
  final DioClient dio;

  LocationServiceProvider({required this.dio});
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CommonModel? _commonModel;
  CommonModel? get commonModel => _commonModel;
  //----------------------------------------------------------------------------
  bool _hasLocationPermission = false;
  Position? _currentPosition;
  String _currentAddress = '';

  bool get hasLocationPermission => _hasLocationPermission;
  Position? get currentPosition => _currentPosition;
  String get currentAddress => _currentAddress;

  Future<bool> checkLocationPermission() async {
    final status = await Permission.location.status;
    _hasLocationPermission = status.isGranted;
    notifyListeners();
    return _hasLocationPermission;
  }

  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    _hasLocationPermission = status.isGranted;
    notifyListeners();
    return _hasLocationPermission;
  }

  Future<bool> showLocationPermissionDialog(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: ColorResources.black.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(Icons.location_on, color: ColorResources.black, size: 32),
              ),
              const SizedBox(height: 16),
              const Text(
                "Enable Location Services",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                "We need your location to provide accurate delivery services and find nearby addresses.",
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),

                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        openAppSettings();
                        Navigator.pop(context, "settings");
                      },
                      child: const Text("Settings", style: TextStyle(fontSize: 16, color: Colors.black)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final granted = await requestLocationPermission();
                        Navigator.pop(context, granted ? "allow" : "denied");
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorResources.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("Allow Access", style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (result == null || result == "denied" || result == "settings") {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Location access is needed to add a new address")));
      return false;
    }

    return result == "allow";
  }

  Future<Position?> getCurrentLocation({required BuildContext context}) async {
    try {
      bool permissionGranted = await checkLocationPermission();
      if (!permissionGranted) {
        bool granted = await showLocationPermissionDialog(context);
        if (!granted) return null;
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      _currentPosition = position;
      notifyListeners();
      await getAddressFromLatLng(position);
      return position;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to get current location")));
      return null;
    }
  }

  Future<void> getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        _currentAddress = '${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}, ${place.country}';
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to get address: $e');
    }
  }

  Future<List<Map<String, dynamic>>> searchLocation(String query) async {
    try {
      if (query.isEmpty) return [];
      List<Location> locations = await locationFromAddress(query);
      List<Map<String, dynamic>> results = [];

      for (var location in locations) {
        List<Placemark> placemarks = await placemarkFromCoordinates(location.latitude, location.longitude);
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          results.add({
            'address': '${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}, ${place.country}',
            'latitude': location.latitude,
            'longitude': location.longitude,
          });
        }
      }
      return results;
    } catch (e) {
      debugPrint('Location search failed: $e');
      return [];
    }
  }

  CityListModel? _cityListModel;
  CityListModel? get cityListModel => _cityListModel;

  Future<CityListModel?> activeLocations(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;

    try {
      final response = await dio.get(AppConstants.location);

      if (response.data != null) {
        _cityListModel = CityListModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _cityListModel;
  }

  String? _selectedLocation;
  String? get selectedLocation => _selectedLocation;

  updateSelectedLocation(location) {
    _selectedLocation = location;
    notifyListeners();
  }
}
