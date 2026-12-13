import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:godseye/viewModel/auth/LoginPageViewModel.dart';

import '../../widgets/AliveCyberBackground.dart';
import '../../widgets/GodsEyeWidget.dart';
import '../../widgets/NeonLoginCard.dart';
import '../home/HomePage.dart';


final loginPageViewModelProvider =
ChangeNotifierProvider.autoDispose<LoginPageViewModel>(
      (ref) => LoginPageViewModel(),
);

class LoginPage extends ConsumerStatefulWidget {
  final VoidCallback? onAuthenticated;

  const LoginPage({super.key, this.onAuthenticated});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final vm = ref.read(loginPageViewModelProvider);
    final credential = await vm.submit(
      email: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      displayName: _nameController.text,
    );

    if (!mounted || credential == null) return;

    if (widget.onAuthenticated != null) {
      widget.onAuthenticated!.call();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(loginPageViewModelProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF030906),
      body: AliveCyberBackground(
        hasError: vm.errorMessage != null,
        isBusy: vm.isLoading,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GodsEyeWidget(
                      isBusy: vm.isLoading,
                      hasError: vm.errorMessage != null,
                    ),
                    const SizedBox(height: 22),
                    NeonLoginCard(
                      vm: vm,
                      nameController: _nameController,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      confirmPasswordController: _confirmPasswordController,
                      onSubmit: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}