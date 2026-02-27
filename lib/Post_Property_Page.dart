import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PostPropertyPage extends StatefulWidget {
  const PostPropertyPage({super.key});

  @override
  State<PostPropertyPage> createState() => _PostPropertyPageState();
}

class _PostPropertyPageState extends State<PostPropertyPage> {
  final ImagePicker _picker = ImagePicker();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  File? _image;
  bool _isLoading = false;

  // Controllers
  final TextEditingController titleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController sqftController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // ================= IMAGE PICKER =================
  Future<void> showImagePickerOptions() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );

      if (!mounted) return;

      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("IMAGE PICK ERROR: $e");
      _showMessage("Camera / Gallery permission denied");
    }
  }

  // ================= SUBMIT PROPERTY =================
  Future<void> submitPost() async {
    if (_image == null) {
      _showMessage("Please select an image");
      return;
    }

    final token = await _storage.read(key: 'auth_token');

    if (token == null) {
      _showMessage("Please login first");
      return;
    }

    if (titleController.text.isEmpty ||
        priceController.text.isEmpty ||
        sqftController.text.isEmpty ||
        cityController.text.isEmpty ||
        streetController.text.isEmpty ||
        mobileController.text.isEmpty) {
      _showMessage("All fields are required");
      return;
    }

    setState(() => _isLoading = true);

    final uri = Uri.parse("https://land-backo.onrender.com/api/lands/");

    try {
      final request = http.MultipartRequest("POST", uri);

      // Headers
      request.headers.addAll({
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      });

      // Fields (backend exact keys)
      request.fields.addAll({
        "title": titleController.text.trim(),
        "price": priceController.text.trim(),
        "squareFeet": sqftController.text.trim(),
        "city": cityController.text.trim(),
        "street": streetController.text.trim(),
        "description": descriptionController.text.trim(),
        "mobile": mobileController.text.trim(),
      });

      // Image (key must be `images`)
      request.files.add(
        await http.MultipartFile.fromPath(
          "images",
          _image!.path,
        ),
      );

      debugPrint("IMAGE PATH: ${_image!.path}");

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      debugPrint("STATUS: ${response.statusCode}");
      debugPrint("BODY: $responseBody");

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage("Property Posted Successfully");

        // Clear form
        titleController.clear();
        priceController.clear();
        sqftController.clear();
        cityController.clear();
        streetController.clear();
        mobileController.clear();
        descriptionController.clear();

        setState(() {
          _image = null;
        });
      } else {
        _showMessage("Failed to post property");
      }
    } catch (e) {
      debugPrint("POST ERROR: $e");
      _showMessage("Something went wrong");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Post Land"),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // IMAGE PICKER
            GestureDetector(
              onTap: showImagePickerOptions,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  image: _image != null
                      ? DecorationImage(
                    image: FileImage(_image!),
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
                child: _image == null
                    ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, size: 40),
                      SizedBox(height: 8),
                      Text("Add Land Image"),
                    ],
                  ),
                )
                    : null,
              ),
            ),

            const SizedBox(height: 16),

            _field(titleController, "Title (sale / rent)"),
            _field(priceController, "Price", isNumber: true),
            _field(sqftController, "Square Feet", isNumber: true),
            _field(cityController, "City"),
            _field(streetController, "Street"),
            _field(mobileController, "Mobile Number", isNumber: true),
            _field(descriptionController, "Description", maxLines: 4),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : submitPost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Post Land",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // COMMON TEXT FIELD
  Widget _field(
      TextEditingController controller,
      String label, {
        bool isNumber = false,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType:
        isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
        ).copyWith(labelText: label),
      ),
    );
  }
}