import 'package:flutter/material.dart';
import '../models/hall.dart';

class HallProvider with ChangeNotifier {
  // 1. The private list of halls
  final List<Hall> _halls = [
    Hall(
      id: 'h1',
      name: 'Lightbox Grand Ballroom',
      description: 'Classic, magical, ideal for weddings and big events.',
      price: 4100.0,
      imageUrl: 'assets/hall1.png',
      capacity: 1000,
      sqft: 12000,
      location: 'Bangi, Kuala Lumpur',
    ),
    Hall(
      id: 'h2',
      name: 'Celestial Hall',
      description: 'A stylish Tribeca-themed venue with soaring ceilings, glass walls, and a rooftop garden with city views. ',
      price: 3170.0,
      imageUrl: 'assets/hall2.png',
      capacity: 300,
      sqft: 4200,
      location: 'Bangsar South, Kuala Lumpur',
    ),
    Hall(
      id: 'h3',
      name: 'Aurora Hall',
      description: 'Inspired by the Northern Lights, stylish and unique.',
      price: 4560.0,
      imageUrl: 'assets/hall3.png',
      capacity: 1500,
      sqft: 15600,
      location: 'Mont Kiara, Kuala Lumpur',
    ),
    Hall(
      id: 'h4',
      name: 'Emerald Suite',
      description: 'Elegant with a touch of nature, suitable for conferences or intimate events.',
      price: 2400.0,
      imageUrl: 'assets/hall4.png',
      capacity: 150,
      sqft: 1950,
      location: 'Bangsar, Kuala Lumpur',
    ),
    Hall(
      id: 'h5',
      name: 'Luna Grand Ballroom',
      description: 'An elegant and intimate ballroom, perfect for stylish weddings and private celebrations.',
      price: 3650.0,
      imageUrl: 'assets/hall5.png',
      capacity: 450,
      sqft: 4950,
      location: 'Damansara, Kuala Lumpur',
    ),
    Hall(
      id: 'h6',
      name: 'Majestic Pavilion',
      description: 'A luxurious, chandelier-filled hall perfect for weddings, dinners, and grand events.',
      price: 6900.0,
      imageUrl: 'assets/hall6.png',
      capacity: 2000,
      sqft: 22680,
      location: 'Kuala Lumpur',
    ),
  ];

  // 2. Getter to access halls
  List<Hall> get halls => [..._halls];

  // 3. ADD FUNCTION
  void addHall(Hall hall) {
    _halls.add(hall);
    notifyListeners();
  }

  // 4. UPDATE FUNCTION
  void updateHall(String id, Hall updatedHall) {
    final index = _halls.indexWhere((h) => h.id == id);
    if (index >= 0) {
      _halls[index] = updatedHall;
      notifyListeners();
    }
  }

  // 5. DELETE FUNCTION
  void deleteHall(String id) {
    _halls.removeWhere((h) => h.id == id);
    notifyListeners();
  }
}