
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../models/app_models.dart';

class RoadWatchService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  User? get currentFirebaseUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // =====================================================
  // TEST KONEKSI SUPABASE & DNS
  // =====================================================

  Future<void> testSupabaseConnection() async {
    const host = 'pbbmxkusmcwetgizpiqb.supabase.co';

    try {
      debugPrint('=== TEST DNS SUPABASE ===');

      final addresses = await InternetAddress.lookup(host);

      for (final address in addresses) {
        debugPrint('IP ditemukan: ${address.address}');
      }

      debugPrint('DNS BERHASIL');

      final response = await _supabase
          .from('users')
          .select('firebase_uid')
          .limit(1);

      debugPrint('SUPABASE BERHASIL: $response');
    } catch (e, stackTrace) {
      debugPrint('SUPABASE GAGAL: $e');
      debugPrint('$stackTrace');
    }
  }

  // =====================================================
  // AUTHENTICATION
  // =====================================================

  Future<AppUser> register({
    required String nama,
    required String email,
    required String password,
    required String role,
    String? wilayahKerja,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = cred.user!.uid;

    final data = {
      'firebase_uid': uid,
      'nama': nama.trim(),
      'email': email.trim(),
      'role': role,
      'wilayah_kerja': wilayahKerja,
      'is_verified': role != 'petugas',
    };

    await _supabase.from('users').insert(data);

    return AppUser.fromJson(data);
  }

  Future<AppUser?> login({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return getCurrentUserProfile();
  }

  Future<void> logout() async => _auth.signOut();

  Future<AppUser?> getCurrentUserProfile() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    final res = await _supabase
        .from('users')
        .select()
        .eq('firebase_uid', user.uid)
        .maybeSingle();

    if (res == null) {
      final fallback = {
        'firebase_uid': user.uid,
        'nama': user.email?.split('@').first ?? 'Pengguna',
        'email': user.email ?? '',
        'role': 'masyarakat',
        'is_verified': true,
      };

      await _supabase.from('users').upsert(fallback);

      return AppUser.fromJson(fallback);
    }

    return AppUser.fromJson(res);
  }

  // =====================================================
  // STORAGE
  // =====================================================

  Future<String> uploadPhoto(File file, String folder) async {
    final ext = file.path.split('.').last;

    final path =
        '$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _supabase.storage
        .from('roadwatch-photos')
        .upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    return _supabase.storage
        .from('roadwatch-photos')
        .getPublicUrl(path);
  }

  // =====================================================
  // REPORTS
  // =====================================================

  Future<List<ReportModel>> fetchReports({
    String? region,
    String? category,
    String? reporterUid,
    String? assignedOfficerUid,
  }) async {
    var query = _supabase.from('reports').select();

    if (region != null &&
        region != 'Semua Kab/Kota (7 Wilayah)') {
      query = query.eq('region', region);
    }

    if (category != null && category != 'Semua') {
      query = query.eq('category', category);
    }

    if (reporterUid != null) {
      query = query.eq('reporter_uid', reporterUid);
    }

    if (assignedOfficerUid != null) {
      query = query.eq(
        'assigned_officer_uid',
        assignedOfficerUid,
      );
    }

    final data = await query.order(
      'created_at',
      ascending: false,
    );

    return (data as List)
        .map((e) => ReportModel.fromJson(e))
        .toList();
  }

  Future<List<TimelineItem>> fetchTimelines(
    String reportId,
  ) async {
    final data = await _supabase
        .from('report_timelines')
        .select()
        .eq('report_id', reportId)
        .order('created_at', ascending: true);

    return (data as List)
        .map((e) => TimelineItem.fromJson(e))
        .toList();
  }

  Future<void> createReport({
    required String title,
    required String category,
    required String region,
    required String description,
    required double lat,
    required double lng,
    required File photoBefore,
  }) async {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final photoUrl = await uploadPhoto(
      photoBefore,
      'before',
    );

    final code =
        'RW-${100 + (DateTime.now().millisecondsSinceEpoch % 900)}';

    final inserted = await _supabase
        .from('reports')
        .insert({
          'report_code': code,
          'title': title.trim(),
          'category': category,
          'region': region,
          'description': description.trim(),
          'latitude': lat,
          'longitude': lng,
          'photo_before_url': photoUrl,
          'status': 'Menunggu',
          'reporter_uid': uid,
        })
        .select()
        .single();

    await _supabase.from('report_timelines').insert({
      'report_id': inserted['id'],
      'step_title': 'Laporan Diterima',
      'note':
          'Dilaporkan oleh masyarakat melalui aplikasi RoadWatch.',
    });
  }

  // =====================================================
  // ADMIN
  // =====================================================

  Future<List<AppUser>> fetchOfficers() async {
    final data = await _supabase
        .from('users')
        .select()
        .eq('role', 'petugas')
        .order('created_at', ascending: false);

    return (data as List)
        .map((e) => AppUser.fromJson(e))
        .toList();
  }

  Future<void> verifyOfficer(
    String uid,
    bool isVerified,
  ) async {
    await _supabase
        .from('users')
        .update({'is_verified': isVerified})
        .eq('firebase_uid', uid);
  }

  Future<void> assignOfficer({
    required String reportId,
    required String officerUid,
    required String officerName,
  }) async {
    await _supabase.from('reports').update({
      'assigned_officer_uid': officerUid,
      'status': 'Diproses',
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', reportId);

    await _supabase.from('report_timelines').insert({
      'report_id': reportId,
      'step_title': 'Diverifikasi Admin & Ditugaskan',
      'note': 'Ditugaskan kepada petugas: $officerName.',
    });
  }

  // =====================================================
  // OFFICER
  // =====================================================

  Future<void> updateReportProgress({
    required String reportId,
    required String status,
    required String note,
    File? photoAfter,
  }) async {
    if (status == 'Selesai' && photoAfter == null) {
      throw Exception(
        'Foto bukti perbaikan wajib diunggah untuk status Selesai.',
      );
    }

    String? afterUrl;

    if (photoAfter != null) {
      afterUrl = await uploadPhoto(
        photoAfter,
        'after',
      );
    }

    final updates = <String, dynamic>{
      'status': status,
      'officer_note': note.trim(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (afterUrl != null) {
      updates['photo_after_url'] = afterUrl;
    }

    await _supabase
        .from('reports')
        .update(updates)
        .eq('id', reportId);

    await _supabase.from('report_timelines').insert({
      'report_id': reportId,
      'step_title': status == 'Selesai'
          ? 'Perbaikan Selesai'
          : 'Pembaruan Penanganan Petugas',
      'note': note.trim().isEmpty
          ? 'Status diperbarui menjadi $status.'
          : note.trim(),
    });
  }
}
