class MotivationalMessages {
  static const List<String> duringWorkout = [
    "Keep going! 💪",
    "You've got this!",
    "Perfect form!",
    "Almost there!",
    "Stay focused!",
    "Great job!",
    "Push yourself!",
    "Breathe and focus!",
    "You're doing amazing!",
    "Don't give up!",
    "Keep pushing!",
    "Show your strength!",
    "Every rep counts!",
    "Make it count!",
    "Stay strong!",
    "Power through!",
    "You're unstoppable!",
    "Champions train hard!",
    "Feel the burn!",
    "One more, you can do it!",
  ];

  static const List<String> repCompleted = [
    "Excellent rep! ✨",
    "Perfect execution! 🎯",
    "You nailed it! 🔥",
    "Outstanding! 💯",
    "Superb! ⭐",
    "Fantastic! 🌟",
    "Brilliant! 💪",
    "Keep it up! 🚀",
  ];

  static const List<String> repIncorrect = [
    "That's okay, learn and improve!",
    "Next one will be better!",
    "Focus on technique!",
    "Every rep is a learning opportunity!",
    "Stay positive, keep going!",
    "You'll get it next time!",
    "Progress over perfection!",
  ];

  static const List<String> breakTime = [
    "Take a deep breath!",
    "Recover and prepare!",
    "Rest well!",
    "Get ready for the next one!",
    "Stay focused!",
    "Hydrate if needed!",
    "Reset and refocus!",
  ];

  static const List<String> workoutComplete = [
    "Incredible work! 🏆",
    "You crushed it! 💪",
    "Amazing effort! ⚡",
    "Phenomenal! 🌟",
    "Outstanding performance! 🎯",
    "You're a champion! 👑",
    "Brilliant session! ✨",
    "Keep up the great work! 🔥",
  ];

  static String getRandomDuringWorkout() {
    return duringWorkout[(DateTime.now().millisecondsSinceEpoch ~/ 1000) % duringWorkout.length];
  }

  static String getRandomRepCompleted() {
    return repCompleted[(DateTime.now().millisecondsSinceEpoch ~/ 1000) % repCompleted.length];
  }

  static String getRandomRepIncorrect() {
    return repIncorrect[(DateTime.now().millisecondsSinceEpoch ~/ 1000) % repIncorrect.length];
  }

  static String getRandomBreakTime() {
    return breakTime[(DateTime.now().millisecondsSinceEpoch ~/ 1000) % breakTime.length];
  }

  static String getRandomWorkoutComplete() {
    return workoutComplete[(DateTime.now().millisecondsSinceEpoch ~/ 1000) % workoutComplete.length];
  }
}
