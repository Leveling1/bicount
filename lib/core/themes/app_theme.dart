import 'package:bicount/core/themes/app_corners.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/themes/app_press_theme.dart';
import 'package:bicount/core/themes/other_theme.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_gradient.dart';
import 'dropdown_chevron_theme.dart';

class AppTheme {
  static const _popupMenuTheme = PopupMenuThemeData(
    shape: RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(AppDimens.borderRadiusMedium),
      ),
    ),
  );

  static const _fabTheme = FloatingActionButtonThemeData(
    shape: RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppSizes.dp16)),
    ),
  );

  static const _datePickerShape = RoundedSuperellipseBorder(
    borderRadius: BorderRadius.all(
      Radius.circular(AppDimens.borderRadiusExtraLarge),
    ),
  );

  static const _checkboxShape = RoundedSuperellipseBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.dp2)),
  );

  static TooltipThemeData _tooltipTheme(Color color) => TooltipThemeData(
    decoration: ShapeDecoration(
      color: color,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(AppDimens.borderRadiusExtraSmall),
        ),
      ),
    ),
  );

  ///================== Light Theme ==================///
  static ThemeData get lightTheme => withAppPressFeedback(_lightTheme());
  static ThemeData get darkTheme => withAppPressFeedback(_darkTheme());

  static final _lightWalletTheme = _lightTheme();
  static final _darkWalletTheme = _darkTheme();

  /// Scopes the Wallets UI back to Material's stock press feedback. Shapes stay
  /// those of [theme], so wallet controls keep the app's rounded superellipse.
  static ThemeData walletCorners(ThemeData theme) {
    if (theme.extension<WalletCorners>() != null) return theme;
    final wallet = theme.brightness == Brightness.dark
        ? _darkWalletTheme
        : _lightWalletTheme;
    ButtonStyle shaped(ButtonStyle? stock, ButtonStyle? app) =>
        (stock ?? const ButtonStyle()).copyWith(shape: app?.shape);
    return theme.copyWith(
      extensions: [
        ...theme.extensions.values.where(
          (extension) => extension is! AppPressFeedback,
        ),
        const WalletCorners(),
      ],
      splashFactory: wallet.splashFactory,
      splashColor: wallet.splashColor,
      highlightColor: wallet.highlightColor,
      checkboxTheme: wallet.checkboxTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: shaped(
          wallet.filledButtonTheme.style,
          theme.filledButtonTheme.style,
        ),
      ),
      floatingActionButtonTheme: wallet.floatingActionButtonTheme,
      iconButtonTheme: wallet.iconButtonTheme,
      listTileTheme: wallet.listTileTheme.copyWith(
        shape: theme.listTileTheme.shape,
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: shaped(
          wallet.menuButtonTheme.style,
          theme.menuButtonTheme.style,
        ),
      ),
      switchTheme: wallet.switchTheme,
      textButtonTheme: TextButtonThemeData(
        style: shaped(
          wallet.textButtonTheme.style,
          theme.textButtonTheme.style,
        ),
      ),
      datePickerTheme: wallet.datePickerTheme,
      elevatedButtonTheme: wallet.elevatedButtonTheme,
      outlinedButtonTheme: wallet.outlinedButtonTheme,
    );
  }

  static ThemeData _lightTheme() => ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primaryColorLight,
    scaffoldBackgroundColor: AppColors.backgroundColorLight,
    iconTheme: const IconThemeData(color: AppColors.inactiveColorLight),
    popupMenuTheme: _popupMenuTheme,
    floatingActionButtonTheme: _fabTheme,
    checkboxTheme: const CheckboxThemeData(shape: _checkboxShape),
    tooltipTheme: _tooltipTheme(Colors.grey[700]!.withValues(alpha: .9)),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceColorLight,
      selectedItemColor: AppColors.surfaceColorDark,
      selectedIconTheme: IconThemeData(
        color: AppColors.surfaceColorDark,
        size: AppDimens.iconSizeMedium,
      ),
    ),

    /// Card theme light
    cardColor: AppColors.cardColorLight,

    /// Input decoration theme light
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardColorLight,
      prefixIconColor: AppColors.inactiveColorLight,
      suffixIconColor: AppColors.inactiveColorLight,
      focusColor: AppColors.primaryColorLight,
      hoverColor: AppColors.primaryColorLight,
      contentPadding: AppDimens.paddingAllSmall,
      enabledBorder: appInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        borderSide: BorderSide.none,
      ),
      border: appInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        borderSide: BorderSide.none,
      ),
      floatingLabelStyle: TextStyle(
        color: AppColors.primaryColorLight,
        fontSize: AppDimens.textSizeSmall,
        fontFamily: 'Lexend',
      ),
      hintStyle: TextStyle(
        color: AppColors.secondaryTextColorLight,
        fontSize: AppDimens.textSizeMedium,
        fontFamily: 'Lexend',
      ),
      labelStyle: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeMedium,
        fontFamily: 'Lexend',
      ),
    ),

    /// Text button theme light
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          TextStyle(color: AppColors.surfaceColorLight),
        ),
      ),
    ),

    /// Elevated button theme light
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.pressed)) {
            return Colors.grey[300]!; // light grey when pressed
          } else if (states.contains(WidgetState.hovered)) {
            return const Color.fromARGB(255, 208, 208, 208);
          }
          return AppColors.surfaceColorLight;
        }),
        elevation: WidgetStateProperty.resolveWith<double>((states) => 0.0),
        shape: WidgetStateProperty.all<OutlinedBorder>(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          ),
        ),
        foregroundColor: WidgetStateProperty.all<Color>(
          AppColors.textColorDark,
        ),
        textStyle: WidgetStateProperty.all<TextStyle>(
          TextStyle(
            color: AppColors.textColorDark,
            fontSize: AppDimens.textSizeMedium,
          ),
        ),
      ),
    ),

    /// Outlined button theme light
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.pressed)) {
            return Colors.grey[300]!; // light grey when pressed
          } else if (states.contains(WidgetState.hovered)) {
            return const Color.fromARGB(255, 208, 208, 208);
          }
          return AppColors.surfaceColorLight.withValues(alpha: 0.1);
        }),
        elevation: WidgetStateProperty.resolveWith<double>((states) => 0.0),
        shape: WidgetStateProperty.all<OutlinedBorder>(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
            side: BorderSide(
              color: AppColors.surfaceColorLight,
              width: AppSizes.dp2,
            ),
          ),
        ),
        foregroundColor: WidgetStateProperty.all<Color>(
          AppColors.surfaceColorLight,
        ),
        textStyle: WidgetStateProperty.all<TextStyle>(
          TextStyle(
            color: AppColors.surfaceColorLight,
            fontSize: AppDimens.textSizeMedium,
          ),
        ),
      ),
    ),

    /// Text theme light
    textTheme: TextTheme(
      titleSmall: TextStyle(
        color: AppColors.secondaryTextColorLight,
        fontSize: AppDimens.textSizeMedium,
      ),
      titleMedium: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeLarge,
      ),
      titleLarge: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeXXLarge,
        fontWeight: FontWeight.bold,
      ),
      bodySmall: TextStyle(
        color: AppColors.secondaryTextColorLight,
        fontSize: AppDimens.textSizeSmall,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeMedium,
      ),
      bodyLarge: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeLarge,
      ),
      headlineSmall: TextStyle(
        color: AppColors.secondaryTextColorLight,
        fontSize: AppDimens.textSizeSmall,
      ),
      headlineMedium: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeLarge,
      ),
      headlineLarge: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeExtraLarge,
      ),
    ),

    /// Date picker theme light
    datePickerTheme: DatePickerThemeData(
      shape: _datePickerShape,
      // Couleurs de base
      backgroundColor: AppColors.cardColorLight,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      elevation: 0,

      // En-tÃªte du calendrier
      headerBackgroundColor: Colors.transparent,
      headerForegroundColor: AppColors.textColorLight,
      headerHeadlineStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textColorLight,
        fontSize: AppSizes.dp28,
        height: AppDimens.calendarHeaderLineHeight,
      ),
      headerHelpStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeLarge,
      ),

      // Dividers/sÃ©parateurs
      dividerColor: AppColors.textColorLight.withValues(alpha: 0.1),

      // Style du jour aujourd'hui
      todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorLight;
        }
        return AppColors.primaryColorLight.withValues(alpha: 0.2);
      }),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return AppColors.primaryColorLight;
      }),
      todayBorder: const BorderSide(
        color: AppColors.primaryColorLight,
        width: AppDimens.thicknessThin,
      ),

      // Style du jour sÃ©lectionnÃ©
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorLight;
        }
        if (states.contains(WidgetState.disabled)) {
          return Colors.transparent;
        }
        return Colors.transparent;
      }),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textColorLight.withValues(alpha: 0.3);
        }
        return AppColors.textColorLight;
      }),

      // Style des jours au survol/focus/pressed
      dayOverlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primaryColorLight.withValues(alpha: 0.3);
        }
        if (states.contains(WidgetState.hovered)) {
          return AppColors.primaryColorLight.withValues(alpha: 0.1);
        }
        if (states.contains(WidgetState.focused)) {
          return AppColors.primaryColorLight.withValues(alpha: 0.2);
        }
        return Colors.transparent;
      }),

      // Styles de texte pour les jours
      dayStyle: const TextStyle(
        fontWeight: FontWeight.w400,
        color: AppColors.textColorLight,
      ),

      // Style des en-tÃªtes des jours
      weekdayStyle: TextStyle(
        fontSize: AppDimens.textSizeSmall,
        fontWeight: FontWeight.w500,
        color: AppColors.textColorLight.withValues(alpha: 0.7),
      ),

      // Style des annÃ©es
      yearStyle: const TextStyle(
        fontWeight: FontWeight.w400,
        color: AppColors.textColorLight,
      ),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textColorLight.withValues(alpha: 0.3);
        }
        return AppColors.textColorLight;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorLight;
        }
        return Colors.transparent;
      }),
      yearOverlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primaryColorLight.withValues(alpha: 0.3);
        }
        if (states.contains(WidgetState.hovered)) {
          return AppColors.primaryColorLight.withValues(alpha: 0.1);
        }
        if (states.contains(WidgetState.focused)) {
          return AppColors.primaryColorLight.withValues(alpha: 0.2);
        }
        return Colors.transparent;
      }),

      // Boutons de confirmation/annulation
      confirmButtonStyle: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(AppColors.primaryColorLight),
        foregroundColor: WidgetStateProperty.all(Colors.white),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontWeight: FontWeight.w500),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingMedium,
            vertical: AppDimens.paddingSmall,
          ),
        ),
        shape: WidgetStateProperty.all(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          ),
        ),
      ),
      cancelButtonStyle: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(Colors.transparent),
        foregroundColor: WidgetStateProperty.all(AppColors.primaryColorLight),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontWeight: FontWeight.w500),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingMedium,
            vertical: AppDimens.paddingSmall,
          ),
        ),
        overlayColor: WidgetStateProperty.all(
          AppColors.primaryColorLight.withValues(alpha: 0.1),
        ),
        shape: WidgetStateProperty.all(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          ),
        ),
      ),

      // Forme gÃ©nÃ©rale des Ã©lÃ©ments
      dayShape: WidgetStateProperty.all(CircleBorder()),
      yearShape: WidgetStateProperty.all(CircleBorder()),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardColorLight,
        border: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          borderSide: BorderSide(
            color: AppColors.primaryColorLight.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          borderSide: const BorderSide(
            color: AppColors.primaryColorLight,
            width: AppSizes.dp2,
          ),
        ),
        labelStyle: const TextStyle(color: AppColors.textColorLight),
        hintStyle: TextStyle(
          color: AppColors.textColorLight.withValues(alpha: 0.6),
        ),
      ),
    ),

    /// Color scheme light
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryColorLight,
      surface: AppColors.cardColorLight,
      error: AppColors.negativeColorLight,
      secondary: AppColors.positiveColorLight,
      tertiary: AppColors.inactiveColorLight,
    ),

    /// Dropdown menu theme light
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardColorLight,
        prefixIconColor: AppColors.inactiveColorLight,
        suffixIconColor: AppColors.inactiveColorLight,
        focusColor: AppColors.primaryColorLight,
        hoverColor: AppColors.primaryColorLight,
        enabledBorder: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
          borderSide: BorderSide.none,
        ),
        border: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
          borderSide: BorderSide.none,
        ),
        floatingLabelStyle: TextStyle(
          color: AppColors.textColorLight,
          fontSize: AppDimens.textSizeMedium,
          fontFamily: 'Poppins',
        ),
        contentPadding: AppDimens.paddingAllSmall,
        hintStyle: TextStyle(
          color: AppColors.inactiveColorLight,
          fontSize: AppDimens.textSizeMedium,
          fontFamily: 'Poppins',
        ),
        labelStyle: TextStyle(
          color: AppColors.textColorLight,
          fontSize: AppDimens.textSizeMedium,
          fontFamily: 'Poppins',
        ),
      ),
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.cardColorLight),
        elevation: WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          appCornerShape(
            borderRadius: BorderRadius.all(
              Radius.circular(AppDimens.radiusLarge),
            ),
          ),
        ),
        padding: WidgetStatePropertyAll(AppDimens.paddingAllSmall),
      ),
      textStyle: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeMedium,
        fontFamily: 'Poppins',
      ),
    ),

    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primaryColorLight,
      selectionColor: AppColors.primaryColorLight,
      selectionHandleColor: AppColors.primaryColorLight,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.cardColorLight,
      surfaceTintColor: Colors.transparent,
      shape: appCornerShape(
        borderRadius: BorderRadius.circular(AppDimens.radiusExtraLarge),
      ),
      titleTextStyle: TextStyle(
        color: AppColors.textColorLight,
        fontSize: AppDimens.textSizeLarge,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(
        color: AppColors.secondaryTextColorLight,
        fontSize: AppDimens.textSizeMedium,
        height: AppDimens.dialogBodyLineHeight,
      ),
    ),

    /// Switch list tile theme dark
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.backgroundColorLight;
        }
        return AppColors.backgroundColorLight;
      }),
      trackColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorLight;
        }
        return AppColors.textColorLight;
      }),
    ),

    /// Chip theme light
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.cardColorLight,
      selectedColor: AppColors.surfaceColorLight,
      disabledColor: AppColors.cardColorLight,
      secondaryLabelStyle: const TextStyle(color: AppColors.textColorDark),
      checkmarkColor: AppColors.textColorDark,
      color: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.surfaceColorLight; // Couleur sélectionné
        }
        return AppColors.cardColorLight; // Couleur non sélectionné
      }),
      shape: appCornerShape(
        borderRadius: BorderRadius.circular(AppDimens.borderRadiusMediumLarge),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingMedium,
        vertical: AppDimens.paddingSmall,
      ),
    ),

    /// Extensions light
    extensions: <ThemeExtension<dynamic>>[
      DropdownChevronTheme.defaults,
      AppGradients(
        primaryGradient: LinearGradient(
          colors: [Color(0xFFE1DFD7), Color(0xFFD4D1CC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        secondaryGradient: LinearGradient(colors: [Colors.orange, Colors.red]),
      ),
      OtherTheme(
        income: AppColors.incomeColorLight,
        expense: AppColors.expensesColorLight,
        personnalIncome: Color(0xFF2196F3),
        companyIncome: Colors.purple,
        salary: AppColors.salaryColorLight,
        equipment: AppColors.equipmentColorLight,
        service: AppColors.serviceColorLight,
        error: AppColors.errorColorLight,
        success: AppColors.successColorLight,
        analysisRevenue: AppColors.analysisRevenueColorLight,
        analysisSalary: AppColors.analysisSalaryColorLight,
        analysisExpense: AppColors.analysisExpenseColorLight,
        analysisSubscription: AppColors.analysisSubscriptionColorLight,
        analysisDebt: AppColors.analysisDebtColorLight,
        analysisRepayment: AppColors.analysisRepaymentColorLight,
        analysisOther: AppColors.analysisOtherColorLight,
      ),
    ],
  );

  ///================== Dark Theme ==================///
  static ThemeData _darkTheme() => ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryColorDark,
    scaffoldBackgroundColor: AppColors.backgroundColorDark,
    iconTheme: const IconThemeData(color: AppColors.inactiveColorDark),
    popupMenuTheme: _popupMenuTheme,
    floatingActionButtonTheme: _fabTheme,
    checkboxTheme: const CheckboxThemeData(shape: _checkboxShape),
    tooltipTheme: _tooltipTheme(Colors.white.withValues(alpha: .9)),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.black,
      selectedItemColor: AppColors.surfaceColorDark,
      selectedIconTheme: IconThemeData(
        color: AppColors.surfaceColorDark,
        size: AppDimens.iconSizeMedium,
      ),
    ),

    /// Card theme dark
    cardColor: AppColors.cardColorDark,

    /// Input theme dark
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardColorDark,
      prefixIconColor: AppColors.inactiveColorDark,
      suffixIconColor: AppColors.inactiveColorDark,
      focusColor: AppColors.primaryColorDark,
      hoverColor: AppColors.primaryColorDark,
      enabledBorder: appInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        borderSide: BorderSide.none,
      ),
      border: appInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        borderSide: BorderSide.none,
      ),
      floatingLabelStyle: TextStyle(
        color: AppColors.primaryColorDark,
        fontSize: AppDimens.textSizeMedium,
        fontFamily: 'Lexend',
      ),
      contentPadding: AppDimens.paddingAllSmall,
      hintStyle: TextStyle(
        color: AppColors.inactiveColorDark,
        fontSize: AppDimens.textSizeMedium,
        fontFamily: 'Lexend',
      ),
      labelStyle: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeMedium,
        fontFamily: 'Lexend',
      ),
    ),

    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primaryColorDark,
      selectionColor: AppColors.primaryColorDark,
      selectionHandleColor: AppColors.primaryColorDark,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.cardColorDark,
      surfaceTintColor: Colors.transparent,
      shape: appCornerShape(
        borderRadius: BorderRadius.circular(AppDimens.radiusExtraLarge),
      ),
      titleTextStyle: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeLarge,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(
        color: AppColors.secondaryTextColorDark,
        fontSize: AppDimens.textSizeMedium,
        height: AppDimens.dialogBodyLineHeight,
      ),
    ),

    /// Text button theme dark
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          TextStyle(color: AppColors.surfaceColorDark),
        ),
      ),
    ),

    /// Elevated button theme dark
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.pressed)) {
            return Colors.grey[800]!; // darker grey when pressed
          } else if (states.contains(WidgetState.hovered)) {
            return Colors.grey[700]!; // dark grey when hovered
          }
          return AppColors.surfaceColorDark;
        }),
        elevation: WidgetStateProperty.resolveWith<double>((states) => 0.0),
        shape: WidgetStateProperty.all<OutlinedBorder>(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          ),
        ),
        foregroundColor: WidgetStateProperty.all<Color>(
          AppColors.textColorLight,
        ),
        textStyle: WidgetStateProperty.all<TextStyle>(
          TextStyle(
            color: AppColors.textColorLight,
            fontSize: AppDimens.textSizeMedium,
          ),
        ),
      ),
    ),

    /// Outlined button theme light
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.pressed)) {
            return Colors.grey[800]!; // darker grey when pressed
          } else if (states.contains(WidgetState.hovered)) {
            return Colors.grey[700]!; // dark grey when hovered
          }
          return AppColors.surfaceColorDark.withValues(alpha: 0.1);
        }),
        elevation: WidgetStateProperty.resolveWith<double>((states) => 0.0),
        shape: WidgetStateProperty.all<OutlinedBorder>(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
            side: BorderSide(
              color: AppColors.surfaceColorDark,
              width: AppSizes.dp2,
            ),
          ),
        ),
        foregroundColor: WidgetStateProperty.all<Color>(
          AppColors.surfaceColorDark,
        ),
        textStyle: WidgetStateProperty.all<TextStyle>(
          TextStyle(
            color: AppColors.surfaceColorDark,
            fontSize: AppDimens.textSizeMedium,
          ),
        ),
      ),
    ),

    /// Text theme dark
    textTheme: TextTheme(
      titleSmall: TextStyle(
        color: AppColors.secondaryTextColorDark,
        fontSize: AppDimens.textSizeMedium,
      ),
      titleMedium: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeLarge,
      ),
      titleLarge: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeXXLarge,
      ),

      bodySmall: TextStyle(
        color: AppColors.secondaryTextColorDark,
        fontSize: AppDimens.textSizeSmall,
      ),
      bodyLarge: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeLarge,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeMedium,
      ),

      headlineSmall: TextStyle(
        color: AppColors.secondaryTextColorDark,
        fontSize: AppDimens.textSizeSmall,
      ),
      headlineMedium: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeExtraLarge,
      ),
      headlineLarge: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeLarge,
      ),
    ),

    /// Date picker theme dark
    datePickerTheme: DatePickerThemeData(
      shape: _datePickerShape,
      // Couleurs de base
      backgroundColor: AppColors.cardColorDark,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      elevation: 0,

      // En-tÃªte du calendrier - MODIFIÃ‰ POUR AGRANDIR
      headerBackgroundColor: Colors.transparent,
      headerForegroundColor: AppColors.textColorDark,
      headerHeadlineStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textColorDark,
        fontSize:
            AppSizes.dp28, // Taille plus grande pour une meilleure visibilitÃ©
        height: AppDimens.calendarHeaderLineHeight, // Espacement des lignes
      ),
      headerHelpStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeLarge, // AugmentÃ© aussi
      ),

      // Dividers/sÃ©parateurs
      dividerColor: AppColors.textColorDark.withValues(alpha: 0.1),

      // Style du jour aujourd'hui
      todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorDark;
        }
        return AppColors.primaryColorDark.withValues(alpha: 0.2);
      }),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return AppColors.primaryColorDark;
      }),
      todayBorder: const BorderSide(
        color: AppColors.primaryColorDark,
        width: AppDimens.thicknessThin,
      ),

      // Style du jour sÃ©lectionnÃ©
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorDark;
        }
        if (states.contains(WidgetState.disabled)) {
          return Colors.transparent;
        }
        return Colors.transparent;
      }),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textColorDark.withValues(alpha: 0.3);
        }
        return AppColors.textColorDark;
      }),

      // Style des jours au survol/focus/pressed
      dayOverlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primaryColorDark.withValues(alpha: 0.3);
        }
        if (states.contains(WidgetState.hovered)) {
          return AppColors.primaryColorDark.withValues(alpha: 0.1);
        }
        if (states.contains(WidgetState.focused)) {
          return AppColors.primaryColorDark.withValues(alpha: 0.2);
        }
        return Colors.transparent;
      }),

      // Styles de texte pour les jours
      dayStyle: const TextStyle(
        fontWeight: FontWeight.w400,
        color: AppColors.textColorDark,
      ),

      // Style des en-tÃªtes des jours de la semaine (L M M J V S D)
      weekdayStyle: TextStyle(
        fontSize: AppDimens.textSizeSmall,
        fontWeight: FontWeight.w500,
        color: AppColors.textColorDark.withValues(alpha: 0.7),
      ),

      // Style des annÃ©es dans la vue annÃ©e
      yearStyle: const TextStyle(
        fontWeight: FontWeight.w400,
        color: AppColors.textColorDark,
      ),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textColorDark.withValues(alpha: 0.3);
        }
        return AppColors.textColorDark;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorDark;
        }
        return Colors.transparent;
      }),
      yearOverlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primaryColorDark.withValues(alpha: 0.3);
        }
        if (states.contains(WidgetState.hovered)) {
          return AppColors.primaryColorDark.withValues(alpha: 0.1);
        }
        if (states.contains(WidgetState.focused)) {
          return AppColors.primaryColorDark.withValues(alpha: 0.2);
        }
        return Colors.transparent;
      }),

      // Boutons de confirmation/annulation (si utilisÃ©s)
      confirmButtonStyle: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(AppColors.primaryColorDark),
        foregroundColor: WidgetStateProperty.all(Colors.white),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontWeight: FontWeight.w500),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingMedium,
            vertical: AppDimens.paddingSmall,
          ),
        ),
        shape: WidgetStateProperty.all(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          ),
        ),
      ),
      cancelButtonStyle: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(Colors.transparent),
        foregroundColor: WidgetStateProperty.all(AppColors.primaryColorDark),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontWeight: FontWeight.w500),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingMedium,
            vertical: AppDimens.paddingSmall,
          ),
        ),
        overlayColor: WidgetStateProperty.all(
          AppColors.primaryColorDark.withValues(alpha: 0.1),
        ),
        shape: WidgetStateProperty.all(
          appCornerShape(
            borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          ),
        ),
      ),

      // Forme gÃ©nÃ©rale des Ã©lÃ©ments
      dayShape: WidgetStateProperty.all(CircleBorder()),
      yearShape: WidgetStateProperty.all(CircleBorder()),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardColorDark,
        border: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          borderSide: BorderSide(
            color: AppColors.primaryColorDark.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.borderRadiusSmall),
          borderSide: const BorderSide(
            color: AppColors.primaryColorDark,
            width: AppSizes.dp2,
          ),
        ),
        labelStyle: const TextStyle(color: AppColors.textColorDark),
        hintStyle: TextStyle(
          color: AppColors.textColorDark.withValues(alpha: 0.6),
        ),
      ),
    ),

    /// Color scheme dark
    colorScheme: ColorScheme.dark(
      primary: AppColors.primaryColorDark,
      surface: AppColors.cardColorDark,
      error: AppColors.negativeColorDark,
      secondary: AppColors.positiveColorDark,
      tertiary: AppColors.secondaryTextColorDark,
    ),

    /// Dropdown menu theme dark
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardColorDark,
        prefixIconColor: AppColors.inactiveColorDark,
        suffixIconColor: AppColors.inactiveColorDark,
        focusColor: AppColors.primaryColorDark,
        hoverColor: AppColors.primaryColorDark,
        enabledBorder: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          borderSide: BorderSide.none,
        ),
        border: appInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          borderSide: BorderSide.none,
        ),
        floatingLabelStyle: TextStyle(
          color: AppColors.textColorDark,
          fontSize: AppDimens.textSizeMedium,
          fontFamily: 'Poppins',
        ),
        contentPadding: AppDimens.paddingAllSmall,
        hintStyle: TextStyle(
          color: AppColors.inactiveColorDark,
          fontSize: AppDimens.textSizeMedium,
          fontFamily: 'Poppins',
        ),
      ),
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.cardColorDark),
        elevation: WidgetStatePropertyAll(1),
        shape: WidgetStatePropertyAll(
          appCornerShape(
            borderRadius: BorderRadius.all(
              Radius.circular(AppDimens.radiusMedium),
            ),
          ),
        ),
        // padding: WidgetStatePropertyAll(AppDimens.paddingAllSmall),
      ),
      textStyle: TextStyle(
        color: AppColors.textColorDark,
        fontSize: AppDimens.textSizeMedium,
        fontFamily: 'Poppins',
      ),
    ),

    /// Switch list tile theme dark
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.backgroundColorDark;
        }
        return AppColors.backgroundColorDark;
      }),
      trackColor: WidgetStateProperty.resolveWith<Color?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryColorDark;
        }
        return AppColors.textColorDark;
      }),
    ),

    /// Chip theme dark
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.cardColorDark,
      selectedColor: AppColors.surfaceColorDark,
      disabledColor: AppColors.cardColorDark,
      secondaryLabelStyle: const TextStyle(color: AppColors.textColorLight),
      checkmarkColor: AppColors.textColorLight,
      color: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.surfaceColorDark; // Couleur sélectionné
        }
        return AppColors.cardColorDark; // Couleur non sélectionné
      }),
      shape: appCornerShape(
        borderRadius: BorderRadius.circular(AppDimens.borderRadiusMediumLarge),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingMedium,
        vertical: AppDimens.paddingSmall,
      ),
    ),

    /// Extensions dark
    extensions: <ThemeExtension<dynamic>>[
      DropdownChevronTheme.defaults,
      AppGradients(
        primaryGradient: LinearGradient(
          colors: [Color(0XFF1E2028), Color(0XFF2B2E33)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        secondaryGradient: LinearGradient(colors: [Colors.orange, Colors.red]),
      ),
      OtherTheme(
        income: AppColors.incomeColorDark,
        expense: AppColors.expensesColorDark,
        personnalIncome: Color(0xFF2196F3),
        companyIncome: Colors.purpleAccent,
        salary: AppColors.salaryColorDark,
        equipment: AppColors.equipmentColorDark,
        service: AppColors.serviceColorDark,
        error: AppColors.errorColorDark,
        success: AppColors.successColorDark,
        analysisRevenue: AppColors.analysisRevenueColorDark,
        analysisSalary: AppColors.analysisSalaryColorDark,
        analysisExpense: AppColors.analysisExpenseColorDark,
        analysisSubscription: AppColors.analysisSubscriptionColorDark,
        analysisDebt: AppColors.analysisDebtColorDark,
        analysisRepayment: AppColors.analysisRepaymentColorDark,
        analysisOther: AppColors.analysisOtherColorDark,
      ),
    ],
  );
}
