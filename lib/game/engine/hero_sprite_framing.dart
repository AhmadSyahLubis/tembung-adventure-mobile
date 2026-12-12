import 'dart:convert';

import 'animation_helpers.dart';
import 'data.dart';
import 'melee_motion.dart';
import 'types.dart';

const heroSpriteFramingAsset = 'assets/game/fighters/framing.json';

enum HeroAnimation { idle, walk, jump, melee, skill, guard, crouch }

class HeroSpriteFraming {
  final double _jumpTransitionHeight;
  final Map<String, dynamic> _fighters;

  HeroSpriteFraming.fromJson(String json)
    : this._fromMap(jsonDecode(json) as Map<String, dynamic>);

  HeroSpriteFraming._fromMap(Map<String, dynamic> data)
    : _jumpTransitionHeight = (data['jumpTransitionHeight'] as num).toDouble(),
      _fighters = data['fighters'] as Map<String, dynamic>;

  ({double referenceHeight, double originY}) geometry(
    FighterId id,
    HeroAnimation animation,
    double textureHeight,
  ) {
    final sizes = _fighters[fighterAssetId(id)] as Map<String, dynamic>;
    final referenceHeight = animation == HeroAnimation.idle
        ? textureHeight
        : (sizes[animation.name] as num).toDouble();
    final footY = switch (animation) {
      HeroAnimation.idle => (sizes['idleBaseline'] as num).toDouble(),
      HeroAnimation.jump => (sizes['jumpBaseline'] as num).toDouble(),
      HeroAnimation.walk || HeroAnimation.skill => WALK_BASELINE,
      HeroAnimation.guard => GUARD_BASELINE,
      HeroAnimation.melee => MELEE_BASELINE,
      HeroAnimation.crouch => crouchBaseline,
    };
    return (referenceHeight: referenceHeight, originY: footY / textureHeight);
  }

  int? jumpTransitionFrame(double height) {
    if (height <= 0 || height >= _jumpTransitionHeight) return null;
    return crouchFrame(height / _jumpTransitionHeight);
  }
}
