import 'package:eggsplore/constants/colors.dart';
import 'package:flutter/material.dart';

/// Tombol ikuti toko (status hanya disimpan di layar ini; backend belum ada).
class FollowButton extends StatefulWidget {
  final bool isInitiallyFollowing;
  final VoidCallback? onFollow;
  final VoidCallback? onUnfollow;
  final bool expanded;

  /// Untuk latar amber: tombol Ikuti berwarna gelap, "Mengikuti" putih.
  final bool onAmber;

  const FollowButton({
    super.key,
    this.isInitiallyFollowing = false,
    this.onFollow,
    this.onUnfollow,
    this.expanded = false,
    this.onAmber = false,
  });

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  late bool isFollowing;

  @override
  void initState() {
    super.initState();
    isFollowing = widget.isInitiallyFollowing;
  }

  void toggleFollow() {
    setState(() => isFollowing = !isFollowing);
    (isFollowing ? widget.onFollow : widget.onUnfollow)?.call();
  }

  @override
  Widget build(BuildContext context) {
    final label = isFollowing ? 'Mengikuti' : 'Ikuti';
    final icon = isFollowing ? Icons.check_rounded : Icons.add_rounded;
    return SizedBox(
      height: 36,
      width: widget.expanded ? double.infinity : null,
      child: isFollowing
          ? OutlinedButton.icon(
              onPressed: toggleFollow,
              icon: Icon(icon, size: 17),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                backgroundColor: widget.onAmber ? Colors.white : null,
                side: widget.onAmber
                    ? BorderSide.none
                    : const BorderSide(color: AppColors.border),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            )
          : FilledButton.icon(
              onPressed: toggleFollow,
              icon: Icon(icon, size: 17),
              label: Text(label),
              style: FilledButton.styleFrom(
                backgroundColor: widget.onAmber
                    ? AppColors.ink
                    : AppColors.primary,
                foregroundColor: widget.onAmber
                    ? Colors.white
                    : AppColors.ink,
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
    );
  }
}
