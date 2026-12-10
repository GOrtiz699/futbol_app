import 'package:material_ui/material_ui.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'features/match_detail/data/match_detail_data.dart';
import 'features/match_detail/domain/match_detail_domain.dart';
import 'features/matches_list/data/matches_list_data.dart';
import 'features/matches_list/domain/matches_list_domain.dart';
import 'features/matches_list/presentation/pages/matches_list_page.dart';

void main() {
  final dioClient = DioClient();
  final dataSource = MatchesRemoteDataSource(client: dioClient);
  final repository = MatchesRepositoryImpl(dataSource: dataSource);
  final detailRepository = MatchDetailRepositoryImpl(
    dataSource: MatchDetailRemoteDataSource(client: dioClient),
  );

  runApp(FutbolApp(repository: repository, detailRepository: detailRepository));
}

class FutbolApp extends StatelessWidget {
  const FutbolApp({
    super.key,
    required this.repository,
    required this.detailRepository,
  });

  final MatchesRepository repository;
  final MatchDetailRepository detailRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fútbol',
      theme: AppTheme.dark,
      home: MatchesListPage(
        repository: repository,
        detailRepository: detailRepository,
      ),
    );
  }
}
