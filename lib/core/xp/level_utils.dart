int xpRequiredForLevel(int level) {
  const baseXP = 100;
  const increment = 50;

  return baseXP + (level - 1) * increment;
}

int totalXpToReachLevel(int level) {
  int total = 0;
  for (int i = 1; i < level; i++) {
    total += xpRequiredForLevel(i);
  }
  return total;
}

int calculateLevel(int xp) {
  int level = 1;

  while (xp >= totalXpToReachLevel(level + 1)) {
    level++;
  }

  return level;
}

int xpForNextLevel(int xp) {
  final level = calculateLevel(xp);
  final nextLevelXp = totalXpToReachLevel(level + 1);
  return nextLevelXp - xp;
}
