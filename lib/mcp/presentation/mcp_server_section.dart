import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import 'mcp_server_controller.dart';

/// Hands a text to the system share sheet (mail, messenger, notes, …).
final mcpTextSharerProvider = Provider<Future<void> Function(String text)>(
  (ref) =>
      (text) => SharePlus.instance.share(ShareParams(text: text)),
);

/// Settings tiles of the local MCP server (Android only, see
/// `docs/architecture.md`).
class McpServerSection extends ConsumerWidget {
  const McpServerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(mcpServerControllerProvider);
    final controller = ref.read(mcpServerControllerProvider.notifier);
    final running = state.status == McpServerStatus.running;
    final starting = state.status == McpServerStatus.starting;

    Future<void> copy(String text) async {
      final messenger = ScaffoldMessenger.of(context);
      await Clipboard.setData(ClipboardData(text: text));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.mcpCopied)));
    }

    Future<void> confirmNewToken() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.mcpNewTokenConfirmTitle),
          content: Text(l.mcpNewTokenConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              key: const Key('mcp_new_token_confirm_btn'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.mcpNewTokenConfirmAction),
            ),
          ],
        ),
      );
      if (confirmed == true) await controller.regenerateToken();
    }

    final error = switch (state.error) {
      McpServerError.noNetwork => l.mcpErrorNoNetwork,
      McpServerError.startFailed => l.mcpErrorStart(state.errorDetails ?? ''),
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('mcp_server_switch'),
          secondary: const Icon(Icons.smart_toy_outlined),
          title: Text(l.mcpSwitch),
          subtitle: Text(starting ? l.mcpStarting : l.mcpSwitchHint),
          value: running || starting,
          onChanged: starting
              ? null
              : (on) => on ? controller.start() : controller.stop(),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              error,
              key: const Key('mcp_error_text'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        if (running) ...[
          ListTile(
            leading: const Icon(Icons.lan_outlined),
            title: Text(l.mcpAddress),
            subtitle: SelectableText(state.url!),
          ),
          ListTile(
            key: const Key('mcp_share_tile'),
            leading: const Icon(Icons.share_outlined),
            title: Text(l.mcpShare),
            subtitle: Text(l.mcpShareHint),
            onTap: () => ref.read(mcpTextSharerProvider)(
              l.mcpShareText(state.url!, state.token!, state.claudeCommand!),
            ),
          ),
          ListTile(
            key: const Key('mcp_copy_command_tile'),
            leading: const Icon(Icons.terminal),
            title: Text(l.mcpCopyCommand),
            subtitle: Text(l.mcpCopyCommandHint),
            onTap: () => copy(state.claudeCommand!),
          ),
          ListTile(
            key: const Key('mcp_copy_token_tile'),
            leading: const Icon(Icons.key_outlined),
            title: Text(l.mcpCopyToken),
            subtitle: Text(l.mcpCopyTokenHint),
            onTap: () => copy(state.token!),
          ),
          ListTile(
            key: const Key('mcp_new_token_tile'),
            leading: const Icon(Icons.autorenew),
            title: Text(l.mcpNewToken),
            subtitle: Text(l.mcpNewTokenHint),
            onTap: confirmNewToken,
          ),
        ],
      ],
    );
  }
}
