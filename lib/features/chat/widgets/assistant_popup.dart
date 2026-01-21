import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:terapia_app/features/chat/providers/chat_provider.dart';
import 'package:terapia_app/features/chat/models/chat_response.dart';

class AssistantPopup extends StatefulWidget {
  const AssistantPopup({super.key});

  @override
  State<AssistantPopup> createState() => _AssistantPopupState();
}

class _AssistantPopupState extends State<AssistantPopup> {
  final TextEditingController _controller = TextEditingController();

  void _submit() {
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      context.read<ChatProvider>().sendQuery(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D2E),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, -10),
          )
        ],
      ),
      child: Consumer<ChatProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return _buildLoading();
          }

          if (provider.lastResponse != null) {
            return _buildResponse(provider.lastResponse!, provider);
          }

          return _buildInputInput(provider);
        },
      ),
    );
  }

  Widget _buildInputInput(ChatProvider provider) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Asistente IA',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Pregunta sobre protocolos, runas o bienestar.',
          style: GoogleFonts.inter(color: Colors.white54, fontSize: 14),
        ),
        const SizedBox(height: 24),
        if (provider.error != null)
           Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Error: ${provider.error}',
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            maxLines: 3,
            minLines: 1,
            decoration: const InputDecoration(
              hintText: 'Escribe tu pregunta aquí...',
              hintStyle: TextStyle(color: Colors.white24),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9D84FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: const Text('Consultar'),
          ),
        ),
      ],
    );
  }

  Widget _buildLoading() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 40),
        const CircularProgressIndicator(color: Color(0xFF9D84FF)),
        const SizedBox(height: 24),
        Text(
          'Consultando sabiduría ancestral...',
          style: GoogleFonts.inter(color: Colors.white70),
        ).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 2.seconds, color: const Color(0xFF9D84FF)),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildResponse(ChatResponse response, ChatProvider provider) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text(
                'Respuesta',
                style: GoogleFonts.inter(
                  color: const Color(0xFF9D84FF),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white54),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(color: Colors.white10),
          
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    response.answer,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (response.sources.isNotEmpty) ...[
                    Text(
                      'Fuentes y Referencias',
                      style: GoogleFonts.inter(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...response.sources.map((source) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            source.metadata.filePath.split('/').last,
                            style: const TextStyle(
                              color: Color(0xFF90CAF9),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            source.text.trim().substring(0, source.text.length > 150 ? 150 : source.text.length) + '...',
                            style: GoogleFonts.inter(
                              color: Colors.white60,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
                  ],
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () {
                _controller.clear();
                provider.reset();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Nueva Consulta'),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
