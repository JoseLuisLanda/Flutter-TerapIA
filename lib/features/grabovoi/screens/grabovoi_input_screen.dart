import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:terapia_app/features/grabovoi/providers/grabovoi_provider.dart';
import 'package:terapia_app/core/constants/app_colors.dart';

class GrabovoiInputScreen extends StatefulWidget {
  final String category;

  const GrabovoiInputScreen({super.key, required this.category});

  @override
  State<GrabovoiInputScreen> createState() => _GrabovoiInputScreenState();
}

class _GrabovoiInputScreenState extends State<GrabovoiInputScreen> {
  final _intentController = TextEditingController();

  Future<void> _generate() async {
    final text = _intentController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor escribe tu intención')),
      );
      return;
    }

    // Split by comma or spaces and clean up
    final keywords = text
        .split(RegExp(r'[,\s]+'))
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();

    final provider = context.read<GrabovoiProvider>();
    await provider.generateProtocol(keywords);

    if (provider.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error!), backgroundColor: AppColors.error),
        );
      }
    } else {
      if (mounted) context.push('/grabovoi/result');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GrabovoiProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Intención: ${widget.category.toUpperCase()}'),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             Text(
              '¿Qué deseas manifestar?',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ).animate().fadeIn(),
            const SizedBox(height: 8),
             Text(
              'Sé específico. Ej: "Curar mi dolor de cabeza" o "Atraer clientes nuevos"',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white60),
              textAlign: TextAlign.center,
            ).animate().fadeIn(),
            const SizedBox(height: 32),
            TextField(
              controller: _intentController,
              decoration: const InputDecoration(
                labelText: 'Tu Intención',
                prefixIcon: Icon(Icons.psychology_alt),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: provider.isLoading ? null : _generate,
              child: provider.isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Generar Protocolo'),
            ).animate().fadeIn(delay: 400.ms),
          ],
        ),
      ),
    );
  }
}
