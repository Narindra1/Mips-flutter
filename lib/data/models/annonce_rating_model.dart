import 'package:mips/domain/entities/annonce_rating.dart';

/// Résumé des étoiles renvoyé par l'API :
/// - dans le détail d'une annonce (`GET /annonces/{id}`, clé `rating`) ;
/// - en réponse de `POST /annonces/{id}/rating`.
///
/// Le format exact n'étant pas figé, le parsing accepte plusieurs noms de
/// champs (moyenne, nombre de votes, note de l'utilisateur) et aussi un simple
/// nombre (moyenne seule).
class AnnonceRatingModel {
  final double average;
  final int count;
  final int? myNote;

  const AnnonceRatingModel({this.average = 0, this.count = 0, this.myNote});

  static const AnnonceRatingModel empty = AnnonceRatingModel();

  static const List<String> _averageKeys = [
    'average',
    'avg',
    'moyenne',
    'rating',
    'rate',
    'note_moyenne',
  ];
  static const List<String> _countKeys = [
    'count',
    'votes',
    'votes_count',
    'total',
    'nb_votes',
    'ratings_count',
    'nombre_votes',
  ];
  static const List<String> _myNoteKeys = [
    'user_note',
    'userNote',
    'my_note',
    'myNote',
    'user_rating',
    'mine',
    'note',
    'my_rating',
  ];

  factory AnnonceRatingModel.fromJson(dynamic raw) {
    if (raw == null) return empty;
    if (raw is num) {
      return AnnonceRatingModel(average: raw.toDouble());
    }
    if (raw is! Map) return empty;

    num? pick(List<String> keys) {
      for (final key in keys) {
        final value = raw[key];
        if (value is num) return value;
        if (value is String) {
          final parsed = num.tryParse(value.replaceAll(',', '.'));
          if (parsed != null) return parsed;
        }
      }
      return null;
    }

    final int? my = pick(_myNoteKeys)?.toInt();
    return AnnonceRatingModel(
      average: (pick(_averageKeys) ?? 0).toDouble(),
      count: (pick(_countKeys) ?? 0).toInt(),
      // 0 = « pas de note » pour l'utilisateur.
      myNote: (my != null && my >= 1 && my <= 5) ? my : null,
    );
  }

  AnnonceRating toEntity() =>
      AnnonceRating(average: average, count: count, myNote: myNote);
}
