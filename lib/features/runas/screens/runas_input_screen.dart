import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:terapia_app/core/constants/app_colors.dart';
import 'package:terapia_app/features/runas/providers/runas_provider.dart';

class RunasInputScreen extends StatefulWidget {
  const RunasInputScreen({super.key});

  @override
  State<RunasInputScreen> createState() => _RunasInputScreenState();
}

class _RunasInputScreenState extends State<RunasInputScreen> {
  String? _selectedIntention;
  
  // Keywords mapped to likely rune descriptors for better matching
  final Map<String, String> _intentions = {
    'Salud y Fuerza': 'salud', // Uruz
    'Prosperidad y Dinero': 'riqueza', // Fehu
    'Protección': 'protección', // Thurisaz, Algiz
    'Sabiduría y Estudio': 'sabiduría', // Ansuz
    'Viajes y Movimiento': 'viaje', // Raidho
    'Creatividad': 'creatividad', // Kenaz
    'Amor y Pareja': 'alianzas', // Gebo (Regalo y Asociación) -> 'alianzas'? Or 'amor'? Wunjo is 'Alegría'. Berkano 'Fertilidad'.
                                // Let's check JSON: Gebo doesn't say 'amor', says 'alianzas'. 
                                // User text for 'dolor' -> 'curación'. 
                                // Let's simplify to match words IN descriptions.
    'Alegría y Armonía': 'alegría', // Wunjo
    'Transformación': 'transformación', // Hagalaz, Dagaz
    'Paciencia y Resistencia': 'paciencia', // Nauthiz
    'Claridad Mental': 'claridad', // Isa, Kenaz, Sowilo
    'Justicia': 'justicia', // Tiwaz, Jera
    'Fertilidad y Crecimiento': 'fertilidad', // Berkano, Ingwaz
    'Intuición': 'intuición', // Laguz
    'Hogar y Familia': 'hogar', // Othala
  };

  Future<void> _generate() async {
    if (_selectedIntention == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una intención'), backgroundColor: AppColors.error),
      );
      return;
    }
    
    // Unfocus (not needed really) but safe
    FocusScope.of(context).unfocus();

    final keyword = _intentions[_selectedIntention]!;
    // Use 'general' category implicitly or based on keyword analysis if needed
    // The backend handles keyword search
    await context.read<RunasProvider>().generateRuna(keyword: keyword, category: ''); // Empty category for global search

    if (mounted) {
       final provider = context.read<RunasProvider>();
       if (provider.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(provider.error!), backgroundColor: AppColors.error),
          );
       } else if (provider.result != null) {
          context.push('/runas/result');
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<RunasProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text('Consulta de Runas', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/runes_bg.jpg"), // Placeholder or just use colors
            fit: BoxFit.cover,
            opacity: 0.1,
          )
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Descubre tu Runa',
                      style: GoogleFonts.cinzel(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Selecciona tu intención para revelar la runa que te guiará.',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: _intentions.keys.map((intention) {
                        final isSelected = _selectedIntention == intention;
                        return ChoiceChip(
                          label: Text(
                            intention, 
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                            )
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedIntention = selected ? intention : null;
                            });
                          },
                          selectedColor: Colors.cyanAccent,
                          backgroundColor: Colors.white10,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: isSelected ? Colors.cyanAccent : Colors.white24)
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading || _selectedIntention == null ? null : _generate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: Colors.white10,
                  disabledForegroundColor: Colors.white30,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                  shadowColor: Colors.cyanAccent.withOpacity(0.5),
                ),
                child: isLoading 
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('REVELAR RUNA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
