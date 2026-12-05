import 'package:eggsplore/constants/colors.dart';
import 'package:flutter/material.dart';

/// Gelembung pesan: milikku amber di kanan, lawan bicara putih di kiri.
class ChatBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final DateTime time;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final hh = time.toLocal().hour.toString().padLeft(2, '0');
    final mm = time.toLocal().minute.toString().padLeft(2, '0');
    final maxWidth = MediaQuery.of(context).size.width * 0.76;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          border: isMe ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.3,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '$hh:$mm',
              style: TextStyle(
                fontSize: 10.5,
                color: AppColors.ink.withValues(alpha: isMe ? 0.6 : 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
