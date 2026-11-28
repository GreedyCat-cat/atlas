/// 平行金库标识。
///
/// * [primary]：用户主金库，位于 `atlas_vault.db`；
/// * [decoy]：胁迫伪装金库，位于 `atlas_decoy.db`。
///
/// 两者除文件名与密钥外完全对等：表结构、交互、备份格式、快照策略均一致。
enum VaultKind {
  primary,
  decoy;

  String get databaseFileName => switch (this) {
    VaultKind.primary => 'atlas_vault.db',
    VaultKind.decoy => 'atlas_vault_2.db',
  };

  String get envelopeFileName => switch (this) {
    VaultKind.primary => 'atlas_vault.key',
    VaultKind.decoy => 'atlas_vault_2.key',
  };

  /// 界面与系统弹窗中永不区分主库/伪装库，避免任何形式的暴露。
  String get neutralLabel => 'Atlas 金库';

  static VaultKind? fromName(String name) {
    for (final kind in VaultKind.values) {
      if (kind.name == name) return kind;
    }
    return null;
  }
}
