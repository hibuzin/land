import 'package:flutter/material.dart';
import 'package:land/Post_Property_Page.dart';
import 'package:land/pages/apartment.dart';
import 'package:land/pages/villa.dart';
import 'package:land/widget/bottom_nav.dart';
import 'package:land/widget/property_details_page.dart';
import 'package:land/pages/house.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// ---------------- HOME CONTENT ----------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<List<dynamic>> fetchLands() async {
    final response = await http.get(
      Uri.parse("https://land-backo.onrender.com/api/lands"),
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);

      // ✅ filter only LAND objects
      return data.where((item) => item["title"] != null).toList();
    } else {
      throw Exception("Failed to load lands");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        
              /// Location (UNCHANGED)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Location", style: TextStyle(color: Colors.grey)),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 16, color: Colors.teal),
                          SizedBox(width: 4),
                          Text("TENKASI",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PostPropertyPage()),
                      );
                    },
                    icon: const CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.teal,
                      child: Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                ],
              ),
        
              const SizedBox(height: 16),
        
              /// Search (UNCHANGED)
              TextField(
                decoration: InputDecoration(
                  hintText: "Search..",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
        
              const SizedBox(height: 20),
        
              /// Property Type (UNCHANGED)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PropertyType(
                    icon: Icons.house,
                    title: "HOUSE",
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => HousePage()));
                    },
                  ),
                  PropertyType(
                    icon: Icons.villa,
                    title: "VILLA",
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => VillaPage()));
                    },
                  ),
                  PropertyType(
                    icon: Icons.apartment,
                    title: "APARTMENT",
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ApartementPage()));
                    },
                  ),
                ],
              ),
        
              const SizedBox(height: 24),
        
              /// Recommendations
              const Text("Recommendations",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        
              const SizedBox(height: 12),
        
              /// 🔥 API DATA HERE
              FutureBuilder<List<dynamic>>(
                future: fetchLands(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
        
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text("No lands found");
                  }
        
                  return Column(
                    children: snapshot.data!
                        .map((land) => PropertyCard(land: land))
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BuildBottomNavBar(currentIndex: 0),
    );
  }
}


/// ---------------- WIDGETS ----------------

class PropertyType extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const PropertyType({ required this.icon, required this.title,required this.onTap,});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.teal),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class PropertyCard extends StatefulWidget {
  final Map<String, dynamic> land;

  const PropertyCard({super.key, required this.land});

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> {
  bool isFavorite = false;
  bool isLoading = false;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> toggleWishlist() async {
    if (isLoading) return;

    final token = await _storage.read(key: 'auth_token');
    if (token == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Please login")));
      return;
    }

    setState(() {
      isLoading = true;
      isFavorite = !isFavorite; // optimistic UI
    });

    final productId = widget.land["_id"];

    try {
      final response = await http.post(
        Uri.parse("https://land-backo.onrender.com/api/wishlist"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"productId": productId}),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context)
            .showSnackBar( SnackBar(
          content: Text(body["message"] ??
              (isFavorite ? "Added to Wishlist" : "Removed from Wishlist")),
          duration: const Duration(seconds: 2),
        ),);
      } else {
        setState(() {
          isFavorite = !isFavorite; // revert
        });
      }
    } catch (e) {
      setState(() {
        isFavorite = !isFavorite; // revert
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final land = widget.land;

    final imageUrl =
    land["images"] != null && land["images"].isNotEmpty
        ? land["images"][0]
        : null;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PropertyDetailsPage(
              imageUrl: imageUrl,
              title: land["title"],
              city: land["city"],
              street: land["street"],
              price: land["price"],
              squareFeet: land["squareFeet"],
              description: land["description"],
              mobile: land["mobile"],
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            Padding(
              padding: const EdgeInsets.all(20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl ?? "",
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  const SizedBox(height: 200, child: Icon(Icons.broken_image)),
                ),
              ),
            ),

            /// DETAILS
            Padding(
              padding:
              const EdgeInsets.only(left: 20, right: 20, bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// TITLE + PRICE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          land["title"],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "₹ ${land["price"]}",
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  /// LOCATION + ❤️
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 18, color: Colors.teal),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "${land["street"]}, ${land["city"]}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// ❤️ FAVORITE BUTTON
      GestureDetector(
        onTap: toggleWishlist,
        child: isLoading
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
            : Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.teal : Colors.grey,
          size: 22,
        ),
      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}