import 'package:dio/dio.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/dio_client.dart';
import '../domain/match_detail_domain.dart';

class MatchDetailModel extends MatchDetail {
  const MatchDetailModel({
    required super.id,
    required super.homeTeam,
    required super.awayTeam,
    required super.status,
    required super.utcDate,
    required super.homeScore,
    required super.awayScore,
    required super.competitionName,
    required super.country,
    required super.matchday,
    required super.venue,
  });

  factory MatchDetailModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final utcDateText = json['utcDate'];
    final status = json['status'];
    final homeTeam = _nestedMap(json['homeTeam']);
    final awayTeam = _nestedMap(json['awayTeam']);
    final competition = _nestedMap(json['competition']);

    if (id is! int) {
      throw const FormatException('El id del partido es obligatorio');
    }
    if (utcDateText is! String) {
      throw const FormatException('La fecha del partido es obligatoria');
    }

    final homeTeamName = homeTeam['name'];
    final awayTeamName = awayTeam['name'];
    final competitionName = competition['name'];

    if (homeTeamName is! String ||
        awayTeamName is! String ||
        competitionName is! String) {
      throw const FormatException(
        'Los nombres de equipos y competición son obligatorios',
      );
    }

    final utcDate = DateTime.parse(utcDateText);
    final area = _nestedMap(json['area']);
    final countryValue = area['name'];
    final country = countryValue is String ? countryValue : null;

    final matchdayValue = json['matchday'];
    final matchday = matchdayValue is int ? matchdayValue : null;

    final venueValue = json['venue'];
    final venue = venueValue is String && venueValue.isNotEmpty
        ? venueValue
        : null;

    final score = _nestedMap(json['score']);
    final fullTime = _nestedMap(score['fullTime']);

    return MatchDetailModel(
      id: id,
      homeTeam: homeTeamName,
      awayTeam: awayTeamName,
      status: status is String ? status : '',
      utcDate: utcDate,
      homeScore: _nullableInt(fullTime['home']),
      awayScore: _nullableInt(fullTime['away']),
      competitionName: competitionName,
      country: country,
      matchday: matchday,
      venue: venue,
    );
  }

  static Map<String, dynamic> _nestedMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  static int? _nullableInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    throw const FormatException('Marcador con formato inesperado');
  }
}

class MatchDetailRemoteDataSource {
  MatchDetailRemoteDataSource({DioClient? client})
    : _dio = (client ?? DioClient()).dio;

  final Dio _dio;

  Future<MatchDetailModel> getMatchById(int id) async {
    final response = await _dio.get('/matches/$id');
    final data = response.data;

    if (data is! Map) {
      throw const FormatException('Respuesta inesperada de la API');
    }

    return MatchDetailModel.fromJson(Map<String, dynamic>.from(data));
  }
}

class MatchDetailRepositoryImpl implements MatchDetailRepository {
  MatchDetailRepositoryImpl({MatchDetailRemoteDataSource? dataSource})
    : _dataSource = dataSource ?? MatchDetailRemoteDataSource();

  final MatchDetailRemoteDataSource _dataSource;

  @override
  Future<MatchDetail> getMatchById(int id) async {
    try {
      return await _dataSource.getMatchById(id);
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final errorDetail = error.error is Failure
          ? (error.error as Failure).message
          : (error.message ?? error.toString());
      logApiError(
        feature: 'MatchDetail',
        type: error.type.name,
        statusCode: statusCode,
        detail: errorDetail,
      );

      if (error.error is Failure) {
        throw error.error as Failure;
      }
      throw failureFromDioException(error);
    } on FormatException catch (error) {
      logApiError(
        feature: 'MatchDetail',
        type: 'FormatException',
        statusCode: null,
        detail: error.message,
      );
      throw const Failure.invalidResponse();
    } on TypeError catch (error) {
      logApiError(
        feature: 'MatchDetail',
        type: 'TypeError',
        statusCode: null,
        detail: error.toString(),
      );
      throw const Failure.invalidResponse();
    } catch (error) {
      logApiError(
        feature: 'MatchDetail',
        type: error.runtimeType.toString(),
        statusCode: null,
        detail: error.toString(),
      );
      throw const Failure.server();
    }
  }
}
