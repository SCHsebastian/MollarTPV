import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/src/dev/seed_parser.dart';
import 'package:mollar_tpv/src/dev/seed_service.dart';

// --- Events ---

sealed class DevSeedEvent {
  const DevSeedEvent();
}

final class TemplateSeedRequested extends DevSeedEvent {
  const TemplateSeedRequested(this.assetPath);
  final String assetPath;
}

final class JsonStringSeedRequested extends DevSeedEvent {
  const JsonStringSeedRequested(this.jsonString);
  final String jsonString;
}

// --- States ---

sealed class DevSeedState {
  const DevSeedState();
}

final class DevSeedInitial extends DevSeedState {
  const DevSeedInitial();
}

final class DevSeedLoading extends DevSeedState {
  const DevSeedLoading(this.templateName);
  final String templateName;
}

final class DevSeedSuccess extends DevSeedState {
  const DevSeedSuccess();
}

final class DevSeedError extends DevSeedState {
  const DevSeedError(this.message);
  final String message;
}

// --- Bloc ---

class DevSeedBloc extends Bloc<DevSeedEvent, DevSeedState> {
  DevSeedBloc({
    required SeedService seedService,
  })  : _seedService = seedService,
        super(const DevSeedInitial()) {
    on<TemplateSeedRequested>(_onTemplateSeedRequested);
    on<JsonStringSeedRequested>(_onJsonStringSeedRequested);
  }

  final SeedService _seedService;

  Future<void> _onTemplateSeedRequested(
    TemplateSeedRequested event,
    Emitter<DevSeedState> emit,
  ) async {
    emit(const DevSeedLoading(''));
    try {
      final jsonString = await rootBundle.loadString(event.assetPath);
      await _seedFromJson(jsonString, emit);
    } on Exception catch (e) {
      emit(DevSeedError('Failed to load template: $e'));
    }
  }

  Future<void> _onJsonStringSeedRequested(
    JsonStringSeedRequested event,
    Emitter<DevSeedState> emit,
  ) async {
    emit(const DevSeedLoading('Custom JSON'));
    await _seedFromJson(event.jsonString, emit);
  }

  Future<void> _seedFromJson(
    String jsonString,
    Emitter<DevSeedState> emit,
  ) async {
    final parseResult = SeedParser.parse(jsonString);

    switch (parseResult) {
      case Left(value: final failure):
        emit(DevSeedError(failure.message));
      case Right(value: final seedData):
        emit(DevSeedLoading(seedData.templateName));
        final seedResult = await _seedService.seed(seedData);
        switch (seedResult) {
          case Left(value: final failure):
            emit(DevSeedError(failure.message));
          case Right():
            emit(const DevSeedSuccess());
        }
    }
  }
}
