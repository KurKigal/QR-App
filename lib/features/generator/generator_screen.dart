import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/precision_header.dart';
import '../../data/models/qr_payload.dart';
import '../history/history_controller.dart';

class GeneratorScreen extends ConsumerStatefulWidget {
  const GeneratorScreen({super.key});

  @override
  ConsumerState<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends ConsumerState<GeneratorScreen> {
  final _formKey = GlobalKey<FormState>();

  QrPayloadType _type = QrPayloadType.url;
  String _wifiSecurity = 'WPA';

  final _primary = TextEditingController();
  final _secondary = TextEditingController();
  final _tertiary = TextEditingController();

  @override
  void dispose() {
    _primary.dispose();
    _secondary.dispose();
    _tertiary.dispose();
    super.dispose();
  }

  void _selectType(QrPayloadType value) {
    if (_type == value) return;
    setState(() {
      _type = value;
      _primary.clear();
      _secondary.clear();
      _tertiary.clear();
      _wifiSecurity = 'WPA';
    });
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return context.l10n.requiredField;
    return null;
  }

  Future<void> _generate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final payload = switch (_type) {
      QrPayloadType.url => _buildUrl(),
      QrPayloadType.text => QrPayload(
          type: _type,
          data: _primary.text.trim(),
          title: 'TEXT',
          summary: _primary.text.trim(),
        ),
      QrPayloadType.wifi => _buildWifi(),
      QrPayloadType.phone => QrPayload(
          type: _type,
          data: 'tel:${_primary.text.trim()}',
          title: 'PHONE',
          summary: _primary.text.trim(),
        ),
      QrPayloadType.sms => _buildSms(),
      QrPayloadType.email => _buildEmail(),
      QrPayloadType.contact => _buildContact(),
    };

    await ref.read(historyProvider.notifier).addGenerated(payload);
    if (!mounted) return;

    context.push('/qr-preview', extra: payload);
  }

  QrPayload _buildUrl() {
    final raw = _primary.text.trim();
    final uri = Uri.tryParse(raw);
    final data = uri?.hasScheme == true ? raw : 'https://$raw';
    return QrPayload(
      type: _type,
      data: data,
      title: 'URL',
      summary: data,
    );
  }

  QrPayload _buildWifi() {
    final ssid = _escapeWifi(_primary.text.trim());
    final password = _escapeWifi(_secondary.text);
    final hiddenValue = _tertiary.text.trim().toLowerCase();
    final hidden = const {'yes', 'true', '1', 'evet'}.contains(hiddenValue);
    final data = 'WIFI:T:$_wifiSecurity;S:$ssid;P:$password;H:$hidden;;';
    return QrPayload(
      type: _type,
      data: data,
      title: 'WI-FI',
      summary: _primary.text.trim(),
    );
  }

  QrPayload _buildSms() {
    final phone = _primary.text.trim();
    final message = _secondary.text.trim();
    return QrPayload(
      type: _type,
      data: 'SMSTO:$phone:$message',
      title: 'SMS',
      summary: phone,
    );
  }

  QrPayload _buildEmail() {
    final email = _primary.text.trim();
    final subject = _secondary.text.trim();
    final body = _tertiary.text.trim();
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        if (subject.isNotEmpty) 'subject': subject,
        if (body.isNotEmpty) 'body': body,
      },
    );
    return QrPayload(
      type: _type,
      data: uri.toString(),
      title: 'EMAIL',
      summary: email,
    );
  }

  QrPayload _buildContact() {
    final name = _primary.text.trim();
    final phone = _secondary.text.trim();
    final email = _tertiary.text.trim();
    final data = [
      'BEGIN:VCARD',
      'VERSION:3.0',
      'FN:$name',
      if (phone.isNotEmpty) 'TEL:$phone',
      if (email.isNotEmpty) 'EMAIL:$email',
      'END:VCARD',
    ].join('\n');
    return QrPayload(
      type: _type,
      data: data,
      title: 'CONTACT',
      summary: name,
    );
  }

  static String _escapeWifi(String value) {
    return value
        .replaceAll('\\', '\\\\')
        .replaceAll(';', '\\;')
        .replaceAll(',', '\\,')
        .replaceAll(':', '\\:');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: context.pop,
                        icon: const Icon(Icons.arrow_back_rounded),
                        tooltip: context.l10n.back,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PrecisionHeader(
                    index: context.l10n.generatorIndex,
                    title: context.l10n.createQrTitle,
                    subtitle: context.l10n.selectType,
                  ),
                  const SizedBox(height: 26),
                  _TypeGrid(selected: _type, onSelected: _selectType),
                  const SizedBox(height: 28),
                  Form(
                    key: _formKey,
                    child: _Fields(
                      type: _type,
                      primary: _primary,
                      secondary: _secondary,
                      tertiary: _tertiary,
                      requiredValidator: _required,
                      wifiSecurity: _wifiSecurity,
                      onWifiSecurityChanged: (value) {
                        setState(() => _wifiSecurity = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  _GenerateButton(onTap: _generate),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeGrid extends StatelessWidget {
  const _TypeGrid({required this.selected, required this.onSelected});

  final QrPayloadType selected;
  final ValueChanged<QrPayloadType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: QrPayloadType.values.map((type) {
        final active = selected == type;
        return _TypeButton(
          type: type,
          active: active,
          onTap: () => onSelected(type),
        );
      }).toList(),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.type,
    required this.active,
    required this.onTap,
  });

  final QrPayloadType type;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = active ? AppColors.signal : colors.surface;
    final foreground = active ? AppColors.lightInk : colors.onSurface;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: active ? AppColors.lightInk : theme.dividerColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(type.code, style: AppTextStyles.eyebrow(foreground)),
              const SizedBox(width: 8),
              Text(context.l10n.qrTypeLabel(type), style: AppTextStyles.eyebrow(foreground)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields({
    required this.type,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.requiredValidator,
    required this.wifiSecurity,
    required this.onWifiSecurityChanged,
  });

  final QrPayloadType type;
  final TextEditingController primary;
  final TextEditingController secondary;
  final TextEditingController tertiary;
  final FormFieldValidator<String> requiredValidator;
  final String wifiSecurity;
  final ValueChanged<String> onWifiSecurityChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return switch (type) {
      QrPayloadType.url => _PrecisionField(
          controller: primary,
          label: 'URL',
          hint: 'example.com',
          keyboardType: TextInputType.url,
          validator: requiredValidator,
        ),
      QrPayloadType.text => _PrecisionField(
          controller: primary,
          label: l10n.qrTypeLabel(QrPayloadType.text),
          hint: l10n.enterText,
          maxLines: 5,
          validator: requiredValidator,
        ),
      QrPayloadType.wifi => Column(
          children: [
            _PrecisionField(
              controller: primary,
              label: l10n.networkSsid,
              hint: 'Home Wi-Fi',
              validator: requiredValidator,
            ),
            const SizedBox(height: 12),
            _PrecisionField(
              controller: secondary,
              label: l10n.password,
              hint: l10n.passwordHint,
              obscureText: true,
              validator: wifiSecurity == 'nopass' ? null : requiredValidator,
            ),
            const SizedBox(height: 12),
            _SecuritySelector(
              value: wifiSecurity,
              onChanged: onWifiSecurityChanged,
            ),
            const SizedBox(height: 12),
            _PrecisionField(
              controller: tertiary,
              label: l10n.hiddenNetworkOptional,
              hint: l10n.yesOrNo,
            ),
          ],
        ),
      QrPayloadType.phone => _PrecisionField(
          controller: primary,
          label: l10n.phone,
          hint: '+90 5xx xxx xx xx',
          keyboardType: TextInputType.phone,
          validator: requiredValidator,
        ),
      QrPayloadType.sms => Column(
          children: [
            _PrecisionField(
              controller: primary,
              label: l10n.phone,
              hint: '+90 5xx xxx xx xx',
              keyboardType: TextInputType.phone,
              validator: requiredValidator,
            ),
            const SizedBox(height: 12),
            _PrecisionField(
              controller: secondary,
              label: l10n.messageOptional,
              hint: l10n.message,
              maxLines: 3,
            ),
          ],
        ),
      QrPayloadType.email => Column(
          children: [
            _PrecisionField(
              controller: primary,
              label: l10n.email,
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              validator: requiredValidator,
            ),
            const SizedBox(height: 12),
            _PrecisionField(
              controller: secondary,
              label: l10n.subjectOptional,
              hint: l10n.subject,
            ),
            const SizedBox(height: 12),
            _PrecisionField(
              controller: tertiary,
              label: l10n.messageOptional,
              hint: l10n.message,
              maxLines: 3,
            ),
          ],
        ),
      QrPayloadType.contact => Column(
          children: [
            _PrecisionField(
              controller: primary,
              label: l10n.fullName,
              hint: l10n.nameSurname,
              validator: requiredValidator,
            ),
            const SizedBox(height: 12),
            _PrecisionField(
              controller: secondary,
              label: l10n.phoneOptional,
              hint: '+90 5xx xxx xx xx',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _PrecisionField(
              controller: tertiary,
              label: l10n.emailOptional,
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
    };
  }
}

class _PrecisionField extends StatelessWidget {
  const _PrecisionField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.obscureText = false,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final int maxLines;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: obscureText ? 1 : maxLines,
      obscureText: obscureText,
      style: AppTextStyles.body(colors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}

class _SecuritySelector extends StatelessWidget {
  const _SecuritySelector({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.security, style: AppTextStyles.eyebrow(colors.onSurface)),
        const SizedBox(height: 9),
        Row(
          children: [
            for (final item in const ['WPA', 'WEP', 'nopass']) ...[
              Expanded(
                child: InkWell(
                  onTap: () => onChanged(item),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: value == item ? AppColors.signal : colors.surface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: value == item
                            ? AppColors.lightInk
                            : theme.dividerColor,
                      ),
                    ),
                    child: Text(
                      item == 'nopass' ? context.l10n.openNetwork : item,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.eyebrow(
                        value == item ? AppColors.lightInk : colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              if (item != 'nopass') const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }
}

class _GenerateButton extends StatelessWidget {
  const _GenerateButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.signal,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.lightInk),
          ),
          child: Row(
            children: [
              const Icon(Icons.qr_code_2_rounded, color: AppColors.lightInk),
              const SizedBox(width: 12),
              Text(
                context.l10n.generateQr,
                style: AppTextStyles.eyebrow(AppColors.lightInk),
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_outward_rounded,
                color: AppColors.lightInk,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
