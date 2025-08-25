import 'package:doanltdd/models/coopSQLite.dart';
import 'package:doanltdd/models/users.dart';
import 'package:flutter/material.dart';
import '../models/coop.dart';
import '../models/role.dart';
import '../models/todo.dart';
import '../models/coop_log.dart';
import '../database/database_helper.dart';
import '../database/firebase_db_service.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../provider/app_state.dart';
import 'package:provider/provider.dart';
import '../models/realtime_checkin.dart';
import '../models/coopSQLite.dart';
import '../service/coopSQLite_service.dart';
import '../models/pending.dart';

class CoopService {
  final dbHelper = DatabaseHelper.instance;
  static final CoopService instance = CoopService._init();
  CoopService._init();

  Coop createCoop(ToDo t, Users? u){
    CoopLog log = CoopLog(userID: t.userID ?? "", 
      message: "Create coop",
      action: "Create", 
      timestamp: DateTime.now());

    Coop c = Coop(coopID: DateTime.now().millisecondsSinceEpoch.toString()
    , todoID: t.todoID
    , members: {"${u?.verifiedName}":  Role.Owner.name?? 'Guest' },
    logs: [log]);

    CoopSQLite coopSqlite = CoopSQLite(todoID: t.todoID, 
    userID: u?.id ?? "Guest" , 
    role: Role.Owner.name);

    CoopSQLiteService.instance.insertCoop(coopSqlite);

    return c;
  }

Future<Coop?> loadCoopByTodoId(String todoId) async {
    final DataSnapshot ?snapshot = await FirebaseDBService.instance.read(path: 'coop');
    if (snapshot != null || snapshot!.exists) {
      final Map<dynamic, dynamic> coopsData = snapshot.value as Map<dynamic, dynamic>;
      for (var entry in coopsData.entries) {
        final coopMap = Map<String, dynamic>.from(entry.value as Map);
        if (coopMap['todoID'] == todoId) {
          return Coop.fromMap(coopMap);
        }
      }
    }
    return null; // Return null if no matching coop is found
  }

Future<void> addPending(String coopId, BuildContext context) async {
    String verifiedName = context.read<TodoState>().currentUser?.verifiedName ?? '';
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception("No authenticated user found");
    }

    final DataSnapshot? coopSnapshot = await FirebaseDBService.instance.read(path: "coop/$coopId");
    if (coopSnapshot == null || !coopSnapshot.exists) {
      throw Exception("No coop found with ID: $coopId");
    }

    final String path = "coop/$coopId/pending/${DateTime.now().millisecondsSinceEpoch}";
    await FirebaseDBService.instance.create(
      path: path,
      data: {
        'verifiedName': verifiedName,
        'pendingMemberUID': currentUser.uid,
        'status': 'pending',
        'invitedAt': ServerValue.timestamp, 
      },
    );
    print("Pending member added for coop $coopId with verifiedName $verifiedName");
  }

  // Load pending members for a coop
  Future<List<Map<String, dynamic>>> loadPendings(String coopId) async {
    final DataSnapshot? snapshot = await FirebaseDBService.instance.read(path: "coop/$coopId/pending");
    if (snapshot == null || !snapshot.exists) {
      return [];
    }

    final Map<dynamic, dynamic>? data = snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) {
      return [];
    }

    return data.entries.map((entry) {
      return {
        'key': entry.key,
        'verifiedName': entry.value['verifiedName'],
        'pendingMemberUID': entry.value['pendingMemberUID'],
        'status': entry.value['status'],
        'invitedAt': entry.value['invitedAt'],
      };
    }).toList();
  }


Future<void> saveCoop(Coop coop) async {
  final String coopPath = "coop/${coop.coopID}";
  await FirebaseDBService.instance.update(
    path: coopPath,
    data: coop.toMap(),
  );
}

  List<RealtimeCheckin> toRealtimeCheckins(Coop coop) {
    return coop.members.entries.map((entry) {
      return RealtimeCheckin(
        member: entry.value, 
        isChecked: false,  
      );
    }).toList();
  }

  // service/firebase_db_service.dart (partial)
  // Approve a pending member and move to members
  Future<String> approvePending(Coop coop, Pending pendingMember) async {
    final DataSnapshot? snapshot = await FirebaseDBService.instance.read(
      path: "coop/${coop.coopID}/pending/${pendingMember.key}",
    );

    if (snapshot == null || !snapshot.exists) {
      throw Exception("Pending member not found");
    }

    final Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
    final String verifiedName = data['verifiedName'] as String;

    await FirebaseDBService.instance.delete(
      path: "coop/${coop.coopID}/pending/${pendingMember.key}",
    );

    await FirebaseDBService.instance.update(
      path: "coop/${coop.coopID}/members",
      data: {
        verifiedName : Role.Member.name
      },
    );

    CoopSQLite coopSqlite = CoopSQLite(todoID: coop.todoID, 
    userID: pendingMember.pendingMemberUID, 
    role: Role.Member.name);

    CoopSQLiteService.instance.insertCoop(coopSqlite);

    print("✅ Pending member $verifiedName approved and moved to members for coop ${coop.coopID}");
    return verifiedName;
  }

  Future<void> createCheckins(String path, List<RealtimeCheckin> checkins) async {
    final Map<String, dynamic> data = {
      for (var checkin in checkins)
        checkin.member.replaceAll(RegExp(r'[./#\\[\\]]'), '_'): checkin.toMap(),
    };

    await FirebaseDBService.instance.create(
      path: path,
      data: data,
    );

    print("✅ Checkins created at $path");
  }

Future<List<RealtimeCheckin>> getCheckinsByTodoId(String todoId) async {
  final Coop? coop = await CoopService.instance.loadCoopByTodoId(todoId);
  if (coop == null) {
    throw Exception('No coop found for todoId: $todoId');
  }

  final String path = 'Checkin/${coop.coopID}';
  final DataSnapshot? snapshot = await FirebaseDBService.instance.read(path: path);

  if (snapshot?.value == null) {
    return [];
  }

  final Map<dynamic, dynamic> checkinsData = snapshot?.value as Map<dynamic, dynamic>;
  List<RealtimeCheckin> checkins = checkinsData.entries.map((entry) {
    final checkinMap = Map<String, dynamic>.from(entry.value as Map);
    return RealtimeCheckin.fromMap(checkinMap);
  }).toList();

  //thêm sau
  // // (Tùy chọn) Thêm listener realtime
  // ref.onValue.listen((event) {
  //   final Map<dynamic, dynamic>? updatedData = event.snapshot.value as Map<dynamic, dynamic>?;
  //   if (updatedData != null) {
  //     final updatedCheckins = updatedData.entries.map((entry) {
  //       final checkinMap = Map<String, dynamic>.from(entry.value as Map);
  //       return RealtimeCheckin.fromMap(checkinMap);
  //     }).toList();
  //     // Cập nhật UI hoặc state tại đây (cần context hoặc state management)
  //     print("Realtime update: $updatedCheckins");
  //   }
  // }, onError: (error) {
  //   print("Realtime listener error: $error");
  // });

  return checkins;
}

  // Cập nhật checkins
  Future<void> updateCheckins(String path, List<RealtimeCheckin> checkins) async {
    final Map<String, dynamic> data = {
      for (var checkin in checkins)
        checkin.member.replaceAll(RegExp(r'[./#\\[\\]]'), '_'): checkin.toMap(),
    };

    await FirebaseDBService.instance.update(
      path: path,
      data: data,
    );

    print("✅ Checkins updated at $path");
  }

}
