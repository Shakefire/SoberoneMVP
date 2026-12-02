import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/sos_models.dart';
import '../../providers/sos_provider.dart';
import '../settings/settings_widgets.dart';

/// Trusted contacts screen (frontend UI).
/// Supports adding, editing, and removing manual trusted contacts with phone
/// validation and removal confirmation, without contact-import or calling/SMS.
class TrustedContactsScreen extends StatelessWidget {
  const TrustedContactsScreen({super.key});

  static bool isValidPhoneNumber(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return false;
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 7 && digits.length <= 15;
  }

  Future<void> _confirmRemove(
    BuildContext context,
    SosProvider sos,
    TrustedContact contact,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: settingsSurfaceColor(context),
        title: const Text('Remove contact?'),
        content: Text(
          'Remove ${contact.name} from your trusted contacts?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      sos.removeTrustedContact(contact.id);
    }
  }

  Future<void> _openAddOrEdit(
    BuildContext context,
    SosProvider sos, {
    TrustedContact? existing,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _EditTrustedContactPage(
          sos: sos,
          existing: existing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sos = maybeWatchSettingsProvider<SosProvider>(context);
    final contacts = sos?.trustedContacts ?? const <TrustedContact>[];
    final muted = settingsMutedTextColor(context);

    return SettingsPageShell(
      title: 'Trusted contacts',
      children: [
        if (contacts.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.people_outline_rounded,
                  size: 40,
                  color: settingsAccentColor(context),
                ),
                const SizedBox(height: 14),
                Text(
                  "Add someone you trust so they're easy to reach when you need support.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.5,
                    color: settingsPrimaryTextColor(context),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          )
        else ...[
          SettingsGroupContainer(
            children: [
              for (var i = 0; i < contacts.length; i++) ...[
                if (i > 0) const SettingsDivider(),
                ListTile(
                  minTileHeight: 60,
                  leading: Icon(
                    Icons.person_outline_rounded,
                    color: settingsAccentColor(context),
                  ),
                  title: Text(
                    contacts[i].name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: settingsPrimaryTextColor(context),
                    ),
                  ),
                  subtitle: Text(
                    contacts[i].relationship.isNotEmpty
                        ? '${contacts[i].relationship} · ${contacts[i].phoneNumber}'
                        : contacts[i].phoneNumber,
                    style: TextStyle(color: muted, fontSize: 13.5),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit ${contacts[i].name}',
                        icon: Icon(
                          Icons.edit_outlined,
                          color: settingsAccentColor(context),
                        ),
                        onPressed: sos == null
                            ? null
                            : () => _openAddOrEdit(
                                  context,
                                  sos,
                                  existing: contacts[i],
                                ),
                      ),
                      IconButton(
                        tooltip: 'Remove ${contacts[i].name}',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.danger,
                        ),
                        onPressed: sos == null
                            ? null
                            : () => _confirmRemove(
                                  context,
                                  sos,
                                  contacts[i],
                                ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
        ],
        ElevatedButton.icon(
          onPressed: sos == null ? null : () => _openAddOrEdit(context, sos),
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: const Text(
            'Add contact',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

class _EditTrustedContactPage extends StatefulWidget {
  final SosProvider sos;
  final TrustedContact? existing;

  const _EditTrustedContactPage({
    required this.sos,
    this.existing,
  });

  @override
  State<_EditTrustedContactPage> createState() =>
      _EditTrustedContactPageState();
}

class _EditTrustedContactPageState extends State<_EditTrustedContactPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _relationshipController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _phoneController =
        TextEditingController(text: widget.existing?.phoneNumber ?? '');
    _relationshipController =
        TextEditingController(text: widget.existing?.relationship ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final relation = _relationshipController.text.trim();

    if (widget.existing == null) {
      widget.sos.addTrustedContact(
        name: name,
        phoneNumber: phone,
        relationship: relation,
      );
    } else {
      widget.sos.updateTrustedContact(
        widget.existing!.copyWith(
          name: name,
          phoneNumber: phone,
          relationship: relation,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPageShell(
      title: widget.existing == null ? 'Add contact' : 'Edit contact',
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: settingsSurfaceColor(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: settingsDividerColor(context)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Contact name',
                    hintText: 'e.g. Maya or Sam',
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Enter a contact name.'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    hintText: '+1 555 014 8821',
                  ),
                  validator: (val) =>
                      TrustedContactsScreen.isValidPhoneNumber(val ?? '')
                          ? null
                          : 'Enter a valid phone number.',
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _relationshipController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Relationship (optional)',
                    hintText: 'Friend, family, sponsor',
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 50),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Save contact',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
