import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart'; // Ensure this package is added
import 'package:terapia_app/features/numerology/providers/numerology_provider.dart';
import 'package:terapia_app/core/models/numerology_result.dart';
import 'package:terapia_app/core/constants/app_colors.dart';

class NumerologyResultScreen extends StatelessWidget {
  const NumerologyResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine screen text scale for responsive fonts
    final textScale = MediaQuery.of(context).textScaleFactor;
    
    final result = context.select((NumerologyProvider p) => p.result);

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resultados')),
        body: const Center(child: Text('No hay resultados disponibles')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D15), // Deep dark background
      appBar: AppBar(
        title: const Text('Interpretación Maestra', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Section
            const SizedBox(height: 10),
            Text(
              'ANÁLISIS TERAPÉUTICO DIGITAL',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tu Mapa Táctico de Poder',
              style: GoogleFonts.playfairDisplay(
                fontSize: 36 * textScale,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
                color: Colors.white,
                height: 1.1,
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
            
            const SizedBox(height: 20),
            Text(
              'Aquí tienes un análisis numerológico práctico basado en tu fecha de nacimiento. Habla un experto: este es el protocolo energético que guía tu neuroquímica de creencias.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            
            // 2. Quote/Highlight Section
            const SizedBox(height: 32),
            _buildQuoteBox(context, result),
            
            const SizedBox(height: 48),

            // 3. Insight Cards
            // Life Path
            _buildInsightCard(
              context,
              index: "01",
              label: "MISIÓN DE VIDA",
              title: "Sendero Natal: Número ${result.lifePath.number}",
              item: result.lifePath,
              delay: 200,
            ),
            const SizedBox(height: 32),

            // Soul Day (Misión de Alma / Día)
            _buildInsightCard(
              context,
              index: "02",
              label: "MISIÓN DE ALMA (DÍA)",
              title: "Esencia Interna: Número ${result.soulDay.number}",
              item: result.soulDay,
              delay: 300,
            ),
            const SizedBox(height: 32),

            // Karma Month (Personalidad / Karma)
            _buildInsightCard(
              context,
              index: "03",
              label: "PERSONALIDAD (MES)",
              title: "Fuerza Externa: Número ${result.karmaMonth.number}",
              item: result.karmaMonth,
              delay: 400,
            ),
            const SizedBox(height: 32),

             // Gift Year (Don Divino / Año)
            _buildInsightCard(
              context,
              index: "04",
              label: "DON DIVINO (AÑO)",
              title: "Regalo Cósmico: Número ${result.giftYear.number}",
              item: result.giftYear,
              delay: 500,
            ),
            
            const SizedBox(height: 48),
            
            // Final Call to Action or Footer
            Center(
              child: Text(
                'TerapIA Digital v1.0',
                style: TextStyle(color: Colors.white24, fontSize: 12),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteBox(BuildContext context, NumerologyResult result) {
    // Construct a meaningful quote. Priority: LifePath evolution -> Gift title -> Generic.
    String quote = "Tu Don refuerza tu núcleo interno: intuición y protección multiplicadas.";
    if (result.lifePath.evolution.isNotEmpty) {
       quote = "\"${result.lifePath.evolution}\"";
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF004D40).withOpacity(0.4), // Dark Teal
            const Color(0xFF006064).withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.cyanAccent.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Center(
        child: Text(
          quote,
          style: GoogleFonts.inter( // Using Inter or default generic Sans
            color: Colors.cyanAccent,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack);
  }

  Widget _buildInsightCard(
    BuildContext context, {
    required String index,
    required String label,
    required String title,
    required NumerologyItem item,
    int delay = 0,
  }) {
    // If data is empty, skip or show placeholder? Better to show what we have.
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label header
        Row(
          children: [
            Container(
              width: 8, height: 8,
              decoration: const BoxDecoration(
                color: Colors.cyanAccent,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.cyanAccent, blurRadius: 6)]
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'INSIGHT $index • $label',
              style: const TextStyle(
                color: Colors.cyanAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Title
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Card Content
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF151722), // Slightly lighter than bg
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Calculation (Simulated or Real)
              if (item.calculation.isNotEmpty || index == "01") // Show calc mainly for Main or if avail
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black26, 
                    borderRadius: BorderRadius.circular(12)
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calculate_outlined, size: 16, color: Colors.white54),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.calculation.isNotEmpty ? item.calculation : 'Cálculo estándar aplicado',
                          style: const TextStyle(color: Colors.white54, fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Esencia (Title)
              Text(
                'Esencia:',
                style: TextStyle(color: Colors.blue.shade200, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                item.title.isNotEmpty ? item.title : 'Energía pura',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
              ),

              const SizedBox(height: 24),

              // Luz / Sombra Grid
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Luz Box
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A33).withOpacity(0.5), // Dark Green tint
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.greenAccent.withOpacity(0.2))
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Luz',
                            style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.positive.isNotEmpty ? item.positive : 'Potencial positivo activo.',
                            style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Sombra Box
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A1E22).withOpacity(0.5), // Dark Red tint
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.redAccent.withOpacity(0.2))
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sombra',
                            style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.negative.isNotEmpty ? item.negative : 'Retos a superar definidos.',
                            style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              // Separator line
              const Divider(color: Colors.white10),
              const SizedBox(height: 8),
              
              // Evolution/Clave (Bottom line)
              if (item.evolution.isNotEmpty)
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.white60),
                    children: [
                      const TextSpan(text: 'Clave de Evolución: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amberAccent)),
                      TextSpan(text: item.evolution),
                    ]
                  )
                ),
            ],
          ),
        ).animate(delay: delay.ms).fadeIn().slideY(begin: 0.1, end: 0, duration: 500.ms),
      ],
    );
  }
}
