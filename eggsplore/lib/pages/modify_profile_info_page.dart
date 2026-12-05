import 'dart:io';
import 'package:eggsplore/constants/api_config.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/model/user.dart';
import 'package:eggsplore/service/user_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Edit profil: foto di header bermotif, lalu dua kartu isian
/// (akun, kontak & alamat) dan tombol simpan tetap di bawah.
class ModifyProfileInfoPage extends StatefulWidget {
  final User currentUser;
  const ModifyProfileInfoPage({super.key, required this.currentUser});

  @override
  State<ModifyProfileInfoPage> createState() => _ModifyProfileInfoPageState();
}

class _ModifyProfileInfoPageState extends State<ModifyProfileInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  File? _selectedImage;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.currentUser.name;
    _emailController.text = widget.currentUser.email;
    _phoneController.text = widget.currentUser.phoneNumber ?? '';
    _addressController.text = widget.currentUser.address ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _selectedImage = File(picked.path));
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: error ? AppColors.danger : AppColors.ink,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final updatedData = {
      "name": _nameController.text.trim(),
      "email": _emailController.text.trim(),
      "phone_number": _phoneController.text.trim(),
      "address": _addressController.text.trim(),
    };

    try {
      final success = await UserService.updateUserProfile(
        updatedData,
        imagePath: _selectedImage?.path,
      );
      if (!mounted) return;
      if (success) {
        _snack(AppStrings.modifysuccessprofile);
        Navigator.pop(context);
      } else {
        setState(() => _saving = false);
        _snack(AppStrings.modifyfailprofile, error: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack('${AppStrings.failedattempt} $e', error: true);
    }
  }

  String? get _currentImageUrl {
    final img = widget.currentUser.image;
    if (img == null || img.isEmpty) return null;
    return img.startsWith('http') ? img : '${ApiConfig.serverUrl}$img';
  }

  InputDecoration _decoration(
    String hint,
    IconData icon, {
    bool topIcon = false,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
      prefixIcon: topIcon ? null : Icon(icon, size: 20, color: AppColors.muted),
      filled: true,
      fillColor: AppColors.canvas,
      contentPadding: topIcon
          ? const EdgeInsets.fromLTRB(48, 14, 14, 14)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.6),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 1.6),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, {
    String? hint,
    TextInputType? type,
    int maxLines = 1,
    int? minLines,
    String? helper,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Stack(
            children: [
              TextFormField(
                controller: controller,
                keyboardType: type,
                maxLines: maxLines,
                minLines: minLines,
                style: const TextStyle(fontSize: 14.5, color: AppColors.ink),
                decoration: _decoration(
                  hint ?? label,
                  icon,
                  topIcon: maxLines > 1,
                ),
                validator: validator,
              ),
              if (maxLines > 1)
                Positioned(
                  left: 14,
                  top: 14,
                  child: Icon(icon, size: 20, color: AppColors.muted),
                ),
            ],
          ),
          if (helper != null) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    helper,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _card(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.ink),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _avatar() {
    final url = _currentImageUrl;
    final Widget image = _selectedImage != null
        ? Image.file(_selectedImage!, fit: BoxFit.cover)
        : (url != null
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _AvatarPlaceholder(),
                )
              : const _AvatarPlaceholder());

    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: SizedBox(width: 96, height: 96, child: image),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header foto
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      AppImages.shopPattern,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 22),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _avatar(),
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: _pickImage,
                            child: const Text(
                              'Ubah Foto',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _card('Informasi Akun', Icons.person_outline_rounded, [
                    _field(
                      'Nama Lengkap',
                      _nameController,
                      Icons.badge_outlined,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Masukkan nama lengkap'
                          : null,
                    ),
                    _field(
                      'Email',
                      _emailController,
                      Icons.mail_outline_rounded,
                      type: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Masukkan email';
                        }
                        return v.contains('@')
                            ? null
                            : 'Format email tidak valid';
                      },
                    ),
                  ]),
                  const SizedBox(height: 12),
                  _card('Kontak & Alamat', Icons.location_on_outlined, [
                    _field(
                      'Nomor Telepon',
                      _phoneController,
                      Icons.phone_outlined,
                      type: TextInputType.phone,
                      hint: 'Contoh: 081234567890',
                    ),
                    _field(
                      'Alamat Pengiriman',
                      _addressController,
                      Icons.home_outlined,
                      minLines: 2,
                      maxLines: 6,
                      hint:
                          'Nama jalan, nomor rumah, RT/RW, kelurahan, kota, dan kode pos',
                      helper:
                          'Alamat ini dipakai sebagai tujuan pengiriman pesananmu.',
                    ),
                  ]),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _saving ? null : _submitForm,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.ink,
                      ),
                    )
                  : const Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.canvas,
    child: const Icon(Icons.person_rounded, size: 52, color: AppColors.muted),
  );
}
