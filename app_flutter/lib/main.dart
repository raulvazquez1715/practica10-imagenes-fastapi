import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

// IMPORTANTE:
// - Si usas el emulador de Android Studio, usa: http://10.0.2.2:8000
// - Si usas un teléfono físico en la misma red Wi-Fi, usa la IP de tu PC (ej. http://192.168.1.50:8000)
const String baseUrl = "http://10.0.2.2:8000";

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: SubirFotoPage(),
  ));
}

// --- PANTALLA PARA TOMAR Y SUBIR FOTOS ---
class SubirFotoPage extends StatefulWidget {
  const SubirFotoPage({super.key});

  @override
  State<SubirFotoPage> createState() => _SubirFotoPageState();
}

class _SubirFotoPageState extends State<SubirFotoPage> {
  File? _imagen;
  final TextEditingController _descripcionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  bool _subiendo = false;

  final String apiUrl = "$baseUrl/fotos";

  Future<void> _tomarFoto() async {
    final XFile? foto = await _picker.pickImage(source: ImageSource.camera);
    if (foto != null) {
      setState(() {
        _imagen = File(foto.path);
      });
    }
  }

  Future<void> _subirAApi() async {
    if (_imagen == null || _descripcionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor toma una foto y escribe una descripción")),
      );
      return;
    }

    setState(() {
      _subiendo = true;
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
      request.fields['descripcion'] = _descripcionController.text.trim();
      request.files.add(
        await http.MultipartFile.fromPath('file', _imagen!.path),
      );

      var response = await request.send();
      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Foto subida correctamente")),
        );
        setState(() {
          _imagen = null;
          _descripcionController.clear();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al subir: ${response.statusCode}")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error de conexión: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _subiendo = false;
        });
      }
    }
  }

  void _abrirGaleria() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GaleriaPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Subir Foto"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            tooltip: "Ver galería",
            onPressed: _abrirGaleria,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Vista previa de imagen o texto por defecto
            _imagen == null
                ? const Text(
                    "No hay imagen seleccionada",
                    style: TextStyle(fontSize: 16),
                  )
                : Image.file(
                    _imagen!,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
            const SizedBox(height: 20),
            // Campo Descripción
            TextField(
              controller: _descripcionController,
              decoration: const InputDecoration(
                labelText: "Descripción",
              ),
            ),
            const SizedBox(height: 20),
            // Botón Tomar Foto
            ElevatedButton(
              onPressed: _tomarFoto,
              child: const Text("Tomar Foto"),
            ),
            const SizedBox(height: 10),
            // Botón Subir a API
            _subiendo
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _subirAApi,
                    child: const Text("Subir a API"),
                  ),
            const SizedBox(height: 10),
            // Botón Ver Galería (consume GET /fotos)
            TextButton.icon(
              onPressed: _abrirGaleria,
              icon: const Icon(Icons.photo_library),
              label: const Text("Ver fotos subidas"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA DE GALERÍA: LISTA LAS FOTOS CON GET /fotos ---
class GaleriaPage extends StatefulWidget {
  const GaleriaPage({super.key});

  @override
  State<GaleriaPage> createState() => _GaleriaPageState();
}

class _GaleriaPageState extends State<GaleriaPage> {
  late Future<List<dynamic>> _fotos;

  @override
  void initState() {
    super.initState();
    _fotos = _cargarFotos();
  }

  Future<List<dynamic>> _cargarFotos() async {
    final response = await http.get(Uri.parse("$baseUrl/fotos"));
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    }
    throw Exception("Error ${response.statusCode} al obtener las fotos");
  }

  Future<void> _recargar() async {
    final futuro = _cargarFotos();
    setState(() => _fotos = futuro);
    await futuro;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Galería"),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _fotos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("No se pudieron cargar las fotos:\n${snapshot.error}",
                      textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _recargar, child: const Text("Reintentar")),
                ],
              ),
            );
          }

          final fotos = snapshot.data ?? [];
          if (fotos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _recargar,
              child: ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(child: Text("Aún no hay fotos subidas")),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _recargar,
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.8,
              ),
              itemCount: fotos.length,
              itemBuilder: (context, index) {
                final foto = fotos[index];
                // ruta_foto viene como "uploads/archivo.jpg" y se sirve en /uploads
                final url = "$baseUrl/${foto['ruta_foto']}";
                final fecha = (foto['fecha'] ?? '').toString().replaceFirst('T', ' ');
                return Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              const Center(child: Icon(Icons.broken_image, size: 40)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              foto['descripcion'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(fecha, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
