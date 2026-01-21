import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:terapia_app/core/constants/app_colors.dart';
import 'package:terapia_app/features/grabovoi/providers/grabovoi_provider.dart';

class GrabovoiCategoriesScreen extends StatefulWidget {
  const GrabovoiCategoriesScreen({super.key});

  @override
  State<GrabovoiCategoriesScreen> createState() => _GrabovoiCategoriesScreenState();
}

class _GrabovoiCategoriesScreenState extends State<GrabovoiCategoriesScreen> {
  // To track expanded state of categories locally if needed, 
  // or rely on ExpansionTile's internal state. 
  // For the custom look, ExpansionTile with custom theme is easiest.

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GrabovoiProvider>().fetchAvailableProtocols();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GrabovoiProvider>();
    final protocols = provider.availableProtocols;
    final isLoading = protocols.isEmpty;

    // Grouping
    final Map<String, List<dynamic>> groupedParams = {};
    for (var p in protocols) {
      final cat = p.categoria.toLowerCase();
      if (!groupedParams.containsKey(cat)) groupedParams[cat] = [];
      groupedParams[cat]!.add(p);
    }
    final sortedCategories = groupedParams.keys.toList()..sort();

    return Scaffold(
      backgroundColor: const Color(0xFF0F111F), // Dark deep blue/black
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F111F),
        elevation: 0,
        leading: Builder(
            builder: (context) => IconButton(
                icon: const CircleAvatar(
                    backgroundColor: Color(0xFF1E2130),
                    child: Icon(Icons.arrow_back, color: Colors.white, size: 20)),
                onPressed: () => Navigator.of(context).pop())),
        centerTitle: true,
        title: Text('Protocolos Grabovoi', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const CircleAvatar(
                backgroundColor: Color(0xFF1E2130),
                child: Icon(Icons.info_outline, color: Colors.white, size: 20)),
            onPressed: () {},
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TERAPIA AVANZADA',
                      style: TextStyle(
                          color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                  const SizedBox(height: 8),
                  Text('Protocolos Grabovoi\nAvanzados',
                      style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2)),
                  const SizedBox(height: 12),
                  const Text(
                    'Intervención neuroquímica a través de secuencias numéricas de alta frecuencia.',
                    style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  ...sortedCategories.map((cat) {
                    return _CategoryAccordion(
                      category: cat,
                      count: groupedParams[cat]!.length,
                      protocols: groupedParams[cat]!,
                    );
                  }).toList(),
                  const SizedBox(height: 80), // Padding for navbar
                ],
              ),
            ),
      bottomNavigationBar: _buildCustomNavBar(),
    );
  }

  Widget _buildCustomNavBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F111F), 
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(icon: Icons.home_filled, label: 'Inicio', isActive: false),
          _NavBarItem(icon: Icons.psychology_alt, label: 'Protocolos', isActive: true),
          _NavBarItem(icon: Icons.bar_chart_rounded, label: 'Progreso', isActive: false),
          _NavBarItem(icon: Icons.person_outline, label: 'Perfil', isActive: false),
        ],
      ),
    );
  }
}

class _CategoryAccordion extends StatelessWidget {
  final String category;
  final int count;
  final List<dynamic> protocols;

  const _CategoryAccordion({required this.category, required this.count, required this.protocols});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ExpansionTile(
            backgroundColor: const Color(0xFF161929),
            collapsedBackgroundColor: const Color(0xFF161929),
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2235),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getIconForCategory(category), color: Colors.cyanAccent),
            ),
            title: Text(
              _capitalize(category),
              style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.w600, fontSize: 16),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.expand_more, color: Colors.white54),
              ],
            ),
            children: protocols.map((p) => _ProtocolItemCard(protocol: p)).toList(),
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  String _capitalize(String s) => s.isEmpty ? '' : s[0].toUpperCase() + s.substring(1);
  
  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'salud': return Icons.medical_services_outlined;
      case 'dinero': return Icons.account_balance_wallet_outlined;
      case 'bienestar': return Icons.spa_outlined;
      case 'relaciones': return Icons.favorite_border;
      case 'trabajo': return Icons.work_outline;
      case 'espiritualidad': return Icons.auto_awesome_outlined;
      case 'proteccion': return Icons.shield_outlined;
      case 'limpieza': return Icons.cleaning_services_outlined;
      case 'aceleración': case 'aceleracion': return Icons.flash_on_outlined;
      case 'amor': return Icons.favorite_outlined;
      case 'finanzas': return Icons.attach_money;
      default: return Icons.category_outlined;
    }
  }
}

class _ProtocolItemCard extends StatelessWidget {
  final dynamic protocol;

  const _ProtocolItemCard({required this.protocol});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2235), // Slightly lighter than accordion bg
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
             context.read<GrabovoiProvider>().selectProtocol(protocol);
             context.push('/grabovoi/result');
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        protocol.nombre,
                        style: GoogleFonts.inter(
                          color: Colors.white, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 15
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        protocol.descripcion,
                        style: const TextStyle(color: Colors.white54, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.play_circle_fill, color: Colors.cyanAccent, size: 32),
              ],
            ),
          ),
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
        Icon(icon, color: isActive ? Colors.cyanAccent : Colors.white24, size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: isActive ? Colors.cyanAccent : Colors.white24, fontSize: 10)),
      ],
    );
  }
}
