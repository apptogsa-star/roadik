import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';

class LeadChatComposer extends StatefulWidget {
  const LeadChatComposer({
    super.key,
    required this.title,
    required this.isDemo,
    required this.onSubmit,
  });

  final String title;
  final bool isDemo;
  final Future<ChatComposerResult> Function(String message) onSubmit;

  @override
  State<LeadChatComposer> createState() => _LeadChatComposerState();
}

class _LeadChatComposerState extends State<LeadChatComposer> {
  final TextEditingController _messageController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(
        () => _error = AppStringsCatalog07.writeFirstMessagePrompt.tr(context),
      );
      return;
    }
    if (message.length > 2000) {
      setState(
        () => _error = AppStringsCatalog07.maxMessageLengthNotice.tr(context),
      );
      return;
    }
    if (widget.isDemo) {
      Navigator.of(context).pop(ChatComposerResult.demo(message));
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final result = await widget.onSubmit(message);
      if (mounted) Navigator.of(context).pop(result);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = LeadContactCoordinator.instance.errorMessage(context, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${AppStringsCatalog07.startChatWithTarget.tr(context)} ${widget.title}',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(AppStringsCatalog07.sendShortMessageNotice.tr(context)),
          const SizedBox(height: 14),
          TextField(
            controller: _messageController,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            maxLength: 2000,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              hintText: AppStringsCatalog07.chatFirstMessageHint.tr(context),
              errorText: _error,
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(AppStringsCatalog07.sendAndOpenChatAction.tr(context)),
            ),
          ),
        ],
      ),
    );
  }
}
