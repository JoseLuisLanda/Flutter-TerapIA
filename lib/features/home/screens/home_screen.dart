import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:terapia_app/features/auth/providers/auth_provider.dart';
import 'package:terapia_app/core/constants/app_colors.dart';
import 'package:terapia_app/features/chat/widgets/assistant_popup.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine greeting
    final user = context.watch<AuthProvider>().user;
    String userName = 'Viajero';

    if (user != null) {
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        userName = user.displayName!;
      } else if (user.email != null && user.email!.isNotEmpty) {
        userName = user.email!.split('@')[0];
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F111F),
      appBar: AppBar(
        title: Text('TerapIA', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white10,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, size: 20),
              onPressed: () {
                context.read<AuthProvider>().logout();
                context.go('/login');
              },
            ),
          )
        ],
      ),
      body: Column( // Main Column is NOT scrollable
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    children: [
                      const TextSpan(text: 'Hola, '),
                      TextSpan(text: userName, style: const TextStyle(color: Color(0xFF9D84FF))), // Purple accent
                    ],
                  ),
                ).animate().fadeIn().slideX(begin: -0.1, end: 0),
                
                const SizedBox(height: 8),
                Text(
                  '¿Qué deseas explorar hoy?',
                  style: TextStyle(color: Colors.white54, fontSize: 16),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
              child: Column(
                children: [
                  // Grid Modules
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(), // Scroll handled by parent SingleChildScrollView
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85, 
                    children: [
                      _buildGridCard(
                        context,
                        title: 'Asistente IA',
                        subtitle: 'Consulta sabiduría ancestral.',
                        icon: Icons.psychology_alt,
                        color: const Color(0xFF9D84FF),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => Padding(
                              padding: EdgeInsets.only(
                                bottom: MediaQuery.of(context).viewInsets.bottom,
                              ),
                              child: const AssistantPopup(),
                            ),
                          );
                        },
                      ),
                      _buildGridCard(
                        context,
                        title: 'Astrología',
                        subtitle: 'Tus astros y alineaciones estelares.',
                        icon: Icons.auto_awesome,
                        color: const Color(0xFFFFB74D), 
                        onTap: () {}, 
                      ),
                      _buildGridCard(
                        context,
                        title: 'Numerología',
                        subtitle: 'Mapa vibracional de vida y destino.',
                        icon: Icons.looks_one_rounded,
                        color: const Color(0xFFFF80AB), 
                        onTap: () => context.push('/numerology/input'),
                      ),
                      _buildGridCard(
                        context,
                        title: 'P. Grabovoi',
                        subtitle: 'Secuencias para el bienestar.',
                        icon: Icons.grid_3x3,
                        color: const Color(0xFF4DB6AC), 
                        onTap: () => context.push('/grabovoi/categories'),
                      ),
                      _buildGridCard(
                        context,
                        title: 'Método Yuen',
                        subtitle: 'Neutralidad y corrección energética.',
                        icon: Icons.psychology, 
                        color: const Color(0xFFFFF176), 
                        onTap: () {}, 
                      ),
                      _buildGridCard(
                        context,
                        title: 'Manifestación',
                        subtitle: 'Tu intención hecha realidad.',
                        icon: Icons.edit_note, 
                        color: const Color(0xFFFF8A80), 
                        onTap: () {}, 
                      ),
                      _buildGridCard(
                        context,
                        title: 'Jardín Digital',
                        subtitle: 'Crecimiento y paz interior.',
                        icon: Icons.spa, 
                        color: const Color(0xFFAED581), 
                        onTap: () {}, 
                      ),
                      _buildGridCard(
                        context,
                        title: 'Runas',
                        subtitle: 'Sabiduría ancestral nórdica.',
                        icon: Icons.change_history, 
                        color: const Color(0xFF90CAF9), 
                        onTap: () => context.push('/runas/input'),
                      ),
                    ],
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
      
                  const SizedBox(height: 32),
      
                  // Recommended Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8A65), Color(0xFFFF5722)], 
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF5722).withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10)
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RECOMENDADO',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Meditación Cuántica',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Reprograma tu subconsciente en solo 10 minutos.',
                          style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.2),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                          child: const Text('Iniciar Ahora'),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 500.ms),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F111F), 
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavBarItem(icon: Icons.home_filled, label: 'Inicio', isActive: true),
            _NavBarItem(icon: Icons.auto_awesome, label: 'Astro', isActive: false),
            _NavBarItem(icon: Icons.looks_one_outlined, label: 'Num', isActive: false), // Using generic icon
            _NavBarItem(icon: Icons.book_outlined, label: 'Diario', isActive: false),
            _NavBarItem(icon: Icons.settings_outlined, label: 'Ajustes', isActive: false),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // Glassmorphism effect with warm tint
          color: color.withOpacity(0.15), 
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white60, // Slightly brighter text
                fontSize: 11,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;

  const _NavBarItem({required this.icon, required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: isActive ? const Color(0xFF9D84FF) : Colors.white24, size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: isActive ? const Color(0xFF9D84FF) : Colors.white24, fontSize: 10)),
      ],
    );
  }
}
