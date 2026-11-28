import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../wallet/application/wallet_providers.dart';
import '../data/constellation_repository.dart';
import '../domain/constellation_models.dart';

final Provider<ConstellationRepository?> constellationRepositoryProvider =
    Provider<ConstellationRepository?>((Ref ref) {
      final database = ref.watch(vaultDatabaseProvider);
      final wallet = ref.watch(walletRepositoryProvider);
      if (database == null || wallet == null) return null;
      return ConstellationRepository(database, wallet);
    });

final StreamProvider<ConstellationGraph> constellationGraphProvider =
    StreamProvider<ConstellationGraph>((Ref ref) {
      final ConstellationRepository? repository = ref.watch(
        constellationRepositoryProvider,
      );
      if (repository == null) {
        return Stream<ConstellationGraph>.value(
          ConstellationGraph(
            passports: const <Never>[],
            groups: const <Never>[],
            links: const <Never>[],
          ),
        );
      }
      return repository.watchGraph();
    });
