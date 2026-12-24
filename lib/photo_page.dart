import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:path_provider/path_provider.dart';

import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

/// In-app photo capture; pops with the file path, or null when cancelled.
/// Why not the system camera app: under FreeKiosk (device owner, locked to the PDV) any other app that comes to
/// the foreground is thrown out and the till restarts from scratch, losing the product form.
/// The gallery tab follows the same rule per OS: Android >= 33 uses the system photo picker (no storage
/// permission needed; Google Play's photos/videos policy), Android < 33 the in-app MediaStore grid.
class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key});

  @override
  State<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<PhotoPage> {
  CameraController? _controller;
  String? _error;
  bool _taking = false;
  bool _torch = false;
  static const _gallery = MethodChannel('ibirapay/gallery');
  static const _device = MethodChannel('ibirapay/device');
  int? _sdk;
  bool _inGallery = false;
  List<Map<Object?, Object?>> _imgs = const [];
  bool _imgsLoading = false;
  bool _galCanAsk = false;
  String? _galErr;

  /// Android API level, lido uma única vez: em >= 33 a galeria é o SELETOR DE SISTEMA
  /// (a política de fotos/vídeos do Google Play não permite pedir armazenamento amplo sem
  /// justificativa; decisão do dono em 2026-12-23: o alvo é o celular). Em < 33 a galeria
  /// in-app continua: nos terminais M3 sob FreeKiosk o lock encerra qualquer app externo
  /// (seletor do sistema incluído) e reinicia o caixa, e READ_EXTERNAL_STORAGE (maxSdk 32)
  /// ainda dá acesso ao MediaStore ali.
  Future<int> _androidSdk() async {
    if (_sdk != null) return _sdk!;
    final v = await _device.invokeMethod<int>('sdkInt') ?? 0;
    _sdk = v;
    return v;
  }

  /// A aba de galeria: em Android >= 33 abre o seletor de sistema; abaixo, a grade in-app.
  Future<void> _openGallery() async {
    setState(() => _taking = true); // guarda contra segundo toque com o seletor aberto
    try {
      final sdk = Platform.isAndroid ? await _androidSdk() : 0;
      if (!mounted) return;
      if (sdk < 33) {
        setState(() {
          _taking = false;
          _inGallery = true;
        });
        if (_imgs.isEmpty && !_imgsLoading) _loadGallery();
        return;
      }
      // o photo picker do sistema só liga sozinho em API 36+; em 33–35 o plugin abre um
      // seletor genérico que pode não devolver arquivo. Liga o seletor forçado.
      final p = ImagePickerPlatform.instance;
      if (p is ImagePickerAndroid && !p.useAndroidPhotoPicker) p.useAndroidPhotoPicker = true;
      // o arquivo devolvido pelo plugin é uma cópia de cache: temp=true para quem chamou
      // apagar depois de copiar para o armazenamento privado do app (product_image.dart)
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 80);
      if (!mounted) return;
      if (x == null) { // cancelou: fica na página, a câmera volta
        setState(() => _taking = false);
        return;
      }
      Navigator.pop(context, {'path': x.path, 'temp': true});
    } catch (e) {
      if (mounted) {
        setState(() => _taking = false);
        // o erro não substitui a prévia: a câmera continua usável
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.photoError('$e'))));
      }
    }
  }

  /// The device gallery through the ibirapay/gallery channel: in-app on purpose (Android < 33), the
  /// kiosk lock throws out any external app and restarts the till (see the class doc).
  Future<void> _loadGallery() async {
    setState(() {
      _imgsLoading = true;
      _galErr = null;
      _galCanAsk = false;
    });
    try {
      var granted = await _gallery.invokeMethod<bool>('hasMediaPermission') ?? false;
      if (!granted) granted = await _gallery.invokeMethod<bool>('requestMediaPermission') ?? false;
      if (!granted) {
        // after a permanent denial Android answers without showing a dialog: the tap would do
        // nothing, so the message only offers a retry while the system would still ask
        final canAsk = await _gallery.invokeMethod<bool>('shouldShowRationale') ?? false;
        if (mounted) {
          setState(() {
            _imgsLoading = false;
            _galCanAsk = canAsk;
            _galErr = canAsk ? context.l.galleryPerm : context.l.galleryDenied;
          });
        }
        return;
      }
      final list = await _gallery.invokeMethod<List<Object?>>('listImages') ?? const <Object?>[];
      if (mounted) {
        setState(() {
          _imgs = list.map((e) => e! as Map<Object?, Object?>).toList();
          _imgsLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _imgsLoading = false; _galErr = context.l.photoError('$e'); });
    }
  }

  static final _uuidDir = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');

  @override
  void initState() {
    super.initState();
    _open();
    _cleanPickerCache();
  }

  /// O plugin image_picker deixa no cache uma cópia em resolução cheia de cada escolha
  /// (deleteOnExit não funciona no Android): apaga os diretórios UUID de escolhas anteriores.
  Future<void> _cleanPickerCache() async {
    if (!Platform.isAndroid) return; // no desktop o cache é o /tmp compartilhado: não mexer
    try {
      final tmp = await getTemporaryDirectory();
      await for (final e in tmp.list()) {
        if (e is Directory && _uuidDir.hasMatch(e.path.split('/').last)) {
          await e.delete(recursive: true);
        }
      }
    } catch (_) {
      // cache é best-effort: se a limpeza falhar, o app segue funcionando
    }
  }

  Future<void> _open() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) throw CameraException('none', 'sem câmera neste aparelho');
      final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
      final c = CameraController(back, ResolutionPreset.medium, enableAudio: false);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _controller = c);
    } catch (e) {
      if (mounted) setState(() => _error = context.l.cameraOff('${e is CameraException ? e.code : e}'));
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    setState(() => _taking = true); // a second tap while the first is saving must not start another capture
    try {
      final shot = await _controller!.takePicture();
      if (mounted) Navigator.pop(context, {'path': shot.path, 'temp': true});
    } catch (e) {
      if (mounted) {
        setState(() {
          _taking = false;
          _error = context.l.shotFailed('${e is CameraException ? e.code : e}');
        });
      }
    }
  }

  Future<void> _toggleTorch() async {
    final on = !_torch;
    try {
      await _controller?.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torch = on);
    } on CameraException {
      // no torch on this camera: the button just does nothing
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller, l = context.l, t = Theme.of(context).textTheme;
    final ready = c != null && !_taking;
    return Scaffold(
      backgroundColor: Palette.tile,
      appBar: AppBar(
        backgroundColor: Palette.tile,
        foregroundColor: Colors.white,
        titleTextStyle: t.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        leading: IconButton(
          tooltip: l.close,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(l.photoTitle),
        actions: [
          IconButton(
            tooltip: _inGallery ? l.cameraTab : l.galleryTab,
            icon: Icon(_inGallery ? Icons.photo_camera : Icons.photo_library_outlined),
            onPressed: _inGallery
                ? () => setState(() => _inGallery = false)
                : (_taking ? null : _openGallery),
          ),
          if (c != null && !_inGallery)
            IconButton(
              tooltip: l.torch,
              icon: Icon(_torch ? Icons.flashlight_off : Icons.flashlight_on),
              onPressed: _toggleTorch,
            ),
        ],
      ),
      body: _inGallery
          ? _galleryGrid(l, t)
          : Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: t.titleMedium?.copyWith(color: Colors.white),
                        ),
                      ),
                    )
                  : c == null
                  ? const Center(child: CircularProgressIndicator())
                  : CameraFrame(
                      hint: l.centerProduct,
                      child: ColoredBox(
                        color: Colors.black,
                        child: Center(child: CameraPreview(c)),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Semantics(
              button: true,
              label: l.takePhoto,
              child: InkResponse(
                onTap: ready ? _shoot : null,
                radius: 44,
                child: Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(shape: BoxShape.circle, color: ready ? Colors.white : Colors.white38),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _galleryGrid(AppLocalizations l, TextTheme t) {
    if (_imgsLoading) return const Center(child: CircularProgressIndicator());
    if (_imgs.isEmpty) {
      final msg = Text(
        _galErr ?? l.galleryEmpty,
        textAlign: TextAlign.center,
        style: t.titleMedium?.copyWith(color: Colors.white),
      );
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _galCanAsk ? InkWell(onTap: _loadGallery, child: msg) : msg,
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
      itemCount: _imgs.length,
      itemBuilder: (context, i) {
        final p = _imgs[i]['path'] as String? ?? '';
        return InkWell(
          onTap: () => Navigator.pop(context, {'path': p, 'temp': false}),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(p),
              // decode downsampled: a 100 MP photo at native size is ~400 MB of RGBA and the
              // kiosk till cannot afford a dozen of them (see ProductThumb in product_image.dart)
              cacheWidth: (MediaQuery.sizeOf(context).width / 3 * MediaQuery.devicePixelRatioOf(context)).round(),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                  color: Colors.black26, child: Icon(Icons.broken_image, color: Colors.white54)),
            ),
          ),
        );
      },
    );
  }
}
