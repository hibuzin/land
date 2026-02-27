import 'package:flutter/material.dart';

class PropertyDetailsPage extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String city;
  final String street;
  final int price;
  final int squareFeet;
  final String description;
  final String? mobile;

  const PropertyDetailsPage({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.city,
    required this.street,
    required this.price,
    required this.squareFeet,
    required this.description,
    required this.mobile
  });


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _bottomBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// IMAGE + ICONS
            Stack(
              children: [
                Image.network(
                  imageUrl,
                  height: 350,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 350,
                      child: Center(child: Icon(Icons.broken_image, size: 40)),
                    );
                  },
                ),


                Positioned(
                  top: 40,
                  left: 16,
                  child: _circleIcon(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 16,
                  child: _circleIcon(
                    icon: Icons.favorite_border,
                    onTap: () {},
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// TYPE + RATING
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          "House",
                          style: TextStyle(color: Colors.blue),
                        ),
                      ),
                      Row(
                        children: const [
                          Icon(Icons.star, color: Colors.amber, size: 18),
                          SizedBox(width: 4),
                          Text("4.5"),
                          SizedBox(width: 4),
                          Text("(500 reviews)",
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  /// TITLE
                   Text(
                    title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// LOCATION
                  Row(
                    children:  [
                      Icon(Icons.location_on,
                          size: 20, color: Colors.teal),
                      SizedBox(width: 4),
                      Text(
                        "$street, $city",
                        style: TextStyle(color: Colors.grey,
                        fontSize: 14),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  /// FEATURES
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children:  [
                      _Feature(icon: Icons.bed, label: "4 Beds"),
                      _Feature(icon: Icons.bathtub, label: "2 Bath"),
                      _Feature(
                        icon: Icons.square_foot,
                        label: "$squareFeet sqft",
                      ),

                    ],
                  ),

                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30), // 👈 width reduce
                    child: Divider(
                      color: Colors.grey,
                      thickness: 1,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// AGENT
                  const Text(
                    "Listing Agent",
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.only(left: 25,right: 25),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 26,
                          backgroundImage: AssetImage('assets/img.png'),
                        ),
                        const SizedBox(width: 12),

                         Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Mansoor",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              mobile ?? "No mobile available",
                            ),
                          ],
                        ),

                        const Spacer(), // 🔥 pushes icons to right

                        Row(
                          children: [
                            _listingIcon(
                              icon: Icons.chat_bubble_outline,
                              onTap: () {},
                            ),
                            const SizedBox(width: 8),
                            _listingIcon(
                              icon: Icons.call,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// OVERVIEW
                  const Text(
                    "Overview",
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                 Text(
                  description,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    color: Colors.grey,
                    height: 1.6,
                    fontSize: 14,
                  ),
                ),


                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// BOTTOM BAR
  Widget _bottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("price", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "₹ $price ",
                      style: TextStyle(
                        color: Colors.teal, // 🔹 number green
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: "/ month",
                      style: TextStyle(
                        color: Colors.grey, // 🔹 month grey
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              padding:
              const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {},
            child: const Text(
              "BUY",
              style:
              TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
              color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIcon({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade400,
          shape: BoxShape.circle,
        ),
        child: Icon(icon),
      ),
    );
  }
}

/// FEATURE WIDGET
class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Feature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Colors.black),
        const SizedBox(width: 4),
        Text(label,style:
          TextStyle(
            color: Colors.teal,
            fontSize: 17
          ),),
      ],
    );
  }
}

Widget _listingIcon({required IconData icon, required VoidCallback onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        shape: BoxShape.circle,
      ),
      child: Icon(icon,color: Colors.teal,),
    ),
  );
}

