import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../history/data/history_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/barcode_encode_spec.dart';
import '../domain/barcode_payload_encoder.dart';
import 'barcode_preview_card.dart';

enum _GeneratorMode { qr, barcode }

/// Screen for creating QR codes (9 types) and 1D barcodes (5 formats).
class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({super.key});

  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends ConsumerState<CreateScreen> {
  _GeneratorMode _mode = _GeneratorMode.qr;
  QrContentKind _qrKind = QrContentKind.text;
  OneDBarcodeKind _oneDKind = OneDBarcodeKind.ean13;
  WifiSecurityType _wifiSecurity = WifiSecurityType.wpa;
  bool _wifiHidden = false;

  // Shared & QR controllers
  final _textCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _wifiSsidCtrl = TextEditingController();
  final _wifiPassCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _smsMsgCtrl = TextEditingController();
  final _emailAddrCtrl = TextEditingController();
  final _emailSubjCtrl = TextEditingController();
  final _emailBodyCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _contactOrgCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _contactEmailCtrl = TextEditingController();
  final _contactWebCtrl = TextEditingController();
  final _eventTitleCtrl = TextEditingController();
  final _eventLocCtrl = TextEditingController();
  final _eventDescCtrl = TextEditingController();
  DateTime _eventStart = DateTime.now().add(const Duration(hours: 1));
  DateTime _eventEnd = DateTime.now().add(const Duration(hours: 2));
  final _geoLatCtrl = TextEditingController();
  final _geoLngCtrl = TextEditingController();
  final _geoLabelCtrl = TextEditingController();

  // 1D Barcode controller
  final _barcodeCtrl = TextEditingController();

  String? _lastSavedPayload;

  @override
  void dispose() {
    for (final c in [
      _textCtrl,
      _urlCtrl,
      _wifiSsidCtrl,
      _wifiPassCtrl,
      _phoneCtrl,
      _smsMsgCtrl,
      _emailAddrCtrl,
      _emailSubjCtrl,
      _emailBodyCtrl,
      _contactNameCtrl,
      _contactOrgCtrl,
      _contactPhoneCtrl,
      _contactEmailCtrl,
      _contactWebCtrl,
      _eventTitleCtrl,
      _eventLocCtrl,
      _eventDescCtrl,
      _geoLatCtrl,
      _geoLngCtrl,
      _geoLabelCtrl,
      _barcodeCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  ({String? error, String? data, Barcode barcode, String formatLabel})
      _buildCurrentPayload() {
    if (_mode == _GeneratorMode.barcode) {
      final res = BarcodePayloadEncoder.validateAndNormalize1D(
        _oneDKind,
        _barcodeCtrl.text,
      );
      final barcode = switch (_oneDKind) {
        OneDBarcodeKind.ean13 => Barcode.ean13(),
        OneDBarcodeKind.ean8 => Barcode.ean8(),
        OneDBarcodeKind.upcA => Barcode.upcA(),
        OneDBarcodeKind.code128 => Barcode.code128(),
        OneDBarcodeKind.code39 => Barcode.code39(),
      };
      return (
        error: _barcodeCtrl.text.trim().isEmpty ? null : res.error,
        data: res.error == null && res.normalized.isNotEmpty
            ? res.normalized
            : null,
        barcode: barcode,
        formatLabel: _oneDKind.label,
      );
    }

    String? error;
    String? data;
    switch (_qrKind) {
      case QrContentKind.text:
        if (_textCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validateText(_textCtrl.text);
          if (error == null) {
            data = BarcodePayloadEncoder.encodeText(_textCtrl.text);
          }
        }
      case QrContentKind.url:
        if (_urlCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validateUrl(_urlCtrl.text);
          if (error == null) {
            data = BarcodePayloadEncoder.encodeUrl(_urlCtrl.text);
          }
        }
      case QrContentKind.wifi:
        if (_wifiSsidCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validateWifi(
            ssid: _wifiSsidCtrl.text,
            password: _wifiPassCtrl.text,
            security: _wifiSecurity,
          );
          if (error == null) {
            data = BarcodePayloadEncoder.encodeWifi(
              ssid: _wifiSsidCtrl.text,
              password: _wifiPassCtrl.text,
              security: _wifiSecurity,
              hidden: _wifiHidden,
            );
          }
        }
      case QrContentKind.phone:
        if (_phoneCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validatePhone(_phoneCtrl.text);
          if (error == null) {
            data = BarcodePayloadEncoder.encodePhone(_phoneCtrl.text);
          }
        }
      case QrContentKind.sms:
        if (_phoneCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validatePhone(_phoneCtrl.text);
          if (error == null) {
            data = BarcodePayloadEncoder.encodeSms(
              phone: _phoneCtrl.text,
              message: _smsMsgCtrl.text,
            );
          }
        }
      case QrContentKind.email:
        if (_emailAddrCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validateEmail(_emailAddrCtrl.text);
          if (error == null) {
            data = BarcodePayloadEncoder.encodeEmail(
              address: _emailAddrCtrl.text,
              subject: _emailSubjCtrl.text,
              body: _emailBodyCtrl.text,
            );
          }
        }
      case QrContentKind.contact:
        if (_contactNameCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validateContact(_contactNameCtrl.text);
          if (error == null) {
            data = BarcodePayloadEncoder.encodeContact(
              fullName: _contactNameCtrl.text,
              organization: _contactOrgCtrl.text,
              phone: _contactPhoneCtrl.text,
              email: _contactEmailCtrl.text,
              website: _contactWebCtrl.text,
            );
          }
        }
      case QrContentKind.event:
        if (_eventTitleCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validateEvent(
            summary: _eventTitleCtrl.text,
            start: _eventStart,
            end: _eventEnd,
          );
          if (error == null) {
            data = BarcodePayloadEncoder.encodeEvent(
              summary: _eventTitleCtrl.text,
              start: _eventStart,
              end: _eventEnd,
              location: _eventLocCtrl.text,
              description: _eventDescCtrl.text,
            );
          }
        }
      case QrContentKind.location:
        if (_geoLatCtrl.text.trim().isNotEmpty &&
            _geoLngCtrl.text.trim().isNotEmpty) {
          error = BarcodePayloadEncoder.validateLocation(
            latitude: _geoLatCtrl.text,
            longitude: _geoLngCtrl.text,
          );
          if (error == null) {
            data = BarcodePayloadEncoder.encodeLocation(
              latitude: _geoLatCtrl.text,
              longitude: _geoLngCtrl.text,
              label: _geoLabelCtrl.text,
            );
          }
        }
    }

    return (
      error: error,
      data: data,
      barcode: Barcode.qrCode(),
      formatLabel: 'QR Code (${_qrKind.label})',
    );
  }

  Future<void> _recordCreatedHistory(String data, String formatLabel) async {
    if (_lastSavedPayload == data) return;
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    if (!settings.saveHistory) return;
    _lastSavedPayload = data;
    await ref.read(historyRepositoryProvider).saveEntry(
          rawValue: data,
          formatName: formatLabel,
          source: 'created',
        );
  }

  Future<void> _pickEventDateTime({required bool isStart}) async {
    final initial = isStart ? _eventStart : _eventEnd;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _eventStart = combined;
        if (_eventEnd.isBefore(_eventStart)) {
          _eventEnd = _eventStart.add(const Duration(hours: 1));
        }
      } else {
        _eventEnd = combined;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final payload = _buildCurrentPayload();

    return Scaffold(
      appBar: AppBar(title: const Text('Create')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<_GeneratorMode>(
            segments: const [
              ButtonSegment(
                value: _GeneratorMode.qr,
                icon: Icon(Icons.qr_code_2_rounded),
                label: Text('QR Code'),
              ),
              ButtonSegment(
                value: _GeneratorMode.barcode,
                icon: Icon(Icons.barcode_reader),
                label: Text('Barcode'),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (selection) {
              setState(() => _mode = selection.first);
            },
          ),
          const SizedBox(height: 16),

          // Type / Symbology selector
          if (_mode == _GeneratorMode.qr)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: QrContentKind.values.map((kind) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(kind.label),
                      selected: _qrKind == kind,
                      onSelected: (_) => setState(() => _qrKind = kind),
                    ),
                  );
                }).toList(),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: OneDBarcodeKind.values.map((kind) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(kind.label),
                      selected: _oneDKind == kind,
                      onSelected: (_) => setState(() => _oneDKind = kind),
                    ),
                  );
                }).toList(),
              ),
            ),

          const SizedBox(height: 16),

          // Dynamic Form Fields
          ..._buildFormFields(theme),

          if (payload.error != null) ...[
            const SizedBox(height: 10),
            Text(
              payload.error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Live Preview
          if (payload.data != null)
            BarcodePreviewCard(
              data: payload.data!,
              barcode: payload.barcode,
              formatLabel: payload.formatLabel,
              isSquare: _mode == _GeneratorMode.qr,
              onExported: () => _recordCreatedHistory(
                payload.data!,
                _mode == _GeneratorMode.qr ? 'QR Code' : _oneDKind.label,
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      _mode == _GeneratorMode.qr
                          ? Icons.qr_code_2_rounded
                          : Icons.view_week_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Fill in the fields above for a live preview',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildFormFields(ThemeData theme) {
    void onChanged(String _) => setState(() {});

    if (_mode == _GeneratorMode.barcode) {
      return [
        TextField(
          controller: _barcodeCtrl,
          onChanged: onChanged,
          keyboardType: _oneDKind == OneDBarcodeKind.ean13 ||
                  _oneDKind == OneDBarcodeKind.ean8 ||
                  _oneDKind == OneDBarcodeKind.upcA
              ? TextInputType.number
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: '${_oneDKind.label} Value',
            helperText: _oneDKind.hint,
          ),
        ),
      ];
    }

    switch (_qrKind) {
      case QrContentKind.text:
        return [
          TextField(
            controller: _textCtrl,
            onChanged: onChanged,
            maxLines: 4,
            minLines: 2,
            decoration: const InputDecoration(
              labelText: 'Text',
              hintText: 'Enter any text...',
            ),
          ),
        ];

      case QrContentKind.url:
        return [
          TextField(
            controller: _urlCtrl,
            onChanged: onChanged,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Website URL',
              hintText: 'https://example.com',
            ),
          ),
        ];

      case QrContentKind.wifi:
        return [
          TextField(
            controller: _wifiSsidCtrl,
            onChanged: onChanged,
            decoration: const InputDecoration(
              labelText: 'Network Name (SSID)',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<WifiSecurityType>(
            initialValue: _wifiSecurity,
            decoration: const InputDecoration(labelText: 'Security'),
            items: WifiSecurityType.values
                .map(
                  (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                )
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _wifiSecurity = val);
            },
          ),
          if (_wifiSecurity != WifiSecurityType.nopass) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _wifiPassCtrl,
              onChanged: onChanged,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hidden Network'),
            value: _wifiHidden,
            onChanged: (val) => setState(() => _wifiHidden = val),
          ),
        ];

      case QrContentKind.phone:
        return [
          TextField(
            controller: _phoneCtrl,
            onChanged: onChanged,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+1 555 123 4567',
            ),
          ),
        ];

      case QrContentKind.sms:
        return [
          TextField(
            controller: _phoneCtrl,
            onChanged: onChanged,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _smsMsgCtrl,
            onChanged: onChanged,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Message (optional)',
            ),
          ),
        ];

      case QrContentKind.email:
        return [
          TextField(
            controller: _emailAddrCtrl,
            onChanged: onChanged,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailSubjCtrl,
            onChanged: onChanged,
            decoration: const InputDecoration(labelText: 'Subject (optional)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailBodyCtrl,
            onChanged: onChanged,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Body (optional)'),
          ),
        ];

      case QrContentKind.contact:
        return [
          TextField(
            controller: _contactNameCtrl,
            onChanged: onChanged,
            decoration: const InputDecoration(labelText: 'Full Name *'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contactPhoneCtrl,
            onChanged: onChanged,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone (optional)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contactEmailCtrl,
            onChanged: onChanged,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email (optional)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contactOrgCtrl,
            onChanged: onChanged,
            decoration: const InputDecoration(
              labelText: 'Organization (optional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contactWebCtrl,
            onChanged: onChanged,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(labelText: 'Website (optional)'),
          ),
        ];

      case QrContentKind.event:
        String fmt(DateTime dt) =>
            '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
            '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
        return [
          TextField(
            controller: _eventTitleCtrl,
            onChanged: onChanged,
            decoration: const InputDecoration(labelText: 'Event Title *'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickEventDateTime(isStart: true),
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text('Start: ${fmt(_eventStart)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickEventDateTime(isStart: false),
                  icon: const Icon(Icons.schedule_outlined),
                  label: Text('End: ${fmt(_eventEnd)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _eventLocCtrl,
            onChanged: onChanged,
            decoration: const InputDecoration(
              labelText: 'Location (optional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _eventDescCtrl,
            onChanged: onChanged,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
            ),
          ),
        ];

      case QrContentKind.location:
        return [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _geoLatCtrl,
                  onChanged: onChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Latitude *',
                    hintText: '37.4220',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _geoLngCtrl,
                  onChanged: onChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Longitude *',
                    hintText: '-122.0841',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _geoLabelCtrl,
            onChanged: onChanged,
            decoration: const InputDecoration(
              labelText: 'Place Label (optional)',
            ),
          ),
        ];
    }
  }
}
