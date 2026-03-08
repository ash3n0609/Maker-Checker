// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final makerConfig = chatProvider.makerConfig;

    return AlertDialog(
      title: const Text('Settings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Maker AI Model:'),
          const SizedBox(height: 8),
          RadioListTile<String>(
            title: Text(ChatProvider.kimiModel.name),
            subtitle: const Text('Will act as Maker, Llama as Checker'),
            value: ChatProvider.kimiModel.name,
            groupValue: makerConfig.name,
            onChanged: (value) {
              if (value != null) {
                chatProvider.setMakerModel(ChatProvider.kimiModel);
                Navigator.pop(context);
              }
            },
          ),
          RadioListTile<String>(
            title: Text(ChatProvider.llamaModel.name),
            subtitle: const Text('Will act as Maker, Kimi as Checker'),
            value: ChatProvider.llamaModel.name,
            groupValue: makerConfig.name,
            onChanged: (value) {
              if (value != null) {
                chatProvider.setMakerModel(ChatProvider.llamaModel);
                Navigator.pop(context);
              }
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Clear Chat'),
            leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onTap: () {
              chatProvider.clearChat();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
