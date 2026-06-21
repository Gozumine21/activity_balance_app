import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/profile_store.dart';

class ProfileSetupScreen extends StatefulWidget {
  final UserProfile? initial;
  final void Function(UserProfile profile) onSaved;

  const ProfileSetupScreen({super.key, this.initial, required this.onSaved});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _weightController = TextEditingController(
    text: widget.initial?.weightKg.toString() ?? '',
  );
  late final _heightController = TextEditingController(
    text: widget.initial?.heightCm.toString() ?? '',
  );
  late final _ageController = TextEditingController(
    text: widget.initial?.age.toString() ?? '',
  );
  Sex _sex = Sex.male;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _sex = widget.initial!.sex;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = UserProfile(
      weightKg: double.parse(_weightController.text),
      heightCm: double.parse(_heightController.text),
      age: int.parse(_ageController.text),
      sex: _sex,
    );
    await ProfileStore().save(profile);
    widget.onSaved(profile);
    if (mounted && widget.initial != null) {
      Navigator.of(context).pop();
    }
  }

  String? _requiredNumber(String? value) {
    if (value == null || value.isEmpty) return '入力してください';
    if (double.tryParse(value) == null) return '数値を入力してください';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('プロフィール設定')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text('基礎代謝の計算に使用します', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: '体重 (kg)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _heightController,
                decoration: const InputDecoration(labelText: '身長 (cm)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(labelText: '年齢'),
                keyboardType: TextInputType.number,
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              RadioGroup<Sex>(
                groupValue: _sex,
                onChanged: (value) => setState(() => _sex = value!),
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile(value: Sex.male, title: const Text('男性')),
                    ),
                    Expanded(
                      child: RadioListTile(value: Sex.female, title: const Text('女性')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _submit, child: const Text('保存')),
            ],
          ),
        ),
      ),
    );
  }
}
