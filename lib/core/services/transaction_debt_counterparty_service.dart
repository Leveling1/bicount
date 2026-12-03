import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/core/services/transaction_participant_identity_service.dart';
import 'package:bicount/features/debt/data/models/debt.model.dart';
import 'package:bicount/features/main/data/models/friends.model.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';

enum DebtCounterpartyRole {
  /// The current user is the borrower: the counterparty is owed money.
  lender,

  /// The current user is the lender: the counterparty owes money.
  borrower,
}

class DebtCounterparty {
  const DebtCounterparty({required this.role, required this.name});

  final DebtCounterpartyRole role;
  final String name;
}

/// Names the other side of a debt transaction, for the transaction card.
///
/// The role comes from the debt contract (lender or borrower), never from the
/// direction of the money: a repayment flows from the borrower to the lender,
/// the opposite of the principal, but both belong to the same debt.
///
/// Returns null whenever the answer is not certain, so the caller can keep
/// its default content rather than show a blank or a raw identifier.
class TransactionDebtCounterpartyService {
  const TransactionDebtCounterpartyService({
    this.identityService = const TransactionParticipantIdentityService(),
  });

  final TransactionParticipantIdentityService identityService;

  DebtCounterparty? resolve({
    required TransactionEntity transaction,
    required String currentUserId,
    required List<FriendsModel> friends,
    required List<DebtModel> debts,
  }) {
    if (!TransactionTypes.isDebtType(transaction.type)) {
      return null;
    }
    final debt = _findDebt(transaction.originId, debts);
    if (debt == null) {
      return null;
    }

    final myIds = identityService.currentUserParticipantIds(
      currentUserId: currentUserId,
      friends: friends,
    );
    final DebtCounterpartyRole role;
    final String counterpartId;
    if (myIds.contains(debt.lenderId)) {
      role = DebtCounterpartyRole.borrower;
      counterpartId = debt.borrowerId;
    } else if (myIds.contains(debt.borrowerId)) {
      role = DebtCounterpartyRole.lender;
      counterpartId = debt.lenderId;
    } else {
      return null;
    }

    final name = _nameOf(counterpartId, friends);
    if (name == null) {
      return null;
    }
    return DebtCounterparty(role: role, name: name);
  }

  DebtModel? _findDebt(String? originId, List<DebtModel> debts) {
    if (originId == null || originId.isEmpty) {
      return null;
    }
    for (final debt in debts) {
      if (debt.debtId == originId) {
        return debt;
      }
    }
    return null;
  }

  String? _nameOf(String partyId, List<FriendsModel> friends) {
    for (final friend in friends) {
      if (friend.sid == partyId || friend.uid == partyId) {
        final name = friend.username.trim();
        return name.isEmpty ? null : name;
      }
    }
    return null;
  }
}
