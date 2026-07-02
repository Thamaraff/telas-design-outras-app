import 'package:flutter/foundation.dart' show kReleaseMode;

/// Defaults to test mode until production keys are explicitly injected.
/// Use:
/// `--dart-define=STRIPE_FORCE_TEST_MODE=false`
/// only after configuring the live publishable key and merchant id.
const bool kForceStripeTestMode =
    bool.fromEnvironment('STRIPE_FORCE_TEST_MODE', defaultValue: true);

bool stripeIsProdMode() => !kForceStripeTestMode && kReleaseMode;
