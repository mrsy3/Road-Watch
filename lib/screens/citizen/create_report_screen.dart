import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/babel_regions.dart';
import '../../core/theme/app_theme.dart';
import '../../services/roadwatch_service.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _service = RoadWatchService();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _picker = ImagePicker();

  String _category = BabelRegions.damageCategories.first;
  String _region = BabelRegions.selectableRegions.first;
  File? _photoFile;
  double? _lat;
  double? _lng;
  bool _gettingGps = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _fetchGps();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked =
        await _picker.pickImage(source: source, imageQuality: 75, maxWidth: 1280);
    if (picked != null && mounted) {
      setState(() => _photoFile = File(picked.path));
    }
  }

  Future<void> _fetchGps() async {
    setState(() => _gettingGps = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Aktifkan GPS perangkat terlebih dahulu.');

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever ||
          perm == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak.');
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
        });
      }
    } catch (e) {
      if (mounted) {
        // Fallback koordinat default Pangkalpinang agar mudah diuji di emulator
        setState(() {
          _lat ??= -2.1316;
          _lng ??= 106.1169;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Info GPS: ${e.toString().replaceAll("Exception: ", "")}')),
        );
      }
    } finally {
      if (mounted) setState(() => _gettingGps = false);
    }
  }

  Future<void> _submit() async {
    if (_photoFile == null) {
      _msg('Ambil foto kondisi jalan terlebih dahulu.');
      return;
    }
    if (_titleCtrl.text.trim().isEmpty) {
      _msg('Judul atau patokan lokasi wajib diisi.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await _service.createReport(
        title: _titleCtrl.text,
        category: _category,
        region: _region,
        description: _descCtrl.text,
        lat: _lat ?? -2.1316,
        lng: _lng ?? 106.1169,
        photoBefore: _photoFile!,
      );
      if (mounted) {
        _msg('Laporan berhasil dikirim!');
        Navigator.pop(context, true);
      }
    } catch (e) {
      _msg('Gagal mengirim: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan Kerusakan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Foto Kondisi Jalan (Wajib)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => showModalBottomSheet(
                context: context,
                builder: (_) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.camera_alt),
                        title: const Text('Ambil dari Kamera'),
                        onTap: () {
                          Navigator.pop(context);
                          _pickImage(ImageSource.camera);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo_library),
                        title: const Text('Pilih dari Galeri'),
                        onTap: () {
                          Navigator.pop(context);
                          _pickImage(ImageSource.gallery);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              child: Container(
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: _photoFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(_photoFile!, fit: BoxFit.cover),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              size: 42, color: AppTheme.primarySlate),
                          SizedBox(height: 8),
                          Text('Ketuk untuk ambil foto jalan',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('Foto otomatis disimpan ke Supabase Storage',
                              style: TextStyle(
                                  fontSize: 11, color: AppTheme.textMuted)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // GPS Card dengan styling lebih modern
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF16A34A).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF16A34A).withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.gps_fixed, 
                      color: Color(0xFF15803D), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _gettingGps
                              ? 'Mengambil titik GPS...'
                              : 'Koordinat GPS Terkunci',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Color(0xFF166534),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _lat != null
                              ? '${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}'
                              : 'Belum tersedia',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF15803D),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _gettingGps ? null : _fetchGps,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Perbarui'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF15803D),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Form fields dengan label icons
            const Row(
              children: [
                Icon(Icons.map_outlined, size: 18, color: AppTheme.primarySlate),
                SizedBox(width: 8),
                Text(
                  'Wilayah Kabupaten/Kota',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primarySlate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _dropdown(
              value: _region,
              items: BabelRegions.selectableRegions,
              onChanged: (v) => setState(() => _region = v),
            ),
            const SizedBox(height: 18),

            const Row(
              children: [
                Icon(Icons.category_outlined, size: 18, color: AppTheme.primarySlate),
                SizedBox(width: 8),
                Text(
                  'Kategori Kerusakan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primarySlate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _dropdown(
              value: _category,
              items: BabelRegions.damageCategories,
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 18),

            const Row(
              children: [
                Icon(Icons.title_outlined, size: 18, color: AppTheme.primarySlate),
                SizedBox(width: 8),
                Text(
                  'Judul / Patokan Lokasi',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primarySlate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                hintText: 'Contoh: Lubang besar dekat Simpang Koba',
                prefixIcon: Icon(Icons.edit_location_alt_outlined),
              ),
            ),
            const SizedBox(height: 18),

            const Row(
              children: [
                Icon(Icons.description_outlined, size: 18, color: AppTheme.primarySlate),
                SizedBox(width: 8),
                Text(
                  'Deskripsi Kerusakan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primarySlate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Ceritakan kondisi dan tingkat bahaya jalan...',
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: AppTheme.primarySlate),
                    )
                  : const Text('Kirim Laporan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight, width: 1.5),
        boxShadow: AppTheme.cardShadow,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.primarySlate,
            fontWeight: FontWeight.w500,
          ),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}