import 'package:flutter/material.dart';

/// Centralized radii, spacing, and elevation constants matching Hyperlocal Pulse.
class AppDimensions {
  AppDimensions._();

  // Border Radii
  static const double radiusSm = 4.0;
  static const double radiusDefault = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusFull = 9999.0;

  static const BorderRadius roundedSm =
      BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius roundedDefault =
      BorderRadius.all(Radius.circular(radiusDefault));
  static const BorderRadius roundedMd =
      BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius roundedLg =
      BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius roundedXl =
      BorderRadius.all(Radius.circular(radiusXl));
  static const BorderRadius roundedFull =
      BorderRadius.all(Radius.circular(radiusFull));

  // Spacing & Padding
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double margin = 16.0;
  static const double spaceLg = 16.0;
  static const double marginLg = 20.0;
  static const double spaceXl = 24.0;

  // Subtle Elevation Shadows
  static const List<BoxShadow> shadowCard = [
    BoxShadow(
      color: Color.fromRGBO(28, 28, 28, 0.04),
      offset: Offset(0, 2),
      blurRadius: 8,
      spreadRadius: -2,
    ),
    BoxShadow(
      color: Color.fromRGBO(28, 28, 28, 0.02),
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
  ];
}
