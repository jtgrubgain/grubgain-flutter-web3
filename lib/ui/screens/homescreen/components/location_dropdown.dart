import 'package:app/provider/location_provider.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

class LocationSelector extends StatefulWidget {
  final List<String> locations;
  final Function(String selectedLocation) onLocationSelected;
  final bool showOnlyDropdown;

  const LocationSelector({super.key, required this.locations, required this.onLocationSelected, this.showOnlyDropdown = false});

  @override
  State<LocationSelector> createState() => _LocationSelectorState();
}

class _LocationSelectorState extends State<LocationSelector> {
  String? _selectedLocation;
  bool _fetchingLocation = false;

  @override
  Widget build(BuildContext context) {
    final locationService = Provider.of<LocationServiceProvider>(context, listen: false);
    _selectedLocation = locationService.selectedLocation;

    if (_fetchingLocation) {
      return const SizedBox(
        height: 18,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
      );
    }

    // Minimal Dropdown
    if (widget.showOnlyDropdown) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        margin: EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white54),
          borderRadius: BorderRadius.circular(16),
          color: Colors.transparent,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: _selectedLocation,
            hint: const Text("Select", style: TextStyle(fontSize: 14, color: Colors.white)),
            items: widget.locations
                .map(
                  (location) => DropdownMenuItem<String>(
                    value: location,
                    child: Text(
                      location,
                      style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              locationService.updateSelectedLocation(value);
              widget.onLocationSelected(value!);
              setState(() {});
            },
            icon: const Icon(Icons.keyboard_arrow_down, size: 20, color: Colors.white),
            dropdownColor: ColorResources.appColor.withBlue(80),
            style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    // Original PopupMenuButton
    return Row(
      children: [
        const Icon(Icons.location_on, color: Colors.white, size: 22),
        const SizedBox(width: 6),
        Expanded(
          child: PopupMenuButton<String>(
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
                locationService.updateSelectedLocation(value);
              }
              setState(() {});
            },
            itemBuilder: (context) {
              return widget.locations.map((location) => PopupMenuItem(value: location, child: Text(location))).toList();
            },
            child: Row(
              children: [
                Text(
                  _selectedLocation ?? "Select Location",
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                const Icon(Icons.keyboard_arrow_down, color: Colors.white),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
