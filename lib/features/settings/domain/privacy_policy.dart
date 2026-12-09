/// Base URL of the public privacy policy (the `habloom-site` repository,
/// served by GitHub Pages).
const String privacyPolicyBaseUrl =
    'https://matheusm-luz.github.io/habloom-site/privacy/';

/// The privacy policy page for [languageCode]: the pt-BR page for `pt`, the
/// en-US page for every other language.
Uri privacyPolicyUrl(String languageCode) => languageCode == 'pt'
    ? Uri.parse(privacyPolicyBaseUrl)
    : Uri.parse('${privacyPolicyBaseUrl}en/');
