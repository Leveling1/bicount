import 'package:flutter/material.dart';

/// Marks the Wallets UI, which keeps Material's stock press feedback.
///
/// Its corners follow the app's rounded superellipse like everywhere else.
/// Only the wallet card faces, their placeholders and the shared container in
/// `home_wallet_scene.dart` keep circular corners, outside this scope.
class WalletCorners extends ThemeExtension<WalletCorners> {
  const WalletCorners();

  static bool of(BuildContext context) =>
      Theme.of(context).extension<WalletCorners>() != null;

  @override
  WalletCorners copyWith() => this;

  @override
  WalletCorners lerp(WalletCorners? other, double t) => this;
}

/// The app's corner shape. [legacy] gives the circular corners kept only by
/// wallet card faces and their placeholders.
OutlinedBorder appCornerShape({
  required BorderRadiusGeometry borderRadius,
  BorderSide side = BorderSide.none,
  bool legacy = false,
}) {
  return legacy
      ? RoundedRectangleBorder(borderRadius: borderRadius, side: side)
      : RoundedSuperellipseBorder(borderRadius: borderRadius, side: side);
}

InputBorder appInputBorder({
  required BorderRadius borderRadius,
  BorderSide borderSide = const BorderSide(),
}) {
  return ShapedInputBorder(
    shape: RoundedSuperellipseBorder(borderRadius: borderRadius),
    borderSide: borderSide,
  );
}

Decoration appCornerDecoration({
  required BorderRadius borderRadius,
  Color? color,
}) {
  return ShapeDecoration(
    color: color,
    shape: RoundedSuperellipseBorder(borderRadius: borderRadius),
  );
}
