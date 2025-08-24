import 'package:flutter/material.dart';
import '../widgets/demo_attendance.dart';
import '../service/demo_attendance_service.dart';
import '../models/coop.dart';

class AttendancePage extends StatefulWidget {
  final Coop c;
  const AttendancePage({super.key, required this.c});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final AttendancePageLogic _logic = AttendancePageLogic();

  @override
  Widget build(BuildContext context) {
    return AttendancePageUI(
      imageFile: _logic.imageFile,
      searchResults: _logic.searchResults,
      pickImage: () async {
        await _logic.pickImage(context);
        setState(() {});
      },
      searchFace: () async {
        await _logic.searchFace(context, widget.c);
        setState(() {});
      },
      clearImage: () {
        _logic.clearImage();
        setState(() {});
      },
    );
  }
}