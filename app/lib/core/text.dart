final _before = RegExp(r' (?=[?!:;»€%])');

/// Espaces insécables du français : « ? », « ! » et « » » ne se retrouvent jamais seuls en début de ligne.
String nbsp(String s) => s.replaceAll(_before, '\u00A0').replaceAll('« ', '«\u00A0');
