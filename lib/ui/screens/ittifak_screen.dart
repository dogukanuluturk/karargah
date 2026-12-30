import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/player_save_state.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/game_providers.dart';
import '../widgets/info_dialog.dart';

class IttifakScreen extends ConsumerWidget {
  const IttifakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildLeftTopCards(context, ref),
          _buildLeftBottomCard(context, ref),
          _buildRightPanel(context, ref),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 70,
      floating: true,
      pinned: true,
      backgroundColor: AppTheme.canvas,
      foregroundColor: AppTheme.textTitle,
      elevation: 0,
      title: const Text(
        'İTTİFAK • "Aynı sancak altında, daha güçlü."',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            children: [
              const Icon(Icons.label_rounded, size: 18),
              const SizedBox(width: 4),
              const Text('TR-07 / KUZEY DİYARI', style: TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeftTopCards(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Üst kart: KUZEY MUHAFIZLARI
              _IttifakHeaderCard(
                title: 'KUZEY MUHAFIZLARI',
              subtitle: 'İttifak Sancağı, [KUZ] • Ittifak Sv. 12 • 32 / 40 üye',
              power: '8.420.600',
              ranking: 'Güç • Sıralama #18',
              actions: [
                ElevatedButton.icon(
                  onPressed: () => InfoDialog.show(
                    context,
                    title: 'Yardım İste',
                    status: 'İttifak • KUZ',
                    description: 'Muhafız birliğinden yardım isteyebilirsiniz. Yardım talebi gönderilecek.',
                    actionLabel: 'Talep Gönder',
                  ),
                  icon: const Icon(Icons.handshake, size: 14),
                  label: const Text('Yardım İste'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.cardInner,
                    foregroundColor: AppTheme.gold,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    minimumSize: const Size(0, 0),
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton.icon(
                  onPressed: () => InfoDialog.show(
                    context,
                    title: 'Katkı Yap',
                    status: 'İttifak • KUZ',
                    description: 'Katkı yaparak üye sayısını ve ittifakı güçlendirebilirsiniz.',
                    actionLabel: 'Katkı Yap',
                  ),
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('Katkı Yap'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.gold,
                    foregroundColor: AppTheme.canvas,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    minimumSize: const Size(0, 0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // İlerleme çubuğu
            _ProgressBar(
              current: 75000,
              total: 100000,
              label: '75.000 / 100.000 katkı',
              subtitle: 'Ödül: +%5 üretim bonusu • 2 gün 14 saat kaldı',
            ),
          ],
        ),
      ),
    ),
  );
  }

  Widget _buildLeftBottomCard(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: const _MemberTable(),
        ),
      ),
    );
  }

  Widget _buildRightPanel(BuildContext context, WidgetRef ref) {
    return SliverFillRemaining(
      child: Container(
        color: AppTheme.canvas,
        child: const _ChatPanel(),
      ),
    );
  }
}

class _IttifakHeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String power;
  final String ranking;
  final List<Widget> actions;

  const _IttifakHeaderCard({
    required this.title,
    required this.subtitle,
    required this.power,
    required this.ranking,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const Spacer(),
              Text(power, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.gold)),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Row(children: actions),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;
  final String label;
  final String subtitle;

  const _ProgressBar({
    required this.current,
    required this.total,
    required this.label,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final progress = current / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: progress, backgroundColor: AppTheme.border, color: AppTheme.gold),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
      ],
    );
  }
}

class _MemberTable extends StatelessWidget {
  const _MemberTable();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('İTTİFAK ÜYELERİ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
        const SizedBox(height: 8),
        // Sayfalanabilir tablo (basit gösterim)
        _TableRow('OYUNCU', 'RÜTBE', 'SEVİYE', 'GÜÇ', 'DURUM'),
        const _TableRow('can_y', 'Lider', '15', '1.240.000', 'Çevrimiçi • 2 dk önce'),
        const _TableRow('Ayşe_93', 'Subay', '12', '980.500', 'Çevrimiçi'),
        const _TableRow('Mehmet_Tr', 'Üye', '8', '450.200', '15 dk önce'),
        const _TableRow('Kerem_Al', 'Üye', '5', '210.800', 'Çevrimiçi'),
        const SizedBox(height: 8),
        // Sayfa navigasyonu
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.chevron_left, size: 18),
            SizedBox(width: 6),
            Text('1-6 / 32 üye'),
            SizedBox(width: 6),
            Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ],
    );
  }
}

class _TableRow extends StatelessWidget {
  final String col1;
  final String col2;
  final String col3;
  final String col4;
  final String col5;

  const _TableRow(this.col1, this.col2, this.col3, this.col4, this.col5);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => InfoDialog.show(
        context,
        title: '$col1 • $col2',
        status: 'Rütbe: $col2',
        description: 'Üye bilgileri: Seviye $col3, Güç $col4, Durum: $col5.',
        details: {'Seviye': col3, 'Güç': col4, 'Durum': col5},
        actionLabel: 'Kapat',
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
        children: [
          Expanded(child: Text(col1, style: const TextStyle(fontSize: 10))),
          Expanded(child: Text(col2, style: const TextStyle(fontSize: 10))),
          Expanded(child: Text(col3, style: const TextStyle(fontSize: 10))),
          Expanded(child: Text(col4, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600))),
          const Expanded(child: Text('Çevrimiçi', style: TextStyle(fontSize: 10, color: AppTheme.positive))),
        ],
      ),
      ),
    );
  }
}

class _ChatPanel extends ConsumerStatefulWidget {
  const _ChatPanel();

  @override
  ConsumerState<_ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends ConsumerState<_ChatPanel> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(BuildContext context, WidgetRef ref) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final saveAsync = ref.read(gameStateProvider);
    final save = saveAsync.value;
    if (save == null) return;

    final tick = save.elapsedGameSec ~/ 60;
    final message = ChatMessage(
      sender: save.stateName,
      text: text,
      dayTick: tick,
    );

    save.allianceChat.insert(0, message);
    ref.read(gameRepositoryProvider).saveSave(save);

    setState(() {
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final saveAsync = ref.watch(gameStateProvider);
    final save = saveAsync.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('İTTİFAK SOHBETİ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.gold)),
        const SizedBox(height: 8),
        Row(
          children: [
            _ChatTab('İttifak', true),
            const SizedBox(width: 4),
            _ChatTab('Dünya', false),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.cardInner,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border, width: 1),
          ),
          child: const Row(
            children: [
              Icon(Icons.announcement, size: 16, color: AppTheme.textMuted),
              SizedBox(width: 6),
              Expanded(child: Text('Kuzey geçidi için savunma desteği bekleniyor.', style: TextStyle(fontSize: 10, color: AppTheme.textMuted))),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: save == null || save.allianceChat.isEmpty
              ? const Center(child: Text('Henüz mesaj yok.', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)))
              : ListView.builder(
                  reverse: true,
                  itemCount: save.allianceChat.length,
                  itemBuilder: (context, index) {
                    final msg = save.allianceChat[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 110,
                            child: Text(msg.sender, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(msg.text, style: const TextStyle(fontSize: 11, color: AppTheme.textTitle)),
                                const SizedBox(height: 2),
                                Text('Gün ${msg.dayTick}', style: const TextStyle(fontSize: 9, color: AppTheme.textMuted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Container(
          color: AppTheme.card,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textTitle),
                  decoration: InputDecoration(
                    hintText: 'Mesaj yaz...',
                    hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppTheme.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppTheme.gold),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    isDense: true,
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(context, ref),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _send(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.canvas,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 0),
                ),
                child: const Text('Gönder', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatTab extends StatelessWidget {
  final String label;
  final bool isActive;

  const _ChatTab(this.label, this.isActive);

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppTheme.gold : AppTheme.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 9)),
    );
  }
}