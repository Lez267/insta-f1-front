import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'services/tweet_service.dart';
import 'services/auth_service.dart';
import 'models/tweet.dart';
import 'models/reaccion.dart';
import 'models/comentario.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/admin_panel_screen.dart';
import 'theme/f1_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = AuthService();
  await authService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'F1 INSTA',
      debugShowCheckedModeBanner: false,
      theme: F1Theme.themeData,
      home: _buildHome(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const SignupScreen(),
        '/home': (context) => const MyHomePage(title: 'FEED'),
      },
    );
  }

  Widget _buildHome() {
    final authService = AuthService();
    if (authService.isAuthenticated()) {
      return const MyHomePage(title: 'F1 INSTA');
    } else {
      return const LoginScreen();
    }
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late TweetService _tweetService;
  late AuthService _authService;
  late Future<List<Tweet>> _tweetsFuture;
  List<Tweet>? _loadedTweets;
  bool _isLoading = false;

  final Map<int, String> _reactionEmojis = {
    1: '❤️',
    2: '🏆',
    3: '🔥',
    4: '🏁',
    5: '👎',
  };

  @override
  void initState() {
    super.initState();
    _tweetService = TweetService();
    _authService = AuthService();
    _loadTweets();
  }

  void _loadTweets() {
    setState(() {
      _tweetsFuture = _tweetService.fetchTweets();
    });
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
      F1Theme.showInfoSnackBar(context, 'Sesión cerrada paddock');
    }
  }

  Future<void> _deletePost(int id) async {
    setState(() => _isLoading = true);
    try {
      await _tweetService.deleteTweet(id);
      _loadTweets();
      if (mounted) {
        F1Theme.showSuccessSnackBar(context, 'Publicación eliminada correctamente');
      }
    } catch (e) {
      _showErrorDialog('Error al eliminar publicación: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleToggleReaction(int publicacionId, int reaccionId) async {
    if (_loadedTweets == null) return;

    final tweetIndex = _loadedTweets!.indexWhere((t) => t.id == publicacionId);
    if (tweetIndex == -1) return;

    final tweet = _loadedTweets![tweetIndex];
    final username = _authService.getUser()?.username ?? '';
    final backupReactions = List<Reaccion>.from(tweet.reacciones);

    setState(() {
      final existingIndex = tweet.reacciones.indexWhere((r) => r.username == username);

      if (existingIndex != -1) {
        final oldReactionId = tweet.reacciones[existingIndex].reaccionId;
        tweet.reacciones.removeAt(existingIndex);

        if (oldReactionId != reaccionId) {
          tweet.reacciones.add(Reaccion(
            userId: -1,
            username: username,
            reaccionId: reaccionId,
            descripcion: '',
          ));
        }
      } else {
        tweet.reacciones.add(Reaccion(
          userId: -1,
          username: username,
          reaccionId: reaccionId,
          descripcion: '',
        ));
      }
    });

    try {
      await _tweetService.toggleReaction(publicacionId, reaccionId);
    } catch (e) {
      setState(() {
        tweet.reacciones.clear();
        tweet.reacciones.addAll(backupReactions);
      });
      _showErrorDialog('Error al reaccionar: $e');
    }
  }

  void _showDeleteConfirmation(int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AlertDialog(
            backgroundColor: F1Colors.carbonGrey.withOpacity(0.9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
            ),
            title: const Text('¿Eliminar publicación?', style: TextStyle(color: F1Colors.highVisWhite, fontWeight: FontWeight.bold)),
            content: const Text('Esta acción borrará permanentemente la publicación del feed.', style: TextStyle(color: F1Colors.telemetryGrey)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar', style: TextStyle(color: F1Colors.telemetryGrey)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _deletePost(id);
                },
                style: TextButton.styleFrom(foregroundColor: F1Colors.red),
                child: const Text('Eliminar', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: F1Colors.carbonGrey,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Error', style: TextStyle(color: F1Colors.red, fontWeight: FontWeight.bold)),
          content: Text(message, style: const TextStyle(color: F1Colors.highVisWhite)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK', style: TextStyle(color: F1Colors.highVisWhite)),
            ),
          ],
        );
      },
    );
  }

  // Show bottom sheet to create a new post
  void _showCreatePostSheet() {
    final TextEditingController contentCtrl = TextEditingController();
    final TextEditingController imageCtrl = TextEditingController();
    final TextEditingController pilotCtrl = TextEditingController();
    String? selectedTeam;
    bool isUploading = false;
    String? uploadError;

    final List<String> f1Teams = [
      'Red Bull Racing',
      'Ferrari',
      'Mercedes-AMG',
      'McLaren',
      'Aston Martin',
      'Alpine',
      'Williams',
      'Haas',
      'Kick Sauber',
      'Visa Cash App RB'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: F1Colors.carbonGrey.withOpacity(0.92),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    border: Border.all(color: F1Colors.glassBorder.withOpacity(0.1), width: 1.5),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Drag Indicator
                        Center(
                          child: Container(
                            width: 50,
                            height: 6,
                            decoration: BoxDecoration(
                              color: F1Colors.glassBorder.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'NUEVA PUBLICACIÓN',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: F1Colors.highVisWhite,
                                    letterSpacing: 1.0,
                                    fontStyle: FontStyle.italic,
                                  ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: F1Colors.highVisWhite),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Post Content Textfield
                        TextField(
                          controller: contentCtrl,
                          maxLines: 3,
                          style: const TextStyle(color: F1Colors.highVisWhite),
                          decoration: InputDecoration(
                            hintText: '¿Qué está pasando en el paddock?',
                            hintStyle: const TextStyle(color: F1Colors.telemetryGrey),
                            filled: true,
                            fillColor: Colors.black38,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.05)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: F1Colors.red, width: 1.2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Image Upload / URL Row
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: imageCtrl,
                                style: const TextStyle(color: F1Colors.highVisWhite),
                                decoration: InputDecoration(
                                  hintText: 'URL de imagen (Cloudinary o Web)',
                                  hintStyle: const TextStyle(color: F1Colors.telemetryGrey),
                                  prefixIcon: const Icon(Icons.image, color: F1Colors.telemetryGrey),
                                  filled: true,
                                  fillColor: Colors.black38,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.05)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(color: F1Colors.red, width: 1.2),
                                  ),
                                ),
                                onChanged: (val) {
                                  setModalState(() {});
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            isUploading
                                ? const SizedBox(
                                    height: 32,
                                    width: 32,
                                    child: CircularProgressIndicator(strokeWidth: 2.5, color: F1Colors.red),
                                  )
                                : Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: F1Colors.red.withOpacity(0.15),
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.upload_file, color: F1Colors.red),
                                      tooltip: 'Subir archivo de imagen',
                                      onPressed: () async {
                                        try {
                                          final result = await FilePicker.platform.pickFiles(
                                            type: FileType.image,
                                            withData: true,
                                          );
                                          if (result != null && result.files.first.bytes != null) {
                                            setModalState(() {
                                              isUploading = true;
                                              uploadError = null;
                                            });
                                            
                                            final url = await _tweetService.uploadImage(
                                              result.files.first.bytes!,
                                              result.files.first.name,
                                            );
                                            
                                            setModalState(() {
                                              imageCtrl.text = url;
                                              isUploading = false;
                                            });
                                          }
                                        } catch (e) {
                                          setModalState(() {
                                            isUploading = false;
                                            uploadError = e.toString().replaceAll('Exception: ', '');
                                          });
                                        }
                                      },
                                    ),
                                  ),
                          ],
                        ),
                        if (uploadError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                            child: Text(
                              uploadError!,
                              style: const TextStyle(color: F1Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        if (imageCtrl.text.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: F1GlassCard(
                              padding: const EdgeInsets.all(12),
                              color: Colors.black45,
                              child: Row(
                                children: [
                                  Container(
                                    height: 50,
                                    width: 50,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: F1Colors.glassBorder.withOpacity(0.1)),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        imageCtrl.text,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, o, s) => const Icon(Icons.broken_image, color: F1Colors.telemetryGrey),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  const Expanded(
                                    child: Text(
                                      '¡Imagen lista para pista!',
                                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: F1Colors.red),
                                    onPressed: () {
                                      setModalState(() {
                                        imageCtrl.clear();
                                      });
                                    },
                                  )
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        // Dropdown team
                        DropdownButtonFormField<String>(
                          dropdownColor: F1Colors.carbonGrey,
                          style: const TextStyle(color: F1Colors.highVisWhite),
                          decoration: InputDecoration(
                            hintText: 'Selecciona Escudería',
                            hintStyle: const TextStyle(color: F1Colors.telemetryGrey),
                            prefixIcon: const Icon(Icons.flag, color: F1Colors.telemetryGrey),
                            filled: true,
                            fillColor: Colors.black38,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.05)),
                            ),
                          ),
                          items: f1Teams.map((team) {
                            return DropdownMenuItem(
                              value: team,
                              child: Text(team),
                            );
                          }).toList(),
                          onChanged: (val) => selectedTeam = val,
                        ),
                        const SizedBox(height: 16),
                        // Pilot or Notice Textfield with drop-down listing
                        TextField(
                          controller: pilotCtrl,
                          style: const TextStyle(color: F1Colors.highVisWhite),
                          decoration: InputDecoration(
                            labelText: 'Piloto o Tipo de Aviso',
                            labelStyle: const TextStyle(color: F1Colors.telemetryGrey, fontSize: 13),
                            hintText: 'Ej. Leclerc, AVISO o selecciona...',
                            hintStyle: const TextStyle(color: F1Colors.telemetryGrey, fontSize: 13),
                            prefixIcon: const Icon(Icons.person, color: F1Colors.telemetryGrey),
                            suffixIcon: PopupMenuButton<String>(
                              icon: const Icon(Icons.arrow_drop_down, color: F1Colors.red, size: 28),
                              tooltip: 'Ver tipos de avisos',
                              color: F1Colors.carbonGrey,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: F1Colors.glassBorder.withOpacity(0.12)),
                              ),
                              onSelected: (String value) {
                                setModalState(() {
                                  if (value == 'CLEAR') {
                                    pilotCtrl.clear();
                                  } else {
                                    pilotCtrl.text = value;
                                  }
                                });
                              },
                              itemBuilder: (BuildContext context) {
                                return [
                                  const PopupMenuItem<String>(
                                    value: 'CLEAR',
                                    child: Row(
                                      children: [
                                        Icon(Icons.clear, color: F1Colors.red, size: 16),
                                        SizedBox(width: 8),
                                        Text(
                                          'Limpiar Selección',
                                          style: TextStyle(
                                            color: F1Colors.highVisWhite,
                                            fontSize: 12,
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuDivider(),
                                  const PopupMenuItem<String>(
                                    enabled: false,
                                    child: Text(
                                      '--- TIPOS DE AVISO ---',
                                      style: TextStyle(
                                        color: F1Colors.red,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ),
                                  ...[
                                    'AVISO',
                                    'COMUNICADO',
                                    'ALERT',
                                    'IMPORTANTE',
                                    'SANCIÓN',
                                    'INFO',
                                    'BANDERA ROJA',
                                    'BANDERA AMARILLA',
                                    'SAFETY CAR',
                                  ].map((notice) {
                                    return PopupMenuItem<String>(
                                      value: notice,
                                      child: Row(
                                        children: [
                                          const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 16),
                                          const SizedBox(width: 8),
                                          Text(
                                            notice,
                                            style: const TextStyle(
                                              color: F1Colors.highVisWhite,
                                              fontSize: 12,
                                              fontFamily: 'monospace',
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ];
                              },
                            ),
                            filled: true,
                            fillColor: Colors.black38,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.05)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: F1Colors.red, width: 1.2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            'AVISO',
                            'COMUNICADO',
                            'ALERT',
                            'IMPORTANTE',
                            'SANCIÓN',
                            'INFO',
                          ].map((noticeType) {
                            return ActionChip(
                              backgroundColor: Colors.white.withOpacity(0.04),
                              side: BorderSide(color: F1Colors.glassBorder.withOpacity(0.08)),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              label: Text(
                                noticeType,
                                style: const TextStyle(
                                  color: F1Colors.highVisWhite,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              onPressed: () {
                                setModalState(() {
                                  pilotCtrl.text = noticeType;
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                        // Submit button
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(
                              colors: [F1Colors.red, Color(0xFFC00500)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: F1Colors.red.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              final content = contentCtrl.text.trim();
                              if (content.isEmpty) {
                                F1Theme.showErrorSnackBar(context, 'El contenido no puede estar vacío');
                                return;
                              }
                              Navigator.of(context).pop();
                              
                              setState(() => _isLoading = true);
                              try {
                                await _tweetService.createTweetWithMetadata(
                                  content: content,
                                  imagenUrl: imageCtrl.text.trim().isEmpty ? null : imageCtrl.text.trim(),
                                  escuderia: selectedTeam,
                                  piloto: pilotCtrl.text.trim().isEmpty ? null : pilotCtrl.text.trim(),
                                );
                                _loadTweets();
                              } catch (e) {
                                _showErrorDialog('Error al crear post: $e');
                              } finally {
                                setState(() => _isLoading = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Enviar a Pista',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: F1Colors.highVisWhite),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Show bottom sheet to manage post comments
  void _showCommentsSheet(Tweet tweet) {
    final TextEditingController commentCtrl = TextEditingController();
    final currentUser = _authService.getUser();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.65,
                  decoration: BoxDecoration(
                    color: F1Colors.carbonGrey.withOpacity(0.92),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    border: Border.all(color: F1Colors.glassBorder.withOpacity(0.1), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 14),
                      // Drag Bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: F1Colors.glassBorder.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'COMENTARIOS PADDOCK',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: F1Colors.highVisWhite,
                                    letterSpacing: 1.0,
                                    fontStyle: FontStyle.italic,
                                  ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: F1Colors.highVisWhite),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                      const Divider(color: F1Colors.glassBorder, height: 1),
                      // List of comments
                      Expanded(
                        child: FutureBuilder<List<Comentario>>(
                          future: _tweetService.fetchComments(tweet.id),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator(color: F1Colors.red));
                            }
                            if (snapshot.hasError) {
                              return Center(
                                child: Text('Error: ${snapshot.error}', style: const TextStyle(color: F1Colors.red)),
                              );
                            }
                            final comments = snapshot.data ?? [];
                            if (comments.isEmpty) {
                              return const Center(
                                child: Text(
                                  'Aún no hay mensajes. ¡Abre debate!',
                                  style: TextStyle(color: F1Colors.telemetryGrey, fontStyle: FontStyle.italic),
                                ),
                              );
                            }
                            return ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: comments.length,
                              itemBuilder: (context, index) {
                                final comment = comments[index];
                                final hasModPrivileges = currentUser?.roles.any((r) => r == 'ROLE_MODERATOR' || r == 'ROLE_ADMIN') ?? false;
                                final isMyComment = (comment.user?.username != null &&
                                    currentUser?.username != null &&
                                    comment.user?.username == currentUser?.username) ||
                                    hasModPrivileges;
                                
                                return TweenAnimationBuilder<double>(
                                  duration: Duration(milliseconds: 200 + (index * 50)),
                                  tween: Tween<double>(begin: 0.0, end: 1.0),
                                  builder: (context, val, child) {
                                    return Opacity(
                                      opacity: val,
                                      child: Transform.translate(
                                        offset: Offset(0, 15 * (1 - val)),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.black26,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: F1Colors.glassBorder.withOpacity(0.04)),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor: F1Colors.carbonDark,
                                          child: Text(
                                            (comment.user != null && comment.user!.username.isNotEmpty)
                                                ? comment.user!.username[0].toUpperCase()
                                                : '?',
                                            style: const TextStyle(color: F1Colors.highVisWhite, fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              RichText(
                                                text: TextSpan(
                                                  style: const TextStyle(color: F1Colors.highVisWhite),
                                                  children: [
                                                    TextSpan(
                                                      text: '${comment.user?.username ?? "Usuario"} ',
                                                      style: const TextStyle(fontWeight: FontWeight.w900, color: F1Colors.highVisWhite),
                                                    ),
                                                    if (comment.user != null && comment.user!.roles.contains('ROLE_ADMIN'))
                                                      WidgetSpan(
                                                        alignment: PlaceholderAlignment.middle,
                                                        child: Container(
                                                          margin: const EdgeInsets.only(right: 6, left: 2),
                                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                          decoration: BoxDecoration(
                                                            color: F1Colors.red.withOpacity(0.15),
                                                            borderRadius: BorderRadius.circular(3),
                                                            border: Border.all(color: F1Colors.red.withOpacity(0.4), width: 0.8),
                                                          ),
                                                          child: const Text(
                                                            'ADM',
                                                            style: TextStyle(
                                                              color: F1Colors.red,
                                                              fontSize: 7,
                                                              fontWeight: FontWeight.bold,
                                                              fontFamily: 'monospace',
                                                            ),
                                                          ),
                                                        ),
                                                      )
                                                    else if (comment.user != null && comment.user!.roles.contains('ROLE_MODERATOR'))
                                                      WidgetSpan(
                                                        alignment: PlaceholderAlignment.middle,
                                                        child: Container(
                                                          margin: const EdgeInsets.only(right: 6, left: 2),
                                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                          decoration: BoxDecoration(
                                                            color: Colors.orangeAccent.withOpacity(0.15),
                                                            borderRadius: BorderRadius.circular(3),
                                                            border: Border.all(color: Colors.orangeAccent.withOpacity(0.4), width: 0.8),
                                                          ),
                                                          child: const Text(
                                                            'MOD',
                                                            style: TextStyle(
                                                              color: Colors.orangeAccent,
                                                              fontSize: 7,
                                                              fontWeight: FontWeight.bold,
                                                              fontFamily: 'monospace',
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    TextSpan(
                                                      text: comment.contenido,
                                                      style: TextStyle(color: F1Colors.highVisWhite.withOpacity(0.9)),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${comment.fechaComentario.day}/${comment.fechaComentario.month} ${comment.fechaComentario.hour}:${comment.fechaComentario.minute.toString().padLeft(2, '0')}',
                                                style: const TextStyle(color: F1Colors.telemetryGrey, fontSize: 11),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isMyComment)
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, size: 18, color: F1Colors.red),
                                            onPressed: () async {
                                              try {
                                                await _tweetService.deleteComment(comment.id);
                                                setModalState(() {}); // Trigger FutureBuilder refresh
                                                _loadTweets(); // Refresh main feed count
                                              } catch (e) {
                                                _showErrorDialog('Error al borrar comentario: $e');
                                              }
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      const Divider(color: F1Colors.glassBorder, height: 1),
                      // Comment Input Container
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: commentCtrl,
                                style: const TextStyle(color: F1Colors.highVisWhite),
                                decoration: InputDecoration(
                                  hintText: 'Escribe un comentario...',
                                  hintStyle: const TextStyle(color: F1Colors.telemetryGrey),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  filled: true,
                                  fillColor: Colors.black38,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.05)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: const BorderSide(color: F1Colors.red, width: 1.2),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            CircleAvatar(
                              backgroundColor: F1Colors.red,
                              radius: 22,
                              child: IconButton(
                                icon: const Icon(Icons.send, color: F1Colors.highVisWhite, size: 18),
                                onPressed: () async {
                                  final text = commentCtrl.text.trim();
                                  if (text.isEmpty) return;
                                  commentCtrl.clear();
                                  try {
                                    await _tweetService.createComment(tweet.id, text);
                                    setModalState(() {}); // Trigger rebuild of comment list
                                    _loadTweets(); // Refresh main feed comment count
                                  } catch (e) {
                                    _showErrorDialog('Error al comentar: $e');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.getUser();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: F1Colors.carbonBlack,
      appBar: AppBar(
        backgroundColor: F1Colors.carbonGrey.withOpacity(0.8),
        elevation: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/f1logo.png',
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.sports_motorsports, color: F1Colors.red, size: 28);
              },
            ),
            const SizedBox(width: 8),
            Text(
              widget.title,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: F1Colors.highVisWhite,
                letterSpacing: 2.0,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: F1Colors.glassBorder.withOpacity(0.1)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: F1Colors.red,
                    child: Text(
                      (user != null && user.username.isNotEmpty)
                          ? user.username[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(color: F1Colors.highVisWhite, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    user?.username ?? 'Invitado',
                    style: const TextStyle(color: F1Colors.highVisWhite, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          PopupMenuButton(
            iconColor: F1Colors.highVisWhite,
            color: F1Colors.carbonGrey,
            itemBuilder: (BuildContext context) {
              final isAdmin = user?.roles.contains('ROLE_ADMIN') ?? false;
              return [
                if (isAdmin)
                  PopupMenuItem(
                    onTap: () {
                      Future.delayed(Duration.zero, () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const AdminPanelScreen()),
                        );
                      });
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.admin_panel_settings, color: F1Colors.red),
                        SizedBox(width: 8),
                        Text('Race Control (Admin)', style: TextStyle(color: F1Colors.highVisWhite, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  onTap: _logout,
                  child: const Row(
                    children: [
                      Icon(Icons.logout, color: F1Colors.telemetryGrey),
                      SizedBox(width: 8),
                      Text('Cerrar Sesión', style: TextStyle(color: F1Colors.highVisWhite)),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: F1TelemetryBackground(
        child: Stack(
          children: [
            // Feed List
            RefreshIndicator(
              onRefresh: () async {
                _loadTweets();
              },
              color: F1Colors.red,
              backgroundColor: F1Colors.carbonGrey,
              child: FutureBuilder<List<Tweet>>(
                future: _tweetsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: F1Colors.red));
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, color: F1Colors.red, size: 64),
                            const SizedBox(height: 16),
                            Text(
                              'Error: ${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: F1Colors.red, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: _loadTweets,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reintentar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: F1Colors.red,
                                foregroundColor: F1Colors.highVisWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        textAlign: TextAlign.center,
                        'No hay publicaciones en el Paddock, publica algo nuevo para que la gente se entere ahora!',
                        style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: F1Colors.telemetryGrey),
                      ),
                    );
                  } else {
                    final tweets = snapshot.data!;
                    _loadedTweets = tweets;
                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 100, top: 12),
                      itemCount: tweets.length,
                      itemBuilder: (context, index) {
                        final tweet = tweets[index];
                        
                        // Animate post appearance
                        return TweenAnimationBuilder<double>(
                          duration: Duration(milliseconds: 300 + (index * 80)),
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 30 * (1 - value)),
                                child: child,
                              ),
                            );
                          },
                          child: _buildPostCard(tweet, index),
                        );
                      },
                    );
                  }
                },
              ),
            ),
            if (_isLoading)
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  color: Colors.black38,
                  child: const Center(child: CircularProgressIndicator(color: F1Colors.red)),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [F1Colors.red, Color(0xFFC00500)],
          ),
          boxShadow: [
            BoxShadow(
              color: F1Colors.red.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _showCreatePostSheet,
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: F1Colors.highVisWhite,
          icon: const Icon(Icons.add_photo_alternate),
          label: const Text('CREAR POST', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5)),
        ),
      ),
    );
  }

  // Liquid Glass Instagram Post Card
  Widget _buildPostCard(Tweet tweet, int index) {
    final currentUser = _authService.getUser();
    final hasModPrivileges = currentUser?.roles.any((r) => r == 'ROLE_MODERATOR' || r == 'ROLE_ADMIN') ?? false;
    final isMyPost = (tweet.postedBy?.username != null &&
        currentUser?.username != null &&
        tweet.postedBy?.username == currentUser?.username) ||
        hasModPrivileges;
    final isFeatured = index == 0;
    final teamColor = F1Colors.getTeamColor(tweet.escuderia);
    
    // Group reactions by their id
    final Map<int, List<Reaccion>> groupedReactions = {};
    for (int id in _reactionEmojis.keys) {
      groupedReactions[id] = tweet.reacciones.where((r) => r.reaccionId == id).toList();
    }

    // Check which reaction is clicked by current user
    final int userSelectedReactionId = tweet.reacciones
        .firstWhere(
          (r) => r.username == currentUser?.username,
          orElse: () => Reaccion(userId: -1, username: '', reaccionId: -1, descripcion: ''),
        )
        .reaccionId;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: F1GlassCard(
        borderColor: teamColor != F1Colors.telemetryGrey ? teamColor : null,
        padding: EdgeInsets.zero, // Outer border card has padding zero to align image correctly
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Post Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: F1Colors.carbonDark,
                    child: Text(
                      (tweet.postedBy != null && tweet.postedBy!.username.isNotEmpty)
                          ? tweet.postedBy!.username[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(color: F1Colors.highVisWhite, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              tweet.postedBy?.username ?? 'Piloto',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: F1Colors.highVisWhite),
                            ),
                            if (tweet.postedBy != null && tweet.postedBy!.roles.contains('ROLE_ADMIN')) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: F1Colors.red.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: F1Colors.red.withOpacity(0.4), width: 0.8),
                                ),
                                child: const Text(
                                  'ADM',
                                  style: TextStyle(
                                    color: F1Colors.red,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ] else if (tweet.postedBy != null && tweet.postedBy!.roles.contains('ROLE_MODERATOR')) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: Colors.orangeAccent.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.orangeAccent.withOpacity(0.4), width: 0.8),
                                ),
                                child: const Text(
                                  'MOD',
                                  style: TextStyle(
                                    color: Colors.orangeAccent,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        // Meta details: F1 livery tags
                        if ((tweet.escuderia != null && tweet.escuderia!.isNotEmpty) ||
                            (tweet.piloto != null && tweet.piloto!.isNotEmpty))
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (tweet.escuderia != null && tweet.escuderia!.isNotEmpty)
                                  F1TeamTelemetryBadge(teamName: tweet.escuderia!),
                                if (tweet.piloto != null && tweet.piloto!.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                    decoration: ShapeDecoration(
                                      color: Colors.white.withOpacity(0.03),
                                      shape: const BeveledRectangleBorder(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(8),
                                          bottomRight: Radius.circular(8),
                                        ),
                                        side: BorderSide(
                                          color: Colors.white10,
                                          width: 1.0,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      '${(['AVISO', 'COMUNICADO', 'ALERT', 'IMPORTANTE', 'SANCIÓN', 'INFO', 'BANDERA', 'SAFETY', 'VSC'].any((kw) => tweet.piloto!.toUpperCase().contains(kw))) ? '⚠️' : '🏁'} ${tweet.piloto!.toUpperCase()}',
                                      style: TextStyle(
                                        color: F1Colors.highVisWhite.withOpacity(0.8),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        fontFamily: 'monospace',
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isMyPost)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: F1Colors.red),
                      onPressed: () => _showDeleteConfirmation(tweet.id),
                      tooltip: 'Eliminar publicación',
                    ),
                ],
              ),
            ),
            
            // Post Image - Asymmetrical Aspect Ratio (16:9 for featured, 1:1 for standard)
            if (tweet.imagenUrl != null && tweet.imagenUrl!.isNotEmpty)
              AspectRatio(
                aspectRatio: isFeatured ? 16.0 / 9.0 : 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: F1Colors.glassBorder.withOpacity(0.04)),
                    ),
                  ),
                  child: ClipRRect(
                    child: Stack(
                      children: [
                        // Imagen de fondo borrosa para llenar el contenedor
                        Positioned.fill(
                          child: Image.network(
                            tweet.imagenUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                          ),
                        ),
                        // Filtro de desenfoque esmerilado
                        Positioned.fill(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                            child: Container(
                              color: Colors.black.withOpacity(0.2),
                            ),
                          ),
                        ),
                        // Imagen nítida en el centro sin recortar (BoxFit.contain)
                        Positioned.fill(
                          child: Image.network(
                            tweet.imagenUrl!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.white10,
                                child: const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.broken_image, size: 48, color: F1Colors.telemetryGrey),
                                      SizedBox(height: 8),
                                      Text('No se pudo cargar la imagen de pista', style: TextStyle(color: F1Colors.telemetryGrey, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(child: CircularProgressIndicator(color: F1Colors.red));
                            },
                          ),
                        ),
                        // Pulse live telemetry badge for featured posts
                        if (isFeatured)
                          const Positioned(
                            top: 12,
                            right: 12,
                            child: F1LiveBadge(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              
            // Post Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(color: F1Colors.highVisWhite, fontSize: 14),
                  children: [
                    TextSpan(
                      text: '${tweet.postedBy?.username ?? "Usuario"}  ',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    if (tweet.postedBy != null && tweet.postedBy!.roles.contains('ROLE_ADMIN'))
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          margin: const EdgeInsets.only(right: 8, left: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: F1Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: F1Colors.red.withOpacity(0.4), width: 0.8),
                          ),
                          child: const Text(
                            'ADM',
                            style: TextStyle(
                              color: F1Colors.red,
                              fontSize: 7,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      )
                    else if (tweet.postedBy != null && tweet.postedBy!.roles.contains('ROLE_MODERATOR'))
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          margin: const EdgeInsets.only(right: 8, left: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: Colors.orangeAccent.withOpacity(0.4), width: 0.8),
                          ),
                          child: const Text(
                            'MOD',
                            style: TextStyle(
                              color: Colors.orangeAccent,
                              fontSize: 7,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                    TextSpan(
                      text: tweet.tweet,
                      style: TextStyle(color: F1Colors.highVisWhite.withOpacity(0.9)),
                    ),
                  ],
                ),
              ),
            ),

            // Subtle divider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Divider(color: F1Colors.glassBorder.withOpacity(0.05), height: 1),
            ),

            // Reactions Bar and Comments Trigger
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // F1 Emojis row with tactile animation
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _reactionEmojis.entries.map((entry) {
                        final reaccionId = entry.key;
                        final emoji = entry.value;
                        final list = groupedReactions[reaccionId] ?? [];
                        final count = list.length;
                        final hasUserSelectedThis = userSelectedReactionId == reaccionId;

                        return F1ReactionButton(
                          emoji: emoji,
                          count: count,
                          isSelected: hasUserSelectedThis,
                          highlightColor: teamColor != F1Colors.telemetryGrey ? teamColor : F1Colors.red,
                          onTap: () => _handleToggleReaction(tweet.id, reaccionId),
                        );
                      }).toList(),
                    ),
                  ),

                  // Comments action
                  TextButton.icon(
                    onPressed: () => _showCommentsSheet(tweet),
                    icon: Icon(Icons.chat_bubble_outline, size: 18, color: F1Colors.highVisWhite.withOpacity(0.8)),
                    label: Text(
                      '${tweet.comentarioCount}',
                      style: TextStyle(color: F1Colors.highVisWhite.withOpacity(0.9), fontSize: 13, fontWeight: FontWeight.w900),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      backgroundColor: Colors.white.withOpacity(0.03),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: F1Colors.glassBorder.withOpacity(0.08)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Time ago
            if (tweet.fechaPublicacion != null)
              Padding(
                padding: const EdgeInsets.only(left: 16.0, bottom: 16.0, top: 4.0),
                child: Text(
                  _formatTimeAgo(tweet.fechaPublicacion!),
                  style: const TextStyle(color: F1Colors.telemetryGrey, fontSize: 11),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Helper to format date nicely
  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Hace unos momentos';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} horas';
    return 'Hace ${diff.inDays} días (${date.day}/${date.month}/${date.year})';
  }
}

// Stateful F1 Reaction Button containing spring scale micro-animation
class F1ReactionButton extends StatefulWidget {
  final String emoji;
  final int count;
  final bool isSelected;
  final Color highlightColor;
  final VoidCallback onTap;

  const F1ReactionButton({
    super.key,
    required this.emoji,
    required this.count,
    required this.isSelected,
    this.highlightColor = F1Colors.red,
    required this.onTap,
  });

  @override
  State<F1ReactionButton> createState() => _F1ReactionButtonState();
}

class _F1ReactionButtonState extends State<F1ReactionButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward().then((_) => _controller.reverse());
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: widget.isSelected 
                ? widget.highlightColor.withOpacity(0.18) 
                : Colors.white.withOpacity(0.04),
            border: Border.all(
              color: widget.isSelected 
                  ? widget.highlightColor.withOpacity(0.7) 
                  : Colors.white.withOpacity(0.08),
              width: widget.isSelected ? 1.0 : 0.6,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: widget.isSelected ? [
              BoxShadow(
                color: widget.highlightColor.withOpacity(0.25),
                blurRadius: 8,
                spreadRadius: 0.5,
              )
            ] : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                '${widget.count}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: widget.isSelected ? FontWeight.w900 : FontWeight.normal,
                  color: widget.isSelected ? widget.highlightColor : F1Colors.highVisWhite.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}