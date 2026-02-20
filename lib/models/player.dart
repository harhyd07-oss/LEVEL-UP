class Player {
  int level;
  int xp;
  int xpToNextLevel;

  Player({this.level = 1, this.xp = 0, this.xpToNextLevel = 100});

  bool addXp(int amount) {
    xp += amount;

    if (xp >= xpToNextLevel) {
      xp -= xpToNextLevel;
      level++;
      xpToNextLevel = (xpToNextLevel * 1.2).round();
      return true;
    }

    return false;
  }

  Map<String, dynamic> toMap() {
    return {'level': level, 'xp': xp, 'xpToNextLevel': xpToNextLevel};
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      level: map['level'] ?? 1,
      xp: map['xp'] ?? 0,
      xpToNextLevel: map['xpToNextLevel'] ?? 100,
    );
  }
}
