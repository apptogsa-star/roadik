import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/more_repository.dart';
import '../datasources/more_remote_data_source.dart';
import '../models/faq_model.dart';
import '../models/privacy_policy_model.dart';

class MoreRepositoryImpl implements MoreRepository {
  final MoreRemoteDataSource remoteDataSource;

  MoreRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<FAQModel>>> getFaqs() async {
    try {
      final faqs = await remoteDataSource.getFaqs();
      return Right(faqs);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PrivacyPolicyModel>>> getPrivacies() async {
    try {
      final policies = await remoteDataSource.getPrivacies();
      return Right(policies);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(ServerFailure(e.toString()));
    }
  }
}
