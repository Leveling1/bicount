part of 'home_wallet_transition.dart';

/// Share of the width a forward drag must reach, once the wallets are fully
/// open, before the next page (Analysis) starts following the finger.
const _nextTabStart = .02;

/// Share of the width past which releasing carries on to the next page.
const _nextTabPull = .32;

extension _HomeWalletDrag on _HomeWalletTransitionState {
  /// [delta] is the drag in widths, positive toward the next page.
  void _dragUpdate(double delta) {
    if (!_dragging) return;
    if (_pullingNext) {
      _pull = (_pull + delta).clamp(0.0, 1.0);
      _animation.value = 1 - _pull;
      return;
    }
    var move = delta;
    if (_open && _position >= 1) {
      // Past the open wallets there is nothing to reveal: the next page
      // slides in under the finger instead.
      final pull = _pull + delta;
      _pull = math.max(0.0, pull);
      move = math.min(0.0, pull);
      if (_pull > _nextTabStart) {
        _beginPullNext();
        return;
      }
    }
    _position = (_position + move).clamp(0.0, 1.0);
    if (_ready) _animation.value = _position;
  }

  /// Hands the scene to the direct slide, driven by the finger.
  void _beginPullNext() {
    _updateScene(() {
      _pullingNext = true;
      _directTab = 1;
      _animation.stop();
      _animation.value = 1 - _pull;
      _paths = [];
      _movingIds = const {};
      _ready = _measuring = false;
    });
    widget.onSelectCoveredTab(1);
  }

  /// [velocity] is positive toward the next page.
  void _dragEnd(double velocity) {
    if (_pullingNext) {
      _finishDirect(
        complete: velocity > 500 || (velocity >= -500 && _pull > _nextTabPull),
      );
      return;
    }
    if (!_dragging) return;
    _pull = 0;
    _go(
      velocity > 500 || (velocity >= -500 && _position > (_open ? .68 : .32)),
    );
  }

  void _dragCancel() {
    if (_pullingNext) {
      _finishDirect(complete: false);
      return;
    }
    _pull = 0;
    if (_dragging) _go(_open);
  }

  /// Settles the direct slide: [complete] lands on the new tab, otherwise it
  /// returns to the open wallets and restores the first tab.
  Future<void> _finishDirect({required bool complete}) async {
    final target = complete ? 0.0 : 1.0;
    _pullingNext = false;
    _dragging = false;
    _pull = 0;
    try {
      await _animation
          .animateTo(
            target,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Duration(
                    milliseconds: math.max(
                      130,
                      (380 * (_animation.value - target).abs()).round(),
                    ),
                  ),
            curve: Curves.easeOutCubic,
          )
          .orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    if (!complete) widget.onSelectCoveredTab(0);
    _updateScene(() {
      _directTab = null;
      if (complete) _showWallet = _open = false;
    });
  }
}
