import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';

class FermeListScreen extends StatefulWidget {
  const FermeListScreen({super.key});

  @override
  State<FermeListScreen> createState() => _FermeListScreenState();
}

class _FermeListScreenState extends State<FermeListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        final userId = context.read<AuthProvider>().currentUser?.id;
        if (userId != null) {
          context.read<FermeProvider>().chargerFermes(userId);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final authProvider = context.watch<AuthProvider>();
    final userId = authProvider.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F4),
      appBar: AppBar(
        title: const Text(
          "Mes Fermes",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF4A6B4E),
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: "Rafraîchir",
            onPressed: () {
              if (userId != null) {
                fermeProvider.chargerFermes(userId);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/ajouter-ferme');
        },
        backgroundColor: const Color(0xFF4A6B4E),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Nouvelle Ferme",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: fermeProvider.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF4A6B4E)),
              )
            : fermeProvider.fermes.isEmpty
                ? _buildEmptyState(context)
                : RefreshIndicator(
                    onRefresh: () async {
                      if (userId != null) {
                        await fermeProvider.chargerFermes(userId);
                      }
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: fermeProvider.fermes.length,
                      itemBuilder: (context, index) {
                        final ferme = fermeProvider.fermes[index];
                        return _buildFermeCard(context, ferme);
                      },
                    ),
                  ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: const Color(0xFF4A6B4E).withValues(alpha: 0.1),
              child: const Icon(
                Icons.home_work_outlined,
                size: 50,
                color: Color(0xFF4A6B4E),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Aucune ferme enregistrée",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E2F),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Commencez par ajouter votre première exploitation agricole pour suivre vos animaux.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/ajouter-ferme');
              },
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "Ajouter une Ferme",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A6B4E),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFermeCard(BuildContext context, FermeModel ferme) {
    final bool isSynced = ferme.isSynced;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    ferme.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E2F),
                    ),
                  ),
                ),
                // Badge de synchronisation
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSynced ? Colors.green.shade50 : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSynced ? Colors.green.shade300 : Colors.orange.shade300,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSynced ? Icons.cloud_done : Icons.cloud_upload,
                        size: 14,
                        color: isSynced ? Colors.green.shade700 : Colors.orange.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isSynced ? "Synchronisé" : "Hors-ligne",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSynced ? Colors.green.shade700 : Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Type d'élevage & Superficie
            Row(
              children: [
                Chip(
                  label: Text(
                    "Élevage ${ferme.type}",
                    style: const TextStyle(fontSize: 12, color: Color(0xFF4A6B4E)),
                  ),
                  backgroundColor: const Color(0xFF4A6B4E).withValues(alpha: 0.1),
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 12),
                if (ferme.totalArea != null) ...[
                  const Icon(Icons.square_foot, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    "${ferme.totalArea} ha",
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ],
            ),

            if (ferme.description != null && ferme.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                ferme.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
