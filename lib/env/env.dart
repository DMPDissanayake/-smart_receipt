import 'package:envied/envied.dart';
part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'GITHUB_API_KEY', obfuscate: true)
  static final String githubApiKey = _Env.githubApiKey;
}
