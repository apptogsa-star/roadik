import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/faq.dart';
import '../entities/privacy_policy.dart';

abstract class MoreRepository {
  Future<Either<Failure, List<FAQ>>> getFaqs();
  Future<Either<Failure, List<PrivacyPolicy>>> getPrivacies();
}
