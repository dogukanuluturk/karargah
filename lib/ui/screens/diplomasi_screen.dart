import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/info_dialog.dart';

class DiplomasiScreen extends ConsumerStatefulWidget {
  const DiplomasiScreen({super.key});

  @override
  ConsumerState<DiplomasiScreen> createState() => _DiplomasiScreenState();
}

class _DiplomasiScreenState extends ConsumerState<DiplomasiScreen> {
  String _filter = 'Tümü';
  String? _selected = 'Kızıl Sancak Devleti';

  final List<Map<String, dynamic>> _countries = const [
    {
      'name': 'Kızıl Sancak Devleti',
      'power': '8.420.600',
      'territory': '12',
      'relation': -85,
      'status': 'Savaşta',
    },
    {
      'name': 'Mavigöl Krallığı',
      'power': '5.110.300',
      'territory': '9',
      'relation': 38,
      'status': 'Nötr',
    },
    {
      'name': 'Demirboğaz Hanlığı',
      'power': '6.970.100',
      'territory': '11',
      'relation': -44,
      'status': 'Savaşta',
    },
    {
      'name': 'Griova Beyliği',
      'power': '3.840.700',
      'territory': '6',
      'relation': 15,
      'status': 'Müttefik',
    },
  ];

  Map<String, dynamic>? get _country {
    if (_selected == null) return null;
    return _countries.firstWhere((c) => c['name'] == _selected);
  }

  bool _matchesFilter(Map<String, dynamic> c) {
    if (_filter == 'Tümü') return true;
    if (_filter == 'Müttefik') return c['status'] == 'Müttefik';
    if (_filter == 'Savaşta') return c['status'] == 'Savaşta';
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final leftWidth = (constraints.maxWidth * 0.42).clamp(260.0, 420.0);
            final rightWidth = constraints.maxWidth - leftWidth - 24;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: leftWidth,
                        child: _buildCountryList(),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: rightWidth,
                        child: _buildDetailPanel(),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppTheme.canvas,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(Icons.handshake_rounded, size: 20, color: AppTheme.gold),
          const SizedBox(width: 8),
          const Text('DIPLOMASİ MASASI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textTitle)),
          const Spacer(),
          const Text('TR-07 • KUZEY DİYARI', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _buildCountryList() {
    return Container(
      color: AppTheme.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('KOMŞU DEVLETLER', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
                const SizedBox(height: 8),
                _Chip('Tümü', _filter == 'Tümü', onTap: () => setState(() => _filter = 'Tümü')),
                const SizedBox(width: 6),
                _Chip('Müttefik', _filter == 'Müttefik', onTap: () => setState(() => _filter = 'Müttefik')),
                const SizedBox(width: 6),
                _Chip('Savaşta', _filter == 'Savaşta', onTap: () => setState(() => _filter = 'Savaşta')),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          Expanded(
            child: ListView.builder(
              itemCount: _countries.where(_matchesFilter).length,
              itemBuilder: (context, index) {
                final visible = _countries.where(_matchesFilter).toList();
                final c = visible[index];
                final active = _selected == c['name'];
                return _CountryRow(
                  country: c,
                  active: active,
                  onTap: () => setState(() => _selected = c['name'] as String),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailPanel() {
    return Container(
      color: AppTheme.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailHeader(),
          const Divider(height: 1, color: AppTheme.border),
          // Aksiyonlar: sabırlı yükseklik, taşarsa kendi içinde kaydırır.
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AKSIYONLAR', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
                  const SizedBox(height: 10),
                  _buildActionGrid(),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          // Kayıtlar: kalan yüksekliği alır, son satır kesilmez.
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SON DİPLOMATİK KAYITLAR', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
                  const SizedBox(height: 8),
                  _buildRecords(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailHeader() {
    final c = _country;
    return Container(
      color: AppTheme.cardInner,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c != null ? c['name'] as String : 'Bir devlet seçin', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textTitle)),
                    const SizedBox(height: 4),
                    Text(
                      c != null ? '${c['status']} • Güç: ${c['power']} • Toprak: ${c['territory']} bölge • İlişki: ${c['relation']}' : '',
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _relationColor(c != null ? c['relation'] as int : 0).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: _relationColor(c != null ? c['relation'] as int : 0), width: 1),
                ),
                child: Text(
                  c != null ? '${c['relation']} puan' : '-',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _relationColor(c != null ? c['relation'] as int : 0)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _relationColor(int r) {
    if (r >= 50) return AppTheme.positive;
    if (r <= -30) return AppTheme.danger;
    return AppTheme.gold;
  }

  Widget _buildActionGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.6,
      children: [
        _ActionCard('Barış Teklifi', 'Müttefiklik teklifi gönder', AppTheme.positive, onTap: _selected == null ? null : () => _act('Barış Teklifi')),
        _ActionCard('Ticaret Anlaşması', 'Karşılıklı kaynak değişimi', AppTheme.gold, onTap: _selected == null ? null : () => _act('Ticaret Anlaşması')),
        _ActionCard('Casus / Elçi', 'Güç ve bölge bilgisi topla', AppTheme.textMuted, onTap: _selected == null ? null : () => _act('Casus / Elçi')),
        _ActionCard('İttifaka Bildir', 'Ortak tehdit uyarısı gönder', AppTheme.textMuted, onTap: _selected == null ? null : () => _act('İttifaka Bildir')),
      ],
    );
  }

  Widget _buildRecords() {
    return Column(
      children: const [
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text('Barış Teklifi • Kızıl Sancak Devleti', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          subtitle: Text('Kabul edildi • İlişki +10', style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
          trailing: Text('Gün 12', style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
        ),
        Divider(height: 1, color: AppTheme.border),
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text('Ticaret Anlaşması • Mavigöl Krallığı', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          subtitle: Text('Müzakerede', style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
          trailing: Text('Gün 10', style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
        ),
        Divider(height: 1, color: AppTheme.border),
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text('Savaş İlanı • Demirboğaz Hanlığı', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          subtitle: Text('Reddedildi • İlişki -25', style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
          trailing: Text('Gün 8', style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
        ),
      ],
    );
  }

  void _act(String action) {
    final c = _country;
    if (c == null) return;
    InfoDialog.show(
      context,
      title: action,
      status: '${c['name']} • Kanal: İttifak',
      description: '$action gönderildi: ${c['name']}. Yanıt bekleniyor.',
      actionLabel: 'Tamam',
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Chip(this.label, this.active, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppTheme.gold : AppTheme.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _CountryRow extends StatelessWidget {
  final Map<String, dynamic> country;
  final bool active;
  final VoidCallback onTap;

  const _CountryRow({required this.country, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: active ? AppTheme.cardInner.withValues(alpha: 0.5) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.border.withValues(alpha: 0.5),
              child: Text(country['name'].toString()[0], style: const TextStyle(fontSize: 11, color: AppTheme.textTitle)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(country['name'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? AppTheme.gold : AppTheme.textTitle)),
                  const SizedBox(height: 2),
                  Text('${country['status']} • Güç ${country['power']} • ${country['territory']} bölge', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _relColor(country['relation'] as int).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: _relColor(country['relation'] as int), width: 1),
              ),
              child: Text('${country['relation']}', style: TextStyle(fontSize: 9, color: _relColor(country['relation'] as int), fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Color _relColor(int r) {
    if (r >= 50) return AppTheme.positive;
    if (r <= -30) return AppTheme.danger;
    return AppTheme.gold;
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String description;
  final Color color;
  final VoidCallback? onTap;

  const _ActionCard(this.title, this.description, this.color, {this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardInner,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: onTap == null ? AppTheme.textMuted : AppTheme.textTitle)),
            const SizedBox(height: 4),
            Text(description, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            const Spacer(),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: color, width: 1),
                  ),
                  child: Text(onTap == null ? 'SEÇİNİZ' : 'ÇALIŞTIR', style: TextStyle(fontSize: 8, color: color)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
