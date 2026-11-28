import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/theme/atlas_palette.dart';
import '../application/constellation_providers.dart';
import '../data/constellation_repository.dart';
import '../domain/constellation_models.dart';

/// 新建 / 编辑通行证。
Future<void> showPassportEditor(
  BuildContext context,
  WidgetRef ref, {
  PassportRow? passport,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AtlasPalette.canvas,
    builder: (BuildContext context) => _PassportEditorSheet(passport: passport),
  );
}

class _PassportEditorSheet extends ConsumerStatefulWidget {
  const _PassportEditorSheet({this.passport});

  final PassportRow? passport;

  @override
  ConsumerState<_PassportEditorSheet> createState() =>
      _PassportEditorSheetState();
}

class _PassportEditorSheetState extends ConsumerState<_PassportEditorSheet> {
  late PassportType _type = widget.passport == null
      ? PassportType.phone
      : PassportType.fromDb(widget.passport!.passportType);
  late final TextEditingController _name = TextEditingController(
    text: widget.passport?.displayName ?? '',
  );
  late final TextEditingController _identifier = TextEditingController(
    text: widget.passport?.identifierValue ?? '',
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.passport?.notes ?? '',
  );
  late bool _twoFactor = (widget.passport?.is2faProtected ?? 0) == 1;
  String? _error;

  bool get _isEditing => widget.passport != null;

  @override
  void dispose() {
    _name.dispose();
    _identifier.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ConstellationRepository? repository = ref.read(
      constellationRepositoryProvider,
    );
    if (repository == null) return;
    final String name = _name.text.trim();
    final String identifier = _identifier.text.trim();
    if (name.isEmpty || identifier.isEmpty) {
      setState(() => _error = '请填写名称与标识（号码/邮箱/微信号）');
      return;
    }
    if (_isEditing) {
      await repository.updatePassport(
        passportId: widget.passport!.id,
        displayName: name,
        identifierValue: identifier,
        is2faProtected: _twoFactor,
        migrationStatus: MigrationStatus.fromDb(
          widget.passport!.migrationStatus,
        ),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      );
    } else {
      final int existing =
          ref.read(constellationGraphProvider).value?.passports.length ?? 0;
      await repository.createPassport(
        type: _type,
        displayName: name,
        identifierValue: identifier,
        is2faProtected: _twoFactor,
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        sortOrder: existing,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    _isEditing ? '编辑通行证' : '新增通行证',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  TextButton(onPressed: _save, child: const Text('保存')),
                ],
              ),
              const SizedBox(height: 8),
              if (!_isEditing)
                DropdownButtonFormField<PassportType>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: '类型'),
                  items: PassportType.values
                      .map(
                        (PassportType type) => DropdownMenuItem<PassportType>(
                          value: type,
                          child: Text(type.label),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (PassportType? value) {
                    if (value != null) setState(() => _type = value);
                  },
                ),
              if (!_isEditing) const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: '显示名称',
                  hintText: '如 主用手机号 / 工作邮箱',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _identifier,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: '完整标识',
                  hintText: '手机号 / 邮箱 / 微信号',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: '备注（可选）'),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _twoFactor,
                onChanged: (bool value) => setState(() => _twoFactor = value),
                title: const Text('该通行证自身已开启二次验证'),
                subtitle: const Text(
                  '未开启且关联超过 40 个账号时会被标记为高风险单点',
                  style: TextStyle(fontSize: 11, color: AtlasPalette.slate),
                ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: AtlasPalette.danger,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
