import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:flutter/material.dart';

String localizeRuntimeMessage(BuildContext context, String message) {
  final normalized = message.trim();

  switch (normalized) {
    case 'Unable to read this invitation.':
      return context.l10n.friendUnableToReadInvite;
    case 'This invitation was not found.':
      return context.l10n.friendInvitationNotFound;
    case 'Connect to the internet to load this invitation.':
      return context.l10n.friendInvitationPreviewOnlineRequired;
    case 'Connect to the internet to accept this invitation.':
      return context.l10n.friendInvitationAcceptOnlineRequired;
    case 'Connect to the internet to reject this invitation.':
      return context.l10n.friendInvitationRejectOnlineRequired;
    case 'Sign in to accept this invitation.':
      return context.l10n.friendInvitationAcceptSignInRequired;
    case 'Sign in to reject this invitation.':
      return context.l10n.friendInvitationRejectSignInRequired;
    case 'Unable to load this invitation right now.':
      return context.l10n.friendInvitationLoadFailed;
    case 'Unable to accept this invitation right now.':
      return context.l10n.friendInvitationAcceptFailed;
    case 'Unable to reject this invitation right now.':
      return context.l10n.friendInvitationRejectFailed;
    case 'Invitation ready to share.':
      return context.l10n.friendInvitationReady;
    case 'Invitation accepted.':
      return context.l10n.friendInvitationAccepted;
    case 'Invitation rejected.':
      return context.l10n.friendInvitationRejected;
    case 'Invitation link copied.':
      return context.l10n.friendInvitationLinkCopied;
    case 'This beneficiary is already in the split.':
      return context.l10n.transactionDuplicateBeneficiary;
    case 'Add at least one beneficiary.':
      return context.l10n.transactionAddAtLeastOneBeneficiary;
    case 'Enter a valid amount.':
      return context.l10n.transactionEnterValidAmount;
    case 'Enter a valid total amount to preview the split.':
      return context.l10n.transactionPreviewEnterValidTotal;
    case 'Debt creation supports one beneficiary only.':
      return context.l10n.transactionDebtSingleBeneficiaryOnly;
    case 'Debt due date is required.':
      return context.l10n.transactionDebtDueDateRequired;
    case 'Debt not found.':
      return context.l10n.debtNotFound;
    case 'Enter a valid repayment amount.':
      return context.l10n.debtRepaymentAmountInvalid;
    case 'Repayment amount cannot exceed the remaining balance.':
      return context.l10n.debtRepaymentAmountTooHigh;
    case 'Only the lender can confirm received repayments.':
      return context.l10n.debtOnlyLenderCanRecord;
    case 'Only the creator can update this debt for now.':
      return context.l10n.debtOnlyCreatorCanUpdate;
    case 'Only the creator can delete this debt for now.':
      return context.l10n.debtOnlyCreatorCanDelete;
    case 'Expected repayment amount cannot be lower than the amount already repaid.':
      return context.l10n.debtExpectedAmountTooLow;
    case 'This debt has repayments recorded by someone else.':
      return context.l10n.debtConvertForeignRepayments;
    case 'Debt repayments can only be managed from the debts screen.':
      return context.l10n.debtRepaymentManageFromDebtScreen;
    case 'Unable to save this friend right now.':
    case 'An error occurred while saving your new friend.':
      return context.l10n.runtimeFriendSaveFailed;
    case 'Sign in to separate these accounts.':
      return context.l10n.runtimeFriendUnlinkSignInRequired;
    case 'Connect to the internet to separate these accounts.':
      return context.l10n.runtimeFriendUnlinkOnlineRequired;
    case 'Unable to separate these accounts right now.':
      return context.l10n.runtimeFriendUnlinkFailed;
    case 'This profile is not linked to an account.':
      return context.l10n.runtimeFriendNotLinked;
    case 'Sign in to delete this profile.':
      return context.l10n.runtimeFriendDeleteSignInRequired;
    case 'Separate the two accounts before deleting this profile.':
      return context.l10n.runtimeFriendDeleteLinkedBlocked;
    case 'Unable to delete this profile right now.':
      return context.l10n.runtimeFriendDeleteFailed;
    case 'The transaction could not be saved.':
      return context.l10n.runtimeTransactionSaveFailed;
    case 'Unable to delete this transaction right now.':
      return context.l10n.runtimeTransactionDeleteFailed;
    case 'Unable to update this transaction right now.':
      return context.l10n.runtimeTransactionUpdateFailed;
    case 'Unable to delete this subscription right now.':
      return context.l10n.runtimeSubscriptionDeleteFailed;
    case 'Unable to save this subscription right now.':
      return context.l10n.runtimeSubscriptionSaveFailed;
    case 'Unable to update this subscription right now.':
      return context.l10n.runtimeSubscriptionUnsubscribeFailed;
    case 'Unable to update this recurring plan right now.':
      return context.l10n.runtimeRecurringPlanUpdateFailed;
    case 'Unable to stop this recurring plan right now.':
      return context.l10n.runtimeRecurringPlanTerminateFailed;
    case 'Unable to delete this recurring plan right now.':
      return context.l10n.runtimeRecurringPlanDeleteFailed;
    case 'Unable to delete this account funding right now.':
      return context.l10n.runtimeAccountFundingDeleteFailed;
    case 'Unable to save this account funding right now.':
    case 'Unable to update this account funding right now.':
      return context.l10n.runtimeAccountFundingSaveFailed;
    case 'Unable to confirm this recurring salary right now.':
      return context.l10n.runtimeRecurringSalaryConfirmFailed;
    case 'Unable to update this recurring salary right now.':
      return context.l10n.runtimeRecurringSalaryUpdateFailed;
    case 'Unable to confirm this salary payment right now.':
      return context.l10n.runtimeSalaryConfirmFailed;
    case 'Unable to update this salary tracking right now.':
      return context.l10n.runtimeSalaryTrackingSaveFailed;
    case 'Unable to save your profile right now.':
      return context.l10n.runtimeProfileSaveFailed;
    case 'Unable to load the exchange rate for this record date.':
    case 'Unable to load the latest exchange rates right now.':
      return context.l10n.runtimeCurrencyRateLoadFailed;
    case 'Connect to update this reference currency first.':
      return context.l10n.runtimeCurrencyOnlineSelectionRequired;
    case 'Unable to request Bicount Pro right now.':
      return context.l10n.runtimeProRequestFailed;
    case 'Unable to delete your account right now.':
      return context.l10n.runtimeDeleteAccountFailed;
    case 'An unexpected error occurred.':
    case 'Authentication failure':
    case 'uknown failure':
      return context.l10n.runtimeUnexpectedError;
    case 'Enter an amount greater than zero.':
      return context.l10n.validationAmountGreaterThanZero;
    case 'Every beneficiary needs a percentage greater than zero.':
      return context.l10n.runtimeSplitPercentagePositive;
    case 'Percentages must add up to 100%.':
      return context.l10n.runtimeSplitPercentagesTotal;
    case 'Every beneficiary needs an amount greater than zero.':
      return context.l10n.runtimeSplitAmountPositive;
    case 'The split does not match the total amount. Check the individual amounts.':
      return context.l10n.runtimeSplitMismatch;
    case 'Edit this transaction with one beneficiary only.':
      return context.l10n.transactionEditSingleBeneficiaryOnly;
    case 'An error occurred during the sign in.':
    case 'Sign in failed':
    case 'Exception: Sign in failed':
      return context.l10n.authGenericSignInError;
    case 'An error occurred during registration.':
    case 'Sign up failed':
    case 'Exception: Sign up failed':
      return context.l10n.authGenericSignUpError;
    case 'An error occurred during sign out.':
      return context.l10n.authGenericSignOutError;
    case 'Google sign-in failed.':
    case 'Echec de la connexion avec Google.':
    case 'Echec de l\'authentification avec Google':
      return context.l10n.authGoogleFailed;
    case 'No Google ID token found.':
    case 'Google did not return the email needed for Bicount.':
    case 'Aucun jeton d\'identification trouve.':
    case 'Email non fourni par Google':
      return context.l10n.authGoogleMissingEmail;
    case 'Google sign-in timed out. Please try again.':
    case 'Delai de connexion depasse. Veuillez reessayer.':
      return context.l10n.authGoogleTimeout;
    case 'Google sign-in cancelled.':
    case 'Connexion Google annulee':
      return context.l10n.authGoogleCancelled;
    case 'Token has expired or is invalid':
    case 'Token has expired':
    case 'Invalid token':
    case 'OTP expired':
    case 'Email link is invalid or has expired':
    case 'otp_expired':
    case 'invalid_otp':
      return context.l10n.authOtpInvalidOrExpired;
    case 'Email rate limit exceeded':
    case 'over_email_send_rate_limit':
      return context.l10n.authEmailRateLimit;
    case 'Unable to validate email address: invalid format':
    case 'invalid_email':
      return context.l10n.authInvalidEmailFormat;
    case 'Could not find ID Token from generated credential.':
      return context.l10n.authAppleMissingToken;
    case 'Sign in with Apple was cancelled':
    case 'AuthorizationErrorCode.canceled':
      return context.l10n.authAppleCancelled;
    case 'An error occurred while preparing your account.':
      return context.l10n.authAccountPreparationFailed;
    case 'User not found':
    case 'user_not_found':
      return context.l10n.authUserNotFound;
    case 'Session expired':
    case 'JWT expired':
    case 'session_not_found':
      return context.l10n.authSessionExpired;
  }

  final lower = normalized.toLowerCase();

  if (lower.contains('reseau') || lower.contains('network')) {
    return context.l10n.authNetworkError;
  }

  if (RegExp(
    r'for security purposes.*after\s+\d+\s+seconds?',
    caseSensitive: false,
  ).hasMatch(normalized)) {
    return context.l10n.authOtpRateLimit;
  }

  if (lower.contains('rate limit') || lower.contains('too many requests')) {
    return context.l10n.authEmailRateLimit;
  }

  if (lower.startsWith('local sign out failed')) {
    return context.l10n.authGenericSignOutError;
  }

  if (lower.startsWith('authorizationerrorcode.canceled') ||
      lower.contains('sign in with apple was cancelled')) {
    return context.l10n.authAppleCancelled;
  }

  if (normalized.startsWith('Error fetching ')) {
    return context.l10n.runtimeDataLoadFailed;
  }

  if (normalized.startsWith('Exception: ') ||
      normalized.startsWith('AuthException(') ||
      normalized.startsWith('AuthApiException(')) {
    return context.l10n.runtimeUnexpectedError;
  }

  return message;
}
