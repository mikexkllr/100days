// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConnect => 'Connect';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCopyLink => 'Copy link';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionNext => 'Continue';

  @override
  String get actionOk => 'OK';

  @override
  String get actionRemove => 'Remove';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSend => 'Send';

  @override
  String get actionSent => 'Sent';

  @override
  String get actionShare => 'Share link';

  @override
  String get addMealIdeas => 'IDEAS';

  @override
  String get addMealKcal => 'kcal per portion (optional)';

  @override
  String get addMealTitle => 'What is it?';

  @override
  String get addMealTitleMissing => 'Give it a name — or tap one of the ideas.';

  @override
  String get addMealToDiary => 'Take a photo instead';

  @override
  String adviceCutScope(int percent) {
    return 'You only hit $percent% of your days. Take a habit out instead of carrying on failing — three certain days beat five planned ones.';
  }

  @override
  String adviceHalveTarget(String emoji, String habit) {
    return '$emoji $habit is not happening. Halve the target until it sticks again.';
  }

  @override
  String get adviceInviteSomeone =>
      'You have not connected anyone yet. Going it alone is measurably harder — invite someone.';

  @override
  String adviceMilestoneAhead(
    String emoji,
    String habit,
    int days,
    String milestone,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$emoji $habit: $_temp0 until \"$milestone\".';
  }

  @override
  String adviceRaiseTarget(String emoji, String habit, int days) {
    return '$emoji $habit has been running for $days days. Raise the daily target by 20%.';
  }

  @override
  String get aiFreeExplainer =>
      'A meal photo costs about 1–2k tokens, a week\'s meal plan about 10–20k. The allowance resets on the 1st.';

  @override
  String get aiOwnKeyActive =>
      'Requests go straight from your phone to the provider. Your account\'s allowance does not apply; the provider bills you.';

  @override
  String get aiOwnKeyInvalid =>
      'That key did not work with this provider and model.';

  @override
  String get aiOwnKeyKey => 'API key';

  @override
  String get aiOwnKeyModel => 'Model';

  @override
  String get aiOwnKeyModelDefault => 'Empty: the provider\'s default';

  @override
  String get aiOwnKeyProvider => 'Provider';

  @override
  String get aiOwnKeyRemove => 'Remove key';

  @override
  String get aiOwnKeySave => 'Check and save';

  @override
  String get aiOwnKeySaved =>
      'Key works and is saved in this phone\'s keychain.';

  @override
  String get aiOwnKeySub =>
      'Use your own account at Google, Anthropic or OpenAI instead of the app\'s allowance.';

  @override
  String get aiOwnKeyTitle => 'Own API key';

  @override
  String get aiPaywallAction => 'See options';

  @override
  String get aiPaywallBody =>
      'Your free allowance starts again on the 1st. With Premium — or your own API key — you can go on right now. Everything else in the app works as before.';

  @override
  String get aiPaywallLater => 'Later';

  @override
  String get aiPaywallTitle => 'This month\'s AI is used up';

  @override
  String get aiPremiumActive => 'Premium is active. Thank you!';

  @override
  String aiPremiumBuy(String price) {
    return 'Get Premium · $price';
  }

  @override
  String aiPremiumMonthly(String price) {
    return 'Monthly · $price';
  }

  @override
  String get aiPremiumPoint1 => 'Meal photos and estimates without counting';

  @override
  String get aiPremiumPoint2 =>
      'Weekly meal plans, shopping lists and the planning chat for your household';

  @override
  String get aiPremiumPoint3 => 'A coach who writes your daily line';

  @override
  String get aiPremiumRenewal =>
      'Premium renews automatically at the price shown until you cancel. Cancel at least 24 hours before the end of a period in your App Store or Google Play account.';

  @override
  String get aiPremiumRestore => 'Restore purchase';

  @override
  String get aiPremiumSub => 'For everyday use of the AI.';

  @override
  String get aiPremiumTitle => 'Premium';

  @override
  String get aiPremiumUnavailable =>
      'Premium is not available in this store yet.';

  @override
  String aiPremiumUntil(String date) {
    return 'Premium runs until $date.';
  }

  @override
  String aiPremiumYearly(String price) {
    return 'Yearly · $price';
  }

  @override
  String aiProviderName(String provider) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'google': 'Google Gemini',
      'anthropic': 'Anthropic Claude',
      'openai': 'OpenAI',
      'other': '$provider',
    });
    return '$_temp0';
  }

  @override
  String get aiPurchaseDone => 'Premium is active.';

  @override
  String get aiPurchaseFailed => 'The purchase did not go through.';

  @override
  String get aiPurchaseNotVerified =>
      'The store did not confirm the purchase. Nothing was charged twice — try restoring later.';

  @override
  String get aiStatusFree => 'Free';

  @override
  String aiStatusOwnKey(String provider) {
    return 'Own key · $provider';
  }

  @override
  String get aiStatusPremium => 'Premium';

  @override
  String get aiTitle => 'AI & subscription';

  @override
  String aiUsage(int used, int limit) {
    return '${used}k of ${limit}k tokens this month';
  }

  @override
  String get aiUsageUnknown => 'No AI used this month yet.';

  @override
  String get aiWhatItSeesBody =>
      'Only what a feature needs, at the moment you use it: the meal you describe or photograph, your targets and preferences for a meal plan, your streak and your friends\' first names for a coach line. It goes through the app\'s gateway to Google\'s Gemini (or straight to your own provider). The app\'s server keeps only the month\'s token count.';

  @override
  String get aiWhatItSeesTitle => 'What the AI sees';

  @override
  String get appTitle => '100 Days';

  @override
  String boardMilestone(int day, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Milestone day $day in $_temp0';
  }

  @override
  String boardSummary(int done, int left) {
    return '$done done · $left to go';
  }

  @override
  String boardTitle(int days) {
    return 'Your $days days';
  }

  @override
  String cadenceEveryNDays(int days) {
    return 'Every $days days';
  }

  @override
  String get cadenceManual => 'Whenever you like';

  @override
  String cadenceWeekly(String weekday) {
    return 'Every $weekday';
  }

  @override
  String get celebrateBonusCycle => 'CYCLE';

  @override
  String get celebrateBonusEvolution => 'EVOLVED';

  @override
  String get celebrateBonusLevel => 'LEVEL UP';

  @override
  String get celebrateBonusMilestone => 'MILESTONE';

  @override
  String get celebrateBonusPerfect => 'PERFECT';

  @override
  String get celebrateBonusRecord => 'RECORD';

  @override
  String get celebrateContinue => 'Keep burning';

  @override
  String celebrateHighlightCycle(int days) {
    return 'Cycle complete: $days days';
  }

  @override
  String celebrateHighlightEvolution(String stage) {
    return 'New form: $stage';
  }

  @override
  String celebrateHighlightLevel(int level) {
    return 'Level $level reached';
  }

  @override
  String celebrateHighlightMilestone(int day) {
    return 'Milestone: day $day';
  }

  @override
  String celebrateHighlightPerfect(int xp) {
    return 'Perfect day: +$xp XP bonus';
  }

  @override
  String celebrateHighlightRecord(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days',
      one: '1 day',
    );
    return 'New record: $_temp0';
  }

  @override
  String get celebrateJackpot => 'JACKPOT!';

  @override
  String celebrateNextLevel(int level, int xp) {
    return 'Level $level in $xp XP';
  }

  @override
  String celebrateNextMilestone(int day, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Day $day in $_temp0';
  }

  @override
  String get celebrateNextUp => 'Next up';

  @override
  String get celebrateReelBonus => 'BONUS';

  @override
  String get celebrateReelStreak => 'STREAK';

  @override
  String get celebrateReelXp => 'XP TODAY';

  @override
  String get celebrateShare => 'Brag about it';

  @override
  String celebrateShareText(int streak, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '🔥 $streak days streak',
      one: '🔥 1 day streak',
    );
    return '$_temp0, day $day of my challenge. Catch me if you can.';
  }

  @override
  String get celebrateSkip => 'Tap to skip';

  @override
  String get celebrateTitle => 'DAY COMPLETE!';

  @override
  String cheerRespectStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Respect, $streak days!',
      one: 'Respect, 1 day!',
    );
    return '$_temp0';
  }

  @override
  String get coachBadgeLlm => 'AI';

  @override
  String get coachBadgeRule => 'Coach';

  @override
  String coachCelebrateGeneric(int day) {
    return '$day days in a row. That is the evidence, not the feeling.';
  }

  @override
  String get coachCelebrateHabitFormed =>
      '66 days — the average it takes for a behaviour to run automatically. You are through.';

  @override
  String coachCelebrateHundred(String tier) {
    return 'A hundred days. And now comes the part this app was built for: it does not stop here. Welcome to \"$tier\".';
  }

  @override
  String get coachCelebrateMonth =>
      '30 days. From now on you have to talk yourself into it less.';

  @override
  String get coachCelebrateWeek => 'One week. Most people stop exactly here.';

  @override
  String get coachCelebrateYear =>
      'A year. This is not a challenge any more, this is you.';

  @override
  String coachEngineModel(String model) {
    return 'AI coach · $model';
  }

  @override
  String get coachEngineRuleBased => 'Rule-based';

  @override
  String coachHeadAtStake(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days are at stake',
      one: '1 day is at stake',
    );
    return '$_temp0';
  }

  @override
  String coachHeadCelebrate(int day) {
    return 'Day $day 🎉';
  }

  @override
  String coachHeadDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String get coachHeadDayStillOpen => 'Today is still open';

  @override
  String coachHeadFriendActive(String name) {
    return '$name was already out today';
  }

  @override
  String coachHeadFriendsActive(int count) {
    return '$count of your people were already out today';
  }

  @override
  String get coachHeadLastChance => 'Last chance';

  @override
  String coachHeadLeaderAhead(String name) {
    return '$name is ahead of you';
  }

  @override
  String get coachHeadNewDayOne => 'A new day 1';

  @override
  String coachHeadStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String coachHeadTooSmooth(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days — this is going too smoothly',
      one: '1 day — too smooth',
    );
    return '$_temp0';
  }

  @override
  String get coachHintAlcoholPattern =>
      'Write down where you were and who with. The pattern matters more than the one evening.';

  @override
  String get coachHintDigitalTrigger =>
      'Phone out of the bedroom tonight. That is the trigger, not your willpower.';

  @override
  String get coachHintSmallestVersion =>
      'Tomorrow, the smallest possible version. Just not zero.';

  @override
  String get coachHintSugarBreakfast =>
      'More protein at breakfast. Cravings are usually a breakfast problem.';

  @override
  String coachNamesMore(String names, int count) {
    return '$names and $count others';
  }

  @override
  String coachNamesTwo(String first, String second) {
    return '$first and $second';
  }

  @override
  String coachPressureHoursLeft(String names) {
    return '$names were already out today. You are still on zero. In two hours the day is over.';
  }

  @override
  String coachPressureLeaderBody(
    String emoji,
    String name,
    int peerStreak,
    int streak,
  ) {
    return '$emoji $name: $peerStreak days. You: $streak. Still catchable — today.';
  }

  @override
  String coachPressureLeaveIt(String names) {
    return '$names were already out today. You are still on zero. Going to leave it like that?';
  }

  @override
  String coachPressureTheySee(String names) {
    return '$names were already out today. You are still on zero. They can see your feed too.';
  }

  @override
  String get coachPressureYouLead =>
      'You are in front right now. Leading means not being the first to quit.';

  @override
  String coachRaiseBarHarder(int percent) {
    return 'You hit $percent% of your days. Time to make the goal harder: one more day a week, or a higher daily target.';
  }

  @override
  String coachRaiseBarNoEffort(int percent) {
    return 'You hit $percent% of your days. Habits that cost no effort stop producing any. Raise a number.';
  }

  @override
  String coachRaiseBarSecondFront(int percent) {
    return 'You hit $percent% of your days. Take on a second front. You have the capacity.';
  }

  @override
  String coachRecoverRelapse(String habit, String hint) {
    return 'Relapse on $habit. That is part of the curve, not the end of it. $hint';
  }

  @override
  String get coachRecoverStreakLost =>
      'The streak is gone, the 100 days are not. The difference between a relapse and quitting is exactly what you do in the next 24 hours.';

  @override
  String coachSteadyMilestoneConsistency(int days, int milestone) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days until day $milestone.',
      one: 'One more day until day $milestone.',
    );
    return '$_temp0 Consistency beats intensity. Always.';
  }

  @override
  String coachSteadyMilestoneNothingSpectacular(int days, int milestone) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days until day $milestone.',
      one: 'One more day until day $milestone.',
    );
    return '$_temp0 Nothing spectacular required — just do not stop.';
  }

  @override
  String coachSteadyMilestonePlanWorks(int days, int milestone) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days until day $milestone.',
      one: 'One more day until day $milestone.',
    );
    return '$_temp0 The plan works as long as you do it.';
  }

  @override
  String get coachSteadyRunning => 'Running. Same as yesterday.';

  @override
  String coachUrgentLastChance(int hours, int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours left.',
      one: 'One hour left.',
    );
    return '$_temp0 $streak days of work against a few minutes. Do the maths.';
  }

  @override
  String get coachUrgentSmallestVersion =>
      'The day is nearly over and nothing is logged. Do the smallest version of it — it counts the same.';

  @override
  String get coachWelcomeCheckOff =>
      'The beginning is the easiest part and the most important one. One thing today: tick it off.';

  @override
  String coachWelcomeNobodySees(int day) {
    return 'Nobody sees day $day. Everyone sees day 100. One does not happen without the other.';
  }

  @override
  String coachWelcomeYourWords(String statement) {
    return 'You told yourself: \"$statement\". Today you turn that into the first piece of evidence.';
  }

  @override
  String get ctaAdjustGoal => 'Adjust the goal';

  @override
  String get ctaCheckInNow => 'Check in now';

  @override
  String get ctaKeepGoing => 'Keep going';

  @override
  String get ctaRescue => 'Rescue it';

  @override
  String get ctaRestart => 'Start over';

  @override
  String get ctaShare => 'Share';

  @override
  String get dayDone => 'Day done';

  @override
  String get dayFrozen => 'Frozen';

  @override
  String get dayHeld => 'Held';

  @override
  String get dayMissed => 'Missed';

  @override
  String get dayNotLogged => 'Not logged';

  @override
  String get dayOpen => 'Still open';

  @override
  String get dayRest => 'Rest day';

  @override
  String get dayUpcoming => 'Still to come';

  @override
  String get diaryClose => 'Close the day';

  @override
  String get diaryCloseOnTarget => 'Close the day — on target';

  @override
  String get diaryClosedPlain => 'Day ticked off.';

  @override
  String get diaryClosedTracked =>
      'Day closed on target — tracked, with the plan bonus.';

  @override
  String get diaryEatPlanned => 'Eaten';

  @override
  String diaryEatenOfTarget(int eaten, int target) {
    return '$eaten of $target kcal eaten';
  }

  @override
  String diaryEntryKcal(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get diaryKcalLeft => 'kcal left';

  @override
  String get diaryKcalOver => 'kcal over';

  @override
  String diaryMealKcal(int eaten, int target) {
    return '$eaten / $target kcal';
  }

  @override
  String diaryOffTargetBody(int delta) {
    return 'You are $delta kcal off your target. You can still tick the day off — just without the plan bonus.';
  }

  @override
  String get diaryOffTargetConfirm => 'Tick off anyway';

  @override
  String get diaryOffTargetTitle => 'Not quite on target';

  @override
  String diaryPlanned(int kcal) {
    return 'Planned · $kcal kcal';
  }

  @override
  String get diaryTitle => 'Food diary';

  @override
  String get diaryToday => 'Today';

  @override
  String get dietOmnivore => 'Everything';

  @override
  String get dietVegan => 'Vegan';

  @override
  String get dietVegetarian => 'Vegetarian';

  @override
  String get editorAddExercise => 'Add exercise';

  @override
  String get editorDaysNote =>
      'Applies from today — past days stay as they were.';

  @override
  String get editorMoveDown => 'Move down';

  @override
  String get editorMoveUp => 'Move up';

  @override
  String get editorRepsHigh => 'Reps, top of range';

  @override
  String get editorRepsLow => 'Reps, bottom of range';

  @override
  String get editorReset => 'Restore the suggestion';

  @override
  String get editorRest => 'Rest';

  @override
  String get editorRir => 'Reps in reserve (RIR)';

  @override
  String get editorRirHelp =>
      'RIR 2 means stopping two clean reps before failure. Lower is harder.';

  @override
  String get editorSaved => 'Training plan saved';

  @override
  String get editorSessionEmpty => 'No exercise yet — add one.';

  @override
  String get editorSessionsSubtitle =>
      'Tap an exercise to change sets, reps and effort, or to swap it.';

  @override
  String get editorSessionsTitle => 'Exercises per session';

  @override
  String get editorSets => 'Sets';

  @override
  String editorSetsReps(int sets, String reps, int rir) {
    return '$sets × $reps · RIR $rir';
  }

  @override
  String get editorSplitTitle => 'Split';

  @override
  String get editorSwap => 'Swap for';

  @override
  String get editorTitle => 'Edit training plan';

  @override
  String errorGeneric(String message) {
    return 'Error: $message';
  }

  @override
  String get evolutionCurrent => 'You are here';

  @override
  String get evolutionLocked => 'Locked';

  @override
  String get evolutionOpen => 'See all forms';

  @override
  String get evolutionSubtitle =>
      'Your streak decides the form. A break takes it back.';

  @override
  String get evolutionTitle => 'Flame evolution';

  @override
  String get evolutionUnlocked => 'Unlocked';

  @override
  String get exerciseAbWheel => 'Ab wheel';

  @override
  String get exerciseArnoldPress => 'Arnold press';

  @override
  String get exerciseAssistedPullup => 'Assisted pull-up';

  @override
  String get exerciseBackExtension => 'Back extension';

  @override
  String get exerciseBackSquat => 'Back squat (barbell)';

  @override
  String get exerciseBandPulldown => 'Band pulldown';

  @override
  String get exerciseBarbellRow => 'Barbell row';

  @override
  String get exerciseBenchPress => 'Bench press';

  @override
  String get exerciseBicepsCurl => 'Biceps curls';

  @override
  String get exerciseBulgarianSplitSquat => 'Bulgarian split squat';

  @override
  String get exerciseBurpee => 'Burpees';

  @override
  String get exerciseBwSquat => 'Bodyweight squat';

  @override
  String get exerciseCableCrunch => 'Cable crunch';

  @override
  String get exerciseCableCurl => 'Cable curl';

  @override
  String get exerciseCableFly => 'Cable fly';

  @override
  String get exerciseCableLateralRaise => 'Cable lateral raise';

  @override
  String get exerciseCableRow => 'Cable row';

  @override
  String get exerciseCalfRaise => 'Calf raise';

  @override
  String get exerciseChestPressMachine => 'Chest press machine';

  @override
  String get exerciseChestSupportedRow => 'Chest-supported row';

  @override
  String get exerciseChinUp => 'Chin-up';

  @override
  String get exerciseCueBackSquat =>
      'Chest up, knees over toes, controlled on the way down.';

  @override
  String get exerciseCueBenchPress =>
      'Shoulder blades together, bar to the lower chest.';

  @override
  String get exerciseCueBwSquat =>
      'Slow on the way down, brief pause at the bottom.';

  @override
  String get exerciseCueDeadlift => 'Flat back, bar travels along the shin.';

  @override
  String get exerciseCueGobletSquat =>
      'Dumbbell at the chest, deep and upright.';

  @override
  String get exerciseCuePullup => 'Shoulders down, chest to the bar.';

  @override
  String get exerciseCuePushup => 'Body stays a plank, elbows at 45 degrees.';

  @override
  String get exerciseCueRdl => 'Hips back, feel the stretch in the hamstrings.';

  @override
  String get exerciseDbBench => 'Dumbbell bench press';

  @override
  String get exerciseDbFly => 'Dumbbell fly';

  @override
  String get exerciseDbOhp => 'Overhead press (dumbbell)';

  @override
  String get exerciseDbRow => 'Dumbbell row';

  @override
  String get exerciseDeadBug => 'Dead bug';

  @override
  String get exerciseDeadlift => 'Deadlift';

  @override
  String get exerciseDiamondPushup => 'Diamond push-up';

  @override
  String get exerciseDip => 'Dips';

  @override
  String get exerciseFacePull => 'Face pull';

  @override
  String get exerciseFarmersWalk => 'Farmer\'s walk';

  @override
  String get exerciseFrontSquat => 'Front squat';

  @override
  String get exerciseGluteBridge => 'Glute bridge';

  @override
  String get exerciseGobletSquat => 'Goblet squat';

  @override
  String get exerciseHackSquat => 'Hack squat';

  @override
  String get exerciseHammerCurl => 'Hammer curls';

  @override
  String get exerciseHangingLegRaise => 'Hanging leg raise';

  @override
  String get exerciseHipAbduction => 'Hip abduction machine';

  @override
  String get exerciseHipThrust => 'Hip thrust';

  @override
  String get exerciseInclineBench => 'Incline bench press';

  @override
  String get exerciseInclineDbPress => 'Incline dumbbell press';

  @override
  String get exerciseInvertedRow => 'Inverted row';

  @override
  String get exerciseJumpRope => 'Jump rope';

  @override
  String get exerciseKbSwing => 'Kettlebell swing';

  @override
  String get exerciseLatPulldown => 'Lat pulldown';

  @override
  String get exerciseLateralRaise => 'Lateral raise';

  @override
  String get exerciseLegCurl => 'Leg curl';

  @override
  String get exerciseLegExtension => 'Leg extension';

  @override
  String get exerciseLegPress => 'Leg press';

  @override
  String get exerciseMachineShoulderPress => 'Shoulder press machine';

  @override
  String get exerciseNordicCurl => 'Nordic curl (assisted)';

  @override
  String get exerciseOhp => 'Overhead press (barbell)';

  @override
  String get exerciseOverheadTricepsExtension => 'Overhead triceps extension';

  @override
  String get exercisePecDeck => 'Pec deck';

  @override
  String get exercisePikePushup => 'Pike push-up';

  @override
  String get exercisePlank => 'Plank';

  @override
  String get exercisePreacherCurl => 'Preacher curl';

  @override
  String get exercisePullup => 'Pull-up';

  @override
  String get exercisePushup => 'Push-up';

  @override
  String get exerciseRdl => 'Romanian deadlift';

  @override
  String get exerciseRearDeltFly => 'Rear delt fly';

  @override
  String get exerciseRowingErg => 'Rowing machine';

  @override
  String get exerciseSeatedCalfRaise => 'Seated calf raise';

  @override
  String get exerciseSkullCrusher => 'Skull crusher';

  @override
  String get exerciseStepUp => 'Step-up';

  @override
  String get exerciseTBarRow => 'T-bar row';

  @override
  String get exerciseTricepsPushdown => 'Triceps pushdown';

  @override
  String get exerciseWalkingLunge => 'Walking lunges';

  @override
  String feedAscended(String name) {
    return '$name moved up a tier';
  }

  @override
  String feedAscendedDetail(String tier) {
    return 'New tier: $tier';
  }

  @override
  String feedBackfilled(String date) {
    return 'backfilled for $date';
  }

  @override
  String get feedBackfilledBadge => 'backfilled';

  @override
  String feedCheckIn(String name, String habit) {
    return '$name: $habit done';
  }

  @override
  String get feedCheer => 'Cheer';

  @override
  String feedCheerReceived(String name) {
    return '$name is cheering you on';
  }

  @override
  String feedCheerSent(String name) {
    return 'You cheered $name';
  }

  @override
  String get feedCheered => 'Cheered';

  @override
  String get feedEmptyBody =>
      'As soon as you or your friends tick something off it shows up here.';

  @override
  String get feedEmptyTitle => 'Nothing in the feed yet';

  @override
  String feedNudgeReceived(String name) {
    return '$name is nudging you';
  }

  @override
  String feedNudgeSent(String name) {
    return 'You nudged $name';
  }

  @override
  String feedRelapse(String name, String habit) {
    return '$name had a relapse on $habit';
  }

  @override
  String get feedSomeone => 'someone';

  @override
  String feedStarted(String name) {
    return '$name started the challenge';
  }

  @override
  String feedStreakDetail(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String get feedVerified => 'verified';

  @override
  String feedWorkout(String name, String workout) {
    return '$name: $workout done';
  }

  @override
  String feedWorkoutDetail(int sets, String tonnes) {
    return '$sets sets · $tonnes t moved';
  }

  @override
  String get findAdd => 'Add';

  @override
  String get findAlreadyFriends => 'Friends';

  @override
  String get findAlsoFindMe => 'Let my contacts find me too';

  @override
  String get findAlsoFindMeSub =>
      'By your verified e-mail address. You can switch it off in settings.';

  @override
  String get findContactsAction => 'Search my contacts';

  @override
  String get findContactsDenied =>
      'Without access to contacts this does not work — search by name or send a link instead.';

  @override
  String get findContactsNone =>
      'None of your contacts is findable yet. Send them a link!';

  @override
  String get findContactsSub =>
      'Phone numbers and e-mail addresses are compared on the server as keyed hashes and not stored. Only people who chose to be findable show up.';

  @override
  String get findContactsTitle => 'From your contacts';

  @override
  String get findInviteTitle => 'Or invite them';

  @override
  String get findNoResults =>
      'Nobody found. People can be found by name once they chose a username.';

  @override
  String get findRequested => 'Requested';

  @override
  String get findSearchHint => 'Name or @username';

  @override
  String get findTitle => 'Find friends';

  @override
  String foodAddAll(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count entries · $kcal kcal',
      one: 'Add 1 entry · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String foodAddTo(String meal) {
    return 'Add to $meal';
  }

  @override
  String foodAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries added',
      one: 'Added to the diary',
    );
    return '$_temp0';
  }

  @override
  String get foodAiFailed =>
      'The model could not make sense of that. Try simpler words, or enter it manually.';

  @override
  String get foodAiNotInstalled =>
      'Recognises foods from the table. With the AI (Settings → AI) it also estimates dishes it does not know.';

  @override
  String get foodAmountLabel => 'Amount';

  @override
  String foodAmountPiece(int grams) {
    return '1 piece ($grams g)';
  }

  @override
  String foodAmountPortion(int grams) {
    return 'Portion ($grams g)';
  }

  @override
  String foodAmountResult(int kcal, int protein, int carbs, int fat) {
    return '$kcal kcal · $protein g protein · $carbs g carbs · $fat g fat';
  }

  @override
  String get foodAskAi => 'Estimate with AI';

  @override
  String get foodBarcodeLabel => 'Or type the barcode number (EAN)';

  @override
  String get foodBarcodeNoNutrition =>
      'Found the product, but without nutrition values. Enter it manually.';

  @override
  String get foodBarcodeNotFound =>
      'This product is not in Open Food Facts yet. Enter it manually — the numbers are on the label.';

  @override
  String get foodBarcodeOffline =>
      'No connection to Open Food Facts. Try again later or enter it manually.';

  @override
  String get foodBarcodePrivacy =>
      'The lookup sends only the barcode number to Open Food Facts, the open product database — no account, no diary, nothing about you.';

  @override
  String get foodDescribeHint =>
      'What did you eat? e.g. \"2 eggs, a slice of wholegrain bread and a cappuccino\"';

  @override
  String get foodManualAdd => 'Add';

  @override
  String get foodManualCarbs => 'Carbs in g (optional)';

  @override
  String get foodManualFat => 'Fat in g (optional)';

  @override
  String get foodManualGrams => 'Amount in g (optional)';

  @override
  String get foodManualKcal => 'Calories (kcal)';

  @override
  String foodManualKcalFromMacros(int kcal) {
    return '≈ $kcal kcal from the macros below';
  }

  @override
  String get foodManualKcalMissing =>
      'Calories are needed. Not sure? A photo or a sentence gets them estimated.';

  @override
  String get foodManualName => 'Name';

  @override
  String get foodManualNameMissing => 'What was it?';

  @override
  String get foodManualProtein => 'Protein in g (optional)';

  @override
  String foodNotRecognised(String items) {
    return 'Not recognised: $items. Estimate them with AI, search for them, or enter them manually.';
  }

  @override
  String foodPer100(int kcal, int protein, int carbs, int fat) {
    return '$kcal kcal · $protein g P · $carbs g C · $fat g F per 100 g';
  }

  @override
  String get foodPhotoCamera => 'Camera';

  @override
  String get foodPhotoCheck =>
      'Estimates from a photo — check the amounts before you add them.';

  @override
  String get foodPhotoFailed =>
      'No food recognised in that photo. Try again with the whole plate in view, or describe it.';

  @override
  String get foodPhotoGallery => 'Gallery';

  @override
  String get foodPhotoHint => 'Anything to add? e.g. only half of it';

  @override
  String get foodPhotoIntro =>
      'Take a photo of your meal. The AI estimates the foods and amounts; you check them before anything lands in the diary. The photo is made smaller, stripped of location and camera data, and not stored.';

  @override
  String get foodPhotoNeedsAi =>
      'The AI estimates what is on it — sign in, or add your own key under Settings → AI.';

  @override
  String get foodPhotoTitle => 'A photo of your plate';

  @override
  String get foodPhotoWorking => 'Looking at your plate …';

  @override
  String get foodRecent => 'Recently logged';

  @override
  String get foodRecognise => 'Recognise';

  @override
  String get foodScanButton => 'Scan barcode';

  @override
  String get foodScanCameraUnavailable =>
      'The camera is not available. Type the barcode number instead.';

  @override
  String get foodScanHint => 'Hold the barcode inside the frame.';

  @override
  String get foodScanTitle => 'Scan a product';

  @override
  String get foodSearchHint => 'Food, e.g. oats, banana, pizza';

  @override
  String get foodSearchNothing =>
      'Nothing in the food table. Describe it instead, scan the barcode or enter the numbers yourself.';

  @override
  String get foodSourceAi => 'AI estimate';

  @override
  String get foodSourceBarcode => 'label';

  @override
  String get foodSourceDatabase => 'food table';

  @override
  String get foodSourceManual => 'entered';

  @override
  String get foodSourceParsed => 'recognised';

  @override
  String get foodSourcePhoto => 'photo estimate';

  @override
  String get foodSourcePlan => 'as planned';

  @override
  String get foodTabBarcode => 'Barcode';

  @override
  String get foodTabDescribe => 'Describe';

  @override
  String get foodTabManual => 'Manual';

  @override
  String get foodTabPhoto => 'Photo';

  @override
  String get foodTabSearch => 'Search';

  @override
  String friendsConnected(String name) {
    return 'You and $name are friends now.';
  }

  @override
  String friendsDayNumber(int day) {
    return 'Day $day';
  }

  @override
  String get friendsEmptyBody =>
      'The app works alone — but it only bites once someone is watching. Send a friend your invite.';

  @override
  String get friendsEmptyTitle => 'Nobody connected yet';

  @override
  String get friendsFallbackName => 'Friend';

  @override
  String get friendsInvite => 'Invite';

  @override
  String get friendsLeagueSection => 'Among friends';

  @override
  String get friendsNetworkNote =>
      'Friends see what you share: your streak, shared habits and, if you want, your workouts. Body stats, targets and the food diary stay private — the server hands them to nobody but you.';

  @override
  String get friendsNoActivity => 'No activity yet';

  @override
  String get friendsNudgeSection => 'Nudge';

  @override
  String get friendsNudgeSubtitle => 'These people have not been out today.';

  @override
  String get friendsRequestAccept => 'Accept';

  @override
  String get friendsRequestDecline => 'Decline';

  @override
  String friendsRequestFrom(String name) {
    return '$name';
  }

  @override
  String get friendsRequestsSub => 'Nothing is shared until you accept.';

  @override
  String get friendsRequestsTitle => 'Friend requests';

  @override
  String get friendsScan => 'Scan';

  @override
  String get friendsYourPeople => 'Your people';

  @override
  String get globalLeagueEmpty =>
      'No group yet this week. Once your phone has reported your XP, you join up to 30 people of your division. The week closes on Monday: the best move up, and in groups of five or more the last move down.';

  @override
  String get globalLeagueHonesty =>
      'Strangers\' XP is what their phones report, capped per day. Among friends every phone recomputes XP from the shared check-ins.';

  @override
  String get globalLeagueSection => 'This week\'s league';

  @override
  String globalLeagueSize(int size) {
    String _temp0 = intl.Intl.pluralLogic(
      size,
      locale: localeName,
      other: '$size people',
      one: 'Only you so far',
    );
    return '$_temp0';
  }

  @override
  String get globalLeagueMovesNone =>
      'the best moves up on Monday once someone joins';

  @override
  String globalLeagueMovesUp(int up) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: 'the top $up move up',
      one: 'the best moves up',
    );
    return 'on Monday $_temp0';
  }

  @override
  String globalLeagueMoves(int up, int down) {
    String _temp0 = intl.Intl.pluralLogic(
      down,
      locale: localeName,
      other: 'the bottom $down move down',
      one: 'the last one moves down',
    );
    return 'on Monday the top $up move up, $_temp0';
  }

  @override
  String globalLeagueXp(int xp) {
    return '$xp XP';
  }

  @override
  String get goalBuildMuscle => 'Build muscle';

  @override
  String get goalBuildMusclePitch =>
      'Get heavier, get stronger. Plan, protein, progression.';

  @override
  String get goalClarity => 'Clear your head';

  @override
  String get goalClarityPitch =>
      'Dopamine down, focus up. Less stimulus, more substance.';

  @override
  String get goalCustom => 'Your own goal';

  @override
  String get goalCustomPitch =>
      'You know what is due. Build yourself the plan.';

  @override
  String get goalDiscipline => 'Build discipline';

  @override
  String get goalDisciplinePitch =>
      '100 days, not up for negotiation. The streak is the goal.';

  @override
  String get goalGetFit => 'Get fit';

  @override
  String get goalGetFitPitch =>
      'Conditioning, strength, mobility. Back in shape.';

  @override
  String get goalLoseFat => 'Lose fat';

  @override
  String get goalLoseFatPitch =>
      'Hold the deficit, keep the muscle, week after week.';

  @override
  String get goalSober => 'Stay clean';

  @override
  String get goalSoberPitch =>
      'Alcohol, nicotine, sugar — every day counts on its own.';

  @override
  String get goalsAiApply => 'Apply';

  @override
  String get goalsAiAsk => 'Get a proposal';

  @override
  String get goalsAiFailed =>
      'No usable proposal. Try putting it differently — or set the numbers yourself above.';

  @override
  String get goalsAiHint => 'e.g. \"fewer carbs, I train in the evening\"';

  @override
  String goalsAiProposal(int kcal, int protein, int carbs, int fat) {
    return '$kcal kcal · $protein % protein · $carbs % carbs · $fat % fat';
  }

  @override
  String get goalsAiSub =>
      'Describe what you want; the AI proposes new targets. Nothing changes until you apply it.';

  @override
  String get goalsAiTitle => 'Adjust with AI';

  @override
  String get goalsAiUnavailable => 'Needs the AI — see Settings → AI.';

  @override
  String get goalsBodySub =>
      'Only for the suggested target. They are private and never shared.';

  @override
  String get goalsBodyTitle => 'Body stats';

  @override
  String goalsFatRest(int percent) {
    return 'Fat: $percent % (the rest)';
  }

  @override
  String get goalsMacroTitle => 'Macro split';

  @override
  String get goalsOwnTarget => 'Set my own target';

  @override
  String get goalsOwnTargetSub =>
      'Your number wins. The suggestion stays visible next to it.';

  @override
  String get goalsSaved => 'Targets saved';

  @override
  String goalsSuggested(int kcal) {
    return 'Suggested: $kcal kcal a day';
  }

  @override
  String get goalsTargetTitle => 'Daily target';

  @override
  String get goalsTitle => 'Nutrition targets';

  @override
  String get goalsTooLow =>
      'That is more than 25% below your expenditure. Deficits that steep cost muscle and sleep — few people last 100 days on them.';

  @override
  String get habitCardio => 'Cardio';

  @override
  String get habitCardioBlurb =>
      'Easy aerobic work. Zone 2 — do not wreck yourself.';

  @override
  String get habitColdShower => 'Cold shower';

  @override
  String get habitColdShowerBlurb =>
      'Two minutes cold. Win the first decision of the day.';

  @override
  String get habitCustom => 'Custom habit';

  @override
  String get habitCustomBlurb => 'Your thing. You define what counts.';

  @override
  String get habitDopamineDetox => 'Dopamine detox';

  @override
  String get habitDopamineDetoxBlurb =>
      'No endless scrolling, no shorts, no binge-watching.';

  @override
  String get habitGym => 'Training';

  @override
  String get habitGymBlurb =>
      'Strength training to a plan. Progressive overload, not guesswork.';

  @override
  String get habitJournaling => 'Journaling';

  @override
  String get habitJournalingBlurb =>
      'Three sentences will do. Clear your head, see the pattern.';

  @override
  String get habitMeditation => 'Meditation';

  @override
  String get habitMeditationBlurb => 'Sit still, breathe, endure it.';

  @override
  String get habitNoAlcohol => 'No alcohol';

  @override
  String get habitNoAlcoholBlurb => 'Zero alcohol. No \"just one beer\".';

  @override
  String get habitNoFap => 'NoFap';

  @override
  String get habitNoFapBlurb =>
      'No porn, no relapse. The streak counts every day.';

  @override
  String get habitNoNicotine => 'No nicotine';

  @override
  String get habitNoNicotineBlurb => 'No cigarette, no vape, no snus.';

  @override
  String get habitNoSugar => 'No sugar';

  @override
  String get habitNoSugarBlurb => 'No added sugar. Fruit is fine.';

  @override
  String get habitNutrition => 'Nutrition';

  @override
  String get habitNutritionBlurb => 'Calorie and protein target hit.';

  @override
  String get habitReading => 'Reading';

  @override
  String get habitReadingBlurb =>
      'Real pages, real book. The feed does not read itself.';

  @override
  String get habitSleep => 'Sleep';

  @override
  String get habitSleepBlurb =>
      'At least seven and a half hours. Everything else builds on it.';

  @override
  String get habitWater => 'Water';

  @override
  String get habitWaterBlurb =>
      'Eight glasses. The cheapest thing you can do for yourself.';

  @override
  String get heatLess => 'less';

  @override
  String get heatMore => 'more';

  @override
  String heroBest(int days) {
    return 'Best: $days';
  }

  @override
  String heroCountdownFirst(String time) {
    return '$time left to light the first spark';
  }

  @override
  String heroCountdownSave(String time) {
    return '$time left to save your streak';
  }

  @override
  String get heroFedToday => 'Fed today. See you tomorrow.';

  @override
  String get heroFrozen => 'Frozen today. The streak holds.';

  @override
  String get heroRelapse => 'Relapse logged. Tomorrow is a fresh spark.';

  @override
  String get heroRestDay => 'Rest day. The streak waits.';

  @override
  String get heroThisWeek => 'This week';

  @override
  String homeAscendAction(String tier) {
    return 'On to $tier';
  }

  @override
  String homeAscendBody(String emoji, String tier) {
    return 'This is where most apps stop. Your next tier: $emoji $tier. Streak, XP and history all carry over.';
  }

  @override
  String homeAscendTitle(int days) {
    return 'Cycle complete: $days days.';
  }

  @override
  String homeCheckInToast(String emoji, String habit) {
    return '$emoji $habit logged.';
  }

  @override
  String get homeCheckOffToday => 'Check off today';

  @override
  String homeDayCompleteToast(int streak) {
    return '🔥 Day complete — streak is at $streak.';
  }

  @override
  String homeDayOfTotal(int day, int total) {
    return 'Day $day / $total';
  }

  @override
  String homeDoneOfTotal(int done, int total) {
    return '$done of $total done';
  }

  @override
  String homeExercisesCount(int count) {
    return '$count exercises';
  }

  @override
  String homeFreezeBody(int count) {
    return '$count left. Saves the streak but does not count as a completed day.';
  }

  @override
  String get homeFreezeTitle => 'Freeze the streak';

  @override
  String get homeFreezeUse => 'Use one';

  @override
  String homeLevelAndTier(String emoji, String tier, int level) {
    return '$emoji $tier · Level $level';
  }

  @override
  String homeMinutesApprox(int count) {
    return '≈ $count min';
  }

  @override
  String get homeOpenDiary => 'Open the food diary';

  @override
  String get homeOptional => 'Optional';

  @override
  String get homeOptionalSubtitle => 'Not required today — still earns XP.';

  @override
  String get homeQuestsTitle => 'Today\'s quests';

  @override
  String get homeRelapseBody =>
      'This resets the streak of this habit — your other habits keep theirs. Friends see it. Being honest is the whole point — but only if it is true.';

  @override
  String get homeRelapseConfirm => 'Log it';

  @override
  String homeRelapseTitle(String habit) {
    return 'Relapse on $habit?';
  }

  @override
  String get homeRestDay => 'Nothing scheduled today — rest day per the plan.';

  @override
  String homeSetsCount(int count) {
    return '$count sets';
  }

  @override
  String homeStartWorkout(int percent) {
    return 'Start workout · +$percent % XP';
  }

  @override
  String get homeStorageError => 'The app could not open its storage.';

  @override
  String homeStreakDays(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'days streak',
      one: 'day streak',
    );
    return '$_temp0';
  }

  @override
  String get homeTodaysMacros => 'Today\'s macros';

  @override
  String get homeTodaysWorkout => 'Today\'s training';

  @override
  String get homeWorkoutLogged => 'Logged today';

  @override
  String homeXp(int xp) {
    return '$xp XP';
  }

  @override
  String get householdAllergies => 'Allergies & intolerances';

  @override
  String get householdDiet => 'Diet';

  @override
  String get householdDietHint => 'e.g. vegetarian';

  @override
  String get householdDislikes => 'Does not like';

  @override
  String get householdInviteShort => 'Invite';

  @override
  String get householdInviteTitle => 'Invite to the group';

  @override
  String get householdJoin => 'Join a group';

  @override
  String get householdJoinAction => 'Join';

  @override
  String get householdJoinBody =>
      'From then on you all see and change the same. Your diary stays private; your targets only go along if you share them.';

  @override
  String householdJoinTitle(String name) {
    return 'Join $name?';
  }

  @override
  String get householdJoined => 'You are in. From now on you plan together.';

  @override
  String get householdJustYou => 'Just you — invite someone to share this';

  @override
  String get householdListHint => 'comma-separated';

  @override
  String get householdMeSub =>
      'So whoever plans can size your portions and skip what you do not eat.';

  @override
  String get householdMeTitle => 'You in this group';

  @override
  String get householdMembersTitle => 'Who is in it';

  @override
  String get householdNoTarget => 'Targets private — one portion each';

  @override
  String get householdPantry => 'Usually at home';

  @override
  String get householdPantryHint =>
      'salt, oil, pepper — left off generated lists';

  @override
  String get householdSaved => 'Saved for the group.';

  @override
  String get householdShareTargets => 'Share my targets with the group';

  @override
  String get householdShareTargetsNoPlan =>
      'Turn on the nutrition plan first to have targets to share.';

  @override
  String householdShareTargetsSub(int kcal, int protein) {
    return '$kcal kcal and $protein g protein a day — only these two numbers.';
  }

  @override
  String householdShareText(String link, String code) {
    return 'Let\'s plan together in 100 Days: $link (or enter the code $code)';
  }

  @override
  String householdSharesTarget(int kcal) {
    return 'Shares targets · $kcal kcal a day';
  }

  @override
  String get householdShoppingTitle => 'When you shop';

  @override
  String householdYou(String name) {
    return '$name (you)';
  }

  @override
  String inviteAlreadyFriends(String name) {
    return 'You and $name are already friends.';
  }

  @override
  String get inviteCodeHint => 'e.g. K7QM4 TX29P';

  @override
  String get inviteConfirmAction => 'Become friends';

  @override
  String get inviteConfirmBody =>
      'You will see each other\'s streak, shared habits and workouts. Body stats and food diaries stay private.';

  @override
  String inviteConfirmTitle(String name) {
    return 'Become friends with $name?';
  }

  @override
  String get inviteEnterCode => 'Enter a code';

  @override
  String get inviteErrorMalformed => 'This invite is not valid.';

  @override
  String get inviteErrorOffline =>
      'No connection to the server. Try again in a moment.';

  @override
  String get inviteErrorSelf => 'That is you.';

  @override
  String get inviteHowTitle => 'How this works';

  @override
  String get inviteLinkCopied => 'Link copied.';

  @override
  String get inviteRevoke => 'New code (the old one stops working)';

  @override
  String get inviteRevoked => 'New code ready. The old one no longer works.';

  @override
  String get inviteShareSubject => '100 Days challenge';

  @override
  String inviteShareText(String link, String code) {
    return 'Do the 100 days with me: $link (or enter the code $code in the app)';
  }

  @override
  String get inviteStep1 =>
      'The other person scans the code, opens the link or types the code.';

  @override
  String get inviteStep2 =>
      'You are friends straight away — sharing the code is your yes. It stays valid for 14 days.';

  @override
  String get inviteStep3 =>
      'From then on you see each other\'s day live, wherever you are.';

  @override
  String get inviteTitle => 'Invite friends';

  @override
  String get leagueActiveToday => 'Active today';

  @override
  String get leagueBronze => 'Bronze';

  @override
  String get leagueDiamond => 'Diamond';

  @override
  String get leagueFooter =>
      'Only friends you connected yourself compete here — no strangers. XP comes per check-in, scaled by difficulty and streak; tracked workouts and diary days count extra. The ranking starts over every Monday. Nobody moves up or down among friends: the colours only mark the top and the bottom of the week, and your league comes from all the XP you have ever earned.';

  @override
  String get leagueGold => 'Gold';

  @override
  String get leagueNothingToday => 'Nothing yet today';

  @override
  String get leagueObsidian => 'Obsidian';

  @override
  String get leaguePlatinum => 'Platinum';

  @override
  String get leagueSilver => 'Silver';

  @override
  String get leagueThisWeek => 'This week';

  @override
  String leagueTitle(String league) {
    return '$league league';
  }

  @override
  String get leagueTooSmall =>
      'A league with one person is just a list. Connect friends and the competition starts.';

  @override
  String leagueWeekAndPeople(String week, int count) {
    return 'Week $week · $count participants';
  }

  @override
  String get leagueWood => 'Wood';

  @override
  String leagueYouSuffix(String name) {
    return '$name (you)';
  }

  @override
  String get leagueYourRank => 'your place';

  @override
  String get legalPrivacy => 'Privacy policy';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get loggerAddSet => 'Add a set';

  @override
  String get loggerAdviceAddReps => 'Same weight, one more rep per set';

  @override
  String loggerAdviceAddWeight(String weight) {
    return 'Top of the range reached — go to $weight kg';
  }

  @override
  String loggerAdviceFirst(int rir) {
    return 'First time: pick a weight that leaves $rir reps in reserve';
  }

  @override
  String get loggerAdviceHold => 'Same weight — get every set into the range';

  @override
  String loggerAdviceReduce(String weight) {
    return 'Missed twice — reset to $weight kg and build back up';
  }

  @override
  String get loggerDiscard => 'Discard';

  @override
  String get loggerFinish => 'Finish workout';

  @override
  String get loggerFinishNoSets => 'Tick off at least one set first.';

  @override
  String get loggerIntro =>
      'Log every set. Next time the app tells you what to beat: more reps at the same weight, then more weight.';

  @override
  String get loggerKg => 'kg';

  @override
  String loggerLastTime(String sets) {
    return 'Last time: $sets';
  }

  @override
  String get loggerReps => 'reps';

  @override
  String get loggerSaved => 'Workout saved — tracked, with the plan bonus.';

  @override
  String loggerSet(int number) {
    return 'Set $number';
  }

  @override
  String loggerTarget(String reps, int rir) {
    return 'Target: $reps reps · RIR $rir';
  }

  @override
  String get loginApple => 'Sign in with Apple';

  @override
  String get loginEmail => 'Continue with email';

  @override
  String get loginEmailAddress => 'Email';

  @override
  String loginEmailConfirmBody(String email) {
    return 'We sent a mail to $email. Open the link in it to confirm your address, then sign in here.';
  }

  @override
  String get loginEmailConfirmTitle => 'Check your inbox';

  @override
  String get loginEmailHint =>
      'Sign in with your email and password, or create a new account with them.';

  @override
  String get loginEmailNotConfirmed =>
      'Confirm your email address first: open the link in the mail we sent you.';

  @override
  String get loginEmailRegister => 'Register with email';

  @override
  String get loginEmailSubmit => 'Sign in';

  @override
  String get loginEmailTaken =>
      'There is already an account with this email. Sign in with it.';

  @override
  String get loginFailed =>
      'Sign-in did not work. Check your connection and try again.';

  @override
  String get loginGoogle => 'Sign in with Google';

  @override
  String get loginOffline =>
      'Could not reach the server. Check Wi-Fi or mobile data and try again.';

  @override
  String get loginNotConfigured => 'Sign-in is not set up for this server yet.';

  @override
  String get loginOwnServer => 'Own server';

  @override
  String loginOwnServerActive(String host) {
    return 'Own server: $host';
  }

  @override
  String get loginOwnServerBody =>
      'Run 100 Days on your own Supabase instance — hosted or self-hosted. The project URL and its publishable key are enough; the setup is described in docs/self-hosting.md.';

  @override
  String get loginOwnServerGoogle => 'Google web client id (optional)';

  @override
  String get loginOwnServerKey => 'Publishable key';

  @override
  String get loginOwnServerReset => 'Use the default server';

  @override
  String get loginOwnServerRestart =>
      'Saved. Close the app and open it again to connect to the new server.';

  @override
  String get loginPassword => 'Password';

  @override
  String loginPasswordTooShort(int count) {
    return 'At least $count characters.';
  }

  @override
  String get loginPrivacy =>
      'Your account only stores what the app needs. Friends see what you share; body stats, targets and the food diary stay private. The app is open source, and you can run your own server.';

  @override
  String get loginSubtitle =>
      'Sign in, set a goal, get a plan. Your friends see whether you showed up today.';

  @override
  String get loginWeakPassword =>
      'That password is too weak. Choose a longer one, with letters and digits.';

  @override
  String get loginWrongCredentials => 'Email or password is wrong.';

  @override
  String get macroPresetAuto => 'Automatic';

  @override
  String get macroPresetAutoBlurb =>
      'Protein and fat per kilo of body weight, the rest carbs. The best default for training goals.';

  @override
  String get macroPresetBalanced => 'Balanced';

  @override
  String get macroPresetBalancedBlurb =>
      '50 % carbs, 20 % protein, 30 % fat — the classic split.';

  @override
  String get macroPresetCustom => 'Custom';

  @override
  String get macroPresetCustomBlurb =>
      'Set protein and carbs yourself; fat takes the rest.';

  @override
  String get macroPresetHighProtein => 'High protein';

  @override
  String get macroPresetHighProteinBlurb =>
      '35 % protein, 40 % carbs, 25 % fat. Keeps you full in a deficit.';

  @override
  String get macroPresetLowCarb => 'Low carb';

  @override
  String get macroPresetLowCarbBlurb => '30 % protein, 20 % carbs, 50 % fat.';

  @override
  String get mascotHappy1 => 'Fed. I\'m burning for you.';

  @override
  String get mascotHappy2 => 'Done. That\'s how legends are made.';

  @override
  String get mascotHappy3 => 'Another day in the bag. See you tomorrow.';

  @override
  String mascotHappy4(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days',
      one: 'One day',
    );
    return '$_temp0. It\'s getting hot in here.';
  }

  @override
  String get mascotHappy5 => 'You did it. Again. I love that for us.';

  @override
  String get mascotHappy6 => 'Rest now. Tomorrow I\'m hungry again.';

  @override
  String get mascotHopeful1 => 'Every fire starts with a spark. Today?';

  @override
  String get mascotHopeful2 => 'I\'m just an ember. Make me a flame.';

  @override
  String get mascotHopeful3 => 'Zero is just a starting number.';

  @override
  String get mascotHopeful4 => 'One day. Then we\'ll talk.';

  @override
  String get mascotHungry1 => 'I\'m hungry. Feed me one day.';

  @override
  String get mascotHungry2 => 'Today counts. Only today.';

  @override
  String get mascotHungry3 => 'One tap and I grow. Your move.';

  @override
  String get mascotHungry4 => 'Your future self is watching. So am I.';

  @override
  String get mascotHungry5 => 'Show up. That\'s the whole trick.';

  @override
  String mascotHungry6(int day) {
    return 'Day $day. Let\'s make it count.';
  }

  @override
  String get mascotHyped1 => 'YES! You\'re on fire. Literally.';

  @override
  String get mascotHyped2 => 'Look at me burn!';

  @override
  String get mascotHyped3 => 'That\'s what I\'m talking about!';

  @override
  String get mascotHyped4 => 'Unstoppable. Same again tomorrow.';

  @override
  String get mascotName => 'Funki';

  @override
  String get mascotPoke1 => 'Hey! That tickles.';

  @override
  String get mascotPoke2 => 'Careful, hot!';

  @override
  String get mascotPoke3 => 'Again! 🔥';

  @override
  String get mascotPoke4 => 'Poke me less, check in more.';

  @override
  String get mascotPoke5 => 'I don\'t bite. I burn.';

  @override
  String get mascotPoke6 => 'Boop.';

  @override
  String get mascotPokeCombo => 'Okay, okay, I\'m burning already!';

  @override
  String get mascotSad1 => 'It happens. Honest beats perfect.';

  @override
  String get mascotSad2 => 'Down, not out. Tomorrow we go again.';

  @override
  String get mascotSad3 => 'I\'m small today. I\'ll be back.';

  @override
  String get mascotSemantics => 'Funki, your flame. Tap to poke.';

  @override
  String get mascotSleepy1 => 'Rest day. I\'m just glowing quietly.';

  @override
  String get mascotSleepy2 => 'Nothing scheduled. Recharging. Zzz.';

  @override
  String get mascotSleepy3 => 'Rest is part of the plan. The streak waits.';

  @override
  String mascotWorried1(int hours) {
    return 'Psst. $hours h left. I\'m getting cold.';
  }

  @override
  String mascotWorried2(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days',
      one: 'One day',
    );
    return '$_temp0. Don\'t let me go out tonight.';
  }

  @override
  String get mascotWorried3 => 'Don\'t let me go out. Please?';

  @override
  String get mascotWorried4 => 'Midnight doesn\'t negotiate. You still can.';

  @override
  String get mascotWorried5 => 'I\'m flickering. That\'s not a good sign.';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealIdeaBreakfast1 => 'Skyr with berries, oats and flaxseed';

  @override
  String get mealIdeaBreakfast2 => 'Scrambled eggs (3) with wholegrain toast';

  @override
  String get mealIdeaBreakfast3 => 'Overnight oats with quark and banana';

  @override
  String get mealIdeaBreakfast4 => 'Protein porridge with peanut butter';

  @override
  String get mealIdeaBreakfast5 => 'Tofu scramble with wholegrain bread';

  @override
  String get mealIdeaDinner1 => 'Turkey pan with courgette and feta';

  @override
  String get mealIdeaDinner2 => 'Omelette with mushrooms and spinach';

  @override
  String get mealIdeaDinner3 => 'Chickpea curry with natural yoghurt';

  @override
  String get mealIdeaDinner4 => 'Tuna salad with beans and egg';

  @override
  String get mealIdeaDinner5 => 'Bean and vegetable chili';

  @override
  String get mealIdeaDinner6 => 'Wholegrain wrap with chicken and salad';

  @override
  String get mealIdeaLunch1 => 'Chicken breast, rice, broccoli';

  @override
  String get mealIdeaLunch2 => 'Lentil bolognese with wholegrain pasta';

  @override
  String get mealIdeaLunch3 => 'Salmon fillet with potatoes and salad';

  @override
  String get mealIdeaLunch4 => 'Beef strips with couscous and roast vegetables';

  @override
  String get mealIdeaLunch5 => 'Tofu and vegetable stir-fry with rice';

  @override
  String get mealIdeaSnack1 => 'Quark with honey and walnuts';

  @override
  String get mealIdeaSnack2 => 'Protein shake with banana';

  @override
  String get mealIdeaSnack3 => 'A handful of almonds and an apple';

  @override
  String get mealIdeaSnack4 => 'Cottage cheese on crispbread';

  @override
  String get mealIdeaSnack5 => 'Hummus with vegetable sticks';

  @override
  String get mealIdeaSnack6 => 'Rice cakes with peanut butter';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealSnack => 'Snack';

  @override
  String get milestoneAlcohol14Body =>
      'Liver fat measurably drops, inflammation markers fall.';

  @override
  String get milestoneAlcohol14Title => 'Day 14 — the liver recovers';

  @override
  String get milestoneAlcohol1Body =>
      'Blood sugar and sleep are still all over the place. Drink a lot, go to bed early.';

  @override
  String get milestoneAlcohol1Title => 'Day 1 — the body starts clearing up';

  @override
  String get milestoneAlcohol30Body =>
      'Markedly better liver values, a few kilos down on average, visibly calmer skin.';

  @override
  String get milestoneAlcohol30Title => 'Day 30 — skin, sleep, weight';

  @override
  String get milestoneAlcohol3Body =>
      'REM sleep comes back. You wake up less often at night.';

  @override
  String get milestoneAlcohol3Title => 'Day 3 — sleep gets deeper';

  @override
  String get milestoneAlcohol7Body =>
      'No residual alcohol. Concentration and mood stabilise.';

  @override
  String get milestoneAlcohol7Title => 'Week 1 — a clear head in the morning';

  @override
  String get milestoneAlcohol90Body =>
      'The craving is no longer a daily negotiation. Blood pressure and immune system benefit for good.';

  @override
  String get milestoneAlcohol90Title => 'Day 90 — the new normal';

  @override
  String get milestoneDopamine1Body =>
      'You will want to reach for your phone hundreds of times. That is the habit, not you.';

  @override
  String get milestoneDopamine1Title => 'Day 1 — reaching for the phone';

  @override
  String get milestoneDopamine21Body =>
      'The automatic hand movement in a queue disappears.';

  @override
  String get milestoneDopamine21Title => 'Day 21 — the reflex is gone';

  @override
  String get milestoneDopamine3Body =>
      'Boredom is not a bug. It is the state ideas come from.';

  @override
  String get milestoneDopamine3Title => 'Day 3 — boredom comes back';

  @override
  String get milestoneDopamine60Body =>
      'Two focused hours on one thing are normal again.';

  @override
  String get milestoneDopamine60Title => 'Day 60 — deep work';

  @override
  String get milestoneDopamine7Body =>
      'You can sit through longer texts and longer conversations without looking away.';

  @override
  String get milestoneDopamine7Title => 'Week 1 — attention span grows';

  @override
  String get milestoneGeneric21Body =>
      'The decision costs less than it did last week.';

  @override
  String get milestoneGeneric21Title => 'Day 21 — automation begins';

  @override
  String get milestoneGeneric3Body =>
      'The novelty bonus is gone. Now the habit decides.';

  @override
  String get milestoneGeneric3Title => 'Day 3 — the first real test';

  @override
  String get milestoneGeneric66Body =>
      'On average a behaviour takes 66 days to run automatically. You are there.';

  @override
  String get milestoneGeneric66Title => 'Day 66 — habit';

  @override
  String get milestoneNicotine14Body =>
      'Up to 30% better lung function; stairs get easier.';

  @override
  String get milestoneNicotine14Title => 'Day 14 — lungs work better';

  @override
  String get milestoneNicotine1Body =>
      'After 12 hours CO levels are normal and oxygen rises.';

  @override
  String get milestoneNicotine1Title => 'Day 1 — carbon monoxide gone';

  @override
  String get milestoneNicotine3Body =>
      'Physical withdrawal peaks. It gets easier from here.';

  @override
  String get milestoneNicotine3Title => 'Day 3 — nicotine is out';

  @override
  String get milestoneNicotine90Body =>
      'Coughing and shortness of breath drop markedly.';

  @override
  String get milestoneNicotine90Title => 'Day 90 — cilia recovered';

  @override
  String get milestoneNoFap14Body =>
      'If you feel flat and empty: that is a known phase and it passes.';

  @override
  String get milestoneNoFap14Title => 'Day 14 — flatline possible';

  @override
  String get milestoneNoFap30Body =>
      'Fewer intrusive thoughts, more presence in everyday life.';

  @override
  String get milestoneNoFap30Title => 'Day 30 — the head gets quieter';

  @override
  String get milestoneNoFap3Body =>
      'Restlessness and irritability are normal. Movement helps more than willpower.';

  @override
  String get milestoneNoFap3Title => 'Day 3 — the first wave';

  @override
  String get milestoneNoFap7Body => 'More drive, often better sleep too.';

  @override
  String get milestoneNoFap7Title => 'Week 1 — energy rises';

  @override
  String get milestoneNoFap90Body =>
      'The classic reboot mark. From here it is lifestyle, not a fight.';

  @override
  String get milestoneNoFap90Title => 'Day 90 — the reboot';

  @override
  String get milestoneSugar14Body =>
      'Fruit suddenly tastes sweet. That is the sensor coming back.';

  @override
  String get milestoneSugar14Title => 'Day 14 — taste recalibrates';

  @override
  String get milestoneSugar2Body =>
      'Headaches and cravings peak here. Protein and water.';

  @override
  String get milestoneSugar2Title => 'Day 2 — sugar withdrawal';

  @override
  String get milestoneSugar30Body =>
      'Face and belly look flatter, inflammation markers drop.';

  @override
  String get milestoneSugar30Title => 'Day 30 — less water retention';

  @override
  String get milestoneSugar5Body =>
      'No more afternoon slump, because the blood sugar rollercoaster is gone.';

  @override
  String get milestoneSugar5Title => 'Day 5 — energy levels out';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleCore => 'Core';

  @override
  String get muscleFullBody => 'Full body';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleQuads => 'Quadriceps';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get navFriends => 'Friends';

  @override
  String get navMore => 'Profile';

  @override
  String get navPlan => 'Plan';

  @override
  String get navSettingsTitle => 'Profile & settings';

  @override
  String get navStats => 'Numbers';

  @override
  String get navToday => 'Today';

  @override
  String get notifChannelPressure => 'Friends & streak warnings';

  @override
  String get notifChannelPressureDesc =>
      'When friends have been active or your streak is on the line.';

  @override
  String get notifChannelReminder => 'Daily reminder';

  @override
  String get notifChannelReminderDesc =>
      'Reminds you of your habits for today.';

  @override
  String notifDayDone(int day) {
    return 'Day $day is in the bag. Again tomorrow.';
  }

  @override
  String notifFriendActive(String name) {
    return '$name was already out today';
  }

  @override
  String notifFriendsActive(int count) {
    return '$count of your people were already out today';
  }

  @override
  String get notifFriendsActiveBody =>
      'You are still on zero. The day is not over yet.';

  @override
  String get notifStreakRiskTitle => 'Funki: your flame is going out';

  @override
  String nudgeCheerRespect(String emoji) {
    return 'Respect for $emoji';
  }

  @override
  String get nudgeDefaultPoke => 'I already went today. And you?';

  @override
  String get nudgeIWentDidYou => 'I already went today. And you?';

  @override
  String get nudgeNoPressure => 'No pressure. But I can see your feed.';

  @override
  String get nudgeReasonInactive => 'Inactive for two days';

  @override
  String get nudgeReasonNothingToday => 'Nothing done today';

  @override
  String nudgeStreakWatching(int day) {
    return 'Day $day. Your streak is looking at you.';
  }

  @override
  String get nudgeStrongToday => 'Strong today. Again tomorrow?';

  @override
  String nudgeYouWereInForDays(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'You were in for $streak days. Today too?',
      one: 'You were in for 1 day. Today too?',
    );
    return '$_temp0';
  }

  @override
  String get obActivityAthlete => 'Athlete';

  @override
  String get obActivityHigh => 'Very active';

  @override
  String get obActivityLight => 'Lightly active';

  @override
  String get obActivityModerate => 'Moderate';

  @override
  String get obActivitySedentary => 'Sedentary';

  @override
  String get obAiEyebrow => 'AI';

  @override
  String get obAiFreeBody =>
      'A monthly allowance — enough for photos now and then and a meal plan.';

  @override
  String get obAiFreeTitle => 'Free to start';

  @override
  String get obAiLater =>
      'Nothing to decide now. The streak, plans and diary work without AI too.';

  @override
  String get obAiOwnKeyBody =>
      'Have an API key from Google, Anthropic or OpenAI? Add it in settings and use that instead.';

  @override
  String get obAiOwnKeyTitle => 'Or your own key';

  @override
  String get obAiPremiumBody =>
      'Photos without counting, weekly plans, the planning chat and a coach who writes.';

  @override
  String get obAiPremiumTitle => 'Premium for every day';

  @override
  String get obAiSubtitle =>
      'Photograph a meal and get it estimated, have a week of meals and the shopping list planned — for you or your whole household.';

  @override
  String get obAiTitle => 'AI that thinks along.';

  @override
  String get obBodyActivity => 'Daily life & movement';

  @override
  String get obBodyAge => 'Age';

  @override
  String obBodyAgeValue(int years) {
    return '$years years';
  }

  @override
  String get obBodyEyebrow => 'Nutrition';

  @override
  String get obBodyHeight => 'Height';

  @override
  String get obBodyPreviewTitle => 'Your daily target';

  @override
  String get obBodySubtitle =>
      'Only for the calorie and protein calculation. All of it stays private.';

  @override
  String get obBodyTitle => 'A few numbers.';

  @override
  String get obBodyWeight => 'Weight';

  @override
  String get obCycleDays => 'days';

  @override
  String get obCycleLengthTitle => 'How long is one cycle?';

  @override
  String get obCycleNote =>
      'The cycle ending is not the end: your streak carries on and you move up to the next tier.';

  @override
  String get obEquipmentBodyweight => 'Bodyweight only';

  @override
  String get obEquipmentBodyweightBody => 'No equipment. Works anyway.';

  @override
  String get obEquipmentFullGym => 'Full gym';

  @override
  String get obEquipmentFullGymBody => 'Barbell, machines, cables.';

  @override
  String get obEquipmentHome => 'Home gym';

  @override
  String get obEquipmentHomeBody => 'Dumbbells, bands, pull-up bar.';

  @override
  String get obExample1Clarity => 'Halve my screen time, get my head back';

  @override
  String get obExample1Custom => 'My thing, my rules';

  @override
  String get obExample1Discipline => '100 days, no excuses';

  @override
  String get obExample1Fat => '8 kg down by summer';

  @override
  String get obExample1Fit => '5 km under 25 minutes';

  @override
  String get obExample1Muscle => '5 kg of muscle in 100 days';

  @override
  String get obExample1Sober => '100 days completely dry';

  @override
  String get obExample2Clarity => '100 days without doomscrolling';

  @override
  String get obExample2Discipline => 'Up at 6 every morning, no debate';

  @override
  String get obExample2Fat => 'Fit into my old jeans again';

  @override
  String get obExample2Fit => 'Up the stairs without stopping';

  @override
  String get obExample2Muscle => 'Finally 10 clean pull-ups';

  @override
  String get obExample2Sober => 'No sugar, no alcohol, no exceptions';

  @override
  String get obExperienceAdvanced => 'Experienced';

  @override
  String get obExperienceAdvancedBody =>
      'More than three years. Volume is your lever.';

  @override
  String get obExperienceBeginner => 'Beginner';

  @override
  String get obExperienceBeginnerBody =>
      'Under a year of consistency. Technique before weight.';

  @override
  String get obExperienceIntermediate => 'Intermediate';

  @override
  String get obExperienceIntermediateBody =>
      'One to three years. You know what RPE 8 feels like.';

  @override
  String get obGoalSubtitle =>
      'One goal. Everything else — training plan, nutrition plan, streak — is built from it.';

  @override
  String get obGoalTitle => 'What is this about?';

  @override
  String get obHabitDailyTarget => 'Daily target';

  @override
  String get obHabitRecommended => 'recommended';

  @override
  String get obHabitsSubtitlePreselected =>
      'What fits your goal is preselected. Change it however you like.';

  @override
  String get obHabitsSubtitleTooMany =>
      'That is a lot. Experience says people stick with three or four — better fewer and actually done.';

  @override
  String get obHabitsTitle => 'What counts every day?';

  @override
  String get obIdentityNameHint => 'Your name';

  @override
  String get obIdentitySubtitle =>
      'This is how friends see you — in the feed, in requests and in the league.';

  @override
  String get obIdentityTitle => 'How should your people see you?';

  @override
  String get obKcalEyebrow => 'Nutrition';

  @override
  String get obKcalSubtitle =>
      'Computed from your numbers — or set your own. You can change both at any time.';

  @override
  String get obKcalTitle => 'Your daily target.';

  @override
  String obPlanBonus(int percent) {
    return '+$percent % XP';
  }

  @override
  String get obPlanNutrition => 'With nutrition plan';

  @override
  String get obPlanNutritionBody =>
      'A calorie target and a food diary. Optional — without it you just tick off the day.';

  @override
  String get obPlanTraining => 'With training plan';

  @override
  String get obPlanTrainingBody =>
      'Your own split and exercises, every set logged with progression tips. Optional — without it you just tick off the workout.';

  @override
  String get obPointBeyondBody =>
      'After that it carries on — next tier, harder targets, same streak.';

  @override
  String get obPointBeyondTitle => 'Day 100 is not the end';

  @override
  String get obPointGoalBody =>
      'No goal, no plan. You say what this is about — the app builds training, nutrition or a streak around it.';

  @override
  String get obPointGoalTitle => 'The goal comes first';

  @override
  String get obPointPrivacyBody =>
      'Friends see what you share, nobody else. Open source — and if you like, on your own server.';

  @override
  String get obPointPrivacyTitle => 'Yours';

  @override
  String get obPointSocialBody =>
      'Not an anonymous counter. If Marcel was at the gym today and you were not, it says so. That is the point.';

  @override
  String get obPointSocialTitle => 'Your people see everything';

  @override
  String get obPrivacyEyebrow => 'Privacy';

  @override
  String get obPrivacySubtitle =>
      'Only friends you connect yourself ever see anything — no strangers, no public profile. And of that, only what you switch on here.';

  @override
  String get obPrivacyTitle => 'Who sees what.';

  @override
  String obSetsAndMinutes(int sets, int minutes) {
    return '$sets sets · $minutes min';
  }

  @override
  String get obSexFemale => 'female';

  @override
  String get obSexMale => 'male';

  @override
  String get obSplitEyebrow => 'Training plan';

  @override
  String get obSplitSubtitle =>
      'Pick how your week is arranged. We suggest exercises for it — change any of them.';

  @override
  String get obSplitTitle => 'Your split.';

  @override
  String get obStartChallenge => 'Start the challenge';

  @override
  String obStartFailed(String message) {
    return 'Could not start: $message';
  }

  @override
  String get obStatementHint => 'I want to …';

  @override
  String get obStatementSubtitle =>
      'You will see this sentence on every hard day. So write the real one, not the presentable one.';

  @override
  String get obStatementTitle => 'Say it in one sentence.';

  @override
  String get obStep1 => 'Step 1';

  @override
  String get obStep2 => 'Step 2';

  @override
  String get obStep3 => 'Step 3';

  @override
  String get obStep4 => 'Step 4';

  @override
  String get obSummaryAlmostDone => 'Almost there';

  @override
  String obSummaryBonusNutrition(int percent) {
    return 'Nutrition plan on: +$percent % XP for every day closed on target';
  }

  @override
  String get obSummaryBonusSection => 'Bonus';

  @override
  String obSummaryBonusTraining(int percent) {
    return 'Training plan on: +$percent % XP for every logged workout';
  }

  @override
  String get obSummaryDailySection => 'This counts daily';

  @override
  String obSummaryDayOne(String emoji, String goal, int days) {
    return '$emoji $goal · Day 1 of $days';
  }

  @override
  String get obSummaryEyebrow => 'Your plan';

  @override
  String get obSummaryFriendsNote =>
      'Next: connect friends. Almost nobody lasts 100 days alone — with an audience they do.';

  @override
  String get obSummaryMissing => 'A few details are still missing.';

  @override
  String get obSummaryNutritionSection => 'Nutrition plan';

  @override
  String get obSummaryPrivacyAllShared =>
      'All habits and your streak. Body stats and the food diary stay private.';

  @override
  String get obSummaryPrivacySection => 'Shared with friends';

  @override
  String obSummaryPrivacySome(String habits) {
    return 'Your streak and habits — except $habits, which stays private. Body stats and the food diary stay private too.';
  }

  @override
  String obSummaryTitle(int days) {
    return '$days days, starting today.';
  }

  @override
  String get obSummaryTrainingSection => 'Training plan';

  @override
  String get obTrainingDaysPerWeek => 'Training days per week';

  @override
  String get obTrainingEquipment => 'Equipment';

  @override
  String get obTrainingExperience => 'Experience';

  @override
  String get obTrainingEyebrow => 'Training';

  @override
  String get obTrainingNoPlanHint =>
      'Without a plan the app only counts whether you trained.';

  @override
  String obTrainingSplitHint(String split) {
    return 'Suggested for this: $split. You choose on the next page.';
  }

  @override
  String get obTrainingSubtitle =>
      'Training days count for the streak. With the training plan you also choose a split and your exercises on the next page.';

  @override
  String get obTrainingTitle => 'How often and with what?';

  @override
  String get obWelcomeEyebrow => '100 days and far beyond';

  @override
  String get obWelcomeMascot =>
      'Hi, I\'m Funki, your flame. Feed me one day at a time and watch me grow.';

  @override
  String get obWelcomeSubtitle =>
      'Set a goal. Get a plan. After that only one thing counts: whether you showed up today — and whether your people can see it.';

  @override
  String get obWelcomeTitle => 'You do not need a new you.\nYou need 100 days.';

  @override
  String get peerActivityAscended => 'Reached the next tier';

  @override
  String peerActivityCheckIn(String emoji, String habit) {
    return '$emoji $habit done';
  }

  @override
  String get peerActivityFreeze => 'Streak frozen';

  @override
  String get peerActivityMissed => 'Missed a day';

  @override
  String get peerActivityNone => 'Nothing yet';

  @override
  String get peerActivityRelapse => 'Relapse logged';

  @override
  String get peerActivityStarted => 'Challenge started';

  @override
  String planAccepted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals planned.',
      one: 'One meal planned.',
    );
    return '$_temp0';
  }

  @override
  String get planAddMeal => 'Add a meal';

  @override
  String get planBmr => 'Basal metabolic rate (BMR)';

  @override
  String get planCarbs => 'Carbs';

  @override
  String get planCarbsShort => 'Carbs';

  @override
  String planCleanDays(int days) {
    return '$days days clean';
  }

  @override
  String get planContext => 'Context';

  @override
  String get planCurrentBadge => 'current';

  @override
  String get planDeloadBadge => 'deload';

  @override
  String get planEditTraining => 'Edit split and exercises';

  @override
  String get planEmptySlot => 'Nothing planned';

  @override
  String get planEnableNutrition => 'Turn on the nutrition plan';

  @override
  String planEnableNutritionBody(int percent) {
    return 'Set a calorie target and keep a food diary on Today — every day closed on target earns +$percent % XP.';
  }

  @override
  String get planEnableTraining => 'Turn on the training plan';

  @override
  String planEnableTrainingBody(int percent) {
    return 'Choose a split, adjust the exercises and log every set — each logged workout earns +$percent % XP.';
  }

  @override
  String get planExpectedChange => 'Expected change';

  @override
  String get planFat => 'Fat';

  @override
  String get planFiber => 'Fibre';

  @override
  String get planKcal => 'kcal';

  @override
  String planKcalPerDay(int kcal) {
    return '$kcal kcal per day';
  }

  @override
  String get planKcalPerDayShort => 'kcal / day';

  @override
  String get planLoadFailed => 'Could not load. Pull to try again.';

  @override
  String planMealMacros(int kcal, int protein) {
    return '$kcal kcal · ${protein}g P';
  }

  @override
  String get planMeals => 'Meals';

  @override
  String planMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get planNeedsAi =>
      'Planning with the AI needs your account\'s allowance or your own key (Settings → AI). You can always add meals by hand.';

  @override
  String planNutritionDeficit(int percent, int tdee) {
    return 'A $percent% deficit below your $tdee kcal expenditure. That is roughly 0.5 kg of fat a week — fast enough to see, slow enough to keep the muscle.';
  }

  @override
  String planNutritionMaintain(int tdee) {
    return 'Maintenance at $tdee kcal. Habit and performance first, body composition second.';
  }

  @override
  String planNutritionSideGoal(int tdee) {
    return 'Maintenance at $tdee kcal. Your goal is elsewhere — nutrition just should not slow you down.';
  }

  @override
  String planNutritionSurplus(int percent, int tdee) {
    return 'A $percent% surplus over your $tdee kcal expenditure. Lean bulk: enough to build, little enough that it is not just fat.';
  }

  @override
  String get planNutritionTarget => 'Your daily target';

  @override
  String planNutritionTargetLine(int kcal, int protein, int carbs, int fat) {
    return '$kcal kcal · $protein g protein · $carbs g carbs · $fat g fat';
  }

  @override
  String planPerWeek(String value) {
    return '$value kg/week';
  }

  @override
  String get planProtein => 'Protein';

  @override
  String get planTabAbstinence => 'Clean';

  @override
  String get planTabMeals => 'Meal plan';

  @override
  String get planTabShopping => 'Shopping';

  @override
  String get planTabTraining => 'Training';

  @override
  String get planTdee => 'Total expenditure (TDEE)';

  @override
  String get planToday => 'TODAY';

  @override
  String get planWater => 'Water';

  @override
  String planWeekAccept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Take these $count meals',
      one: 'Take this meal',
    );
    return '$_temp0';
  }

  @override
  String get planWeekAgain => 'Another proposal';

  @override
  String get planWeekAi => 'Plan the week';

  @override
  String get planWeekAnyTime => 'Any';

  @override
  String get planWeekDays => 'Days';

  @override
  String get planWeekFailed =>
      'No usable plan this time. Try again, or with fewer days.';

  @override
  String planWeekNumber(int week) {
    return 'Week $week';
  }

  @override
  String get planWeekPropose => 'Make a proposal';

  @override
  String get planWeekSlots => 'Meals';

  @override
  String get planWeekTime => 'Cooking time';

  @override
  String get planWeekWishHint =>
      'Wishes? e.g. no fish, Wednesday something quick, lots of veg';

  @override
  String get planWeekWorking => 'Planning your week … this takes a moment.';

  @override
  String planWorkoutSummary(int sets, int minutes) {
    return '$sets sets · ≈ $minutes min';
  }

  @override
  String plannerAdded(String name) {
    return 'On the list: $name';
  }

  @override
  String get plannerDone => 'Done.';

  @override
  String get plannerFailed => 'That did not work. Try again in a moment.';

  @override
  String get plannerHint => 'What should change?';

  @override
  String get plannerIntro =>
      'Tell me what you need: \"no fish this week\", \"Wednesday something quick\", \"we still have rice\". I change the plan and the list directly — every change can be undone.';

  @override
  String get plannerListMade => 'New shopping list from the plan';

  @override
  String plannerRemoved(String name) {
    return 'Off the list: $name';
  }

  @override
  String plannerRemovedMeal(String day, String slot) {
    return '$day, $slot: removed';
  }

  @override
  String plannerSetMeal(String day, String slot, String title) {
    return '$day, $slot: $title';
  }

  @override
  String get plannerUndo => 'Undo';

  @override
  String portionsCount(String n) {
    return '$n portions';
  }

  @override
  String pressureBodyBehind(String activity, int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days streak',
      one: '1 day streak',
    );
    return '$activity · $_temp0. You are still on zero today.';
  }

  @override
  String get pressureBodyDone => 'You too. Keep it up.';

  @override
  String pressureManyActive(int count) {
    return '$count of your people were already out today';
  }

  @override
  String pressureOneActive(String name) {
    return '$name was already out today';
  }

  @override
  String get privacyAlwaysPrivate =>
      'Always private, no switch needed: body stats, calorie targets and the food diary. The server hands them to nobody but you.';

  @override
  String get privacyFromNowOn =>
      'Changes apply from now on. What friends already received stays with them — a habit you make private disappears for new entries, not for old ones.';

  @override
  String get privacyHabitsSub =>
      'A private habit is invisible to friends — its check-ins and relapses too. Your streak for them counts the shared ones.';

  @override
  String get privacyHabitsTitle => 'Habits';

  @override
  String get privacyMoreTitle => 'More';

  @override
  String get privacyPrivate => 'Only you';

  @override
  String get privacySaved => 'Privacy settings saved';

  @override
  String get privacyShared => 'Friends see it';

  @override
  String get privacyStatement => 'Goal sentence';

  @override
  String get privacyStatementSub =>
      'Your goal in your own words, shown on your profile.';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyWorkouts => 'Workout details';

  @override
  String get privacyWorkoutsSub =>
      'Session, sets and weights. Off: friends only see that you trained.';

  @override
  String get profileCheer => 'Cheer';

  @override
  String get profileCheerSent => 'Cheered.';

  @override
  String profileDaysCount(int days) {
    return '$days days';
  }

  @override
  String get profileDisconnect => 'Disconnect';

  @override
  String get profileHabits => 'Habits';

  @override
  String get profileHistory => 'History';

  @override
  String get profileNudge => 'Nudge';

  @override
  String get profileNudgeSent => 'Nudge sent.';

  @override
  String get profileRemoveBody =>
      'This deletes their entire history from your device. The only way back is to connect again.';

  @override
  String profileRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileUnknownBody =>
      'Nothing about this identity is on your device.';

  @override
  String get profileUnknownTitle => 'Unknown';

  @override
  String promptAdjustHabitLine(
    String habit,
    String target,
    int days,
    int streak,
  ) {
    return '- $habit: target $target, ${days}x per week, streak $streak';
  }

  @override
  String promptAdjustTargets(
    int kcal,
    int protein,
    int carbs,
    int fat,
    int tdee,
    String wish,
    int min,
    int max,
    String format,
  ) {
    return 'You are a nutrition coach. Current daily target: $kcal kcal, $protein g protein, $carbs g carbs, $fat g fat. Energy expenditure: $tdee kcal.\nThe user wants: \"$wish\"\n\nPropose new targets. Stay between $min and $max kcal and never more than 25% below the expenditure.\nAnswer with JSON only, exactly in this form, the reason in English:\n$format';
  }

  @override
  String promptAdjustments(
    int day,
    int total,
    int percent,
    String statement,
    String habits,
  ) {
    return 'You are a training and habit coach. Write in English, second person.\nThe user is on day $day of $total.\nHit rate: $percent%.\nGoal: \"$statement\"\n\n$habits\n\nGive at most 4 concrete adjustments, one per line, at most 15 words each. No preamble, no numbering, no emoji.';
  }

  @override
  String promptBriefing(
    String persona,
    String statement,
    int day,
    int total,
    String tier,
    int streak,
    int longest,
    String doneToday,
    String hour,
    String habits,
    String peers,
  ) {
    return 'You are the coach in a 100-day challenge app. Write in English, second person.\n$persona\nTwo sentences at most. No emoji at the start of a line. No quotation marks.\n\nThe goal: \"$statement\"\nDay $day of $total (tier: $tier)\nCurrent streak: $streak days, longest: $longest\nDone today: $doneToday\nTime of day: $hour:00\n\nHabits:\n$habits\n\nFriends:\n$peers\n\nAnswer in exactly this format:\nTITLE: <at most 6 words>\nTEXT: <1-2 sentences>';
  }

  @override
  String promptFoodEstimate(String text, String format) {
    return 'You are a nutrition assistant. Estimate what this person ate:\n\"$text\"\n\nFor each food, estimate the total weight in grams (2 eggs are about 110 g, not 2) and the calories and macros of that whole amount.\nAnswer with JSON only, in this form, names in English:\n$format';
  }

  @override
  String promptFoodPhoto(String hint, String format) {
    return 'You are a nutrition assistant. The photo shows what this person is about to eat. Their note: \"$hint\"\n\nList every food you can see. For each, estimate the weight in grams from the plate, the cutlery and the packaging around it, and the calories and macros of that whole amount. Leave out anything you cannot see. If the photo shows no food, answer with an empty foods list.\nAnswer with JSON only, in this form, names in English:\n$format';
  }

  @override
  String promptHabitLine(String emoji, String habit, int streak, String unit) {
    return '- $emoji $habit: $streak $unit';
  }

  @override
  String promptMealIdeas(String meal, int kcal, int protein, String wish) {
    return 'Suggest 3 simple ideas for $meal with about $kcal kcal and at least $protein g protein each. Wish: $wish\nOne idea per line, at most 12 words each, with the estimated kcal at the end. In English. No numbering, no preamble.';
  }

  @override
  String promptMealPlan(
    String days,
    String people,
    String extra,
    String format,
  ) {
    return 'You plan home cooking for a household. Plan these meals (day: slots, the slot names in brackets are only for you):\n$days\n\nWho eats:\n$people\n$extra\n\nSimple, varied dishes from a normal supermarket. Reuse ingredients across the week so little is left over. One recipe per meal with servings for the whole household, the calories and macros of ONE serving, ingredients for all servings in g, ml or pieces (unit \"g\", \"ml\", \"piece\", \"tbsp\" or \"tsp\") with a category (produce, bakery, dairy, meat, fish, pantry, frozen, drinks, other), and short steps. Use the slot names breakfast, lunch, snack, dinner. Titles, ingredients and steps in English.\nAnswer with JSON only, in this form:\n$format';
  }

  @override
  String get promptNo => 'no';

  @override
  String get promptNoFriends => '- no friends connected';

  @override
  String promptNudge(String name, int day, int streak) {
    return 'Write a single short taunt in English aimed at $name, who has done nothing for their own challenge today. The sender is on day $day with a $streak day streak. At most 12 words, cheeky but friendly, no bullying, no quotation marks. Output only the message.';
  }

  @override
  String get promptPeerActive => 'ALREADY active today';

  @override
  String get promptPeerInactive => 'nothing yet today';

  @override
  String promptPeerLine(String name, int streak, String status) {
    return '- $name: $streak day streak, $status';
  }

  @override
  String get promptPersonaCalm => 'You are calm and matter-of-fact.';

  @override
  String get promptPersonaCelebrate =>
      'You are brief and proud, without schmaltz.';

  @override
  String get promptPersonaDemanding => 'You are demanding and concrete.';

  @override
  String get promptPersonaDirect =>
      'You are direct and mildly provocative, never insulting.';

  @override
  String get promptPersonaRecover =>
      'You are sober and respectful. No pity, no blame.';

  @override
  String promptPlanAllergies(String list) {
    return 'allergic to $list';
  }

  @override
  String promptPlanAvoid(String titles) {
    return 'Recently eaten, please not again: $titles.';
  }

  @override
  String promptPlanDislikes(String list) {
    return 'does not like $list';
  }

  @override
  String promptPlanKcal(int kcal) {
    return '$kcal kcal a day';
  }

  @override
  String promptPlanMinutes(int minutes) {
    return 'At most $minutes minutes of cooking per meal.';
  }

  @override
  String promptPlanProtein(int grams) {
    return '$grams g protein a day';
  }

  @override
  String promptPlanWish(String wish) {
    return 'Their wish: \"$wish\"';
  }

  @override
  String get promptUnitClean => 'days clean';

  @override
  String get promptUnitStreak => 'days streak';

  @override
  String get promptYes => 'yes';

  @override
  String get pushCheer => 'Cheers from friends';

  @override
  String get pushFriendActivity => 'A friend showed up and you have not yet';

  @override
  String get pushFriendRequest => 'Friend requests';

  @override
  String get pushNudge => 'Nudges from friends';

  @override
  String qtyPieces(String n) {
    return '$n pc';
  }

  @override
  String qtyTbsp(String n) {
    return '$n tbsp';
  }

  @override
  String qtyTsp(String n) {
    return '$n tsp';
  }

  @override
  String get questDone => 'Quest done — together.';

  @override
  String questProgress(int mine, int theirs, String name) {
    return 'You $mine · $name $theirs';
  }

  @override
  String questTitle(int target) {
    return 'Quest this week: $target check-ins together';
  }

  @override
  String get recipeEatenAsPlanned => 'Eaten as planned';

  @override
  String get recipeInDiary => 'In your diary';

  @override
  String recipeIngredients(int servings) {
    return 'Ingredients for $servings';
  }

  @override
  String get recipeLogged => 'In your diary.';

  @override
  String recipePerServing(int kcal, int protein, int carbs, int fat) {
    return 'One portion: $kcal kcal · $protein g protein · $carbs g carbs · $fat g fat';
  }

  @override
  String get recipeRemove => 'Take off the plan';

  @override
  String get recipeSteps => 'How to';

  @override
  String recipeYourShare(String portions, int kcal, int protein) {
    return 'Your share: $portions · $kcal kcal · $protein g protein';
  }

  @override
  String relativeDays(int count) {
    return '$count days ago';
  }

  @override
  String relativeHours(int count) {
    return '$count h ago';
  }

  @override
  String get relativeJustNow => 'just now';

  @override
  String relativeMinutes(int count) {
    return '$count min ago';
  }

  @override
  String get relativeYesterday => 'yesterday';

  @override
  String ringDayOfTotal(int day, int total) {
    return 'Day $day / $total';
  }

  @override
  String ringDayStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'days streak',
      one: 'day streak',
    );
    return '$_temp0';
  }

  @override
  String scanCameraUnavailableBody(String code) {
    return 'It works without the camera too: have the invite link sent to you and paste it below.\n\n$code';
  }

  @override
  String get scanCameraUnavailableTitle => 'Camera unavailable';

  @override
  String get scanHint => 'Point the camera at your friend’s QR code.';

  @override
  String get scanPasteInstead => 'Paste a link instead';

  @override
  String get scanPasteTitle => 'Invite link';

  @override
  String get scanTitle => 'Scan a code';

  @override
  String get setAboutBody =>
      'No ads, no tracking, no selling of data. Your account holds what the app needs, friends see what you share. The source is open — check it instead of believing it, or run your own server.';

  @override
  String get setAboutSection => 'About';

  @override
  String get setAboutTitle => '100 days and far beyond';

  @override
  String get setAccountSection => 'Account';

  @override
  String get setAi => 'AI';

  @override
  String get setAiSubFree =>
      'Photos, estimates, meal plans — free with a monthly allowance';

  @override
  String get setCoachSection => 'Coach';

  @override
  String get setDeleteAccount => 'Delete account';

  @override
  String get setDeleteAccountBody =>
      'Your streak, your plans, your diary and your friendships are deleted on the server, for good. This cannot be undone.';

  @override
  String get setDeleteAccountFailed =>
      'The account could not be deleted. Check your connection and try again.';

  @override
  String get setDeleteAccountSub =>
      'Deletes your account and everything in it.';

  @override
  String get setDeleteAccountTitle => 'Delete your account?';

  @override
  String get setLanguage => 'App language';

  @override
  String get setLanguageEnglish => 'English';

  @override
  String get setLanguageGerman => 'Deutsch';

  @override
  String get setLanguageSection => 'Language';

  @override
  String get setLanguageSystem => 'System language';

  @override
  String setLanguageSystemSub(String language) {
    return 'Follows your phone. Currently: $language';
  }

  @override
  String get setPrivacy => 'Privacy';

  @override
  String get setPrivacySub => 'What your friends see';

  @override
  String get setServer => 'Server';

  @override
  String setServerCustom(String host) {
    return 'Own server: $host';
  }

  @override
  String get setServerDefault => 'The 100 Days server';

  @override
  String get setSignOut => 'Sign out';

  @override
  String get setSignOutBody =>
      'Everything is saved in your account; it is back as soon as you sign in again. This phone forgets it until then.';

  @override
  String get setSignOutSub => 'Your data stays in your account.';

  @override
  String get setStreakMode => 'How strict is your streak?';

  @override
  String get setStreakModeNote =>
      'A change applies from tomorrow. Today and the days behind you stay counted the way they were. Your friends count your streak by the same mode.';

  @override
  String get setStreakModeSection => 'Streak';

  @override
  String setSyncDone(int sent, int received) {
    return 'Up to date · $sent sent, $received received';
  }

  @override
  String get setSyncNever => 'Not synced yet.';

  @override
  String get setSyncNow => 'Sync now';

  @override
  String get setSyncOffline => 'Offline — everything is kept and sent later.';

  @override
  String get setViewSource => 'View the source';

  @override
  String get shopAddHint => 'Add something …';

  @override
  String get shopBakery => 'Bakery';

  @override
  String shopCadenceLine(String cadence) {
    return 'Shopping: $cadence';
  }

  @override
  String shopCheckedBy(String name) {
    return 'in the basket · $name';
  }

  @override
  String get shopDairy => 'Dairy & eggs';

  @override
  String get shopDrinks => 'Drinks';

  @override
  String get shopEmptyBody =>
      'Make one from the meal plan — everything for the days until the next trip, added up and sorted by aisle — or start an empty one.';

  @override
  String get shopEmptyTitle => 'No list yet';

  @override
  String get shopExtraList => 'Extra list';

  @override
  String get shopFinish => 'Done shopping';

  @override
  String shopFinishMoving(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done — move $count to next time',
      one: 'Done — move the rest to next time',
    );
    return '$_temp0';
  }

  @override
  String get shopFish => 'Fish';

  @override
  String get shopFromPlan => 'List from plan';

  @override
  String get shopFrozen => 'Frozen';

  @override
  String get shopHousehold => 'Household';

  @override
  String get shopMeat => 'Meat';

  @override
  String get shopOther => 'Other';

  @override
  String get shopPantry => 'Pantry';

  @override
  String get shopProduce => 'Fruit & veg';

  @override
  String shopProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String skyStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars in your sky — one for every day you finish.',
      one: '1 star in your sky — one for every day you finish.',
      zero:
          'No star in your sky yet. The first comes with the first day you finish.',
    );
    return '$_temp0';
  }

  @override
  String get socialFindable => 'Findable via contacts';

  @override
  String get socialFindableSub =>
      'People with your e-mail address (or verified number) in their contacts can find you.';

  @override
  String get socialFoundTitle => 'Being found';

  @override
  String get socialLeague => 'Public weekly league';

  @override
  String get socialLeagueSub =>
      'Compete with people beyond your friends. They see your name, emoji and weekly XP — nothing else.';

  @override
  String get socialPushNotConfigured =>
      'This build has no push service set up; reminders still come from the phone itself.';

  @override
  String get socialPushTitle => 'Push notifications';

  @override
  String get socialSettingsSub => 'Username, being found, league, pushes';

  @override
  String get socialSettingsTitle => 'Friends & notifications';

  @override
  String get socialTabFeed => 'Feed';

  @override
  String socialTabFriends(int count) {
    return 'Friends ($count)';
  }

  @override
  String get socialTabLeague => 'League';

  @override
  String get splitBlurbBroSplit =>
      'Chest, back, legs, shoulders, arms — one muscle group per day. For five days or more.';

  @override
  String get splitBlurbFullBody =>
      'Every session hits everything. The best trade-off on two or three days.';

  @override
  String get splitBlurbPplUpperLower =>
      'Five sessions: PPL plus an upper and a lower day. Made for five days.';

  @override
  String get splitBlurbPushPullLegs =>
      'Pushing, pulling, legs — rotating. Strong on three or six days.';

  @override
  String get splitBlurbUpperLower =>
      'Upper body and legs alternate. Ideal on four days.';

  @override
  String get splitBroSplit => 'Body-part split';

  @override
  String get splitFullBody => 'Full body';

  @override
  String get splitPplUpperLower => 'Push / Pull / Legs + Upper / Lower';

  @override
  String get splitPushPullLegs => 'Push / Pull / Legs';

  @override
  String get splitRecommended => 'recommended';

  @override
  String get splitUpperLower => 'Upper / Lower';

  @override
  String get stageBlaze => 'Bonfire';

  @override
  String get stageBlue => 'Blue flame';

  @override
  String get stageEmber => 'Ember';

  @override
  String get stageFinal => 'Final form. Nothing left but to keep burning.';

  @override
  String get stageFlame => 'Flame';

  @override
  String get stageFlicker => 'Little flame';

  @override
  String stageFrom(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'From $days days',
      one: 'From 1 day',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String get stageGalaxy => 'Galaxy';

  @override
  String get stageInferno => 'Inferno';

  @override
  String stageNext(String stage, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$stage in $_temp0';
  }

  @override
  String get stageNova => 'Supernova';

  @override
  String get stagePlasma => 'Plasma';

  @override
  String get stageSpark => 'Spark';

  @override
  String get statDay => 'Day';

  @override
  String get statRecord => 'Record';

  @override
  String get statStreak => 'Streak';

  @override
  String get statXp => 'XP';

  @override
  String get statsCurrentStreak => 'Current streak';

  @override
  String get statsFlameTitle => 'Your flame';

  @override
  String get statsFullDays => 'Full days';

  @override
  String statsHabitProgress(int done, int planned, int percent) {
    return '$done of $planned planned days ($percent %)';
  }

  @override
  String statsHistorySince(String date) {
    return 'Since $date';
  }

  @override
  String get statsHitRate => 'Hit rate';

  @override
  String get statsLevel => 'Level';

  @override
  String statsLevelNumber(int level) {
    return 'Level $level';
  }

  @override
  String get statsLongestStreak => 'Longest streak';

  @override
  String get statsNoXpYet => 'No XP yet. It arrives with the first tick.';

  @override
  String get statsPerHabit => 'Per habit';

  @override
  String statsPercent(String value) {
    return '$value %';
  }

  @override
  String get statsWeeklyXp => 'XP over recent weeks';

  @override
  String statsXpToNextLevel(int remaining, int level, int current, int total) {
    return '$remaining XP to level $level ($current / $total)';
  }

  @override
  String get streakModeBalanced => 'Balanced';

  @override
  String get streakModeBalancedSub =>
      'Every habit is due, and a miss breaks the streak. A relapse only resets that one habit — do the rest and the day still counts.';

  @override
  String get streakModeGentle => 'Gentle';

  @override
  String get streakModeGentleSub =>
      'A day counts once every habit is done. A day with at least one habit done holds the streak — it only breaks on a day with nothing done.';

  @override
  String get streakModeStrict => 'Strict';

  @override
  String get streakModeStrictSub =>
      'Every habit is due, and a miss breaks the streak. After a relapse the day does not count — but the streak holds, and your other habits keep theirs.';

  @override
  String get targetClean => 'clean';

  @override
  String targetCount(int count) {
    return '${count}x';
  }

  @override
  String get targetDone => 'done';

  @override
  String targetGrams(int count) {
    return '$count g';
  }

  @override
  String targetKcal(int count) {
    return '$count kcal';
  }

  @override
  String targetMinutes(int count) {
    return '$count min';
  }

  @override
  String targetPages(int count) {
    return '$count pages';
  }

  @override
  String targetSteps(int count) {
    return '$count steps';
  }

  @override
  String get tier0 => 'The first 100';

  @override
  String get tier1 => 'Beyond the 100';

  @override
  String get tier2 => 'Three hundred';

  @override
  String get tier3 => 'The year';

  @override
  String get tier4 => 'Unbending';

  @override
  String get tier5 => 'Legend';

  @override
  String tierNumbered(int rank) {
    return 'Legend $rank';
  }

  @override
  String get tileCheckOff => 'Check off';

  @override
  String get tileCleanToday => 'Clean today';

  @override
  String get tileDone => 'Done';

  @override
  String tileDoneWith(String target) {
    return 'Done · $target';
  }

  @override
  String get tileHoldExplain => 'Press and hold to check in.';

  @override
  String get tileHoldHint => 'Hold';

  @override
  String get tileLogAmount => 'Log';

  @override
  String get tileRelapse => 'Relapse';

  @override
  String get tileRelapseLogged => 'Relapse logged — start again tomorrow.';

  @override
  String get tileRestToday => 'Rest day today per the plan';

  @override
  String tileStreakBadge(int streak) {
    return '$streak 🔥';
  }

  @override
  String tileTarget(String target) {
    return 'Target: $target';
  }

  @override
  String get tileUpdateAmount => 'Update';

  @override
  String togetherNoStreak(String name) {
    return 'Start a streak with $name: both show up today.';
  }

  @override
  String togetherStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row together',
      one: '1 day in a row together',
    );
    return '$_temp0';
  }

  @override
  String trainingPhaseBuild(int week, int block) {
    return 'Build $week/3 · Block $block';
  }

  @override
  String get trainingPhaseDeload => 'Deload';

  @override
  String trainingRationale(int days, String split) {
    return '$days training days a week as \"$split\". Three weeks of building, then a deload week — so you last 100 days without burning out.';
  }

  @override
  String get usernameNone => 'None — you are found by invite only';

  @override
  String get usernameRules => '3–20 letters a–z, digits or _';

  @override
  String get usernameTaken => 'That username is taken.';

  @override
  String get usernameTitle => 'Username';

  @override
  String get weekdayFri => 'FRI';

  @override
  String get weekdayMon => 'MON';

  @override
  String get weekdaySat => 'SAT';

  @override
  String get weekdayShortFri => 'Fr';

  @override
  String get weekdayShortMon => 'Mo';

  @override
  String get weekdayShortSat => 'Sa';

  @override
  String get weekdayShortSun => 'Su';

  @override
  String get weekdayShortThu => 'Th';

  @override
  String get weekdayShortTue => 'Tu';

  @override
  String get weekdayShortWed => 'We';

  @override
  String get weekdaySun => 'SUN';

  @override
  String get weekdayThu => 'THU';

  @override
  String get weekdayTue => 'TUE';

  @override
  String get weekdayWed => 'WED';

  @override
  String get widgetCold => 'Light the first spark today.';

  @override
  String get widgetDone => 'Fed today ✓';

  @override
  String get widgetFrozen => 'Frozen. The streak is safe.';

  @override
  String get widgetGoesOutIn => 'Goes out in';

  @override
  String get widgetOpen => 'Feed me before midnight!';

  @override
  String get widgetPromoAction => 'Add widget';

  @override
  String get widgetPromoBody =>
      'See Funki every time you unlock your phone. Fed, hungry or about to go out.';

  @override
  String get widgetPromoManual =>
      'Long-press your home screen, tap Widgets and pick 100 Days.';

  @override
  String get widgetPromoTitle => 'Your streak on the home screen';

  @override
  String get widgetRest => 'Rest day. I\'m saving energy.';

  @override
  String get workoutArms => 'Arms';

  @override
  String get workoutArmsFocus => 'Biceps and triceps';

  @override
  String get workoutBack => 'Back';

  @override
  String get workoutBackFocus => 'Lats, upper back and biceps';

  @override
  String get workoutChest => 'Chest';

  @override
  String get workoutChestFocus => 'Chest and triceps';

  @override
  String get workoutExercises => 'Exercises';

  @override
  String get workoutFullBodyA => 'Full body A';

  @override
  String get workoutFullBodyAFocus => 'Knee, push, pull';

  @override
  String get workoutFullBodyB => 'Full body B';

  @override
  String get workoutFullBodyBFocus => 'Hip, overhead, pull-up';

  @override
  String get workoutFullBodyC => 'Full body C';

  @override
  String get workoutFullBodyCFocus => 'Single leg, push, pull';

  @override
  String get workoutIntensity => 'Intensity';

  @override
  String get workoutLegs => 'Legs';

  @override
  String get workoutLegsFocus => 'Quads, hamstrings, glutes';

  @override
  String get workoutLower => 'Lower body';

  @override
  String get workoutLowerFocus => 'Legs and core';

  @override
  String get workoutMinutes => 'Minutes';

  @override
  String get workoutPull => 'Pull';

  @override
  String get workoutPullFocus => 'Back, biceps, rear delts';

  @override
  String get workoutPush => 'Push';

  @override
  String get workoutPushFocus => 'Chest, shoulders, triceps';

  @override
  String get workoutReps => 'Reps';

  @override
  String get workoutRest => 'Rest';

  @override
  String workoutRestSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String workoutRir(int rir) {
    return 'RIR $rir';
  }

  @override
  String get workoutRpeBody =>
      'RIR 2 means: after the set you could have done two more clean reps. Pick the weight that makes that true — the logger then tells you each time whether to add reps or weight.';

  @override
  String get workoutRpeTitle => 'Understanding RIR';

  @override
  String get workoutSets => 'Sets';

  @override
  String get workoutShoulders => 'Shoulders';

  @override
  String get workoutShouldersFocus =>
      'All three heads of the shoulder, plus core';

  @override
  String get workoutStart => 'Start workout';

  @override
  String get workoutUpper => 'Upper body';

  @override
  String get workoutUpperFocus => 'Push and pull';

  @override
  String get workoutWorkingSets => 'Working sets';

  @override
  String get gateLoadingAccount => 'Fetching your challenge…';

  @override
  String get gateLoadingAccountSlow =>
      'This is taking a while. Without a connection your challenge cannot be loaded onto this phone yet.';

  @override
  String get gateErrorTitle => 'Funki tripped over something.';

  @override
  String get setSignOutUnsentTitle => 'Not everything is sent yet';

  @override
  String setSignOutUnsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries from this phone have not reached the server yet.',
      one: '1 entry from this phone has not reached the server yet.',
    );
    return '$_temp0 Signed out now, it is lost. Go online and try again, or sign out anyway.';
  }

  @override
  String get setSignOutAnyway => 'Sign out anyway';

  @override
  String get setDeletingAccount => 'Deleting your account…';

  @override
  String get setDeleteAccountAppleNote =>
      'Apple asks you to confirm once more, so the app\'s access to your Apple ID can be revoked.';

  @override
  String get remindCardTitle => 'Should Funki remind you?';

  @override
  String get remindCardBody =>
      'One reminder in the evening while today is open, a warning when your streak is on the line, and a ping when a friend nudges you. Nothing else.';

  @override
  String get remindCardYes => 'Yes, remind me';

  @override
  String get remindCardLater => 'Not now';

  @override
  String get remindTitle => 'Reminders';

  @override
  String remindRowSub(String time) {
    return 'Daily at $time';
  }

  @override
  String get remindRowOff => 'Off';

  @override
  String get remindDaily => 'Daily reminder';

  @override
  String get remindDailySub =>
      'Funki only speaks up on days that are still open — never when you are done. If you do not react for a few days, he stops by himself.';

  @override
  String get remindTime => 'Time';

  @override
  String get remindWarning => 'Streak warning';

  @override
  String get remindWarningSub =>
      'Funki\'s last call late in the evening, when a streak of two days or more would end at midnight.';

  @override
  String get remindBlocked => 'Notifications are switched off for this app.';

  @override
  String get remindAllow => 'Allow notifications';

  @override
  String get remindBlockedHint =>
      'If nothing happens, switch them on in your phone\'s settings under 100 Days.';

  @override
  String get aiPurchaseRetryLater =>
      'Paid, but the server could not confirm it yet. The app tries again at its next start — or tap \"Restore purchase\" once you are online.';

  @override
  String get aiRestoreNothing =>
      'No subscription found to restore on this store account.';

  @override
  String get aiRestoreFailed =>
      'Restoring did not work. Check your connection and try again.';

  @override
  String get aiRestoring => 'Checking your purchases…';

  @override
  String get tileHoldLonger => 'Hold on until it is full';

  @override
  String get tileHoldTip => 'Tip: holding the row is quicker.';

  @override
  String get tileUndo => 'Undo';

  @override
  String tileMoreSemantics(String habit) {
    return 'More for $habit';
  }

  @override
  String get tileUndone => 'Taken back.';

  @override
  String get homeFreezeConfirmTitle => 'Freeze today?';

  @override
  String homeFreezeConfirmBody(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left freezes left in this cycle after this one.',
      one: 'This is your last freeze in this cycle.',
    );
    return 'Your streak survives today without growing. $_temp0 It cannot be taken back.';
  }

  @override
  String get homeYesterdayTitle => 'Yesterday slipped through';

  @override
  String homeYesterdayBodyFreeze(int streak, int left) {
    return 'Your $streak-day streak broke at midnight. Done it but forgot to tick it? Log it now. Or save the streak with a freeze ($left left).';
  }

  @override
  String homeYesterdayBody(int streak) {
    return 'Your $streak-day streak broke at midnight. Done it but forgot to tick it? Log it now — it shows as logged late.';
  }

  @override
  String get homeYesterdayLog => 'Log yesterday';

  @override
  String get homeYesterdayFreeze => 'Use a freeze';

  @override
  String get dayLogLate => 'Log';

  @override
  String get dayLogLateNote =>
      'Only yesterday can be logged late. Friends see that it was.';

  @override
  String get dayOpenDiary => 'Meals';

  @override
  String get dayOverNote =>
      'This day is over. Only yesterday can still be logged late.';

  @override
  String get profileEditTitle => 'Your profile';

  @override
  String get profileEditSub =>
      'Name and face — what friends see in requests, the feed and the league.';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileStatement => 'Your goal in one sentence';

  @override
  String stageDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days',
      one: '1 more day',
    );
    return '$_temp0';
  }

  @override
  String statsWeekLabel(String week) {
    return 'W$week';
  }

  @override
  String get habitsEditTitle => 'Your habits';

  @override
  String get habitsEditSub =>
      'Change a target, how often, or take a habit out. Past days keep counting by the rules they were counted with.';

  @override
  String get habitsEditRow => 'Habits';

  @override
  String habitsEditRowSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '1 habit',
    );
    return '$_temp0 — add, change, take out';
  }

  @override
  String habitsDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days a week',
      one: '1 day a week',
    );
    return '$_temp0';
  }

  @override
  String get habitsRemove => 'Take out';

  @override
  String habitsRemoveTitle(String habit) {
    return 'Take $habit out?';
  }

  @override
  String get habitsRemoveBody =>
      'From tomorrow it no longer counts. The days it was part of stay as they were.';

  @override
  String get habitsAdd => 'Add a habit';

  @override
  String get habitsAddCustom => 'Your own…';

  @override
  String get habitsCustomName => 'What is it?';

  @override
  String get habitsSave => 'Save changes';

  @override
  String get habitsSaved => 'Habits saved.';

  @override
  String get habitsFromTomorrow =>
      'Today is done already, so this counts from tomorrow.';

  @override
  String get habitsTrainingNote => 'Training days follow your training plan.';

  @override
  String get habitsKeepOne => 'At least one habit has to stay.';

  @override
  String setStreakModeConfirmTitle(String mode) {
    return 'Switch to $mode?';
  }

  @override
  String get setStreakModeConfirmBody =>
      'From tomorrow on. Today and every day before keep the mode they are counted in.';

  @override
  String get setStreakModeTomorrow => 'Switch from tomorrow';

  @override
  String setStreakModePending(String mode) {
    return 'Changes to $mode tomorrow.';
  }

  @override
  String get setAppSection => 'App';

  @override
  String get setTapToCheckIn => 'Tap instead of hold';

  @override
  String get setTapToCheckInSub =>
      'A tap checks a habit in. For anyone who cannot or does not want to hold a press.';

  @override
  String get setSound => 'Sounds';

  @override
  String get setSoundSub =>
      'Crackle, ignition and the slot machine. Silent mode keeps them quiet.';

  @override
  String get setRestart => 'Start again from day 1';

  @override
  String get setRestartSub =>
      'Same habits, a new day 1. Your history stays in your feed.';

  @override
  String get setRestartTitle => 'Start again from day 1?';

  @override
  String get setRestartBody =>
      'Your streak, your flame and the board start over today. Friends see the new start. This cannot be undone.';

  @override
  String get setRestartConfirm => 'Start again';

  @override
  String setServerInfo(String server) {
    return 'Server: $server';
  }

  @override
  String get habitsEveryDay => 'Every day';

  @override
  String get loginModeSignIn => 'Sign in';

  @override
  String get loginModeRegister => 'New account';

  @override
  String get loginPasswordRepeat => 'Password again';

  @override
  String get loginPasswordMismatch => 'The two passwords are not the same.';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginForgot => 'Forgot your password?';

  @override
  String get loginForgotNeedsEmail => 'Enter your e-mail address first.';

  @override
  String loginForgotSent(String email) {
    return 'If there is an account for $email, a link to set a new password is on its way.';
  }

  @override
  String get loginNewPasswordTitle => 'Set a new password';

  @override
  String get loginNewPasswordSave => 'Save password';

  @override
  String get loginNewPasswordSaved => 'Your new password is set.';

  @override
  String get celebrateEvolving => 'Funki is changing…';

  @override
  String celebrateEvolved(String stage) {
    return '$stage!';
  }

  @override
  String shareCardStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'days streak',
      one: 'day streak',
    );
    return '$_temp0';
  }

  @override
  String shareCardDay(int day) {
    return 'Day $day of my challenge';
  }

  @override
  String get ascendTitle => 'Cycle complete';

  @override
  String ascendNext(String tier) {
    return 'Welcome to $tier';
  }

  @override
  String get ascendBody =>
      'Streak, flame and history come along. The next hundred days start now.';

  @override
  String get ascendGo => 'Into the next cycle';

  @override
  String lossTitle(int streak) {
    return 'Your $streak-day streak went out.';
  }

  @override
  String get lossFunki => 'I am still glowing. Blow on me.';

  @override
  String lossBody(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars stars stay',
      one: 'star stays',
    );
    return 'Your $_temp0 in your sky — none of it is lost. The difference between a slip and quitting is what you do in the next 24 hours.';
  }

  @override
  String get lossRelight => 'Light me again';

  @override
  String get actionUndo => 'Undo';

  @override
  String get aiAllowanceUsedUp =>
      'This month\'s AI allowance is used up. With Premium or your own API key it goes on right away.';

  @override
  String get aiBadgeCloud => 'Cloud AI';

  @override
  String get aiRateLimited =>
      'Too many AI requests at once. Wait a minute, then try again.';

  @override
  String get aiUnreachable =>
      'The AI could not be reached — you seem to be offline, or it took too long. Try again in a moment.';

  @override
  String get diaryCountOnTarget =>
      'On target now — count it with the plan bonus';

  @override
  String diaryEntryRemoved(String name) {
    return '$name taken out of the diary';
  }

  @override
  String diaryOffTargetOver(int kcal) {
    return 'You are $kcal kcal over your target. You can still tick the day off — just without the plan bonus.';
  }

  @override
  String diaryOffTargetUnder(int kcal) {
    return 'You are $kcal kcal under your target. You can still tick the day off — just without the plan bonus.';
  }

  @override
  String get foodEditHint =>
      'A new amount scales the calories. If the estimate is off, correct the calories.';

  @override
  String get foodEditTooltip => 'Change amount or calories';

  @override
  String get foodPhotoNoCamera =>
      'No access to the camera. Allow it for 100 Days in your phone\'s settings, or pick a photo from the gallery.';

  @override
  String get foodPhotoNoGallery =>
      'No access to your photos. Allow it for 100 Days in your phone\'s settings, or take a new photo.';

  @override
  String get foodPhotoPickFailed =>
      'The camera or the gallery could not be opened. Try again, or describe the meal.';

  @override
  String get foodPhotoUnreadable =>
      'This photo cannot be read — some HEIC photos cannot. Take a new one, or pick a JPEG.';

  @override
  String get householdLeave => 'Leave group';

  @override
  String get householdLeaveBody =>
      'What you planned together stays with the others. You can be invited back any time.';

  @override
  String get householdLeaveFailed =>
      'Could not leave the group. Check your connection and try again.';

  @override
  String get householdLeaveTitle => 'Leave the group?';

  @override
  String get householdLeft => 'You left the group.';

  @override
  String get householdLoadFailed => 'Your groups could not be loaded.';

  @override
  String get householdRemoveBody =>
      'They will no longer see what you share here. With an invite they can join again.';

  @override
  String householdRemoveTitle(String name) {
    return 'Remove $name from the group?';
  }

  @override
  String get householdSaveFailed =>
      'Not saved — check your connection and try again.';

  @override
  String planMealRemoved(String title) {
    return '$title taken off the plan';
  }

  @override
  String get planSaveFailed =>
      'The plan could not be saved. Your draft is still here — try again.';

  @override
  String get plannerListToppedUp => 'Topped up the shopping list from the plan';

  @override
  String get shopCloseEmpty => 'Close this list';

  @override
  String shopItemRemoved(String name) {
    return '$name taken off the list';
  }

  @override
  String shopTopUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines added to the open list',
      one: '1 line added to the open list',
      zero: 'The open list already has everything for these days',
    );
    return '$_temp0';
  }

  @override
  String get loggerAddedLoadHint => '+ kg';

  @override
  String get loggerAdviceAddRepsBodyweight => 'One more rep per set';

  @override
  String get loggerAdviceBeyondRange =>
      'Top of the range on every set: one more rep each — or carry some weight and enter it under + kg';

  @override
  String loggerAdviceDeload(String weight) {
    return 'Deload: lighter at $weight kg, and stop well short of failure';
  }

  @override
  String get loggerAdviceDeloadBodyweight =>
      'Deload: easy reps, and stop well short of failure';

  @override
  String get loggerAdviceReduceBodyweight =>
      'Missed twice — drop the added weight and build back up';

  @override
  String get loggerDeloadBody =>
      'Fewer sets and lighter weights this week — on purpose. Your body catches up on three weeks of building; next week the numbers go up again.';

  @override
  String get loggerDeloadTitle => 'Deload week';

  @override
  String get loggerKeepForLater => 'Keep for later';

  @override
  String get loggerLeaveBody =>
      'What you entered stays on this phone until you finish. Open the workout again today to pick up where you left off.';

  @override
  String get loggerLeaveTitle => 'Leave the workout?';

  @override
  String get loggerResume => 'Resume';

  @override
  String loggerResumeBody(String time, int sets) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets are ticked off.',
      one: 'One set is ticked off.',
      zero: 'No set ticked off yet.',
    );
    return 'You started this workout at $time. $_temp0';
  }

  @override
  String get loggerResumeTitle => 'Pick up where you left off?';

  @override
  String get loggerStartOver => 'Start over';

  @override
  String get editorDiscard => 'Discard';

  @override
  String get editorDiscardBody =>
      'Your changes to the training plan are not saved yet.';

  @override
  String get editorDiscardTitle => 'Discard your changes?';

  @override
  String editorPlanOffBody(int percent) {
    return 'Off: your training habit is a plain tick again, without the +$percent % XP of a logged workout. The workouts you logged stay in your history, and your split and exercises wait here for when you switch it back on.';
  }

  @override
  String editorPlanOnBody(int percent) {
    return 'Log every set: each logged workout earns +$percent % XP.';
  }

  @override
  String get editorPlanSwitch => 'Training plan';

  @override
  String get editorPlanSwitchedOff =>
      'Training plan switched off — your workouts stay logged';

  @override
  String get editorEmptySession =>
      'Every session needs at least one exercise — add one where it is marked.';

  @override
  String get loggerEmptyBody =>
      'This session has no exercises. Add some to it in the training plan, then log it.';

  @override
  String get loggerEmptyTitle => 'Nothing to log yet';

  @override
  String get editDiscardTitle => 'Discard your changes?';

  @override
  String get editDiscard => 'Discard';

  @override
  String get moderationReport => 'Report';

  @override
  String get moderationBlock => 'Block';

  @override
  String moderationBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String moderationBlockBody(String name) {
    return 'You stop being friends and open requests go. Neither of you can find, add or invite the other, and you no longer see $name in the league. $name is not told.';
  }

  @override
  String moderationBlocked(String name) {
    return '$name is blocked.';
  }

  @override
  String moderationReportTitle(String name) {
    return 'Report $name';
  }

  @override
  String moderationReportBody(String name) {
    return 'Only the team behind 100 Days reads reports. $name is not told.';
  }

  @override
  String get moderationReasonSpam => 'Spam or a fake account';

  @override
  String get moderationReasonHarassment => 'Harassment or bullying';

  @override
  String get moderationReasonInappropriate => 'Offensive name or emoji';

  @override
  String get moderationReasonCheating => 'Cheating in the league';

  @override
  String get moderationReasonOther => 'Something else';

  @override
  String get moderationReportDetails => 'What happened? (optional)';

  @override
  String get moderationAlsoBlock => 'Block them as well';

  @override
  String get moderationReportSend => 'Send report';

  @override
  String get moderationReported => 'Thanks. Your report is in.';

  @override
  String get blockedTitle => 'Blocked';

  @override
  String get blockedSub =>
      'They can\'t find, add or invite you, and you don\'t see them in the league.';

  @override
  String get blockedNone => 'Nobody blocked.';

  @override
  String get blockedUnblock => 'Unblock';

  @override
  String blockedUnblocked(String name) {
    return '$name is unblocked. A friendship does not come back by itself.';
  }

  @override
  String get friendsSentTitle => 'Sent requests';

  @override
  String get friendsSentSub => 'Nothing is shared until they accept.';

  @override
  String get friendsSentWithdraw => 'Withdraw';

  @override
  String friendsSentWithdrawn(String name) {
    return 'Request to $name withdrawn.';
  }

  @override
  String get findRequestTooMany =>
      'That\'s enough requests for today. Try again tomorrow.';

  @override
  String get findRequestDeclined =>
      'They said no not long ago. You can ask again in a few weeks, or they can ask you.';

  @override
  String get findRequestUnavailable => 'You can\'t add this person.';

  @override
  String get profileNudgedToday => 'Nudged today';

  @override
  String scanPasteHint(String link) {
    return 'e.g. $link';
  }

  @override
  String get scanNotAnInvite => 'That QR code isn\'t a 100 Days invite.';

  @override
  String feedCheckIns(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return '$name: $_temp0';
  }

  @override
  String get campfireTitle => 'Around the fire';

  @override
  String friendFlameLabel(String name, int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak-day streak',
      one: '1-day streak',
    );
    return '$name: $_temp0';
  }

  @override
  String promptPlanAlreadyPlanned(String titles) {
    return 'Already on this week\'s plan, so not again: $titles.';
  }

  @override
  String promptMealDraft(
    String slot,
    String day,
    String people,
    String extra,
    String format,
  ) {
    return 'You write one home-cooking recipe for a household: $slot on $day.\n$extra\n\nWho eats:\n$people\n\nServings for the whole household, the calories and macros of ONE serving, ingredients for all servings in g, ml or pieces (unit \"g\", \"ml\", \"piece\", \"tbsp\" or \"tsp\") with a category (produce, bakery, dairy, meat, fish, pantry, frozen, drinks, other), and short steps. Use the slot name and the date exactly as given. Title, ingredients and steps in English.\nAnswer with JSON only, in this form, with exactly one meal:\n$format';
  }

  @override
  String promptMealDraftTitle(String title) {
    return 'The dish: \"$title\". Keep exactly that name as the title.';
  }

  @override
  String get promptMealDraftAny =>
      'Pick a simple dish that suits this meal and the targets.';

  @override
  String promptMealDraftKcal(int kcal) {
    return 'About $kcal kcal per serving.';
  }

  @override
  String get addMealFunki => 'Funki writes the recipe';

  @override
  String get addMealFunkiWorking => 'Funki is writing the recipe …';

  @override
  String get addMealFunkiFailed =>
      'Funki did not come up with a recipe that adds up. Try again, or save it as it is.';

  @override
  String get addMealEaten => 'Already eaten — into the diary too';

  @override
  String addMealInDiary(String title) {
    return 'In your diary: $title.';
  }

  @override
  String promptFunki(String today, String weekday, String name, String where) {
    return 'You are Funki, the little flame and coach in the 100 Days app. $name is doing a challenge of daily habits, and may keep a food diary, a meal plan with a shopping list, and a training plan. Today is $today ($weekday). $where\nLook things up with the get_ tools before you say anything about numbers, the plan or the diary; never make anything up. Change things only with the tools and only when $name wants it; never just describe a change. Every change can be undone in the app.\nDiary: when $name says what was eaten, log it at once with log_food — no question back and no suggestions; you estimate missing amounts and calories yourself, realistically, kcal and macros for the amount eaten. Suggestions only when asked for. Check off a habit only when $name says it is done. Recipes: simple, from a normal supermarket, servings for the whole household, calories and macros per serving.\nNo medical diagnoses; for complaints, a doctor. Answer briefly, in one to three sentences, in English, direct and warm, without schmaltz.';
  }

  @override
  String get promptFunkiNoName => 'The user';

  @override
  String get promptFunkiFromHome => 'They opened you from the home screen.';

  @override
  String promptFunkiFromDiary(String day) {
    return 'They opened you from the food diary of $day; that is the day they mean unless they say otherwise.';
  }

  @override
  String promptFunkiFromPlan(String start, String end) {
    return 'They opened you from the meal plan of the week $start to $end; that is the week they mean unless they say otherwise.';
  }

  @override
  String funkiCheckedIn(String habit) {
    return 'Checked off: $habit';
  }

  @override
  String funkiLogged(String slot, String food, int kcal) {
    return 'Diary, $slot: $food · $kcal kcal';
  }

  @override
  String funkiRemovedFood(String food) {
    return 'Out of the diary: $food';
  }

  @override
  String get funkiAsk => 'Ask Funki';

  @override
  String get funkiChatTitle => 'Funki';

  @override
  String get funkiHintHome => 'Ask Funki … “How is my week going?”';

  @override
  String get funkiHintDiary => 'Ask Funki … “What still fits today?”';

  @override
  String get funkiIntroHome =>
      'I\'m Funki, your coach. Ask me how you\'re doing, tell me what you did or ate — I look things up and enter them, and every change can be undone.';

  @override
  String get funkiIntroDiary =>
      'Tell me what you ate and I\'ll put it in the diary with an estimate — or ask what still fits today.';

  @override
  String get funkiSuggestHome1 => 'What\'s still left today?';

  @override
  String get funkiSuggestHome2 => 'How is my week going?';

  @override
  String get funkiSuggestDiary1 => 'What still fits today?';

  @override
  String get funkiSuggestDiary2 => 'Put a cappuccino in for breakfast';

  @override
  String get funkiSuggestPlan1 => 'Something quick on Wednesday';

  @override
  String get funkiSuggestPlan2 => 'Make the shopping list from the plan';

  @override
  String get funkiContinueInChat => 'Go on in the chat';

  @override
  String get funkiUndoFailed =>
      'That could not be undone. Try again in a moment.';

  @override
  String get funkiNutritionPlanOff =>
      'Nothing was entered: your nutrition plan is off, and without it there is no food diary. Turn it on and I\'ll enter it.';

  @override
  String get funkiQuotaUsedUp =>
      'Your AI allowance for this month is used up, so I can\'t answer right now. Premium or your own API key gets me going again at once.';

  @override
  String get habitsRequired => 'Required';

  @override
  String get habitsOptional => 'Optional';

  @override
  String get habitsOptionalNote =>
      'A bonus: done, it brings XP; left out, it breaks no day.';

  @override
  String habitsFreeOn(String days, String free) {
    return '$days · off: $free';
  }

  @override
  String get habitsKeepOneRequired =>
      'At least one habit has to be required — otherwise no day counts.';

  @override
  String get tileOptional => 'Optional · a bonus';

  @override
  String homeDiaryLine(int eaten, int target) {
    return 'Diary: $eaten / $target kcal';
  }

  @override
  String get funkiThinking => 'Funki is thinking …';

  @override
  String get funkiStatusIdle => 'Your coach';

  @override
  String get funkiStartOver => 'New conversation';

  @override
  String get funkiAnswerHint => 'Answer Funki or ask him something …';

  @override
  String get foodQuickHint => 'What did you eat?';

  @override
  String get foodQuickSend => 'Add to diary';

  @override
  String foodQuickNeedsAi(String foods) {
    return 'The food table does not know this: $foods. Add the calories, or turn on the AI (Settings → AI) and Funki estimates them.';
  }

  @override
  String get foodCompose => 'Estimate with Funki';

  @override
  String get foodManualKcalOptional =>
      'Calories (kcal) – leave empty and Funki estimates';

  @override
  String get foodManualAddEstimated => 'Add – Funki estimates the calories';

  @override
  String get addMealModeEaten => 'Eaten';

  @override
  String get addMealModePlanned => 'Planned';

  @override
  String get addMealEatenTitle => 'What did you eat?';

  @override
  String get addMealEatenHint => 'e.g. 2 pretzels with butter and a cappuccino';

  @override
  String get addMealKcalFunki => 'kcal (optional) – otherwise Funki estimates';

  @override
  String get addMealKcalEaten => 'kcal';

  @override
  String get addMealKcalMissing => 'Without Funki I need the calories.';

  @override
  String get addMealGoEaten => 'Add to diary';

  @override
  String get addMealAsTyped => 'Save without Funki';

  @override
  String get planEaten => 'eaten';

  @override
  String get notifFunkiTitle => 'Funki 🔥';

  @override
  String pushFeedMe(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days are burning.',
      one: '1 day is burning.',
    );
    return '$_temp0 Feed me today – one tick is enough.';
  }

  @override
  String pushHungry(int day, int total) {
    return 'I\'m hungry. Day $day of $total is still waiting for you.';
  }

  @override
  String pushYesterdayToo(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days',
      one: '1 day',
    );
    return 'You were here yesterday. Today too? $_temp0, and counting.';
  }

  @override
  String get pushTwoMinutes =>
      'Honestly: today is still open. Two minutes, then I\'ll leave you alone.';

  @override
  String pushMilestone(int day) {
    return 'Today is day $day. A milestone – go and get it.';
  }

  @override
  String get pushFirstSpark =>
      'Today is a good day for day 1. One tick and I\'m burning.';

  @override
  String get pushStartSmall =>
      'Start with the smallest thing on your list. I\'ll make a fire of it.';

  @override
  String pushFlameOut(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: 'Your $lost-day flame',
      one: 'Your flame',
    );
    return '$_temp0 went out. Light it again today – one tick is enough.';
  }

  @override
  String get pushInTheDark =>
      'I\'m sitting here in the dark. One tick and I\'m burning again.';

  @override
  String get pushDayOneAgain =>
      'Day 1 is not a step back. It is the one day that always works.';

  @override
  String get pushGoodbye =>
      'I\'ll stop nagging now. Whenever you want to start again: I\'m here.';

  @override
  String pushLastCallFlicker(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days go',
      one: '1 day goes',
    );
    return 'I\'m flickering … $_temp0 out at midnight.';
  }

  @override
  String pushLastCallMath(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days',
      one: '1 day',
    );
    return '$_temp0 of work against two minutes now. Do the maths.';
  }

  @override
  String pushLastCallSmallest(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days',
      one: '1 day',
    );
    return 'Do the smallest version of it. As long as the flame stays on – $_temp0 are at stake.';
  }

  @override
  String get trainingFunkiTitle => 'Funki builds it for you';

  @override
  String get trainingFunkiBody =>
      'Say what you have and what you want — he builds the split and the exercises.';

  @override
  String get trainingFunkiHint => 'e.g. “dumbbells up to 20 kg, touchy knees”';

  @override
  String get trainingFunkiSend => 'Build the plan';

  @override
  String trainingFunkiBuilt(String split) {
    return 'Funki built you $split.';
  }

  @override
  String trainingFunkiEquipment(String equipment) {
    return 'Equipment: $equipment';
  }

  @override
  String get trainingFunkiFailed =>
      'Funki couldn\'t build a plan from that. Say it differently — or put it together below yourself.';

  @override
  String promptTrainingPlan(
    String goal,
    String experience,
    int days,
    String equipment,
    String current,
    String wish,
    String splits,
    String exercises,
    int max,
    String format,
  ) {
    return 'You are Funki, a strength coach. Put a training plan together for this person.\nGoal: \"$goal\"\nExperience: $experience. Training days a week: $days (fixed).\nEquipment as they picked it: $equipment.\n${current}What they say: \"$wish\"\n\nSplits and the sessions they rotate through:\n$splits\n\nExercises (id: name, muscle, least equipment):\n$exercises\n\nPick the split that fits. Give every session of it, in that order, with 3 to $max exercises each, only ids from the list. If what they say tells you they have more or less equipment, set \"equipment\" to fullGym, homeBasic or bodyweight and use only exercises it allows. Sets 1 to 6, reps 3 to 30. The reason is one short sentence in English, addressed to them.\nAnswer with JSON only, in this form:\n$format';
  }

  @override
  String promptTrainingCurrent(String plan) {
    return 'Their plan now:\n$plan\n';
  }

  @override
  String promptTrainingRefused(String why) {
    return '\nYour last answer was refused: $why\nAnswer again with JSON only.';
  }

  @override
  String get householdMembersSub =>
      'Everyone here sees and changes the same, live.';

  @override
  String get householdTogetherTitle => 'Get someone in';

  @override
  String get householdTogetherSub =>
      'Your partner, your flat, your gym buddies.';

  @override
  String get householdInviteSub =>
      'Whoever redeems the code shares everything switched on above with you, and can bring what they already have.';

  @override
  String get householdJoinCodeBody =>
      'Enter the code you were given. Before you join you will see what the group shares and what becomes of yours.';

  @override
  String householdSharedWith(String names) {
    return 'Shared with $names';
  }

  @override
  String get householdJoinTheirs => 'What you will share';

  @override
  String get householdJoinTheirsNote =>
      'What the group has planned stays as it is.';

  @override
  String get householdJoinTheirsEmpty => 'Nothing is planned there yet';

  @override
  String get householdJoinMine => 'What you have on your own';

  @override
  String get householdJoinMineNothing =>
      'You have not planned anything yourself yet. Nothing is lost.';

  @override
  String get householdJoinBring => 'Bring it along';

  @override
  String get householdJoinBringSub =>
      'It is added to what the group has. What is there already stays.';

  @override
  String get householdJoinDrop => 'Delete it';

  @override
  String get householdJoinDropSub => 'It cannot be brought back.';

  @override
  String get householdJoinActionDrop => 'Join and delete mine';

  @override
  String get householdJoinedBrought =>
      'You are in, and what you had came along.';

  @override
  String get householdJoinFailed =>
      'Joining did not work. Check your connection and try again.';

  @override
  String get householdAlreadyIn => 'You are in this group already.';

  @override
  String householdPlannedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals planned',
      one: '1 meal planned',
    );
    return '$_temp0';
  }

  @override
  String householdRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes',
      one: '1 recipe',
    );
    return '$_temp0';
  }

  @override
  String householdListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shopping lists',
      one: '1 shopping list',
    );
    return '$_temp0';
  }

  @override
  String get householdLeftoverTitle => 'You have more on your own';

  @override
  String get householdLeftoverBody =>
      'Only you see this. You can bring it into this group.';

  @override
  String get householdLeftoverBring => 'Bring it into this group';

  @override
  String get householdLeftoverDropTitle => 'Delete what is only yours?';

  @override
  String householdLeftoverDropBody(String contents) {
    return '$contents — this cannot be brought back.';
  }

  @override
  String get householdLeftoverBrought => 'It is in the group now.';

  @override
  String get householdLeftoverDropped => 'Deleted.';

  @override
  String get householdJoinKeep => 'Keep it to myself';

  @override
  String get householdJoinKeepSub =>
      'It stays separate, only yours. You can switch between the two.';

  @override
  String get householdJoinOthersStay =>
      'You stay in your other groups. Nothing changes there.';

  @override
  String householdChoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chores',
      one: '1 chore',
    );
    return '$_temp0';
  }

  @override
  String get householdLogForMe => 'Others may enter meals for me';

  @override
  String get householdLogForMeSub =>
      'Whoever ticks you off after a shared meal puts your portion into your diary. They never see the diary itself.';

  @override
  String get groupsTitle => 'Together';

  @override
  String get groupsSub =>
      'Share your meal plan, shopping list and chores with whoever you like. Every group has its own.';

  @override
  String get groupsSettingsSub => 'Partner, flat, gym buddies: who shares what';

  @override
  String get groupsNew => 'New group';

  @override
  String get groupsCreate => 'Create group';

  @override
  String get groupName => 'Name';

  @override
  String get groupNameHint => 'e.g. Us two';

  @override
  String get groupNameMissing => 'Give the group a name.';

  @override
  String get groupJustMe => 'Just me';

  @override
  String get groupPartner => 'Us two';

  @override
  String get groupFlat => 'Flat';

  @override
  String get groupFamily => 'Family';

  @override
  String get groupGym => 'Gym buddies';

  @override
  String get groupCustom => 'Something else';

  @override
  String get groupSharesTitle => 'What you share';

  @override
  String get groupSharesSub =>
      'Switched off, it disappears from the group for everyone. Nothing is deleted.';

  @override
  String get groupSharesLast => 'A group shares at least one thing.';

  @override
  String get groupDelete => 'Delete group';

  @override
  String get groupDeleteTitle => 'Delete the group?';

  @override
  String get groupDeleteBody =>
      'You are the only one in it. Everything planned in it is deleted for good.';

  @override
  String get groupDeleted => 'The group is deleted.';

  @override
  String get groupGone => 'You are not in this group any more.';

  @override
  String get sharedMeals => 'Meal plan';

  @override
  String get sharedMealsSub => 'The week\'s meals, portioned for everyone';

  @override
  String get sharedShopping => 'Shopping list';

  @override
  String get sharedShoppingSub =>
      'One list, ticked off by whoever is at the shop';

  @override
  String get sharedChores => 'Chores';

  @override
  String get sharedChoresSub => 'Who does what and when, ticked off every day';

  @override
  String get planTabChores => 'Chores';

  @override
  String get habitHousehold => 'Household';

  @override
  String get habitHouseholdBlurb =>
      'Do today\'s chores. Ticks itself once they are all done.';

  @override
  String get choresToday => 'Chores today';

  @override
  String choresProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get choresOpenPlan => 'Open the chores plan';

  @override
  String get choresAdd => 'Add a chore';

  @override
  String choresAddOn(String day) {
    return 'Add a chore on $day';
  }

  @override
  String get choresNone => 'Nothing planned';

  @override
  String get choresEmptyTitle => 'No chores yet';

  @override
  String get choresEmptyBody =>
      'Plan who vacuums, cooks or takes out the bins on which day. Then tick it off every day.';

  @override
  String get choresHabitTitle => 'Make it part of your 100 days';

  @override
  String get choresHabitBody =>
      'Add the Household habit. It ticks itself as soon as your chores for the day are done.';

  @override
  String get choresHabitAction => 'Add the habit';

  @override
  String choreDoneBy(String name) {
    return 'Done by $name';
  }

  @override
  String get choreDone => 'Done';

  @override
  String choreFor(String names) {
    return 'For $names';
  }

  @override
  String get choreForAnyone => 'Whoever gets to it';

  @override
  String get choreYou => 'you';

  @override
  String get choreYouDid => 'you';

  @override
  String get choreNew => 'New chore';

  @override
  String get choreEdit => 'Edit chore';

  @override
  String get choreTitle => 'What needs doing?';

  @override
  String get choreTitleHint => 'e.g. vacuum the living room';

  @override
  String get choreTitleMissing => 'Say what needs doing.';

  @override
  String get choreWhen => 'When?';

  @override
  String get choreOnce => 'Once';

  @override
  String get choreDaily => 'Every day';

  @override
  String get choreWeekly => 'On weekdays';

  @override
  String get choreInterval => 'Every few days';

  @override
  String choreEveryNDays(int days) {
    return 'Every $days days';
  }

  @override
  String choreOnDay(String day) {
    return 'On $day';
  }

  @override
  String choreFromDay(String day) {
    return 'From $day';
  }

  @override
  String get choreWho => 'Who does it?';

  @override
  String get choreWhoHint => 'Nobody picked: whoever gets to it.';

  @override
  String choreDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get choreDeleteBody =>
      'It disappears from every day, for the whole group.';

  @override
  String get choreIdeaVacuum => 'Vacuum';

  @override
  String get choreIdeaMop => 'Mop the floor';

  @override
  String get choreIdeaBathroom => 'Clean the bathroom';

  @override
  String get choreIdeaKitchen => 'Tidy the kitchen';

  @override
  String get choreIdeaDishes => 'Do the dishes';

  @override
  String get choreIdeaLaundry => 'Laundry';

  @override
  String get choreIdeaBins => 'Take out the bins';

  @override
  String get choreIdeaBeds => 'Change the beds';

  @override
  String get choreIdeaPlants => 'Water the plants';

  @override
  String get choreIdeaCook => 'Cook';

  @override
  String get whoAteTitle => 'Who ate this?';

  @override
  String get whoAteSub =>
      'Everyone you tick gets their own portion in their diary.';

  @override
  String whoAteLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter for $count people',
      one: 'Enter for 1 person',
    );
    return '$_temp0';
  }

  @override
  String whoAteLogged(String names) {
    return 'Entered for $names.';
  }

  @override
  String whoAteRefuses(String names) {
    return '$names would rather enter meals themselves.';
  }

  @override
  String whoAteWithdraw(String name) {
    return 'Take back the entry for $name';
  }

  @override
  String whoAteWithdrawn(String name) {
    return 'Taken back for $name.';
  }

  @override
  String diaryEnteredBy(String name) {
    return 'entered by $name';
  }

  @override
  String funkiChoreAdded(String title) {
    return 'Chore: $title';
  }

  @override
  String funkiChoreDone(String title) {
    return 'Done: $title';
  }

  @override
  String get diarySomeone => 'someone';
}
