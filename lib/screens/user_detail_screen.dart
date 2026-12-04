import 'package:flutter/material.dart';

import '../models/user.dart';

/// Halaman detail user yang menampilkan informasi lengkap kontak,
/// alamat beserta koordinat geo, dan informasi perusahaan.
class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final address = user.address;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pengguna'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        user.initial,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${user.username}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _DetailSectionCard(
              title: 'Informasi Kontak',
              icon: Icons.contact_mail_outlined,
              rows: [
                _DetailRow(label: 'Email', value: user.email),
                _DetailRow(label: 'Telepon', value: user.phone),
                _DetailRow(label: 'Website', value: user.website),
              ],
            ),
            if (address != null) ...[
              const SizedBox(height: 12),
              _DetailSectionCard(
                title: 'Alamat & Koordinat Geo',
                icon: Icons.location_on_outlined,
                rows: [
                  _DetailRow(label: 'Jalan', value: address.street),
                  _DetailRow(label: 'Suite', value: address.suite),
                  _DetailRow(label: 'Kota', value: address.city),
                  _DetailRow(label: 'Kode Pos', value: address.zipcode),
                  _DetailRow(
                    label: 'Koordinat Geo',
                    value: 'Lat: ${address.geo.lat}, Lng: ${address.geo.lng}',
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            _DetailSectionCard(
              title: 'Perusahaan',
              icon: Icons.business_outlined,
              rows: [
                _DetailRow(label: 'Nama', value: user.company.name),
                _DetailRow(
                  label: 'Catch Phrase',
                  value: user.company.catchPhrase,
                ),
                _DetailRow(label: 'Bidang (BS)', value: user.company.bs),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_DetailRow> rows;

  const _DetailSectionCard({
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.deepPurple, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...rows,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
