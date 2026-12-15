import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_07/logic/session/session_cubit.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static final _formKey = GlobalKey<FormState>();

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
        var name = '';
        var email = '';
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
                          'Ваш Smart Garden — під контролем',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Увійдіть у локальний профіль, щоб продовжити.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        TextFormField(
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Ім’я',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          onSaved: (value) => name = value?.trim() ?? '',
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Введіть ім’я.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Електронна пошта',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          onSaved: (value) => email = value?.trim() ?? '',
                          validator: (value) =>
                              value == null ||
                                  !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                      .hasMatch(value.trim())
                              ? 'Введіть коректну електронну пошту.'
                              : null,
                          onFieldSubmitted: (_) {
                            final form = _formKey.currentState!;
                            if (!form.validate() || state.isBusy) return;
                            form.save();
                            context.read<SessionCubit>().signIn(name, email);
                          },
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: state.isBusy
                                ? null
                                : () {
                                    final form = _formKey.currentState!;
                                    if (!form.validate()) return;
                                    form.save();
                                    context.read<SessionCubit>().signIn(
                                      name,
                                      email,
                                    );
                                  },
                            child: Text(
                              state.isBusy ? 'Збереження…' : 'Продовжити',
                            ),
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
