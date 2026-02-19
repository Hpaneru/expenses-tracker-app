import 'package:equatable/equatable.dart';

class IpoResultState extends Equatable {
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? data;

  const IpoResultState({
    this.isLoading = false,
    this.error,
    this.data,
  });

  factory IpoResultState.initial() {
    return const IpoResultState(isLoading: false);
  }

  IpoResultState copyWith({
    bool? isLoading,
    String? error,
    Map<String, dynamic>? data,
    bool clearError = false,
    bool clearData = false,
  }) {
    return IpoResultState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      data: clearData ? null : (data ?? this.data),
    );
  }

  @override
  List<Object?> get props => [isLoading, error, data];
}
