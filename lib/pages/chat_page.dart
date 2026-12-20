import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../chat/mesin_chat.dart';
import '../state/app_state.dart';
import '../widgets/input_dekor.dart';

// Halaman chat dengan asisten gizi. Hanya bergantung pada antarmuka MesinChat,
// jadi mesin berbasis aturan bisa diganti mesin AI (REST API) tanpa mengubah tampilan.
class ChatPage extends StatefulWidget {
  final MesinChat? mesin;
  const ChatPage({super.key, this.mesin});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final MesinChat _mesin = widget.mesin ?? MesinAturan();
  final List<PesanChat> _pesan = [];
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _mengetik = false;

  KonteksChat get _konteks {
    final s = AppState.instance;
    return KonteksChat(profil: s.aktif!, terbaru: s.terbaru);
  }

  @override
  void initState() {
    super.initState();
    _pesan.add(_mesin.sambutan(_konteks));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _gulung() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _kirim(String teks) async {
    final t = teks.trim();
    if (t.isEmpty || _mengetik) return;
    setState(() {
      _pesan.add(PesanChat(t, dariUser: true));
      _mengetik = true;
    });
    _ctrl.clear();
    _gulung();
    final jawaban = await _mesin.jawab(t, _konteks);
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      _pesan.add(jawaban);
      _mengetik = false;
    });
    _gulung();
  }

  Widget _gelembung(PesanChat p) {
    final cs = Theme.of(context).colorScheme;
    final lebarMaks = MediaQuery.of(context).size.width * 0.82;
    final user = p.dariUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: lebarMaks),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: user ? cs.primary : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(user ? 18 : 4),
              bottomRight: Radius.circular(user ? 4 : 18),
            ),
            border: Border.all(
              color: user ? cs.primary : const Color(0xFFE3E8E7),
            ),
          ),
          child: SelectableText(
            p.teks,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              height: 1.5,
              color: user ? Colors.white : const Color(0xFF1F2A2E),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mengetikGelembung() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE3E8E7)),
        ),
        child: Text(
          'Mengetik...',
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.black45),
        ),
      ),
    );
  }

  Widget _barisSaran() {
    if (_mengetik || _pesan.isEmpty) return const SizedBox.shrink();
    final terakhir = _pesan.last;
    if (terakhir.dariUser || terakhir.saran.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        children: terakhir.saran.map((s) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              label: Text(s, style: GoogleFonts.plusJakartaSans(fontSize: 12)),
              onPressed: () => _kirim(s),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama = AppState.instance.aktif?.nama ?? '';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Asisten Gizi',
              style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              'Untuk $nama',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6F3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Informasi gizi umum dari data TKPI dan pedoman Kemenkes. Bukan pengganti tenaga kesehatan.',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, height: 1.4, color: Colors.black54),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                itemCount: _pesan.length + (_mengetik ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == _pesan.length) return _mengetikGelembung();
                  return _gelembung(_pesan[i]);
                },
              ),
            ),
            _barisSaran(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _kirim,
                      decoration: dekorInput('Tulis pertanyaan'),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    onPressed: () => _kirim(_ctrl.text),
                    icon: const Icon(Icons.send_rounded),
                    tooltip: 'Kirim',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
