import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:terapia_app/features/grabovoi/providers/grabovoi_provider.dart';
import 'package:terapia_app/core/constants/app_colors.dart';
import 'package:terapia_app/core/models/grabovoi_protocol.dart';

class GrabovoiProtocolScreen extends StatefulWidget {
  const GrabovoiProtocolScreen({super.key});

  @override
  State<GrabovoiProtocolScreen> createState() => _GrabovoiProtocolScreenState();
}

class _GrabovoiProtocolScreenState extends State<GrabovoiProtocolScreen> {
  // Audio logic moved to the Modal usually, but we can keep some helpers here or just static methods.
  // Actually cleaner to have the logic inside the button handler or a separate helper class.
  
  @override
  Widget build(BuildContext context) {
    final protocol = context.select((GrabovoiProvider p) => p.protocol);

    if (protocol == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Protocolo')),
        body: const Center(child: Text('No hay protocolo generado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(protocol.tipo.toUpperCase()),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.secondary, Colors.purpleAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
                ],
              ),
              child: Column(
                children: [
                   Text(
                    protocol.nombre,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${protocol.duracionMinutos} min • ${protocol.dificultad}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    protocol.descripcion,
                    style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ).animate().scale(curve: Curves.easeOut),

            const SizedBox(height: 24),

            // Audio Download/Play Button
            if (protocol.audioPath != null || (protocol.audioUrl != null && protocol.audioUrl!.isNotEmpty))
              _buildAudioButton(context, protocol),
            
            if (protocol.audioPath != null || (protocol.audioUrl != null && protocol.audioUrl!.isNotEmpty))
              const SizedBox(height: 24),
            
            Text(
              'Pasos del Protocolo',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ).animate().fadeIn(delay: 200.ms),
            
            const SizedBox(height: 16),

            // Steps List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: protocol.pasos.length,
              itemBuilder: (context, index) {
                final step = protocol.pasos[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step Number
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle
                        ),
                        child: Text(
                          '${step.orden}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Step Content
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.accion,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppColors.secondary
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(step.descripcion, style: const TextStyle(height: 1.4)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().slideX(begin: 0.1, end: 0, delay: (100 * index + 300).ms).fadeIn();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioButton(BuildContext context, GrabovoiProtocol protocol) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E2235),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.cyanAccent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.headphones, color: Colors.cyanAccent),
        ),
        title: const Text(
          'Meditación Guiada',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        subtitle: const Text(
          'Descargar y escuchar',
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        trailing: const Icon(Icons.download_rounded, color: Colors.cyanAccent),
        onTap: () => _handleAudioAction(context, protocol),
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Future<void> _handleAudioAction(BuildContext context, GrabovoiProtocol protocol) async {
    // 1. Determine safe filename
    final safeName = protocol.audioPath != null 
        ? 'meditation_path_${protocol.audioPath.hashCode}.mp3' 
        : 'meditation_${protocol.nombre.hashCode}.mp3';
    
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/$safeName';
      final file = File(filePath);

      if (await file.exists()) {
        // Play local
        if (context.mounted) _showPlayerModal(context, filePath, protocol.nombre);
        return;
      }

      // 2. Download flow
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => const Dialog(
            backgroundColor: Color(0xFF1E2235),
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.cyanAccent),
                  SizedBox(height: 20),
                  Text("Descargando meditación...", style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        );
      }

      // Attempt Download
      String? currentUrl = protocol.audioUrl;
      bool needsRefresh = currentUrl == null || currentUrl.isEmpty;
      bool downloaded = false;

      // Unsuccessful attempt with existing URL?
      if (!needsRefresh) {
        try {
           await Dio().download(currentUrl!, filePath);
           downloaded = true;
        } catch (e) {
           print("Initial download failed (expired?): $e");
           needsRefresh = true;
        }
      }

      // Retry with Fresh URL
      if (needsRefresh && !downloaded) {
         // Refresh protocol to get signed URL
         await context.read<GrabovoiProvider>().refreshCurrentProtocol();
         final newProtocol = context.read<GrabovoiProvider>().protocol;
         
         currentUrl = newProtocol?.audioUrl;
         
         if (currentUrl == null || currentUrl.isEmpty) {
           // Fallback: Try constructing public URL manually (since rules are open)
           if (newProtocol?.audioPath != null) {
              try {
                const bucketName = 'terapia-4bb02.firebasestorage.app';
                // Encode path correctly for Firebase URL: replace / with %2F, spaces with %20
                final encodedPath = Uri.encodeComponent(newProtocol!.audioPath!); 
                final fallbackUrl = 'https://firebasestorage.googleapis.com/v0/b/$bucketName/o/$encodedPath?alt=media';
                
                print("Backend signing failed. Attempting manual fallback: $fallbackUrl");
                
                await Dio().download(fallbackUrl, filePath);
                
                // If we reached here, download succeeded!
                if (context.mounted) Navigator.pop(context); // Close loading
                if (context.mounted) _showPlayerModal(context, filePath, protocol.nombre);
                return;

              } catch (fallbackError) {
                 print("Fallback failed: $fallbackError");
                 // Proceed to show error dialog below
              }
           }

           if (context.mounted) {
             showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF1E2235),
                  title: const Text("Error de Audio", style: TextStyle(color: Colors.white)),
                  content: Text(
                    "El servidor no pudo generar el enlace y el acceso directo falló.\n\nPath: ${newProtocol?.audioPath}\n\nVerifique:\n1. Que el archivo exista exactamente con ese nombre.\n2. Espacios en blanco al inicio/final del path en BD.\n3. Logs del servidor backend.",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  actions: [
                    TextButton(
                      child: const Text("Cerrar", style: TextStyle(color: Colors.cyanAccent)),
                      onPressed: () => Navigator.pop(ctx),
                    )
                  ],
                )
             );
           }
           return; // Stop execution without throwing
         }
         
         print("Retrying download with fresh URL...");
         await Dio().download(currentUrl, filePath);
      }
      
      // Close loading dialog if still open (check if top route is dialog? Navigator.pop might pop screen if dialog already closed)
      // Safest way: check if we are still strictly in this context logic.
      // We opened a dialog at start. We need to close it.
      if (context.mounted) Navigator.pop(context);

      // Open Player
      if (context.mounted) _showPlayerModal(context, filePath, protocol.nombre);

    } catch (e) {
      if (context.mounted) Navigator.pop(context); // Close loading dialog
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text('Error: ${e.toString().replaceAll("Exception:", "")}'), 
             backgroundColor: Colors.red
           ),
        );
      }
    }
  }

  void _showPlayerModal(BuildContext context, String filePath, String title) {
    showDialog(
      context: context,
      barrierDismissible: false, // User must close it explicitly
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF0F111F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: _AudioPlayerModal(filePath: filePath, title: title),
      ),
    );
  }
}

class _AudioPlayerModal extends StatefulWidget {
  final String filePath;
  final String title;

  const _AudioPlayerModal({required this.filePath, required this.title});

  @override
  State<_AudioPlayerModal> createState() => _AudioPlayerModalState();
}

class _AudioPlayerModalState extends State<_AudioPlayerModal> {
  final _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initAndPlay();
  }

  Future<void> _initAndPlay() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    try {
      await _player.setFilePath(widget.filePath);
      _player.play();
    } catch (e) {
      print("Error playing file: $e");
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine screen height to avoid overflow on small screens
    final isSmallScreen = MediaQuery.of(context).size.height < 700;
    
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Fit content
        children: [
          // Close button
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          
          Container(
             padding: const EdgeInsets.all(20),
             decoration: BoxDecoration(
               color: Colors.cyanAccent.withOpacity(0.1),
               shape: BoxShape.circle,
               boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 20)]
             ),
             child: const Icon(Icons.music_note_rounded, size: 50, color: Colors.cyanAccent),
          ),
          SizedBox(height: isSmallScreen ? 16 : 24),
          
          Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          const Text('Meditación Guiada', style: TextStyle(color: Colors.white54)),
          SizedBox(height: isSmallScreen ? 20 : 32),
          
          StreamBuilder<Duration>(
            stream: _player.positionStream,
            builder: (context, snapshot) {
              final position = snapshot.data ?? Duration.zero;
              final duration = _player.duration ?? Duration.zero;
              return Column(
                children: [
                   SliderTheme(
                     data: SliderTheme.of(context).copyWith(
                       thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                       trackHeight: 2,
                       overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                     ),
                     child: Slider(
                      value: position.inSeconds.toDouble().clamp(0.0, duration.inSeconds.toDouble()),
                      max: duration.inSeconds.toDouble(),
                      activeColor: Colors.cyanAccent,
                      inactiveColor: Colors.white10,
                      onChanged: (val) => _player.seek(Duration(seconds: val.toInt())),
                                     ),
                   ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(position), style: const TextStyle(color: Colors.white30, fontSize: 12)),
                        Text(_formatDuration(duration), style: const TextStyle(color: Colors.white30, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          
          SizedBox(height: isSmallScreen ? 16 : 24),
          
          StreamBuilder<PlayerState>(
            stream: _player.playerStateStream,
            builder: (context, snapshot) {
              final playing = snapshot.data?.playing ?? false;
              final processingState = snapshot.data?.processingState;
               
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                     icon: const Icon(Icons.replay_10_rounded, color: Colors.white),
                     iconSize: 32,
                     onPressed: () => _player.seek(_player.position - const Duration(seconds: 10)),
                  ),
                  const SizedBox(width: 20),
                  FloatingActionButton(
                    backgroundColor: Colors.cyanAccent,
                    elevation: 4,
                    onPressed: () {
                      if (playing) {
                        _player.pause();
                      } else {
                        if (processingState == ProcessingState.completed) {
                          _player.seek(Duration.zero);
                        }
                        _player.play();
                      }
                    },
                    child: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 30),
                  ),
                  const SizedBox(width: 20),
                   IconButton(
                     icon: const Icon(Icons.forward_10_rounded, color: Colors.white),
                     iconSize: 32,
                     onPressed: () => _player.seek(_player.position + const Duration(seconds: 10)),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    return "${minutes.toString().padLeft(2,'0')}:${seconds.toString().padLeft(2,'0')}";
  }
}
