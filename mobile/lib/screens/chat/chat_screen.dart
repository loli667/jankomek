import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/section_card.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.bottomNav});

  final Widget? bottomNav;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final auth = context.watch<AuthProvider>();

    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      appBar: AppBar(
        title: const Text('AI Психолог'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Онлайн',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.success),
            ),
          ),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warningBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: const [
                Icon(Icons.warning_amber_outlined,
                    color: AppColors.warningText, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Қауіпті мазмұн байқалса, маманға жүгіну ұсынылады.',
                    style: TextStyle(
                      color: AppColors.warningText,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: chatProvider.messages.length,
              itemBuilder: (_, index) {
                final reversedIndex = chatProvider.messages.length - 1 - index;
                final message = chatProvider.messages[reversedIndex];
                final isUser = message.role == 'user';
                return MessageBubble(
                  isUser: isUser,
                  text: message.content,
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Хабарламаңызды жазыңыз...',
                      border: InputBorder.none,
                    ),
                    minLines: 1,
                    maxLines: 3,
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: chatProvider.sending
                      ? null
                      : () {
                          final text = _controller.text.trim();
                          final token = auth.token;
                          if (text.isNotEmpty && token != null) {
                            _controller.clear();
                            context.read<ChatProvider>().send(token, text);
                          }
                        },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: chatProvider.sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
