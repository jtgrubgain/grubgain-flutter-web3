import 'dart:async';
import 'package:app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:geocoding/geocoding.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final Completer<GoogleMapController> _controller = Completer();
  final TextEditingController _searchController = TextEditingController();

  LatLng _selectedLatLng = const LatLng(28.6139, 77.2090); // Default: Delhi
  String _selectedAddress = "Move map or search to select location";

  @override
  void initState() {
    super.initState();
    _updateAddress(_selectedLatLng);
  }

  /// Update address using reverse geocoding
  Future<void> _updateAddress(LatLng position) async {
    try {
      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _selectedAddress = "${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
        });
      }
    } catch (e) {
      debugPrint("Error fetching address: $e");
    }
  }

  /// Move map when user selects a searched place
  Future<void> _moveToSearchedLocation(double lat, double lng) async {
    final GoogleMapController controller = await _controller.future;
    final LatLng newPos = LatLng(lat, lng);
    controller.animateCamera(CameraUpdate.newLatLngZoom(newPos, 15));
    setState(() {
      _selectedLatLng = newPos;
    });
    _updateAddress(newPos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _selectedLatLng, zoom: 14),
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
            onCameraMove: (pos) {
              _selectedLatLng = pos.target;
            },
            onCameraIdle: () {
              _updateAddress(_selectedLatLng);
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),

          // Center pin with shadow
          const Center(
            child: Icon(
              Icons.location_on,
              size: 50,
              color: Colors.red,
              shadows: [Shadow(blurRadius: 6, color: Colors.black45)],
            ),
          ),

          // Floating Search Bar
          Positioned(
            top: 50,
            left: 15,
            right: 15,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              child: GooglePlaceAutoCompleteTextField(
                textEditingController: _searchController,
                googleAPIKey: AppConstants.googleApiKey,
                debounceTime: 600,
                countries: AppConstants.googleMapAllowedCountries,
                isLatLngRequired: true,
                getPlaceDetailWithLatLng: (prediction) {
                  final lat = double.tryParse(prediction.lat ?? "");
                  final lng = double.tryParse(prediction.lng ?? "");
                  if (lat != null && lng != null) {
                    _moveToSearchedLocation(lat, lng);
                  }
                },
                itemClick: (prediction) {
                  _searchController.text = prediction.description ?? "";
                  FocusScope.of(context).unfocus();
                },
                inputDecoration: InputDecoration(
                  hintText: "Search location",
                  border: InputBorder.none,
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
                ),
              ),
            ),
          ),

          // Bottom Card with Confirm Button
          Positioned(
            bottom: 20,
            left: 15,
            right: 15,
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selectedAddress,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          List<Placemark> placemarks = await placemarkFromCoordinates(_selectedLatLng.latitude, _selectedLatLng.longitude);

                          String city = "";
                          String state = "";
                          String address = _selectedAddress;

                          if (placemarks.isNotEmpty) {
                            final place = placemarks.first;
                            city = place.locality ?? "";
                            state = place.administrativeArea ?? "";
                          }

                          Navigator.pop(context, {
                            "lat": _selectedLatLng.latitude,
                            "lng": _selectedLatLng.longitude,
                            "address": address,
                            "city": city,
                            "state": state,
                          });
                        },
                        icon: const Icon(Icons.check),
                        label: const Text("Confirm Location", style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
