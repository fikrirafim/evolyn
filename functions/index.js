const { setGlobalOptions } = require("firebase-functions");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");
const admin = require("firebase-admin");
const {
  getFirestore,
  FieldValue,
} = require("firebase-admin/firestore");

admin.initializeApp();

const db = getFirestore();

setGlobalOptions({
  maxInstances: 10,
  region: "asia-southeast2",
});

const TIME_ZONE = "Asia/Jakarta";
const LOOKBACK_DAYS = 29;
const LOOKAHEAD_DAYS = 7;

// Mengubah Date menjadi YYYY-MM-DD berdasarkan timezone aplikasi.
function getDateKey(date) {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: TIME_ZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(date);

  const values = {};

  for (const part of parts) {
    values[part.type] = part.value;
  }

  return `${values.year}-${values.month}-${values.day}`;
}

// Operasi tanggal menggunakan UTC agar tidak terkena perubahan timezone server.
function addDays(dateKey, amount) {
  const [year, month, day] = dateKey.split("-").map(Number);

  const date = new Date(Date.UTC(year, month - 1, day));
  date.setUTCDate(date.getUTCDate() + amount);

  return date.toISOString().slice(0, 10);
}

function getWeekday(dateKey) {
  const [year, month, day] = dateKey.split("-").map(Number);

  const weekday = new Date(
    Date.UTC(year, month - 1, day),
  ).getUTCDay();

  // Dart: Senin = 1, Minggu = 7.
  return weekday === 0 ? 7 : weekday;
}

function getDifficultyExp(difficulty) {
  const rewards = {
    easy: 10,
    medium: 20,
    hard: 30,
  };

  return rewards[difficulty] ?? 0;
}

function isScheduledOnDate(activity, dateKey) {
  const startDate = getDateKey(activity.startDate.toDate());

  if (dateKey < startDate) {
    return false;
  }

  if (activity.endDate) {
    const endDate = getDateKey(activity.endDate.toDate());

    if (dateKey > endDate) {
      return false;
    }
  }

  if (activity.scheduleType === "once") {
    if (!activity.scheduledDate) {
      return false;
    }

    return getDateKey(activity.scheduledDate.toDate()) === dateKey;
  }

  if (activity.scheduleType === "weekly") {
    const weekdays = activity.weekdays ?? [];

    return weekdays.includes(getWeekday(dateKey));
  }

  return false;
}

function getLevelFromExp(totalExp) {
  let level = 1;

  while (totalExp >=
    100 * (level - 1) +
    25 * (level - 1) * (level - 2)) {
    level++;
  }

  return level - 1;
}

// ==================================================
// INTERNAL: Generate Activity Occurrences
// ==================================================

async function generateOccurrencesForUser(uid) {
  const userRef = db.collection("users").doc(uid);

  const activitiesSnapshot = await userRef
    .collection("activities")
    .where("isActive", "==", true)
    .get();

  const today = getDateKey(new Date());

  const firstDate = addDays(today, -LOOKBACK_DAYS);
  const lastDate = addDays(today, LOOKAHEAD_DAYS);

  const occurrenceRef = userRef.collection(
    "activity_occurrences",
  );

  let checkedCount = 0;
  let createdCount = 0;

  for (const activityDoc of activitiesSnapshot.docs) {
    const activity = activityDoc.data();
    const activityId = activityDoc.id;

    if (!activity.startDate) {
      continue;
    }

    const difficulty = activity.difficulty;
    const expReward = getDifficultyExp(difficulty);

    if (expReward === 0) {
      logger.warn("Invalid activity difficulty", {
        uid,
        activityId,
        difficulty,
      });

      continue;
    }

    const dates = [];

    for (
      let dateKey = firstDate;
      dateKey <= lastDate;
      dateKey = addDays(dateKey, 1)
    ) {
      if (isScheduledOnDate(activity, dateKey)) {
        dates.push(dateKey);
      }
    }

    for (const dateKey of dates) {
      checkedCount++;

      const occurrenceId = `${activityId}_${dateKey}`;
      const docRef = occurrenceRef.doc(occurrenceId);

      const wasCreated = await db.runTransaction(
        async (transaction) => {
          const existing = await transaction.get(docRef);

          if (existing.exists) {
            return false;
          }

          transaction.create(docRef, {
            activityId,
            title: activity.title ?? "",
            description: activity.description ?? "",
            category: activity.category ?? "",
            difficulty,
            expReward,
            scheduledDate: dateKey,
            status: "pending",
            linkedGoalIds: activity.linkedGoalIds ?? [],
            goalContributions: activity.goalContributions ?? {},
            createdAt: FieldValue.serverTimestamp(),
            completedAt: null,
          });

          return true;
        },
      );

      if (wasCreated) {
        createdCount++;
      }
    }
  }

  logger.info("Occurrence generation completed", {
    uid,
    checkedCount,
    createdCount,
  });

  return {
    success: true,
    message: "Occurrence berhasil diperiksa.",
    checkedCount,
    createdCount,
    period: {
      from: firstDate,
      to: lastDate,
      timezone: TIME_ZONE,
    },
  };
}

// Temporary test function.
exports.testConnection = onCall(
  { maxInstances: 2 },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "Pengguna harus login.",
      );
    }

    logger.info("Cloud Functions connection test", {
      uid: request.auth.uid,
    });

    return {
      success: true,
      message: "Cloud Functions Evolyn berhasil dipanggil!",
      uid: request.auth.uid,
    };
  },
);

// Membuat occurrence berdasarkan jadwal aktivitas pengguna.
// ==================================================
// CALLABLE: Generate Activity Occurrences
// ==================================================

exports.generateOccurrences = onCall(
  {
    maxInstances: 5,
    timeoutSeconds: 120,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "Pengguna harus login.",
      );
    }

    const uid = request.auth.uid;

    try {
      return await generateOccurrencesForUser(uid);
    } catch (error) {
      logger.error("Occurrence generation failed", {
        uid,
        error,
      });

      if (error instanceof HttpsError) {
        throw error;
      }

      throw new HttpsError(
        "internal",
        "Gagal membuat activity occurrence.",
      );
    }
  },
);



exports.completeActivity = onCall(
  { maxInstances: 10 },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "User harus login terlebih dahulu."
      );
    }

    const uid = request.auth.uid;
    const { occurrenceId } = request.data;

    if (
      typeof occurrenceId !== "string" ||
      occurrenceId.trim() === ""
    ) {
      throw new HttpsError(
        "invalid-argument",
        "Occurrence ID tidak valid."
      );
    }

    const userRef = db.collection("users").doc(uid);

    const occurrenceRef = userRef
      .collection("activity_occurrences")
      .doc(occurrenceId);

    try {
      const result = await db.runTransaction(async (transaction) => {
        // ==========================================
        // 1. READ: Ambil occurrence dan user
        // ==========================================

        const occurrenceSnapshot =
          await transaction.get(occurrenceRef);

        const userSnapshot =
          await transaction.get(userRef);

        if (!occurrenceSnapshot.exists) {
          throw new HttpsError(
            "not-found",
            "Activity occurrence tidak ditemukan."
          );
        }

        if (!userSnapshot.exists) {
          throw new HttpsError(
            "not-found",
            "Data user tidak ditemukan."
          );
        }

        const occurrence = occurrenceSnapshot.data();

        if (occurrence.status === "completed") {
          return {
            success: true,
            alreadyCompleted: true,
            expEarned: 0,
            activityExpEarned: 0,
            milestoneBonusExp: 0,
            message: "Aktivitas sudah pernah diselesaikan."
          };
        }

        if (occurrence.status !== "pending") {
          throw new HttpsError(
            "failed-precondition",
            "Aktivitas tidak dapat diselesaikan."
          );
        }

        // ==========================================
        // 2. VALIDATE: Validasi reward EXP
        // ==========================================

        const expMap = {
          easy: 10,
          medium: 20,
          hard: 30
        };

        const expectedExp = expMap[occurrence.difficulty];

        if (
          !expectedExp ||
          occurrence.expReward !== expectedExp
        ) {
          throw new HttpsError(
            "failed-precondition",
            "Reward EXP aktivitas tidak valid."
          );
        }

        // Validasi kontribusi Goal dari occurrence.
        const goalContributions =
          occurrence.goalContributions ?? {};

        if (
          typeof goalContributions !== "object" ||
          Array.isArray(goalContributions) ||
          goalContributions === null
        ) {
          throw new HttpsError(
            "failed-precondition",
            "Data kontribusi Goal tidak valid."
          );
        }

        for (const [goalId, contribution] of
          Object.entries(goalContributions)) {
          if (
            !goalId ||
            !Number.isSafeInteger(contribution) ||
            contribution <= 0
          ) {
            throw new HttpsError(
              "failed-precondition",
              "Nilai kontribusi Goal harus berupa bilangan bulat positif."
            );
          }
        }

        // ==========================================
        // 3. READ: Ambil data progression
        // ==========================================

        const userData = userSnapshot.data();
        const oldProgression = userData.progression ?? {};

        const oldCurrentStreak =
          oldProgression.currentStreak ?? 0;

        const oldLongestStreak =
          oldProgression.longestStreak ?? 0;

        const lastStreakDate =
          oldProgression.lastStreakDate ?? null;

        // ==========================================
        // 4. READ: Ambil semua Goal
        // ==========================================

        const goalEntries = Object.entries(goalContributions);

        const goalSnapshots = await Promise.all(
          goalEntries.map(([goalId]) => {
            const goalRef = userRef
              .collection("goals")
              .doc(goalId);

            return transaction.get(goalRef);
          })
        );

        const goalUpdates = [];

        // Semua Goal dan milestone dibaca sebelum WRITE.
        for (let i = 0; i < goalEntries.length; i++) {
          const [goalId, contribution] = goalEntries[i];
          const goalSnapshot = goalSnapshots[i];

          if (!goalSnapshot.exists) {
            logger.warn("Goal contribution skipped: goal not found", {
              uid,
              occurrenceId,
              goalId
            });

            continue;
          }

          const goal = goalSnapshot.data();

          // Goal yang tidak aktif tidak menerima kontribusi.
          if (goal.status !== "active") {
            continue;
          }

          const targetValue = goal.targetValue;

          if (
            !Number.isSafeInteger(targetValue) ||
            targetValue <= 0
          ) {
            throw new HttpsError(
              "failed-precondition",
              `Target Goal ${goalId} tidak valid.`
            );
          }

          const oldValue = Number.isSafeInteger(goal.currentValue)
            ? goal.currentValue
            : 0;

          const newValue = Math.min(
            oldValue + contribution,
            targetValue
          );

          const goalRef = userRef
            .collection("goals")
            .doc(goalId);

          const milestonesRef = goalRef.collection("milestones");

          const milestonesSnapshot =
            await transaction.get(milestonesRef);

          goalUpdates.push({
            goalId,
            goalRef,
            newValue,
            targetValue,
            milestones: milestonesSnapshot.docs
          });
        }

        // ==========================================
        // 5. CALCULATE: Hitung Streak
        // ==========================================

        const todayKey = getDateKey(new Date());

        const shiftDateKey = (dateKey, days) => {
          const date = new Date(`${dateKey}T00:00:00.000Z`);

          date.setUTCDate(date.getUTCDate() + days);

          return date.toISOString().slice(0, 10);
        };

        const yesterdayKey = shiftDateKey(todayKey, -1);

        let hasMissedActiveDay = false;

        if (
          lastStreakDate &&
          lastStreakDate < todayKey
        ) {
          const firstDateToCheck =
            shiftDateKey(lastStreakDate, 1);

          if (firstDateToCheck <= yesterdayKey) {
            const previousOccurrencesQuery = userRef
              .collection("activity_occurrences")
              .where(
                "scheduledDate",
                ">=",
                firstDateToCheck
              )
              .where(
                "scheduledDate",
                "<=",
                yesterdayKey
              );

            const previousOccurrencesSnapshot =
              await transaction.get(previousOccurrencesQuery);

            const plannedDates = new Set();
            const completedDates = new Set();

            previousOccurrencesSnapshot.forEach((doc) => {
              const data = doc.data();
              const scheduledDate = data.scheduledDate;

              if (!scheduledDate) return;

              plannedDates.add(scheduledDate);

              if (
                data.status === "completed" &&
                data.completedAt &&
                typeof data.completedAt.toDate === "function"
              ) {
                const completedDate = getDateKey(
                  data.completedAt.toDate()
                );

                if (completedDate === scheduledDate) {
                  completedDates.add(scheduledDate);
                }
              }
            });

            for (const date of plannedDates) {
              if (!completedDates.has(date)) {
                hasMissedActiveDay = true;
                break;
              }
            }
          }
        }

        let currentStreak = oldCurrentStreak;
        let longestStreak = oldLongestStreak;
        let updatedLastStreakDate = lastStreakDate;

        if (hasMissedActiveDay) {
          currentStreak = 0;
        }

        if (!lastStreakDate) {
          currentStreak = 0;
        }

        if (occurrence.scheduledDate === todayKey) {
          if (lastStreakDate !== todayKey) {
            currentStreak += 1;
            updatedLastStreakDate = todayKey;
          }
        }

        longestStreak = Math.max(
          longestStreak,
          currentStreak
        );

        // ==========================================
        // 6. CALCULATE: Progress Goal dan Milestone
        // ==========================================

        let milestoneBonusExp = 0;
        let completedMilestoneCount = 0;

        const reachedMilestoneRefs = [];

        for (const goalUpdate of goalUpdates) {
          const {
            goalId,
            goalRef,
            newValue,
            targetValue,
            milestones
          } = goalUpdate;

          for (const milestoneDoc of milestones) {
            const milestone = milestoneDoc.data();
            const milestoneTarget = milestone.targetValue;

            if (
              !Number.isSafeInteger(milestoneTarget) ||
              milestoneTarget <= 0
            ) {
              continue;
            }

            if (
              newValue >= milestoneTarget &&
              milestone.bonusExpClaimed !== true
            ) {
              milestoneBonusExp += 40;
              completedMilestoneCount++;

              reachedMilestoneRefs.push({
                ref: milestoneDoc.ref,
                isCompleted: milestone.isCompleted === true
              });
            }
          }

          goalUpdate.isCompleted = newValue >= targetValue;
        }

        // ==========================================
        // 7. CALCULATE: Total EXP dan Level
        // ==========================================

        const totalExp =
          (oldProgression.totalExp ?? 0) +
          expectedExp +
          milestoneBonusExp;

        const level = getLevelFromExp(totalExp);

        // ==========================================
        // 8. WRITE: Update Activity Occurrence
        // ==========================================

        transaction.update(occurrenceRef, {
          status: "completed",
          completedAt: FieldValue.serverTimestamp()
        });

        // ==========================================
        // 9. WRITE: Update Goal dan Milestone
        // ==========================================

        for (const goalUpdate of goalUpdates) {
          transaction.update(goalUpdate.goalRef, {
            currentValue: goalUpdate.newValue,
            status: goalUpdate.isCompleted
              ? "completed"
              : "active",
            updatedAt: FieldValue.serverTimestamp()
          });
        }

        for (const milestone of reachedMilestoneRefs) {
          transaction.update(milestone.ref, {
            isCompleted: true,
            ...(milestone.isCompleted
              ? {}
              : { completedAt: FieldValue.serverTimestamp() }),
            bonusExpClaimed: true
          });
        }

        // ==========================================
        // 10. WRITE: Update Progression
        // ==========================================

        transaction.set(
          userRef,
          {
            progression: {
              ...oldProgression,
              totalExp,
              level,
              currentStreak,
              longestStreak,
              lastStreakDate: updatedLastStreakDate
            }
          },
          { merge: true }
        );

        return {
          success: true,
          alreadyCompleted: false,
          expEarned: expectedExp + milestoneBonusExp,
          activityExpEarned: expectedExp,
          milestoneBonusExp,
          completedMilestoneCount,
          totalExp,
          level,
          currentStreak,
          longestStreak,
          lastStreakDate: updatedLastStreakDate,
          hasMissedActiveDay,
          message: "Aktivitas berhasil diselesaikan!"
        };
      });

      logger.info("Activity completed", {
        uid,
        occurrenceId,
        ...result
      });

      return result;
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }

      logger.error("Failed to complete activity", {
        uid,
        occurrenceId,
        error
      });

      throw new HttpsError(
        "internal",
        "Gagal menyelesaikan aktivitas."
      );
    }
  }
);


