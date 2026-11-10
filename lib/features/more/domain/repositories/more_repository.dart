import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/faq_model.dart';
import '../../data/models/privacy_policy_model.dart';

abstract class MoreRepository {
  Future<Either<Failure, List<FAQModel>>> getFaqs();
  Future<Either<Failure, List<PrivacyPolicyModel>>> getPrivacies();
}
