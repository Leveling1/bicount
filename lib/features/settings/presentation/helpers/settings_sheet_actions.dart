import 'dart:async';

import 'package:bicount/core/constants/constants.dart';
import 'package:bicount/core/localization/data/fcm_locale_sync.dart';
import 'package:bicount/core/errors/failure.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/localization/presentation/cubit/locale_cubit.dart';
import 'package:bicount/core/localization/runtime_message_localizer.dart';
import 'package:bicount/core/services/notification_helper.dart';
import 'package:bicount/core/utils/confirm_delete.dart';
import 'package:bicount/core/widgets/custom_bottom_sheet.dart';
import 'package:bicount/features/currency/domain/entities/app_currency_entity.dart';
import 'package:bicount/features/currency/presentation/bloc/currency_cubit.dart';
import 'package:bicount/features/settings/domain/entities/theme_preference.dart';
import 'package:bicount/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:bicount/features/settings/presentation/bloc/settings_event.dart';
import 'package:bicount/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:bicount/features/settings/presentation/widgets/settings_delete_account_sheet.dart';
import 'package:bicount/features/settings/presentation/widgets/settings_option_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<T?> showSettingsSheet<T>(BuildContext context, Widget child) {
  return showCustomBottomSheet<T>(
    context: context,
    minHeight: 0.8,
    color: null,
    child: child,
  );
}

void showThemeSettingsSheet(BuildContext context, ThemeState state) {
  showSettingsSheet(
    context,
    SettingsOptionSheet<AppThemePreference>(
      title: context.l10n.settingsThemeSheetTitle,
      description: context.l10n.settingsThemeSheetDescription,
      selectedValue: state.preference,
      options: AppThemePreference.values,
      labelBuilder: context.themePreferenceLabel,
      onSelected: (value) async {
        await context.read<ThemeCubit>().selectPreference(value);
      },
    ),
  );
}

void showLanguageSettingsSheet(BuildContext context, LocaleState state) {
  showSettingsSheet(
    context,
    SettingsOptionSheet<AppLocalePreference>(
      title: context.l10n.languageSheetTitle,
      description: context.l10n.settingsLanguageSheetDescription,
      selectedValue: state.preference,
      options: AppLocalePreference.values,
      labelBuilder: context.localePreferenceLabel,
      onSelected: (value) async {
        await context.read<LocaleCubit>().selectPreference(value);
        // The server writes push notifications, so it must learn the choice.
        unawaited(FcmLocaleSync.push(Supabase.instance.client));
      },
    ),
  );
}

void showCurrencySettingsSheet(
  BuildContext context,
  CurrencyState state,
  int connectionState,
) {
  showSettingsSheet(
    context,
    SettingsOptionSheet<AppCurrencyEntity>(
      title: context.l10n.settingsCurrencySheetTitle,
      description: context.l10n.settingsCurrencySheetDescription,
      selectedValue: state.config.currencyFor(
        state.config.referenceCurrencyCode,
      ),
      options: state.config.sortedCurrencies,
      labelBuilder: (value) => '${value.name} (${value.code})',
      onSelected: (value) async {
        try {
          if (connectionState == Constants.disconnected) {
            NotificationHelper.showFailureNotification(
              context,
              context.l10n.settingsCurrencyUpdatedOfflineError,
            );
            return;
          }
          await context.read<CurrencyCubit>().selectReferenceCurrency(
            value.code,
          );
          if (context.mounted) {
            NotificationHelper.showSuccessNotification(
              context,
              context.l10n.settingsCurrencyUpdatedSuccess,
            );
          }
        } catch (error) {
          final message = error is Failure ? error.message : '$error';
          if (context.mounted) {
            NotificationHelper.showFailureNotification(
              context,
              localizeRuntimeMessage(context, message),
            );
          }
        }
      },
    ),
  );
}

Future<void> confirmDeleteAccountRequest(BuildContext context) async {
  final settingsBloc = context.read<SettingsBloc>();

  confirmDelete(
    context,
    title: context.l10n.settingsDeleteConfirmTitle,
    description: context.l10n.settingsDeleteConfirmDescription,
    onConfirm: () async {
      final deleted = await showSettingsSheet<bool>(
        context,
        const SettingsDeleteAccountSheet(),
      );
      if (deleted != true) {
        return;
      }
      // The session is dropped only now. Doing it while the sheet was still
      // open rebuilt the whole route stack underneath it and left a black
      // screen.
      settingsBloc.add(const SettingsAccountDeletionFinalized());
    },
  );
}
