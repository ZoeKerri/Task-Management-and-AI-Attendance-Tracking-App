import 'package:flutter/material.dart';
import 'dart:io';

class AttendancePageUI extends StatefulWidget {
  final File? imageFile;
  final List<String> searchResults;
  final VoidCallback pickImage;
  final VoidCallback searchFace;
  final VoidCallback clearImage;

  const AttendancePageUI({
    required this.imageFile,
    required this.searchResults,
    required this.pickImage,
    required this.searchFace,
    required this.clearImage,
    super.key,
  });

  @override
  State<AttendancePageUI> createState() => _AttendancePageUIState();
}

class _AttendancePageUIState extends State<AttendancePageUI> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 48, 61, 65),
        title: const Text(
          'Điểm Danh',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Nút chọn ảnh
            ElevatedButton.icon(
              onPressed: widget.pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text('Chọn ảnh từ thư viện'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Hiển thị ảnh đã chọn
            if (widget.imageFile != null)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image.file(
                  widget.imageFile!,
                  height: 200,
                  width: 200,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                height: 200,
                width: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.image,
                  size: 100,
                  color: Colors.grey,
                ),
              ),
            const SizedBox(height: 16),
            // Nút gửi ảnh để điểm danh
            if (widget.imageFile != null)
              ElevatedButton.icon(
                onPressed: widget.searchFace,
                icon: const Icon(Icons.search),
                label: const Text('Điểm danh'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.green,
                ),
              ),
            const SizedBox(height: 16),
            // Hiển thị danh sách kết quả điểm danh
            if (widget.searchResults.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Danh sách điểm danh:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 150, // Optional: Set a fixed height or remove for dynamic size
                      child: ListView.builder(
                        itemCount: widget.searchResults.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            leading: const Icon(Icons.person, color: Colors.blue),
                            title: Text(
                              widget.searchResults[index],
                              style: const TextStyle(fontSize: 14),
                            ),
                          );
                        },
                    ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            // Nút clear ảnh và kết quả
            if (widget.imageFile != null || widget.searchResults.isNotEmpty)
              ElevatedButton.icon(
                onPressed: widget.clearImage,
                icon: const Icon(Icons.clear),
                label: const Text('Clear ảnh và kết quả'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}