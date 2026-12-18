const Map<int, String> conversationMarkEmojiByType = {
  1: '⭐',
  2: '📌',
  3: '🔥',
  4: '💡',
  5: '✅',
};

const Map<int, String> conversationMarkLabelByType = {
  1: '重要',
  2: '稍后处理',
  3: '紧急',
  4: '灵感',
  5: '已完成',
};

String conversationMarkEmojis(Iterable<int> marks) {
  return marks
      .map((mark) => conversationMarkEmojiByType[mark])
      .whereType<String>()
      .join();
}
