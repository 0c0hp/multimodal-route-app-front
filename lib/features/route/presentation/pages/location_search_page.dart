import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import '../../data/models/route_model.dart';
import '../../providers/route_provider.dart';

class LocationSearchPage extends StatefulWidget {
  final bool isOrigin;

  const LocationSearchPage({
    super.key,
    required this.isOrigin,
  });

  @override
  State<LocationSearchPage> createState() => _LocationSearchPageState();
}

class _LocationSearchPageState extends State<LocationSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  
  // API 키 (.env에서 불러오기)
  static final String _apiKey = dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOrigin ? '출발지 선택' : '도착지 선택'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GooglePlaceAutoCompleteTextField(
              textEditingController: _searchController,
              googleAPIKey: _apiKey,
              inputDecoration: InputDecoration(
                hintText: '장소를 검색하세요',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              debounceTime: 400,
              countries: const ["kr"],
              isLatLngRequired: true,
              language: "ko",
              
              getPlaceDetailWithLatLng: (Prediction prediction) {
                final location = LocationModel(
                  name: prediction.description?.split(',').first ?? '',
                  address: prediction.description ?? '',
                  lat: double.tryParse(prediction.lat ?? '') ?? 37.5665,
                  lng: double.tryParse(prediction.lng ?? '') ?? 126.9780,
                );
                
                final routeProvider = context.read<RouteProvider>();
                
                if (widget.isOrigin) {
                  routeProvider.setOrigin(location);
                } else {
                  routeProvider.setDestination(location);
                }
                
                Navigator.pop(context);
              },
              
              itemClick: (Prediction prediction) {
                _searchController.text = prediction.description ?? '';
                _searchController.selection = TextSelection.fromPosition(
                  TextPosition(offset: _searchController.text.length),
                );
              },
              
              seperatedBuilder: const Divider(),
              containerHorizontalPadding: 10,
              
              itemBuilder: (context, index, Prediction prediction) {
                return Container(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Icon(
                        widget.isOrigin ? Icons.my_location : Icons.place,
                        color: widget.isOrigin ? Colors.blue : Colors.red,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prediction.description?.split(',').first ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              prediction.description ?? '',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              
              isCrossBtnShown: true,
            ),
          ],
        ),
      ),
    );
  }
}