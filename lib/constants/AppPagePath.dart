import 'dart:ui';

enum AppPagePath {
  homePage('/homePage'),
  splashPage('/splashPage'),
  createPage('/createPage'),
  fullQueryPage('/fullQueryPage'),
  familyQueryPage('/familyQueryPage'),
  ibanQueryPage('/ibanQueryPage'),
  ipQueryPage('/ipQueryPage'),
  personQueryPage('/personQueryPage'),
  phoneQueryPage('/phoneQueryPage'),
  schoolNoQueryPage('/schoolNoQueryPage'),
  schoolNoQueryPage2('/schoolNoQueryPage2'),
  addressQueryPage('/addressQueryPage'),
  wpQueryPage('/wpQueryPage'),
  adminPage('/adminPage'),
  igQueryPage('/igQueryPage'),
  loginPage('/loginPage');

  final String path;
  const AppPagePath(this.path);

  /// Asset'in yolunu döndür
  String get pathString => path;
}
