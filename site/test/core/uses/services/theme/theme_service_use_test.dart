import 'package:kitsune_site/core/core.dart';
import 'package:test/test.dart';

/// Where nothing is kept, which is what happens outside a browser and in one
/// whose reader does not allow it.
void main() {
  final theme = ThemeServiceUse();

  test('what cannot be kept is a failure, never an exception (R19)', () {
    bool isInfrastructure(ResponseRule<Object?> response) => response.resolve(
      onSuccess: (_, _) => false,
      onFailure: (failure) => failure is InfrastructureFailuresResponseRule,
    );
    expect(isInfrastructure(theme.chosen()), isTrue);
    expect(isInfrastructure(theme.choose(ThemeDataRule.dark)), isTrue);
  });

  test('how a page asks for it needs no browser', () {
    expect(
      theme.beforeLoading().resolve(
        onSuccess: (expression, _) => expression,
        onFailure: (_) => null,
      ),
      'localStorage.getItem("kitsune-theme")',
    );
  });
}
