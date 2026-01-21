import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:terapia_app/features/numerology/providers/numerology_provider.dart';
import 'package:terapia_app/features/auth/providers/auth_provider.dart';
import 'package:terapia_app/core/constants/app_colors.dart';

class NumerologyInputScreen extends StatefulWidget {
  const NumerologyInputScreen({super.key});

  @override
  State<NumerologyInputScreen> createState() => _NumerologyInputScreenState();
}

class _NumerologyInputScreenState extends State<NumerologyInputScreen> {
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  DateTime? _selectedDate;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _calculate() async {
    if (_nameController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    final provider = context.read<NumerologyProvider>();
    await provider.calculatePreview(
      _nameController.text.trim(),
      _dateController.text, // "YYYY-MM-DD"
    );

    if (provider.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error!), backgroundColor: AppColors.error),
        );
      }
    } else {
      if (mounted) context.push('/numerology/result');
    }
  }

  @override
  void initState() {
    super.initState();
    // Load history or cache when screen opens
    Future.microtask(() {
       // We load history which handles cache logic inside
       context.read<NumerologyProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NumerologyProvider>();
    final authProvider = context.watch<AuthProvider>();
    final isPremium = authProvider.isPremium;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Numerología'),
        backgroundColor: Colors.transparent,
        elevation: 0,
       ),
      body: Builder(
        builder: (context) {
          if (authProvider.user != null) {
            print('DEBUG UI: User: ${authProvider.user!.email}, Premium: $isPremium');
          }

          if (isPremium) {
            return _buildPremiumView(context, provider);
          }
          
          return provider.hasCachedResult
            ? _buildCachedView(context)
            : _buildInputForm(context, provider, isPremium: false);
        }
      ),
    );
  }

  Widget _buildPremiumView(BuildContext context, NumerologyProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Text(
            'Historial de Mapas',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          
          // History List
          if (provider.history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('No hay mapas guardados aún.', style: TextStyle(color: Colors.white54)),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = provider.history[index];
                
                // Fallback logic for label
                String name = 'Mapa sin nombre';
                String date = DateFormat('yyyy-MM-dd').format(item.createdAt);

                if (item.label != null && item.label!.isNotEmpty) {
                  final parts = item.label!.split('\n');
                  if (parts.isNotEmpty) name = parts.first;
                  if (parts.length > 1) date = parts.last;
                } else {
                  // Try to recover from JSON
                  try {
                    final map = jsonDecode(item.jsonData);
                    if (map['fullNameResult'] != null) {
                      name = map['fullNameResult'];
                    }
                    if (map['birthDateResult'] != null) {
                      date = map['birthDateResult'];
                    }
                  } catch (_) {}
                }

                return Card(
                  color: AppColors.surface,
                  child: ListTile(
                    leading: const CircleAvatar(
                       backgroundColor: AppColors.primary,
                       child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(date, style: const TextStyle(color: Colors.white60)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.white54),
                          onPressed: () async {
                             final confirm = await showDialog<bool>(
                               context: context,
                               builder: (ctx) => AlertDialog(
                                 title: const Text('Eliminar Mapa'),
                                 content: const Text('¿Estás seguro de que quieres eliminar este mapa de tu historial?'),
                                 actions: [
                                   TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                                   TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
                                 ],
                               )
                             );
                             
                             if (confirm == true) {
                               provider.deleteFromHistory(item);
                             }
                          },
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    onTap: () {
                      provider.selectFromHistory(item);
                      context.push('/numerology/result');
                    },
                  ),
                ).animate().fadeIn(delay: (50 * index).ms);
              },
            ),
            
          const SizedBox(height: 32),
          
          // Collapsible New Calculation Form
          Card(
            color: Colors.white.withOpacity(0.05),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.white, width: 1), // White border
            ),
            child: ExpansionTile(
              title: const Text(
                'Nuevo Cálculo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white), // White Text
              ),
              leading: const Icon(Icons.add_circle, color: Colors.white), // White Icon
              childrenPadding: const EdgeInsets.all(16),
              children: [
                _buildInputFields(context, provider),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  // Refactored input fields to be reusable
  Widget _buildInputFields(BuildContext context, NumerologyProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Nombre Completo',
            prefixIcon: Icon(Icons.person),
            helperText: 'Como aparece en tu acta de nacimiento'
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _dateController,
          decoration: const InputDecoration(
            labelText: 'Fecha de Nacimiento',
            prefixIcon: Icon(Icons.calendar_today),
          ),
          readOnly: true,
          onTap: () => _selectDate(context),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: provider.isLoading ? null : _calculate,
          child: provider.isLoading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Calcular'),
        ),
      ],
    );
  }

  // Adjusted _buildInputForm to use the refactored fields
  Widget _buildInputForm(BuildContext context, NumerologyProvider provider, {required bool isPremium}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
           Text(
            'Descubre tu Mapa',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ).animate().fadeIn(),
          const SizedBox(height: 32),
          _buildInputFields(context, provider),
        ],
      ),
    );
  }

  Widget _buildCachedView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history_edu, size: 80, color: Colors.cyanAccent),
            const SizedBox(height: 24),
            Text(
              'Tu Mapa ya está calculado',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
             const Text(
              'Como usuario gratuito, puedes consultar tu mapa numerológico existente en cualquier momento.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/numerology/result'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Ver mi Mapa'),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  // TODO: Go to subscription screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Funcionalidad de Suscripción Próximamente')),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.amberAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.amberAccent),
                ),
                child: const Text('Actualizar a Premium (Calcular Nuevos)'),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }


}
