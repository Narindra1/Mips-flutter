import 'package:mips/domain/domain.dart';

import '../../../common/common.dart';

/// Note une annonce de 1 à 5 étoiles (crée la note ou met à jour la précédente).
class RateAnnonceUseCase {
  final AnnonceRepository annonceRepository;

  const RateAnnonceUseCase({required this.annonceRepository});

  Future<Result<Failure, AnnonceRating>> call(int id, int note) async {
    return annonceRepository.rateAnnonce(id, note);
  }
}
