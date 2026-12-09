import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/action_launcher_service.dart';
import '../../history/data/history_repository.dart';
import '../domain/barcode_content_parser.dart';
import '../domain/parsed_barcode.dart';
import 'wifi_password_card.dart';

/// Route arguments for [ResultScreen].
class ResultRouteArgs {
  const ResultRouteArgs({
    required this.rawValue,
    required this.formatName,
    this.historyId,
    this.isFavorite = false,
  });

  final String rawValue;
  final String formatName;
  final int? historyId;
  final bool isFavorite;
}

/// Minimal result screen with clickable links, single-source actions, and no duplicacy.
class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, required this.args});

  final ResultRouteArgs args;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  late final ParsedBarcode _parsed;
  late bool _isFavorite;
  int? _historyId;

  @override
  void initState() {
    super.initState();
    _parsed = BarcodeContentParser.parse(
      widget.args.rawValue,
      formatName: widget.args.formatName,
    );
    _historyId = widget.args.historyId;
    _isFavorite = widget.args.isFavorite;
    if (_historyId != null) {
      _syncFavoriteFromDb();
    }
  }

  Future<void> _syncFavoriteFromDb() async {
    final id = _historyId;
    if (id == null) return;
    final current =
        await ref.read(historyRepositoryProvider).isFavoriteById(id);
    if (current != null && mounted) {
      setState(() => _isFavorite = current);
    }
  }

  Future<void> _toggleFavorite() async {
    final repo = ref.read(historyRepositoryProvider);
    final next = !_isFavorite;
    if (_historyId == null) {
      final newId = await repo.saveEntry(
        rawValue: widget.args.rawValue,
        formatName: widget.args.formatName,
        source: 'scanned',
        isFavorite: next,
      );
      if (!mounted) return;
      setState(() {
        _historyId = newId;
        _isFavorite = next;
      });
    } else {
      await repo.setFavorite(_historyId!, next);
      if (!mounted) return;
      setState(() => _isFavorite = next);
    }
  }

  Future<void> _shareRaw() {
    return SharePlus.instance.share(ShareParams(text: widget.args.rawValue));
  }

  Future<void> _shareTempFile({
    required String fileName,
    required String content,
    required String mimeType,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(content);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
    );
  }

  IconData _iconForType(BarcodeContentType type) {
    return switch (type) {
      BarcodeContentType.url => Icons.link_rounded,
      BarcodeContentType.text => Icons.notes_rounded,
      BarcodeContentType.wifi => Icons.wifi_rounded,
      BarcodeContentType.phone => Icons.phone_rounded,
      BarcodeContentType.sms => Icons.sms_outlined,
      BarcodeContentType.email => Icons.email_outlined,
      BarcodeContentType.contact => Icons.contact_page_outlined,
      BarcodeContentType.event => Icons.event_outlined,
      BarcodeContentType.geo => Icons.location_on_outlined,
      BarcodeContentType.product => Icons.shopping_bag_outlined,
      BarcodeContentType.isbn => Icons.menu_book_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_parsed.type.label),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove favorite' : 'Add to favorites',
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: _isFavorite ? Colors.amber : null,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                Row(
                  children: [
                    Icon(
                      _iconForType(_parsed.type),
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.args.formatName,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDetails(context),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => ActionLauncherService.copyToClipboard(
                          context,
                          widget.args.rawValue,
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _shareRaw,
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: const Text('Share'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_parsed is! ParsedWifi && _parsed is! ParsedText)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: _buildTypeActions(context),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    switch (_parsed) {
      case ParsedWifi wifi:
        return WifiPasswordCard(wifi: wifi);

      case ParsedUrl url:
        return _ClickableLinkBlock(
          label: 'Link (tap to open)',
          displayText: url.uri.toString(),
          onTap: () => ActionLauncherService.launchExternalUri(context, url.uri),
        );

      case ParsedContact contact:
        return _FieldList(
          fields: [
            if (contact.fullName.isNotEmpty) ('Name', contact.fullName, null),
            if (contact.organization.isNotEmpty)
              ('Organization', contact.organization, null),
            if (contact.title.isNotEmpty) ('Title', contact.title, null),
            if (contact.phone.isNotEmpty) ('Phone', contact.phone, null),
            if (contact.email.isNotEmpty) ('Email', contact.email, null),
            if (contact.address.isNotEmpty) ('Address', contact.address, null),
            if (contact.website.isNotEmpty)
              (
                'Website',
                contact.website,
                () {
                  final raw = contact.website.startsWith('http')
                      ? contact.website
                      : 'https://${contact.website}';
                  final uri = Uri.tryParse(raw);
                  if (uri != null) {
                    ActionLauncherService.launchExternalUri(context, uri);
                  }
                },
              ),
          ],
        );

      case ParsedEvent event:
        return _FieldList(
          fields: [
            if (event.summary.isNotEmpty) ('Event', event.summary, null),
            if (event.startRaw.isNotEmpty) ('Starts', event.startRaw, null),
            if (event.endRaw.isNotEmpty) ('Ends', event.endRaw, null),
            if (event.location.isNotEmpty) ('Location', event.location, null),
            if (event.description.isNotEmpty)
              ('Description', event.description, null),
          ],
        );

      case ParsedEmail email:
        return _FieldList(
          fields: [
            ('To', email.address, null),
            if (email.subject.isNotEmpty) ('Subject', email.subject, null),
            if (email.body.isNotEmpty) ('Message', email.body, null),
          ],
        );

      case ParsedSms sms:
        return _FieldList(
          fields: [
            ('Phone', sms.phoneNumber, null),
            if (sms.message.isNotEmpty) ('Message', sms.message, null),
          ],
        );

      case ParsedGeo geo:
        return _FieldList(
          fields: [
            ('Coordinates', '${geo.latitude}, ${geo.longitude}', null),
            if (geo.query.isNotEmpty) ('Label', geo.query, null),
          ],
        );

      case ParsedPhone phone:
        return _FieldList(fields: [('Phone Number', phone.phoneNumber, null)]);

      case ParsedProduct product:
        return _FieldList(
          fields: [('Product Code (${product.formatName})', product.code, null)],
        );

      case ParsedIsbn isbn:
        return _FieldList(fields: [('ISBN', isbn.isbn, null)]);

      case ParsedText text:
        return _LinkifiedTextBlock(text: text.rawValue);
    }
  }

  Widget _buildTypeActions(BuildContext context) {
    switch (_parsed) {
      case ParsedUrl url:
        final isWeb = url.uri.scheme == 'http' || url.uri.scheme == 'https';
        final label = isWeb
            ? 'Open in Browser'
            : (url.uri.scheme == 'upi' ? 'Open in UPI App' : 'Open in App');
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () =>
                ActionLauncherService.launchExternalUri(context, url.uri),
            icon: Icon(
              isWeb
                  ? Icons.open_in_browser_rounded
                  : Icons.open_in_new_rounded,
            ),
            label: Text(label),
          ),
        );

      case ParsedPhone phone:
        return Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => ActionLauncherService.launchExternalUri(
                  context,
                  Uri(scheme: 'tel', path: phone.phoneNumber),
                ),
                icon: const Icon(Icons.call_rounded),
                label: const Text('Call'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => ActionLauncherService.launchExternalUri(
                  context,
                  Uri(scheme: 'smsto', path: phone.phoneNumber),
                ),
                icon: const Icon(Icons.sms_outlined),
                label: const Text('Message'),
              ),
            ),
          ],
        );

      case ParsedSms sms:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => ActionLauncherService.launchExternalUri(
              context,
              Uri(
                scheme: 'smsto',
                path: sms.phoneNumber,
                queryParameters:
                    sms.message.isEmpty ? null : {'body': sms.message},
              ),
            ),
            icon: const Icon(Icons.sms_outlined),
            label: const Text('Send SMS'),
          ),
        );

      case ParsedEmail email:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              final params = <String, String>{};
              if (email.subject.isNotEmpty) params['subject'] = email.subject;
              if (email.body.isNotEmpty) params['body'] = email.body;
              ActionLauncherService.launchExternalUri(
                context,
                Uri(
                  scheme: 'mailto',
                  path: email.address,
                  queryParameters: params.isEmpty ? null : params,
                ),
              );
            },
            icon: const Icon(Icons.email_outlined),
            label: const Text('Send Email'),
          ),
        );

      case ParsedGeo geo:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => ActionLauncherService.launchExternalUri(
              context,
              Uri.parse(
                'geo:${geo.latitude},${geo.longitude}?q=${geo.latitude},${geo.longitude}',
              ),
            ),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Open in Maps'),
          ),
        );

      case ParsedContact contact:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _shareTempFile(
              fileName: 'contact.vcf',
              content: contact.rawValue,
              mimeType: 'text/vcard',
            ),
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: const Text('Add to Contacts'),
          ),
        );

      case ParsedEvent event:
        final ics = event.rawValue.toUpperCase().contains('BEGIN:VCALENDAR')
            ? event.rawValue
            : 'BEGIN:VCALENDAR\nVERSION:2.0\n${event.rawValue}\nEND:VCALENDAR';
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _shareTempFile(
              fileName: 'event.ics',
              content: ics,
              mimeType: 'text/calendar',
            ),
            icon: const Icon(Icons.event_available_outlined),
            label: const Text('Add to Calendar'),
          ),
        );

      case ParsedProduct product:
        return _ProductSearchButtons(query: product.code);

      case ParsedIsbn isbn:
        return _ProductSearchButtons(query: 'ISBN ${isbn.isbn}');

      case ParsedWifi _:
      case ParsedText _:
        return const SizedBox.shrink();
    }
  }
}

class _ClickableLinkBlock extends StatelessWidget {
  const _ClickableLinkBlock({
    required this.label,
    required this.displayText,
    required this.onTap,
  });

  final String label;
  final String displayText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              displayText,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
                decoration: TextDecoration.underline,
                decorationColor: theme.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LinkifiedTextBlock extends StatefulWidget {
  const _LinkifiedTextBlock({required this.text});

  final String text;

  @override
  State<_LinkifiedTextBlock> createState() => _LinkifiedTextBlockState();
}

class _LinkifiedTextBlockState extends State<_LinkifiedTextBlock> {
  static final RegExp _urlRegex = RegExp(
    r'([a-zA-Z][a-zA-Z0-9+.-]*://[^\s]+|www\.[^\s]+)',
  );

  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final theme = Theme.of(context);
    final matches = _urlRegex.allMatches(widget.text).toList();
    if (matches.isEmpty) {
      return SelectableText(widget.text, style: theme.textTheme.bodyLarge);
    }

    final spans = <InlineSpan>[];
    var lastEnd = 0;
    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: widget.text.substring(lastEnd, match.start)));
      }
      final rawUrl = match.group(0)!;
      final normalized =
          rawUrl.toLowerCase().startsWith('www.') ? 'https://$rawUrl' : rawUrl;
      final uri = Uri.tryParse(normalized);
      final recognizer = TapGestureRecognizer()
        ..onTap = uri == null
            ? null
            : () => ActionLauncherService.launchExternalUri(context, uri);
      _recognizers.add(recognizer);

      spans.add(
        TextSpan(
          text: rawUrl,
          recognizer: recognizer,
          style: TextStyle(
            color: theme.colorScheme.primary,
            decoration: TextDecoration.underline,
            decorationColor: theme.colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
      lastEnd = match.end;
    }
    if (lastEnd < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(lastEnd)));
    }

    return SelectableText.rich(
      TextSpan(style: theme.textTheme.bodyLarge, children: spans),
    );
  }
}

class _FieldList extends StatelessWidget {
  const _FieldList({required this.fields});

  final List<(String label, String value, VoidCallback? onTap)> fields;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const Divider(height: 20),
          Text(
            fields[i].$1,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          if (fields[i].$3 != null)
            InkWell(
              onTap: fields[i].$3,
              child: Text(
                fields[i].$2,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: theme.colorScheme.primary,
                ),
              ),
            )
          else
            SelectableText(fields[i].$2, style: theme.textTheme.bodyLarge),
        ],
      ],
    );
  }
}

class _ProductSearchButtons extends StatelessWidget {
  const _ProductSearchButtons({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final encoded = Uri.encodeQueryComponent(query);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          onPressed: () => ActionLauncherService.launchExternalUri(
            context,
            Uri.parse('https://www.google.com/search?q=$encoded'),
          ),
          icon: const Icon(Icons.search_rounded),
          label: const Text('Google'),
        ),
        FilledButton.tonalIcon(
          onPressed: () => ActionLauncherService.launchExternalUri(
            context,
            Uri.parse('https://www.amazon.com/s?k=$encoded'),
          ),
          icon: const Icon(Icons.shopping_cart_outlined),
          label: const Text('Amazon'),
        ),
        FilledButton.tonalIcon(
          onPressed: () => ActionLauncherService.launchExternalUri(
            context,
            Uri.parse('https://www.ebay.com/sch/i.html?_nkw=$encoded'),
          ),
          icon: const Icon(Icons.local_offer_outlined),
          label: const Text('eBay'),
        ),
      ],
    );
  }
}
