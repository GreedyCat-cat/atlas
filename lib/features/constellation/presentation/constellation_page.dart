import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/security/account_mask.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../../../shared/glass/liquid_glass_card.dart';
import '../../wallet/domain/wallet_models.dart';
import '../../wallet/presentation/card_focus_page.dart';
import '../application/constellation_providers.dart';
import '../data/constellation_repository.dart';
import '../domain/constellation_models.dart';
import 'constellation_painter.dart';
import 'passport_editor_sheet.dart';

/// Atlas 账号星图：双环拓扑、焦点高亮、级联影响半径与换号核销。
class ConstellationPage extends ConsumerStatefulWidget {
  const ConstellationPage({super.key});

  @override
  ConsumerState<ConstellationPage> createState() => _ConstellationPageState();
}

class _ConstellationPageState extends ConsumerState<ConstellationPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  String? _selectedPassportId;
  bool _orphanOnly = false;
  BlastRadius? _blastRadius;

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ConstellationGraph> async = ref.watch(
      constellationGraphProvider,
    );

    return Scaffold(
      body: AtlasCanvas(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
                child: Row(
                  children: <Widget>[
                    Text('星图', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(width: 10),
                    FilterChip(
                      label: const Text('只看孤岛'),
                      selected: _orphanOnly,
                      onSelected: (bool value) =>
                          setState(() => _orphanOnly = value),
                      visualDensity: VisualDensity.compact,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: '新增通行证',
                      onPressed: () => _openPassportEditor(),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: async.when(
                  loading: () => const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (Object error, StackTrace stack) => Center(
                    child: Text(
                      '星图加载失败',
                      style: TextStyle(color: AtlasPalette.danger),
                    ),
                  ),
                  data: (ConstellationGraph graph) => _buildGraph(graph),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGraph(ConstellationGraph graph) {
    if (graph.passports.isEmpty && graph.groups.isEmpty) {
      return const _EmptyConstellation();
    }

    final Set<String> orphanIds = <String>{
      for (final AccountEntryRow account in graph.orphanAccounts) account.id,
    };
    final PassportRow? selected = _selectedPassport(graph);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
        final ConstellationLayout layout = ConstellationLayout.compute(
          size: size,
          graph: graph,
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (TapUpDetails details) =>
              _handleTap(graph, layout, details.localPosition),
          onLongPressStart: (LongPressStartDetails details) =>
              _handleLongPress(graph, layout, details.localPosition),
          child: Stack(
            children: <Widget>[
              CustomPaint(
                size: size,
                painter: ConstellationPainter(
                  layout: layout,
                  graph: graph,
                  selectedPassportId: _selectedPassportId,
                  orphanAccountIds: orphanIds,
                  orphanOnly: _orphanOnly,
                  blastRadius: _blastRadius,
                  pulse: _pulse,
                ),
              ),
              if (selected != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 88,
                  child: _PassportPanel(
                    passport: selected,
                    graph: graph,
                    onClose: () => setState(() => _selectedPassportId = null),
                    onMigrate: () => _openMigration(graph, selected),
                    onEdit: () => _openPassportEditor(passport: selected),
                    onBind: () => _openBindAccounts(graph, selected),
                    onDelete: () => _confirmDeletePassport(selected),
                  ),
                ),
              if (graph.passports.isEmpty && graph.groups.isNotEmpty)
                const Positioned(
                  left: 24,
                  right: 24,
                  top: 8,
                  child: Text(
                    '还没有通行证：点击右上角 +，建立手机号/邮箱/微信等底层身份',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AtlasPalette.slate),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  PassportRow? _selectedPassport(ConstellationGraph graph) {
    final String? id = _selectedPassportId;
    if (id == null) return null;
    for (final PassportRow passport in graph.passports) {
      if (passport.id == id) return passport;
    }
    return null;
  }

  void _handleTap(
    ConstellationGraph graph,
    ConstellationLayout layout,
    Offset point,
  ) {
    final String? passportId = layout.passportAt(point);
    if (passportId != null) {
      setState(() {
        _selectedPassportId = passportId == _selectedPassportId
            ? null
            : passportId;
      });
      return;
    }
    final String? groupId = layout.groupAt(point);
    if (groupId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => CardFocusPage(groupId: groupId),
        ),
      );
      return;
    }
    setState(() => _selectedPassportId = null);
  }

  Future<void> _handleLongPress(
    ConstellationGraph graph,
    ConstellationLayout layout,
    Offset point,
  ) async {
    final String? passportId = layout.passportAt(point);
    if (passportId == null) return;
    final BlastRadius radius = graph.blastRadius(passportId);
    setState(() {
      _selectedPassportId = passportId;
      _blastRadius = radius;
    });
    unawaited(_pulse.forward(from: 0).then((_) => _pulse.repeat(count: 2)));

    final PassportRow passport = graph.passports.firstWhere(
      (PassportRow item) => item.id == passportId,
    );
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AtlasPalette.canvas,
      builder: (BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${passport.displayName} 的级联影响',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                '直连 ${radius.directAccountIds.length} 个小号，二跳找回 ${radius.secondaryAccountIds.length} 个',
                style: const TextStyle(fontSize: 12, color: AtlasPalette.slate),
              ),
              const SizedBox(height: 12),
              ..._blastRows(graph, radius),
            ],
          ),
        ),
      ),
    );

    if (mounted) {
      setState(() => _blastRadius = null);
      _pulse
        ..stop()
        ..reset();
    }
  }

  List<Widget> _blastRows(ConstellationGraph graph, BlastRadius radius) {
    final List<Widget> rows = <Widget>[];
    void addAccount(String accountId, String hop) {
      final AccountEntryRow? account = graph.accountsById[accountId];
      if (account == null) return;
      final AppGroupRow? group = graph.groupsByAccountId[accountId];
      rows.add(
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            hop == '一跳' ? Icons.link : Icons.link_off,
            size: 18,
            color: hop == '一跳' ? AtlasPalette.amber : AtlasPalette.slate,
          ),
          title: Text(
            '${group?.appName ?? '未知应用'} · ${account.accountAlias}',
            style: const TextStyle(fontSize: 13),
          ),
          subtitle: Text(
            '$hop · ${maskAccount(account.usernameOrAccount)}',
            style: const TextStyle(fontSize: 11, color: AtlasPalette.slate),
          ),
        ),
      );
    }

    for (final String id in radius.directAccountIds) {
      addAccount(id, '一跳');
    }
    for (final String id in radius.secondaryAccountIds) {
      addAccount(id, '二跳');
    }
    if (rows.isEmpty) {
      rows.add(
        const Text(
          '该通行证暂无关联小号',
          style: TextStyle(fontSize: 13, color: AtlasPalette.slate),
        ),
      );
    }
    return rows;
  }

  Future<void> _openPassportEditor({PassportRow? passport}) async {
    await showPassportEditor(context, ref, passport: passport);
  }

  Future<void> _openMigration(
    ConstellationGraph graph,
    PassportRow passport,
  ) async {
    final ConstellationRepository? repository = ref.read(
      constellationRepositoryProvider,
    );
    if (repository == null) return;
    if (passport.migrationStatus != MigrationStatus.migrating.dbValue) {
      await repository.setMigrationStatus(
        passport.id,
        MigrationStatus.migrating,
      );
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AtlasPalette.canvas,
      builder: (BuildContext context) =>
          _MigrationSheet(passportId: passport.id),
    );
  }

  Future<void> _openBindAccounts(
    ConstellationGraph graph,
    PassportRow passport,
  ) async {
    final ConstellationRepository? repository = ref.read(
      constellationRepositoryProvider,
    );
    if (repository == null) return;

    final List<({String id, String label, String accountId})> candidates =
        <({String id, String label, String accountId})>[];
    for (final WalletGroup group in graph.groups) {
      for (final AccountEntryRow account in group.accounts) {
        final bool linked = graph.links.any(
          (AccountPassportLinkRow link) =>
              link.accountEntryId == account.id &&
              link.passportId == passport.id,
        );
        if (linked) continue;
        candidates.add((
          id: account.id,
          label: '${group.group.appName} · ${account.accountAlias}',
          accountId: account.id,
        ));
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AtlasPalette.canvas,
      builder: (BuildContext context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(
                  '把哪个小号绑定到 ${passport.displayName}？',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Expanded(
                child: candidates.isEmpty
                    ? const Center(
                        child: Text(
                          '所有小号都已绑定',
                          style: TextStyle(color: AtlasPalette.slate),
                        ),
                      )
                    : ListView.builder(
                        itemCount: candidates.length,
                        itemBuilder: (BuildContext context, int index) {
                          final candidate = candidates[index];
                          return ListTile(
                            title: Text(candidate.label),
                            onTap: () async {
                              await repository.linkAccount(
                                accountId: candidate.accountId,
                                passportId: passport.id,
                              );
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeletePassport(PassportRow passport) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('删除通行证？'),
        content: Text('「${passport.displayName}」的关联边会一并删除，账号本身保留。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              '删除',
              style: TextStyle(color: AtlasPalette.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref
        .read(constellationRepositoryProvider)
        ?.deletePassport(passport.id);
    if (mounted) setState(() => _selectedPassportId = null);
  }
}

class _PassportPanel extends StatelessWidget {
  const _PassportPanel({
    required this.passport,
    required this.graph,
    required this.onClose,
    required this.onMigrate,
    required this.onEdit,
    required this.onBind,
    required this.onDelete,
  });

  final PassportRow passport;
  final ConstellationGraph graph;
  final VoidCallback onClose;
  final VoidCallback onMigrate;
  final VoidCallback onEdit;
  final VoidCallback onBind;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final PassportType type = PassportType.fromDb(passport.passportType);
    final MigrationStatus status = MigrationStatus.fromDb(
      passport.migrationStatus,
    );
    final int count = graph.directAccountCount(passport.id);

    return LiquidGlassCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      focused: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: type.color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  passport.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close, size: 18),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          Text(
            '${type.label} · ${maskAccount(passport.identifierValue)} · $count 个小号',
            style: const TextStyle(fontSize: 12, color: AtlasPalette.slate),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              _StatusChip(status: status),
              if (passport.is2faProtected == 1)
                const _StatusChipText(text: '已开 2FA', color: AtlasPalette.mint)
              else
                const _StatusChipText(
                  text: '未开 2FA',
                  color: AtlasPalette.amber,
                ),
              if (graph.isSinglePointOfFailure(passport))
                const _StatusChipText(
                  text: '高风险单点',
                  color: AtlasPalette.danger,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: onMigrate,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    backgroundColor: AtlasPalette.amber,
                  ),
                  child: const Text('换号核销'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onBind,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                  ),
                  child: const Text('绑定小号'),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (String value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (BuildContext context) =>
                    const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(value: 'edit', child: Text('编辑')),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(
                          '删除',
                          style: TextStyle(color: AtlasPalette.danger),
                        ),
                      ),
                    ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final MigrationStatus status;

  @override
  Widget build(BuildContext context) {
    final (String, Color) info = switch (status) {
      MigrationStatus.active => ('正常', AtlasPalette.accent),
      MigrationStatus.migrating => ('待迁移', AtlasPalette.amber),
      MigrationStatus.archived => ('已归档', AtlasPalette.slate),
    };
    return _StatusChipText(text: info.$1, color: info.$2);
  }
}

class _StatusChipText extends StatelessWidget {
  const _StatusChipText({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _MigrationSheet extends ConsumerWidget {
  const _MigrationSheet({required this.passportId});

  final String passportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ConstellationGraph> async = ref.watch(
      constellationGraphProvider,
    );
    return async.when(
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (Object error, StackTrace stack) =>
          const SizedBox(height: 160, child: Center(child: Text('加载失败'))),
      data: (ConstellationGraph graph) {
        final List<AccountPassportLinkRow> links =
            graph.linksByPassport[passportId] ??
            const <AccountPassportLinkRow>[];
        final int done = links
            .where((AccountPassportLinkRow l) => l.isUnlinked == 1)
            .length;
        final PassportRow? passport = graph.passports
            .where((PassportRow item) => item.id == passportId)
            .firstOrNull;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('换号核销清单', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '已完成 $done / ${links.length}，勾选后连线由琥珀金转为薄荷青',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AtlasPalette.slate,
                  ),
                ),
                const SizedBox(height: 10),
                if (links.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      '该通行证还没有绑定任何小号',
                      style: TextStyle(color: AtlasPalette.slate),
                    ),
                  )
                else
                  ...links.map((AccountPassportLinkRow link) {
                    final AccountEntryRow? account =
                        graph.accountsById[link.accountEntryId];
                    final AppGroupRow? group =
                        graph.groupsByAccountId[link.accountEntryId];
                    final RelationType relation = RelationType.fromDb(
                      link.relationType,
                    );
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: link.isUnlinked == 1,
                      onChanged: (bool? value) {
                        if (value == null) return;
                        ref
                            .read(constellationRepositoryProvider)
                            ?.setLinkUnlinked(link.id, value);
                      },
                      title: Text(
                        '${group?.appName ?? '未知应用'} · ${account?.accountAlias ?? ''}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(
                        relation.label,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AtlasPalette.slate,
                        ),
                      ),
                    );
                  }),
                if (links.isNotEmpty && done == links.length) ...<Widget>[
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: passport == null
                        ? null
                        : () async {
                            await ref
                                .read(constellationRepositoryProvider)
                                ?.setMigrationStatus(
                                  passport.id,
                                  MigrationStatus.archived,
                                );
                            if (context.mounted) Navigator.of(context).pop();
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AtlasPalette.mint,
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('全部核销完成，归档该通行证'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyConstellation extends StatelessWidget {
  const _EmptyConstellation();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          '星图会在你添加应用卡片与通行证后自动出现',
          textAlign: TextAlign.center,
          style: TextStyle(color: AtlasPalette.slate, fontSize: 13),
        ),
      ),
    );
  }
}
