import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../l10n/app_localizations.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({Key? key}) : super(key: key);

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<List<dynamic>> futureAdmins;

  @override
  void initState() {
    super.initState();
    futureAdmins = AdminService.getAdmins();
  }

  void refreshData() {
    setState(() {
      futureAdmins = AdminService.getAdmins();
    });
  }

  Future<void> deleteAdmin(int id) async {
    final success = await AdminService.deleteAdmin(id);
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin berhasil dihapus')));
      }
      refreshData();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin tidak ditemukan')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Admin'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: futureAdmins,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final admins = snapshot.data ?? [];
          if (admins.isEmpty) {
            return Center(child: Text(language.noData));
          }
          return ListView.builder(
            itemCount: admins.length,
            itemBuilder: (context, index) {
              final admin = admins[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.shade100,
                    child: Text(admin['name'][0]),
                  ),
                  title: Text(admin['name']),
                  subtitle: Text('${admin['email']} • ${admin['department']}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Konfirmasi Hapus'),
                          content: const Text('Apakah Anda yakin ingin menghapus admin ini?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await deleteAdmin(admin['id'] as int);
                      }
                    },
                  ),
                  onTap: () {
                    // Show detail dialog
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(admin['name']),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ID: ${admin['id']}'),
                            Text('Email: ${admin['email']}'),
                            Text('Department: ${admin['department']}'),
                          ],
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
