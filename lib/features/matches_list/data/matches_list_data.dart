import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/error/failures.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/network/dio_client.dart';
import '../domain/matches_list_domain.dart';

class MatchModel extends MatchSummary {
  const MatchModel({
    required super.id,
    required super.competitionName,
    required super.homeTeam,
    required super.awayTeam,
    required super.status,
    required super.utcDate,
    required super.homeScore,
    required super.awayScore,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    try {
      final competition = json['competition'];
      final homeTeam = json['homeTeam'];
      final awayTeam = json['awayTeam'];
      final score = json['score'];

      if (competition is! Map ||
          homeTeam is! Map ||
          awayTeam is! Map ||
          score is! Map) {
        throw const FormatException('JSON de partido inesperado');
      }

      final fullTime = score['fullTime'];
      if (fullTime is! Map) {
        throw const FormatException('Marcador fullTime inesperado');
      }

      final id = json['id'];
      final competitionName = competition['name'];
      final homeTeamName = homeTeam['name'];
      final awayTeamName = awayTeam['name'];
      final status = json['status'];
      final utcDateText = json['utcDate'];

      if (id is! int ||
          competitionName is! String ||
          homeTeamName is! String ||
          awayTeamName is! String ||
          status is! String ||
          utcDateText is! String) {
        throw const FormatException('Campos obligatorios ausentes o inválidos');
      }

      final utcDate = DateTime.parse(utcDateText);
      final homeScore = _nullableInt(fullTime['home']);
      final awayScore = _nullableInt(fullTime['away']);

      return MatchModel(
        id: id,
        competitionName: competitionName,
        homeTeam: homeTeamName,
        awayTeam: awayTeamName,
        status: status,
        utcDate: utcDate,
        homeScore: homeScore,
        awayScore: awayScore,
      );
    } on FormatException {
      rethrow;
    } on TypeError {
      rethrow;
    } catch (error) {
      throw FormatException('No se pudo interpretar el partido: $error');
    }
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

class MatchesRemoteDataSource {
  MatchesRemoteDataSource({DioClient? client})
    : _dio = (client ?? DioClient()).dio;

  final Dio _dio;

  Future<List<MatchModel>> getMatches({
    required String dateFrom,
    required String dateTo,
  }) async {
    final response = await _dio.get(
      '/matches',
      queryParameters: {'dateFrom': dateFrom, 'dateTo': dateTo},
    );

    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Respuesta inesperada de la API');
    }

    final matches = data['matches'];
    if (matches is! List) {
      throw const FormatException('La lista de partidos no está disponible');
    }

    return matches.map((dynamic match) {
      if (match is! Map) {
        throw const FormatException('Partido con formato inesperado');
      }
      return MatchModel.fromJson(Map<String, dynamic>.from(match));
    }).toList();
  }

  Future<List<MatchModel>> fetchMatches({
    required String dateFrom,
    required String dateTo,
  }) {
    return getMatches(dateFrom: dateFrom, dateTo: dateTo);
  }
}

class MatchesRepositoryImpl implements MatchesRepository {
  MatchesRepositoryImpl({MatchesRemoteDataSource? dataSource})
    : _dataSource = dataSource ?? MatchesRemoteDataSource();

  final MatchesRemoteDataSource _dataSource;

  @override
  Future<List<MatchSummary>> getMatchesByDate(DateTime day) async {
    final dateFrom = day.subtract(const Duration(days: 1));
    final dateTo = day.add(const Duration(days: 2));

    try {
      final models = await _dataSource.getMatches(
        dateFrom: _formatDate(dateFrom),
        dateTo: _formatDate(dateTo),
      );

      final matches = models.where((match) {
        final localDate = match.utcDate.toLocal();
        return localDate.year == day.year &&
            localDate.month == day.month &&
            localDate.day == day.day;
      }).toList();

      matches.sort((a, b) => a.utcDate.compareTo(b.utcDate));
      return matches;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final errorDetail = error.error is Failure
          ? (error.error as Failure).message
          : (error.message ?? error.toString());
      logApiError(
        feature: 'MatchesList',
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
        feature: 'MatchesList',
        type: 'FormatException',
        statusCode: null,
        detail: error.message,
      );
      throw const Failure.invalidResponse();
    } on TypeError catch (error) {
      logApiError(
        feature: 'MatchesList',
        type: 'TypeError',
        statusCode: null,
        detail: error.toString(),
      );
      throw const Failure.invalidResponse();
    } catch (error) {
      logApiError(
        feature: 'MatchesList',
        type: error.runtimeType.toString(),
        statusCode: null,
        detail: error.toString(),
      );
      throw const Failure.server();
    }
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
