import 'package:flutter/material.dart';
import 'package:eggsplore/widget/auth_extras.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/base/auth_base.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/constants/sizes.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/widget/customForm.dart';
import 'package:eggsplore/pages/provider/auth_provider.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void _handleContinue() async {
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref.read(authProvider.notifier).verifyUser(
          firstNameController.text.trim(),
          lastNameController.text.trim(),
          emailController.text.trim(),
        );
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      Navigator.pushNamed(
        context,
        AppRoutes.newpassword,
        arguments: emailController.text.trim(),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User tidak ditemukan")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Appsized(context);
    return AuthPage(
      title: "Lupa ",
      accentTitle: AppStrings.password,
      subtitle: "Saatnya perbarui passwordmu!",
      imagePaths: AppImages.forgetPassLogo,
      fields: [
        Row(
          children: [
            Expanded(
              child: CustomForm(
                controller: firstNameController,
                label: AppStrings.firstName,
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomForm(
                controller: lastNameController,
                label: AppStrings.lastName,
                prefixIcon: const Icon(Icons.person),
              ),
            ),
          ],
        ),
        SizedBox(height: spacing.xl),
        CustomForm(
          controller: emailController,
          label: AppStrings.email,
          prefixIcon: const Icon(Icons.email),
          width: MediaQuery.of(context).size.width * 0.8,
        ),
      ],
      extra: const AuthNote(
        text:
            'Masukkan nama dan email akunmu. Setelah dicocokkan, kamu bisa '
            'langsung membuat password baru.',
      ),
      footer: AuthFooterLink(
        text: 'Ingat passwordmu?',
        action: 'Masuk',
        onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
      ),
      buttonText: _isLoading ? "Memuat..." : "Lanjut",
      onButtonPressed: _isLoading ? null : _handleContinue,
    );
  }
}
