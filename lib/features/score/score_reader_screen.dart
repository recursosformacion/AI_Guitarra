import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdfx/pdfx.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/core/audio/tone_engine.dart';
import 'package:virtuoso_tuner/features/score/score_provider.dart';
import 'package:virtuoso_tuner/features/score/widgets/mock_sheet_music.dart';

class ScoreReaderScreen extends ConsumerStatefulWidget {
  const ScoreReaderScreen({super.key});

  @override
  ConsumerState<ScoreReaderScreen> createState() => _ScoreReaderScreenState();
}

class _ScoreReaderScreenState extends ConsumerState<ScoreReaderScreen> {
  PdfController? _pdfController;
  String? _currentPdfPath;
  final ToneEngine _toneEngine = ToneEngine.instance;
  String _sourceLabel = 'Demo interna';
  int _lastRenderedMeasure = 1;

  static const List<double> _demoVoiceFrequencies = [
    523.25, // Soprano C5
    392.00, // Alto G4
    261.63, // Tenor C4
    196.00, // Bass G3
  ];

  @override
  void didUpdateWidget(covariant ScoreReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPdfController();
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    _toneEngine.stop();
    super.dispose();
  }

  void _syncPdfController() {
    final state = ref.read(scoreProvider);
    if (state.pdfPath != null) {
      if (_pdfController == null || _currentPdfPath != state.pdfPath) {
        _pdfController?.dispose();
        _currentPdfPath = state.pdfPath;
        _pdfController = PdfController(
          document: PdfDocument.openFile(state.pdfPath!),
        );
      }
    } else {
      _pdfController?.dispose();
      _pdfController = null;
      _currentPdfPath = null;
    }
  }

  Future<void> _importDriveSharedLink() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ObsidianTheme.surfaceElevated,
          title: Text(l10n.importDriveLink),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.pasteDriveLink,
              helperText: 'Ej: https://drive.google.com/file/d/FILE_ID/view',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(l10n.import),
            ),
          ],
        );
      },
    );

    if (url == null || url.isEmpty) return;

    // Validate URL format
    if (!url.contains('drive.google.com') && !url.contains('drive.usercontent.google.com')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.driveError),
          backgroundColor: ObsidianTheme.warning,
        ),
      );
      return;
    }

    final fileId = _extractDriveFileId(url);
    if (fileId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.driveError),
          backgroundColor: ObsidianTheme.warning,
        ),
      );
      return;
    }

    final notifier = ref.read(scoreProvider.notifier);
    notifier.startLoadingPdf();

    HttpClient? client;
    try {
      final exportUri = Uri.parse('https://drive.google.com/uc?export=download&id=$fileId');
      client = HttpClient();
      final request = await client.getUrl(exportUri);
      final response = await request.close();
      
      if (response.statusCode == 404) {
        throw Exception('Archivo no encontrado. Verifica que el enlace sea público o compartido contigo.');
      } else if (response.statusCode == 403) {
        throw Exception('Acceso denegado. El archivo puede ser privado.');
      } else if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}: No se pudo descargar el archivo.');
      }

      final bytes = await consolidateHttpClientResponseBytes(response);
      
      // Validate PDF magic bytes
      if (bytes.length < 4 || bytes[0] != 0x25 || bytes[1] != 0x50 || 
          bytes[2] != 0x44 || bytes[3] != 0x46) {
        throw Exception('El archivo descargado no parece ser un PDF válido.');
      }
      
      final tempDir = Directory.systemTemp;
      final file = File('${tempDir.path}/score_drive_$fileId.pdf');
      await file.writeAsBytes(bytes, flush: true);

      notifier.setPdfPath(file.path);
      setState(() {
        _sourceLabel = 'Drive: $fileId';
      });
    } catch (e) {
      notifier.setPdfPath(null);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pdfError(e.toString())),
          backgroundColor: ObsidianTheme.warning,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      // Clean up HttpClient
      try { client?.close(); } catch (_) {}
    }
  }

  String? _extractDriveFileId(String url) {
    final idRegex = RegExp(r'/d/([a-zA-Z0-9_-]+)');
    final match = idRegex.firstMatch(url);
    if (match != null) return match.group(1);

    final parsed = Uri.tryParse(url);
    if (parsed == null) return null;
    final id = parsed.queryParameters['id'];
    if (id != null && id.isNotEmpty) return id;
    return null;
  }

  Future<void> _pickLocalPdf() async {
    final notifier = ref.read(scoreProvider.notifier);
    notifier.startLoadingPdf();

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.isNotEmpty && result.files.single.path != null) {
        final path = result.files.single.path!;
        final fileName = result.files.single.name;
        
        // Validate file size (max 50MB for PDF)
        final file = File(path);
        final fileSize = await file.length();
        if (fileSize > 50 * 1024 * 1024) {
          notifier.setPdfPath(null);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('El archivo es demasiado grande (${(fileSize / 1024 / 1024).toStringAsFixed(1)}MB). Máximo 50MB.'),
              backgroundColor: ObsidianTheme.warning,
            ),
          );
          return;
        }
        
        notifier.setPdfPath(path);
        _sourceLabel = 'Local: $fileName';
        setState(() {
          _currentPdfPath = path;
          _pdfController = PdfController(
            document: PdfDocument.openFile(path),
          );
        });
      } else {
        notifier.setPdfPath(null);
      }
    } catch (e) {
      notifier.setPdfPath(null);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pdfError(e.toString())),
          backgroundColor: ObsidianTheme.warning,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _togglePlaybackWithDemoAudio() async {
    final notifier = ref.read(scoreProvider.notifier);
    notifier.togglePlayback();
    final stateAfter = ref.read(scoreProvider);

    if (!stateAfter.isPlaying) {
      await _toneEngine.stop();
    }
  }

  Future<void> _selectVoiceWithDemoAudio(int index, ScoreNotifier notifier, bool isPlaying) async {
    notifier.selectVoice(index);
    if (!isPlaying) return;
    await _toneEngine.playPulse(
      frequency: _demoVoiceFrequencies[index],
      duration: const Duration(milliseconds: 130),
      volume: 0.42,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scoreProvider);
    final notifier = ref.read(scoreProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    ref.listen<ScoreState>(scoreProvider, (previous, next) {
      if (!next.isPlaying) return;
      if (next.currentMeasure == _lastRenderedMeasure) return;
      _lastRenderedMeasure = next.currentMeasure;
      unawaited(_toneEngine.playPulse(
        frequency: _demoVoiceFrequencies[next.selectedVoiceIndex],
        duration: const Duration(milliseconds: 110),
        volume: 0.38,
      ));
    });

    _syncPdfController();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.scoreTitle,
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: ObsidianTheme.textOnSurface,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelHeight = (constraints.maxHeight * 0.48).clamp(280.0, 460.0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.source_rounded, color: ObsidianTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Origen: $_sourceLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ObsidianTheme.textOnSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Voice selector header
            Padding(
              padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
              child: Text(
                l10n.scoreHighlight.toUpperCase(),
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: ObsidianTheme.outline,
                ),
              ),
            ),

            // Voice Selector Row
            Container(
              padding: const EdgeInsets.all(4.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Row(
                children: [
                  _buildVoiceTab(0, l10n.soprano, state.selectedVoiceIndex, notifier, state.isPlaying),
                  _buildVoiceTab(1, l10n.alto, state.selectedVoiceIndex, notifier, state.isPlaying),
                  _buildVoiceTab(2, l10n.tenor, state.selectedVoiceIndex, notifier, state.isPlaying),
                  _buildVoiceTab(3, l10n.bass, state.selectedVoiceIndex, notifier, state.isPlaying),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Score Display Panel (Interactive Mock or Real PDF View)
            if (state.isPdfLoading)
              Container(
                height: panelHeight,
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: const Center(
                  child: CircularProgressIndicator(color: ObsidianTheme.primary),
                ),
              )
            else if (_pdfController != null)
              // Real PDF View
              Container(
                height: panelHeight,
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: PdfView(
                        controller: _pdfController!,
                        scrollDirection: Axis.vertical,
                      ),
                    ),
                    // Highlighting Overlay over the PDF page
                    IgnorePointer(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.only(
                          // Simulated highlight boxes overlaying the page at relative heights
                          top: 80.0 + (state.selectedVoiceIndex * 60.0),
                          left: 20.0,
                          right: 20.0,
                        ),
                        height: 40.0,
                        decoration: BoxDecoration(
                          color: ObsidianTheme.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4.0),
                          border: Border.all(
                            color: ObsidianTheme.primary.withOpacity(0.4),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              // Interactive Vector Mock Sheet Music (Default fallback)
              MockSheetMusic(
                selectedVoiceIndex: state.selectedVoiceIndex,
                playbackProgress: state.playbackProgress,
              ),

            const SizedBox(height: 24),

            // Playback controls panel
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "REPRODUCCIÓN / REPRODUCCIÓ",
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              color: ObsidianTheme.outline,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Compás: ${state.currentMeasure} / 16",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: ObsidianTheme.textOnSurface,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: notifier.resetPlayback,
                            icon: const Icon(Icons.replay_rounded),
                            color: ObsidianTheme.outline,
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: state.isPlaying ? Colors.red : ObsidianTheme.primary,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _togglePlaybackWithDemoAudio,
                            icon: Icon(
                              state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              size: 20,
                            ),
                            label: Text(
                              state.isPlaying ? "Pausar" : "Tocar / Repr.",
                              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: state.playbackProgress,
                    backgroundColor: ObsidianTheme.surface,
                    valueColor: const AlwaysStoppedAnimation(ObsidianTheme.success),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // File selectors
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      side: const BorderSide(color: ObsidianTheme.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _pickLocalPdf,
                    icon: const Icon(Icons.file_upload_outlined, color: ObsidianTheme.primary),
                    label: Text(
                      l10n.localFile,
                      style: GoogleFonts.inter(color: ObsidianTheme.textOnSurface),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      side: const BorderSide(color: ObsidianTheme.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _sourceLabel = 'Google Drive (demo)';
                      });
                      _importDriveSharedLink();
                    },
                    icon: const Icon(Icons.cloud_queue_outlined, color: ObsidianTheme.success),
                    label: Text(
                      l10n.googleDrive,
                      style: GoogleFonts.inter(color: ObsidianTheme.textOnSurface),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 24),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceTab(int index, String label, int activeIndex, ScoreNotifier notifier, bool isPlaying) {
    final isSelected = index == activeIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => _selectVoiceWithDemoAudio(index, notifier, isPlaying),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: isSelected ? ObsidianTheme.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(8.0),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? ObsidianTheme.primaryLight : ObsidianTheme.outline,
            ),
          ),
        ),
      ),
    );
  }
}
