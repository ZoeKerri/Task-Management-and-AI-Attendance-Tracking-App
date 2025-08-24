import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'dart:io';
import 'dart:convert';
import '../models/coop.dart';
import '../service/coop_service.dart';
import '../database/firebase_db_service.dart';
import '../models/realtime_checkin.dart';

class AttendancePageLogic {
  File? _imageFile;
  List<String> _searchResults = [];
  final ImagePicker _picker = ImagePicker();
  final String _serverUrl = 'http://172.31.98.144:8000';

  File? get imageFile => _imageFile;
  List<String> get searchResults => _searchResults;

  Future<void> pickImage(BuildContext context) async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        _imageFile = File(pickedFile.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi chọn ảnh: $e')),
      );
    }
  }

Future<void> searchFace(BuildContext context, Coop c) async {
  if (_imageFile == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chưa chọn ảnh!')),
    );
    return;
  }

  try {
    final mimeTypeData = lookupMimeType(_imageFile!.path)?.split('/');
    if (mimeTypeData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không xác định được loại tệp ảnh!')),
      );
      return;
    }

    var request = http.MultipartRequest('POST', Uri.parse('$_serverUrl/search/'));

    request.files.add(await http.MultipartFile.fromPath(
      'file',
      _imageFile!.path,
      contentType: MediaType(mimeTypeData[0], mimeTypeData[1]),
    ));

    var response = await request.send();
    final respStr = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final results = jsonDecode(respStr)['results'];
      if (results is List && results.isNotEmpty) {
        final firstResult = results[0]; // Take the first result (k=1)
        final detectedLabel = firstResult['label'] as String; // Extract label
        final distance = firstResult['distance'] as double; // Optional: for logging

        // Assume coop is available (e.g., widget.coop in CoopScreen)
        List<RealtimeCheckin> checkins = CoopService.instance.toRealtimeCheckins(c);

        // Find and update the matching RealtimeCheckin
        bool matchFound = false;
        int index = 0;
        for (var checkin in checkins) {
          
          if (checkin.member == detectedLabel) {
            matchFound = true;
            break; // Stop after first match (adjust if multiple matches are possible)
          }
          index++;
        }
      

        if (matchFound) {
          // Upload the updated list to Firebase
          checkins[index].isChecked = true;
          await CoopService.instance.updateCheckins('Checkin/${c.coopID}', checkins);
          _searchResults.add("${detectedLabel} (${distance.toStringAsFixed(2)})");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Điểm danh thành công!')),
          );
        } else {
          _searchResults.add("${detectedLabel} (${distance.toStringAsFixed(2)})");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Khuôn mặt được tìm thấy nhưng không khớp với thành viên!')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không tìm thấy khuôn mặt!')),
        );
      }
      _imageFile = null; // Clear ảnh sau khi điểm danh
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi ${response.statusCode}: $respStr')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Có lỗi xảy ra: $e')),
    );
  }
}

  void clearImage() {
    _imageFile = null;
    _searchResults = [];
  }
}