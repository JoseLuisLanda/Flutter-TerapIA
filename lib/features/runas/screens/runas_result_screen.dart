import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:terapia_app/core/constants/app_colors.dart';
import 'package:terapia_app/features/runas/providers/runas_provider.dart';

class RunasResultScreen extends StatelessWidget {
  const RunasResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get result and protocol from provider
    final provider = context.watch<RunasProvider>();
    final result = provider.result;


    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Runa')),
        body: const Center(child: Text('No hay resultado disponible')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F111F),
      appBar: AppBar(
        title: Text(result.runaName.toUpperCase(), style: GoogleFonts.cinzel(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Static Header Section (Rune Display + Controls)
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Rune Display Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2C3E50), Color(0xFF000000)], 
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(color: Colors.cyanAccent, blurRadius: 10, spreadRadius: -5, offset: Offset(0, 5))
                    ],
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row( // Changed to Row for more compact static view? Or keep Column but smaller?
                    // User image shows big card. Let's keep card but maybe slightly tighter if needed, 
                    // or just keep as is, it consumes space but that's fine.
                    // Actually, if we make card static, it takes 50% screen.
                    // Let's keep the Card structure as is.
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          if (result.runaUrl.isNotEmpty)
                             CachedNetworkImage(
                               imageUrl: result.runaUrl,
                               height: 80, // Slightly smaller to save space
                               placeholder: (context, url) => const SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
                               errorWidget: (context, url, error) => const Icon(Icons.error, size: 40, color: Colors.white24),
                             )
                          else
                             Text(
                                result.runaName.isNotEmpty ? result.runaName[0] : '?', 
                                style: GoogleFonts.cinzel(fontSize: 60, color: Colors.cyanAccent),
                             ),
                          const SizedBox(height: 12),
                          Text(
                            result.runaName,
                            style: GoogleFonts.cinzel(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: 250,
                            child: Text(
                              result.description,
                              style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.3),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn().scale(),
    
                const SizedBox(height: 24),
    
                // Protocol Selection Section (Static)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Método de Activación',
                            style: GoogleFonts.cinzel(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
                          ),
                          if (provider.selectedProtocol != null)
                            Text(
                              provider.selectedProtocol!.name,
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showProtocolsModal(context, provider),
                      icon: const Icon(Icons.list, size: 18),
                      label: const Text('Cambiar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyanAccent.withOpacity(0.1),
                        foregroundColor: Colors.cyanAccent,
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms),
              ],
            ),
          ),

          // Scrollable Content (Steps)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                   if (provider.selectedProtocol != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.selectedProtocol!.description,
                            style: const TextStyle(color: Colors.white60, fontSize: 14, fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 24),
                          
                          // Steps
                          ...provider.selectedProtocol!.steps.map((step) => Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 28, height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      color: Colors.transparent, 
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.cyanAccent.withOpacity(0.5), width: 1.5)
                                  ),
                                  child: Text('${step.stepNumber}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent, fontSize: 14)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(step.instruction, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4)),
                                      if (step.notes.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Text(
                                            step.notes, 
                                            style: const TextStyle(color: Colors.white38, fontSize: 13, fontStyle: FontStyle.italic)
                                          ),
                                        ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          )).toList(),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, curve: Curves.easeOut),
                  ] else 
                     const Center(child: Padding(
                       padding: EdgeInsets.all(32.0),
                       child: CircularProgressIndicator(),
                     )),
                     
                  const SizedBox(height: 80), // Space for button overlay if needed, or just padding
                ],
              ),
            ),
          ),
          
          // Static Bottom Button?
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
              ),
              child: const Text('Nueva Consulta'),
            ),
          )
        ],
      ),
    );
  }


  void _showProtocolsModal(BuildContext context, RunasProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Color(0xFF1A1D2D),
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        child: Column(
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 16, bottom: 24),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                   Text('Selecciona un Método', style: GoogleFonts.cinzel(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: provider.availableProtocols.length,
                itemBuilder: (context, index) {
                  final protocol = provider.availableProtocols[index];
                  final isSelected = protocol.id == provider.selectedProtocol?.id;
                  
                  return GestureDetector(
                    onTap: () {
                      provider.selectProtocol(protocol);
                      Navigator.pop(context);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.cyanAccent.withOpacity(0.1) : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isSelected ? Colors.cyanAccent : Colors.white10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  protocol.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    color: isSelected ? Colors.cyanAccent : Colors.white,
                                    fontSize: 16
                                  ),
                                ),
                              ),
                              if (isSelected) const Icon(Icons.check_circle, color: Colors.cyanAccent, size: 20),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            protocol.description,
                            style: const TextStyle(color: Colors.white60, fontSize: 13),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
