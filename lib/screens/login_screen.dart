import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_06/logic/session/session_cubit.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegistering = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<SessionCubit>();
    if (_isRegistering) {
      cubit.register(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );
    } else {
      cubit.signIn(_emailController.text.trim(), _passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionCubit, SessionState>(
      listenWhen: (previous, current) => current.error != previous.error,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Icon(
                          Icons.home_rounded,
                          size: 64,
                          color: Color(0xFF167D72),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Безпека дому',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isRegistering
                              ? 'Створіть локальний акаунт.'
                              : 'Увійдіть у свій акаунт.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        if (_isRegistering) ...<Widget>[
                          TextFormField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Ім’я',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) =>
                                _isRegistering &&
                                    (value == null || value.trim().isEmpty)
                                ? 'Введіть ім’я.'
                                : null,
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Електронна пошта',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) =>
                              value == null ||
                                  !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                      .hasMatch(value.trim())
                              ? 'Введіть коректну електронну пошту.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Пароль',
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                          validator: (value) =>
                              value == null || value.length < 8
                              ? 'Пароль має містити щонайменше 8 символів.'
                              : null,
                          onFieldSubmitted: (_) =>
                              state.isBusy ? null : _submit(),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: state.isBusy ? null : _submit,
                            child: Text(
                              state.isBusy
                                  ? 'Зачекайте…'
                                  : _isRegistering
                                  ? 'Створити акаунт'
                                  : 'Увійти',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: state.isBusy
                              ? null
                              : () => setState(
                                  () => _isRegistering = !_isRegistering,
                                ),
                          child: Text(
                            _isRegistering
                                ? 'Вже маєте акаунт? Увійти'
                                : 'Новий користувач? Створити акаунт',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
