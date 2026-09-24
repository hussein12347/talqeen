part of 'quran_cubit.dart';

@immutable
sealed class QuranState {}

final class QuranInitial extends QuranState {}
final class AudioSearchLoading extends QuranState {}
final class AudioSearchDone extends QuranState {
  final AnchorResult?match;
  AudioSearchDone(this.match);
}
final class AudioSearchError extends QuranState {}
final class RecitationWordMatched extends QuranState {
  final WordMatchedEvent event;
  RecitationWordMatched(this.event);
}
final class getTadabourByPageLoading extends QuranState {}
final class getTadabourByPageDone extends QuranState {
  final List<TadabourModel> tadabourList;
  getTadabourByPageDone(this.tadabourList);
}