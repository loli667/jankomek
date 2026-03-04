import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/chat_message.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_toast.dart';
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null) {
        context.read<ChatProvider>().loadHistory(token);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final auth = context.watch<AuthProvider>();
    final latestAssistant =
        chatProvider.messages.reversed.cast<ChatMessageModel?>().firstWhere(
              (message) => message?.role == 'assistant',
              orElse: () => null,
            );

    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      appBar: AppBar(
        title: const Text('Қолдау сұхбаты'),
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
            child: const Row(
              children: [
                Icon(
                  Icons.warning_amber_outlined,
                  color: AppColors.warningText,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Егер өзіңізге зиян келтіру қаупі болса, бірден дағдарыс режиміне ауысыңыз.',
                    style: TextStyle(
                      color: AppColors.warningText,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (latestAssistant?.detectedCrisis ?? false) ...[
            const SizedBox(height: 12),
            SectionCard(
              background: AppColors.warningBg,
              borderColor: Colors.transparent,
              showShadow: false,
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined,
                      color: AppColors.warningText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Жоғары қолдау режимі',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.warningText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Соңғы хабарламада жоғары қауіп белгісі байқалды. Қазір дағдарыс режимін ашыңыз немесе сенімді адамға хабарласыңыз.',
                          style: TextStyle(color: AppColors.warningText),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/crisis'),
                          child: const Text('Дағдарыс режимін ашу'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: Builder(
              builder: (_) {
                if (chatProvider.loadingHistory &&
                    chatProvider.messages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (chatProvider.messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline,
                          size: 44,
                          color: AppColors.mutedText,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Осы жерден бастаңыз.',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ішіңіздегіні айта аласыз, сабырлануға көмек сұрай аласыз немесе шағын жоспар құра аласыз.',
                          style: TextStyle(color: AppColors.mutedText),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.only(bottom: 12),
                  itemCount: chatProvider.messages.length,
                  itemBuilder: (_, index) {
                    final reversedIndex =
                        chatProvider.messages.length - 1 - index;
                    final message = chatProvider.messages[reversedIndex];
                    final isUser = message.role == 'user';
                    return Column(
                      crossAxisAlignment: isUser
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        MessageBubble(
                          isUser: isUser,
                          text: message.content,
                        ),
                        if (!isUser && message.supportActions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 8, bottom: 8),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: message.supportActions
                                  .map(
                                    (action) => ActionChip(
                                      label: Text(action.label),
                                      onPressed: () =>
                                          _handleSupportAction(action),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                      ],
                    );
                  },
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
                      hintText: 'Дәл қазір ең қиыны не болып тұр?',
                      border: InputBorder.none,
                    ),
                    minLines: 1,
                    maxLines: 4,
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: chatProvider.sending
                      ? null
                      : () async {
                          final text = _controller.text.trim();
                          final token = auth.token;
                          if (text.isNotEmpty && token != null) {
                            _controller.clear();
                            try {
                              await context
                                  .read<ChatProvider>()
                                  .send(token, text);
                            } catch (e) {
                              if (!mounted) return;
                              AppToast.showError(context, e.toString());
                            }
                          }
                        },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: chatProvider.sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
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

  void _handleSupportAction(ChatSupportActionModel action) {
    switch (action.payload) {
      case '/crisis':
        Navigator.pushNamed(context, '/crisis');
        return;
      case 'breathing':
        _controller.text =
            'Маған бір минут бойы тынысты баяулатып, сабырлануға көмектес.';
        return;
      case 'reach_out':
        _controller.text = 'Сенімді адамға қысқа хабарлама жазуға көмектес.';
        return;
      case 'plan_next_step':
        _controller.text = 'Өте шағын келесі қадам жоспарын құруға көмектес.';
        return;
      default:
        _controller.text = 'Осыны тағы да жалғастырып сөйлесе аламыз ба?';
    }
  }
}
