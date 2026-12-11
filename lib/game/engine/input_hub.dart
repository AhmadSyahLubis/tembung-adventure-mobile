import 'types.dart';

enum TouchButton {
  left,
  right,
  up,
  down,
  guard,
  punch,
  kick,
  special1,
  special2,
  special3,
  ultimate,
}

class InputHub {
  final Set<TouchButton> _held = <TouchButton>{};
  final Set<TouchButton> _pressed = <TouchButton>{};
  final List<MeleeMove> _meleeQueue = <MeleeMove>[];

  bool isHeld(TouchButton button) => _held.contains(button);

  void setButton(TouchButton button, bool down) {
    if (down && !_held.contains(button)) {
      _pressed.add(button);
      if (button == TouchButton.punch) _meleeQueue.add(MeleeMove.punch);
      if (button == TouchButton.kick) _meleeQueue.add(MeleeMove.kick);
    }
    if (down) {
      _held.add(button);
    } else {
      _held.remove(button);
    }
  }

  void tapButton(TouchButton button) {
    setButton(button, true);
    setButton(button, false);
  }

  void releaseAll() {
    _held.clear();
    _pressed.clear();
    _meleeQueue.clear();
  }

  Controls read() {
    final left = _held.contains(TouchButton.left);
    final right = _held.contains(TouchButton.right);
    final melee = List<MeleeMove>.from(_meleeQueue);
    _meleeQueue.clear();

    final controls = Controls(
      move: (right ? 1.0 : 0.0) - (left ? 1.0 : 0.0),
      crouch: _held.contains(TouchButton.down),
      guard: _held.contains(TouchButton.guard),
      jump: _pressed.contains(TouchButton.up),
      punch: _pressed.contains(TouchButton.punch),
      kick: _pressed.contains(TouchButton.kick),
      melee: melee,
      special1: _pressed.contains(TouchButton.special1),
      special2: _pressed.contains(TouchButton.special2),
      special3: _pressed.contains(TouchButton.special3),
      ultimate: _pressed.contains(TouchButton.ultimate),
    );
    _pressed.clear();
    return controls;
  }
}
