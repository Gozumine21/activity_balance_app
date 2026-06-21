import 'package:flutter/material.dart';

import '../models/activity_intensity.dart';
import '../models/user_profile.dart';
import '../services/activity_calculator.dart';

class HomeScreen extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onEditProfile;

  const HomeScreen({super.key, required this.profile, required this.onEditProfile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _intakeController = TextEditingController();
  final _sleepController = TextEditingController();
  final _exerciseController = TextEditingController();
  ActivityIntensity _intensity = ActivityIntensity.moderate;
  ActivityResult? _result;

  String? _requiredNumber(String? value) {
    if (value == null || value.isEmpty) return '入力してください';
    if (double.tryParse(value) == null) return '数値を入力してください';
    return null;
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;
    final result = ActivityCalculator.calculate(
      profile: widget.profile,
      intakeCalories: double.parse(_intakeController.text),
      sleepHours: double.parse(_sleepController.text),
      exerciseMinutes: double.parse(_exerciseController.text),
      intensity: _intensity,
    );
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ActivityBalance'),
        actions: [
          IconButton(
            onPressed: widget.onEditProfile,
            icon: const Icon(Icons.person_outline),
            tooltip: 'プロフィール編集',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '基礎代謝(BMR): ${widget.profile.bmr.toStringAsFixed(0)} kcal/日',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _intakeController,
                decoration: const InputDecoration(labelText: '今日の摂取カロリー (kcal)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sleepController,
                decoration: const InputDecoration(labelText: '睡眠時間 (時間)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _exerciseController,
                decoration: const InputDecoration(labelText: '今日すでに運動した時間 (分)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ActivityIntensity>(
                initialValue: _intensity,
                decoration: const InputDecoration(labelText: '運動強度'),
                items: ActivityIntensity.values
                    .map((i) => DropdownMenuItem(value: i, child: Text(i.label)))
                    .toList(),
                onChanged: (value) => setState(() => _intensity = value!),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _calculate, child: const Text('計算する')),
              const SizedBox(height: 24),
              if (_result != null) _ResultCard(result: _result!),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ActivityResult result;

  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    if (result.isDeficit) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'カロリーが不足しています',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.red),
              ),
              const SizedBox(height: 8),
              Text('不足: ${result.remainingCalories.abs().toStringAsFixed(0)} kcal'),
              const SizedBox(height: 4),
              const Text('これ以上の運動は控えて、食事や休息を優先しましょう。'),
            ],
          ),
        ),
      );
    }
    final hours = result.remainingMinutes / 60;
    return Card(
      color: Colors.teal.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('あと動ける時間', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              '${result.remainingMinutes.toStringAsFixed(0)} 分 (約 ${hours.toStringAsFixed(1)} 時間)',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('残りカロリー: ${result.remainingCalories.toStringAsFixed(0)} kcal'),
            Text('睡眠による活動効率: ${(result.sleepFactor * 100).toStringAsFixed(0)}%'),
          ],
        ),
      ),
    );
  }
}
