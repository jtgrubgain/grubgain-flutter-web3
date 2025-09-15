import 'package:app/provider/location_provider.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

class LocationSelector extends StatefulWidget {
  final List<String> locations;
  final Function(String selectedLocation) onLocationSelected;

  const LocationSelector({super.key, required this.locations, required this.onLocationSelected});

  @override
  State<LocationSelector> createState() => _LocationSelectorState();
}

class _LocationSelectorState extends State<LocationSelector> {
  String? _selectedLocation;
  bool _fetchingLocation = false;

  @override
  Widget build(BuildContext context) {
    final locationService = Provider.of<LocationServiceProvider>(context, listen: false);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text("My Location", style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 22),
              const SizedBox(width: 6),
              Expanded(
                child: _fetchingLocation
                    ? const SizedBox(
                        height: 18,
                        child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                      )
                    : PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == "current") {
                            setState(() => _fetchingLocation = true);

                            Position? position = await locationService.getCurrentLocation(context: context);

                            setState(() => _fetchingLocation = false);

                            if (position != null && locationService.currentAddress.isNotEmpty) {
                              _selectedLocation = locationService.currentAddress;
                              widget.onLocationSelected(locationService.currentAddress);
                            }
                          } else {
                            _selectedLocation = value;
                            widget.onLocationSelected(value);
                          }

                          setState(() {});
                        },
                        itemBuilder: (context) {
                          return [
                            ...widget.locations.map((location) => PopupMenuItem(value: location, child: Text(location))).toList(),
                            const PopupMenuItem(value: "current", child: Text("Use Current Location")),
                          ];
                        },
                        child: Row(
                          children: [
                            Text(
                              _selectedLocation ?? "Select Location",
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
