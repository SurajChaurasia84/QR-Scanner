import 'package:flutter/material.dart';

import '../../../core/services/action_launcher_service.dart';
import '../domain/parsed_barcode.dart';

/// Displays Wi-Fi SSID, security type, and a toggleable/copyable password.
class WifiPasswordCard extends StatefulWidget {
  const WifiPasswordCard({super.key, required this.wifi});

  final ParsedWifi wifi;

  @override
  State<WifiPasswordCard> createState() => _WifiPasswordCardState();
}

class _WifiPasswordCardState extends State<WifiPasswordCard> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPassword = widget.wifi.password.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(
              icon: Icons.wifi_rounded,
              label: 'Network (SSID)',
              value: widget.wifi.ssid.isEmpty ? '(Unknown)' : widget.wifi.ssid,
              onCopy: widget.wifi.ssid.isEmpty
                  ? null
                  : () => ActionLauncherService.copyToClipboard(
                        context,
                        widget.wifi.ssid,
                        label: 'SSID copied',
                      ),
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.lock_outline_rounded,
              label: 'Security',
              value: widget.wifi.security.isEmpty
                  ? 'Open'
                  : widget.wifi.security,
            ),
            if (widget.wifi.hidden) ...[
              const SizedBox(height: 8),
              Chip(
                avatar: const Icon(Icons.visibility_off_outlined, size: 16),
                label: const Text('Hidden Network'),
                visualDensity: VisualDensity.compact,
              ),
            ],
            if (hasPassword) ...[
              const Divider(height: 20),
              Row(
                children: [
                  Icon(
                    Icons.key_rounded,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Password',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SelectableText(
                          _obscurePassword
                              ? '•' * widget.wifi.password.length.clamp(8, 16)
                              : widget.wifi.password,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip:
                        _obscurePassword ? 'Show password' : 'Hide password',
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy password',
                    onPressed: () => ActionLauncherService.copyToClipboard(
                      context,
                      widget.wifi.password,
                      label: 'Wi-Fi password copied',
                    ),
                    icon: const Icon(Icons.copy_rounded),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              SelectableText(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (onCopy != null)
          IconButton(
            tooltip: 'Copy $label',
            onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded),
          ),
      ],
    );
  }
}
