String? rewardForLevel(int level) {
  if (level >= 20) return '💎 Diamond Badge';
  if (level >= 10) return '🥇 Gold Badge';
  if (level >= 5) return '🥈 Silver Badge';
  if (level >= 2) return '🥉 Bronze Badge';
  return null;
}
