import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/helper/image_helper.dart';
import 'package:eggsplore/model/message.dart';
import 'package:eggsplore/pages/chat_account_page.dart';
import 'package:flutter/material.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Waktu singkat gaya aplikasi chat: jam (hari ini), "Kemarin", atau tanggal.
String chatTimeLabel(DateTime? t) {
  if (t == null) return '';
  final l = t.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(l.year, l.month, l.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) {
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }
  if (diff == 1) return 'Kemarin';
  return '${l.day} ${_months[l.month - 1]}';
}

/// Satu baris percakapan di daftar chat.
class ChatItem extends StatelessWidget {
  final ChatContact contact;

  const ChatItem({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    final String imageUrl = ImageHelper.getImageUrl(contact.image);
    final hasImage = imageUrl.isNotEmpty;
    final preview = contact.lastMessage == null
        ? 'Mulai percakapan'
        : '${contact.lastMessageMine ? 'Kamu: ' : ''}${contact.lastMessage}';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ChatDetailPage(userId: contact.id, username: contact.name),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            ClipOval(
              child: Container(
                width: 50,
                height: 50,
                color: AppColors.primary.withValues(alpha: 0.2),
                alignment: Alignment.center,
                child: hasImage
                    ? Image.network(
                        imageUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _Initial(contact.name),
                      )
                    : _Initial(contact.name),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          contact.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        chatTimeLabel(contact.lastMessageAt),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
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

class _Initial extends StatelessWidget {
  final String name;
  const _Initial(this.name);

  @override
  Widget build(BuildContext context) => Text(
    name.isNotEmpty ? name[0].toUpperCase() : '?',
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
    ),
  );
}
