import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../data/in_memory_db.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String username = '';
  String password = '';
  bool isLogin = true;
  String name = '';
  String error = '';

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      if (isLogin) {
        if (InMemoryDB.login(username, password)) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        } else {
          setState(() => error = 'بيانات الدخول غير صحيحة');
        }
      } else {
        if (username.isEmpty || password.isEmpty || name.isEmpty) {
          setState(() => error = 'يرجى تعبئة جميع الحقول');
          return;
        }
        InMemoryDB.addUser({
          'username': username,
          'password': password,
          'name': name,
          'salary': '0',
          'profile': '',
        });
        setState(() {
          isLogin = true;
          error = 'تم إنشاء الحساب بنجاح!';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(appName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      if (error.isNotEmpty)
                        Text(error, style: const TextStyle(color: Colors.red)),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'اسم المستخدم'),
                        onSaved: (v) => username = v ?? '',
                        validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'كلمة المرور'),
                        obscureText: true,
                        onSaved: (v) => password = v ?? '',
                        validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                      ),
                      if (!isLogin) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          decoration: const InputDecoration(labelText: 'الاسم'),
                          onSaved: (v) => name = v ?? '',
                          validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                        ),
                      ],
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _submit,
                        child: Text(isLogin ? login : signup),
                      ),
                      TextButton(
                        onPressed: () => setState(() => isLogin = !isLogin),
                        child: Text(isLogin ? signup : login),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
