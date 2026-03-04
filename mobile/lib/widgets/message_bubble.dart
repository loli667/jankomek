import 'package:flutter/material.dart';

import '../core/theme.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.isUser,
    required this.text,
  });

  final bool isUser;
  final String text;

  @override
  Widget build(BuildContext context) {
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final color = isUser ? AppColors.primary : AppColors.card;
    final textColor = isUser ? Colors.white : AppColors.primary;

    return Align(
      alignment: alignment,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(24),
            topRight: const Radius.circular(24),
            bottomLeft: Radius.circular(isUser ? 24 : 10),
            bottomRight: Radius.circular(isUser ? 10 : 24),
          ),
          border: isUser ? null : Border.all(color: AppColors.border),
          boxShadow: isUser ? null : const [AppShapes.cardShadow],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            height: 1.5,
            fontWeight: isUser ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
