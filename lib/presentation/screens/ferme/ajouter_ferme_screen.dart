import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';

class AjouterFermeScreen extends StatefulWidget {
  const AjouterFermeScreen({super.key});

  @override
  State<AjouterFermeScreen> createState() => _AjouterFermeScreenState();
}

class _AjouterFermeScreenState extends State<AjouterFermeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _superficieController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  String _selectedType = 'Mixte';

  final List<String> _typesFermes = [
    'Mixte',
    'Bovin',
    'Ovin',
    'Caprin',
    'Avicole',
  ];

  @override
  void dispose() {
    _nomController.dispose();
    _descriptionController.dispose();
    _superficieController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _submit(FermeProvider fermeProvider, AuthProvider authProvider) async {
    if (_formKey.currentState!.validate()) {
      final user = authProvider.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Session expirée. Veuillez vous reconnecter.")),
        );
        return;
      }

      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      final newFerme = FermeModel(
        id: const Uuid().v4(),
        farmerId: user.id,
        name: _nomController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        latitude: double.tryParse(_latController.text.trim()),
        longitude: double.tryParse(_lngController.text.trim()),
        totalArea: double.tryParse(_superficieController.text.trim()),
        type: _selectedType,
        isSynced: false,
        updatedAt: DateTime.now(),
      );

      final success = await fermeProvider.ajouterFerme(newFerme);

      if (success) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text("Ferme ajoutée avec succès !"),
            backgroundColor: Color(0xFF4A6B4E),
          ),
        );
        navigator.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F4),
      appBar: AppBar(
        title: const Text(
          "Ajouter une Ferme",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF4A6B4E),
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Caractéristiques de l'Exploitation",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E2F),
                  ),
                ),
                const SizedBox(height: 16),

                // Nom de la ferme
                TextFormField(
                  controller: _nomController,
                  decoration: InputDecoration(
                    labelText: "Nom de la ferme / Exploitation *",
                    hintText: "ex: Ferme Diambour",
                    prefixIcon: const Icon(Icons.home_work_outlined, color: Colors.green),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Veuillez entrer le nom de la ferme";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Type d'élevage (Dropdown)
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: InputDecoration(
                    labelText: "Type d'élevage principal",
                    prefixIcon: const Icon(Icons.pets_outlined, color: Colors.green),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _typesFermes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Superficie (ha)
                TextFormField(
                  controller: _superficieController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  decoration: InputDecoration(
                    labelText: "Superficie totale (en Hectares)",
                    hintText: "ex: 15.5",
                    prefixIcon: const Icon(Icons.square_foot_outlined, color: Colors.green),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Localisation / Description
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: "Description / Village ou Commune",
                    hintText: "ex: Située près du puits principal de Dahra",
                    prefixIcon: const Icon(Icons.place_outlined, color: Colors.green),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  "Coordonnées GPS (Optionnel)",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E2F),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: "Latitude",
                          hintText: "ex: 15.347",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lngController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: "Longitude",
                          hintText: "ex: -15.482",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Bouton Enregistrer
                ElevatedButton.icon(
                  onPressed: fermeProvider.isLoading ? null : () => _submit(fermeProvider, authProvider),
                  icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                  label: fermeProvider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Enregistrer la ferme",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A6B4E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
