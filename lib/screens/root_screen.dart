import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/profile_store.dart';
import 'home_screen.dart';
import 'profile_setup_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  final _store = ProfileStore();
  late Future<UserProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _store.load();
  }

  void _onProfileSaved(UserProfile profile) {
    setState(() {
      _profileFuture = Future.value(profile);
    });
  }

  Future<void> _editProfile(UserProfile current) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfileSetupScreen(initial: current, onSaved: _onProfileSaved),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final profile = snapshot.data;
        if (profile == null) {
          return ProfileSetupScreen(onSaved: _onProfileSaved);
        }
        return HomeScreen(
          profile: profile,
          onEditProfile: () => _editProfile(profile),
        );
      },
    );
  }
}
