import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/language.dart';
import 'package:wisetalk/data/problem.dart';

void main() {
  test('sign-in problems have sentences of their own', () {
    final texts = appTexts;
    String text(String key) => problemText(texts, {'key': key}, 'english');
    expect(text('signed_out_by_provider'), texts.problemSignedOutByProvider);
    expect(text('disabled'), texts.signInErrorDisabled);
    expect(text('service_account'), texts.problemServiceAccount);
    expect(text('unavailable'), texts.problemSignInUnavailable);
    expect(text('linked_elsewhere'), texts.signInErrorLinkedElsewhere);
    expect(text('link_needs_account'), texts.signInErrorLinkNeedsAccount);
    expect(text('last_identity'), texts.problemLastIdentity);
    expect(text('merge_banned'), 'english');
    expect(
      problemText(texts, null, 'english', code: 'unavailable'),
      texts.problemUnavailable,
    );
  });
}
