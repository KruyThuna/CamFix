import 'package:flutter/material.dart';

import '../services/current_technician.dart';
import '../services/token_store.dart';
import '../../widgets/animated_camfix_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!await TokenStore.instance.hasToken()) {
      _go('/language');
      return;
    }
    await CurrentTechnician.instance.refresh();
    final profile = CurrentTechnician.instance.value;
    if (!mounted) return;
    if (profile == null) {
      _go('/login'); // token stale / rejected
    } else if (profile.isApproved && !profile.isSuspended) {
      _go('/home');
    } else {
      _go('/pending');
    }
  }

  void _go(String route) {
    if (mounted) Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFEDEDF2),
      body: Center(child: AnimatedCamFixLogo(size: 180)),
    );
  }
}
