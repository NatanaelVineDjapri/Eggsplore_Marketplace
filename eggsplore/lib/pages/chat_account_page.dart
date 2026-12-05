import 'dart:async';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/model/message.dart';
import 'package:eggsplore/model/product.dart';
import 'package:eggsplore/service/message_service.dart';
import 'package:eggsplore/service/user_service.dart';
import 'package:eggsplore/widget/chat/chat_bubble.dart';
import 'package:eggsplore/widget/chat/chat_input.dart';
import 'package:eggsplore/widget/formatter.dart';
import 'package:flutter/material.dart';

const _months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Ruang chat dengan satu pengguna / penjual. Pesan terbaru di bawah,
/// pemisah tanggal, balasan cepat, dan kartu produk bila dibuka dari produk.
class ChatDetailPage extends StatefulWidget {
  final int userId;
  final String username;
  final Product? product;

  const ChatDetailPage({
    super.key,
    required this.userId,
    required this.username,
    this.product,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final _controller = TextEditingController();
  int? _myId;
  List<Message>? _messages; // terbaru di indeks 0
  Object? _error;
  bool _sending = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => _refresh());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final user = await UserService.getCurrentUser();
      _myId = user.id;
      final msgs = await MessageService.getMessages(widget.userId);
      if (!mounted) return;
      setState(() {
        _messages = msgs.reversed.toList();
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _refresh() async {
    if (_sending || _messages == null) return;
    try {
      final msgs = (await MessageService.getMessages(widget.userId)).reversed
          .toList();
      if (!mounted) return;
      if (msgs.length != _messages!.length ||
          (msgs.isNotEmpty && msgs.first.id != _messages!.first.id)) {
        setState(() => _messages = msgs);
      }
    } catch (_) {}
  }

  Future<void> _send(String text) async {
    final t = text.trim();
    if (t.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final sent = await MessageService.sendMessage(widget.userId, t);
      if (!mounted) return;
      if (sent != null) {
        setState(() {
          _messages = [sent, ...?_messages];
          _controller.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.failget} $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _dayLabel(DateTime t) {
    final l = t.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(DateTime(l.year, l.month, l.day)).inDays;
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return '${l.day} ${_months[l.month - 1]} ${l.year}';
  }

  bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal(), y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.username;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.ink,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  if (widget.product != null)
                    Text(
                      'Penjual',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.ink.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (widget.product != null) _ProductCard(
            product: widget.product!,
            onSend: () => _send(
              'Halo, saya tertarik dengan "${widget.product!.name}" '
              '(${formatRupiah(widget.product!.price)}). Apakah masih tersedia?',
            ),
          ),
          Expanded(child: _buildMessages()),
          ChatInput(
            controller: _controller,
            sending: _sending,
            onSend: () => _send(_controller.text),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    if (_error != null) {
      return Center(child: Text('${AppStrings.failget} $_error'));
    }
    final messages = _messages;
    if (messages == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.waving_hand_rounded,
                size: 38,
                color: AppColors.primary,
              ),
              const SizedBox(height: 10),
              const Text(
                'Mulai percakapan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tanyakan stok, harga, atau pengiriman ke penjual.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final q in const [
                    'Barang ini masih ready?',
                    'Boleh nego harga?',
                    'Bisa kirim hari ini?',
                  ])
                    ActionChip(
                      label: Text(q, style: const TextStyle(fontSize: 12.5)),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.primary),
                      onPressed: () => _send(q),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final isMe = msg.senderId == _myId;
        // Pesan lebih lama berada di indeks berikutnya.
        final older = index + 1 < messages.length ? messages[index + 1] : null;
        final showDay = older == null || !_sameDay(older.createdAt, msg.createdAt);

        return Column(
          children: [
            if (showDay)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _dayLabel(msg.createdAt),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
            ChatBubble(
              message: msg.message,
              isMe: isMe,
              time: msg.createdAt,
            ),
          ],
        );
      },
    );
  }
}

/// Kartu produk yang sedang dibahas, dengan tombol kirim ke penjual.
class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onSend;
  const _ProductCard({required this.product, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              product.image,
              width: 46,
              height: 46,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 46,
                height: 46,
                color: AppColors.canvas,
                child: const Icon(Icons.image_outlined, color: AppColors.muted),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatRupiah(product.price),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.price,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onSend,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              side: const BorderSide(color: AppColors.primary, width: 1.4),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 34),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Text('Kirim ke Penjual'),
          ),
        ],
      ),
    );
  }
}
