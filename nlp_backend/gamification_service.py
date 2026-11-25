from datetime import date
from datetime import datetime
from datetime import timedelta
from datetime import timezone

from google.api_core.exceptions import AlreadyExists
from google.cloud import firestore as gcloud_firestore


WIB = timezone(timedelta(hours=7))


class GamificationError(Exception):
    def __init__(
        self,
        message: str,
        status_code: int = 400,
    ):
        super().__init__(message)
        self.message = message
        self.status_code = status_code


def now_wib() -> datetime:
    return datetime.now(WIB)


def week_id(current_date: date) -> str:
    monday = current_date - timedelta(
        days=current_date.weekday()
    )
    return monday.isoformat()


def quality_bonus(score: float) -> int:
    if score < 50:
        return 0
    if score < 70:
        return 2
    if score < 85:
        return 4
    if score < 95:
        return 6
    return 8


def calculate_xp(
    *,
    daily_attempt_number: int,
    quality_score: float,
    first_unique_pantun: bool,
) -> dict:
    """Hitung XP pribadi dan XP leaderboard.

    Semua attempt tetap memperoleh XP pribadi. Attempt ke-3 dan
    seterusnya pada pantun yang sama di hari yang sama tidak menambah
    leaderboard untuk mengurangi farming ranking.
    """

    full_quality_bonus = quality_bonus(
        quality_score
    )

    if daily_attempt_number == 1:
        base_xp = 10
        quality_bonus_xp = full_quality_bonus
        leaderboard_xp = (
            base_xp + quality_bonus_xp
        )
    elif daily_attempt_number == 2:
        base_xp = 5
        quality_bonus_xp = (
            full_quality_bonus // 2
        )
        leaderboard_xp = (
            base_xp + quality_bonus_xp
        )
    else:
        base_xp = 2
        quality_bonus_xp = 0
        leaderboard_xp = 0

    discovery_bonus_xp = (
        3 if first_unique_pantun else 0
    )

    xp_awarded = (
        base_xp
        + quality_bonus_xp
        + discovery_bonus_xp
    )

    if daily_attempt_number <= 2:
        leaderboard_xp += discovery_bonus_xp

    return {
        "baseXp": base_xp,
        "qualityBonusXp": quality_bonus_xp,
        "discoveryBonusXp": discovery_bonus_xp,
        "xpAwarded": xp_awarded,
        "leaderboardXpAwarded": leaderboard_xp,
    }


def attempt_ref(
    db,
    uid: str,
    attempt_id: str,
):
    return (
        db.collection("users")
        .document(uid)
        .collection("gamification_attempts")
        .document(attempt_id)
    )


def response_from_saved_answer(
    data: dict,
) -> dict:
    return {
        "semanticScore": float(
            data.get("semanticScore", 0)
        ),
        "contextScore": float(
            data.get("contextScore", 0)
        ),
        "rhymeScore": float(
            data.get("rhymeScore", 0)
        ),
        "finalScore": float(
            data.get("finalScore", 0)
        ),
        "isCorrect": (
            data.get("isCorrect") is True
        ),
        "explanation": str(
            data.get("explanation", "")
        ),
    }


def prepare_attempt(
    *,
    db,
    uid: str,
    attempt_id: str,
    pantun_id: str,
    question_id: str,
):
    """Siapkan attempt dan kembalikan hasil tersimpan bila ada."""

    ref = attempt_ref(
        db,
        uid,
        attempt_id,
    )

    snapshot = ref.get()

    if snapshot.exists:
        data = snapshot.to_dict() or {}

        stored_pantun = str(
            data.get("pantunId", "")
        ).strip()

        if (
            stored_pantun
            and stored_pantun != pantun_id
        ):
            raise GamificationError(
                "Attempt tidak sesuai dengan pantun.",
                409,
            )

        if data.get("status") == "completed":
            raise GamificationError(
                "Attempt sudah selesai.",
                409,
            )
    else:
        ref.set({
            "attemptId": attempt_id,
            "pantunId": pantun_id,
            "status": "active",
            "createdAt": (
                gcloud_firestore.SERVER_TIMESTAMP
            ),
            "updatedAt": (
                gcloud_firestore.SERVER_TIMESTAMP
            ),
        })

    answer_ref = (
        ref.collection("answers")
        .document(question_id)
    )

    existing = answer_ref.get()

    if existing.exists:
        return response_from_saved_answer(
            existing.to_dict() or {}
        )

    return None


def save_attempt_answer(
    *,
    db,
    uid: str,
    attempt_id: str,
    pantun_id: str,
    question_id: str,
    result: dict,
) -> dict:
    ref = attempt_ref(
        db,
        uid,
        attempt_id,
    )

    answer_ref = (
        ref.collection("answers")
        .document(question_id)
    )

    payload = {
        "questionId": question_id,
        "pantunId": pantun_id,
        "semanticScore": float(
            result.get("semanticScore", 0)
        ),
        "contextScore": float(
            result.get("contextScore", 0)
        ),
        "rhymeScore": float(
            result.get("rhymeScore", 0)
        ),
        "finalScore": float(
            result.get("finalScore", 0)
        ),
        "isCorrect": (
            result.get("isCorrect") is True
        ),
        "explanation": str(
            result.get("explanation", "")
        ),
        "createdAt": (
            gcloud_firestore.SERVER_TIMESTAMP
        ),
    }

    try:
        answer_ref.create(payload)
    except AlreadyExists:
        snapshot = answer_ref.get()
        return response_from_saved_answer(
            snapshot.to_dict() or {}
        )

    ref.set(
        {
            "updatedAt": (
                gcloud_firestore.SERVER_TIMESTAMP
            ),
        },
        merge=True,
    )

    return result


def _safe_display_name(
    *,
    db,
    decoded_token: dict,
    uid: str,
) -> str:
    candidate = str(
        decoded_token.get("name", "")
    ).strip()

    if not candidate:
        try:
            snapshot = (
                db.collection("users")
                .document(uid)
                .get()
            )
            if snapshot.exists:
                data = snapshot.to_dict() or {}
                candidate = str(
                    data.get("nama")
                    or data.get("name")
                    or data.get("displayName")
                    or ""
                ).strip()
        except Exception:
            candidate = ""

    if not candidate:
        candidate = "Pengguna"

    return candidate[:40]


def leaderboard_payload(
    *,
    db,
    uid: str,
    current_week_id: str,
    limit: int = 20,
) -> dict:
    entries_ref = (
        db.collection("leaderboards")
        .document(current_week_id)
        .collection("entries")
    )

    rows = []

    for snapshot in entries_ref.stream():
        data = snapshot.to_dict() or {}

        if data.get("leaderboardOptIn", True) is False:
            continue

        weekly_xp = int(
            data.get("weeklyXp", 0) or 0
        )

        if weekly_xp <= 0:
            continue

        score_count = int(
            data.get("scoreCount", 0) or 0
        )
        score_sum = float(
            data.get("scoreSum", 0) or 0
        )
        average_score = (
            score_sum / score_count
            if score_count > 0
            else 0.0
        )

        updated_at = data.get("updatedAt")
        if updated_at is None:
            updated_sort = datetime.max.replace(
                tzinfo=timezone.utc
            )
        else:
            updated_sort = updated_at

        rows.append({
            "uid": snapshot.id,
            "displayName": str(
                data.get("displayName", "Pengguna")
            )[:40],
            "weeklyXp": weekly_xp,
            "uniquePantunCount": len(
                data.get("uniquePantunIds", []) or []
            ),
            "averageScore": round(
                average_score,
                2,
            ),
            "updatedSort": updated_sort,
        })

    rows.sort(
        key=lambda row: (
            -row["weeklyXp"],
            -row["uniquePantunCount"],
            -row["averageScore"],
            row["updatedSort"],
        )
    )

    public_rows = []
    current_user = None

    for index, row in enumerate(rows, start=1):
        public = {
            "rank": index,
            "displayName": row["displayName"],
            "weeklyXp": row["weeklyXp"],
            "uniquePantunCount": row[
                "uniquePantunCount"
            ],
            "averageScore": row["averageScore"],
            "isCurrentUser": row["uid"] == uid,
        }

        if row["uid"] == uid:
            current_user = public

        if index <= limit:
            public_rows.append(public)

    return {
        "weekId": current_week_id,
        "entries": public_rows,
        "currentUser": current_user,
    }


def complete_attempt(
    *,
    db,
    uid: str,
    decoded_token: dict,
    attempt_id: str,
    pantun_id: str,
) -> dict:
    ref = attempt_ref(
        db,
        uid,
        attempt_id,
    )

    attempt_snapshot = ref.get()

    if not attempt_snapshot.exists:
        raise GamificationError(
            "Attempt latihan tidak ditemukan.",
            404,
        )

    attempt_data = (
        attempt_snapshot.to_dict() or {}
    )

    if str(
        attempt_data.get("pantunId", "")
    ) != pantun_id:
        raise GamificationError(
            "Attempt tidak sesuai dengan pantun.",
            409,
        )

    questions_ref = (
        db.collection("pantun")
        .document(pantun_id)
        .collection("questions")
    )

    expected_ids = {
        snapshot.id
        for snapshot in questions_ref.stream()
    }

    if not expected_ids:
        raise GamificationError(
            "Soal pantun belum tersedia.",
            500,
        )

    answer_map = {
        snapshot.id: (
            snapshot.to_dict() or {}
        )
        for snapshot in (
            ref.collection("answers").stream()
        )
    }

    missing_questions = (
        expected_ids - set(answer_map.keys())
    )

    if missing_questions:
        raise GamificationError(
            "Latihan belum lengkap. Selesaikan seluruh soal sebelum menerima XP.",
            409,
        )

    relevant_answers = [
        answer_map[question_id]
        for question_id in expected_ids
    ]

    quality_score = round(
        sum(
            float(answer.get("finalScore", 0))
            for answer in relevant_answers
        )
        / len(relevant_answers)
        * 100,
        2,
    )

    current_time = now_wib()
    current_date = current_time.date()
    today_id = current_date.isoformat()
    current_week_id = week_id(current_date)

    user_ref = (
        db.collection("users").document(uid)
    )
    summary_ref = (
        user_ref.collection("gamification")
        .document("summary")
    )
    daily_ref = (
        user_ref.collection("gamification_daily")
        .document(f"{today_id}__{pantun_id}")
    )
    pantun_user_ref = (
        user_ref.collection("gamification_pantun")
        .document(pantun_id)
    )
    xp_transaction_ref = (
        user_ref.collection("xp_transactions")
        .document(attempt_id)
    )
    leaderboard_ref = (
        db.collection("leaderboards")
        .document(current_week_id)
        .collection("entries")
        .document(uid)
    )

    display_name = _safe_display_name(
        db=db,
        decoded_token=decoded_token,
        uid=uid,
    )

    transaction = db.transaction()

    @gcloud_firestore.transactional
    def award_xp(transaction):
        xp_snapshot = xp_transaction_ref.get(
            transaction=transaction
        )

        if xp_snapshot.exists:
            saved = xp_snapshot.to_dict() or {}
            return {
                "attemptId": attempt_id,
                "pantunId": pantun_id,
                "baseXp": int(saved.get("baseXp", 0)),
                "qualityBonusXp": int(
                    saved.get("qualityBonusXp", 0)
                ),
                "discoveryBonusXp": int(
                    saved.get("discoveryBonusXp", 0)
                ),
                "xpAwarded": int(
                    saved.get("xpAwarded", 0)
                ),
                "leaderboardXpAwarded": int(
                    saved.get("leaderboardXpAwarded", 0)
                ),
                "dailyAttemptNumber": int(
                    saved.get("dailyAttemptNumber", 0)
                ),
                "qualityScore": float(
                    saved.get("qualityScore", 0)
                ),
                "totalXp": int(
                    saved.get("totalXpAfter", 0)
                ),
                "weeklyXp": int(
                    saved.get("weeklyXpAfter", 0)
                ),
                "currentStreak": int(
                    saved.get("currentStreak", 0)
                ),
                "alreadyAwarded": True,
            }

        summary_snapshot = summary_ref.get(
            transaction=transaction
        )
        daily_snapshot = daily_ref.get(
            transaction=transaction
        )
        pantun_snapshot = pantun_user_ref.get(
            transaction=transaction
        )
        leaderboard_snapshot = leaderboard_ref.get(
            transaction=transaction
        )

        summary = (
            summary_snapshot.to_dict()
            if summary_snapshot.exists
            else {}
        ) or {}
        daily = (
            daily_snapshot.to_dict()
            if daily_snapshot.exists
            else {}
        ) or {}
        leaderboard = (
            leaderboard_snapshot.to_dict()
            if leaderboard_snapshot.exists
            else {}
        ) or {}

        daily_attempt_number = (
            int(daily.get("attemptCount", 0)) + 1
        )
        first_unique = not pantun_snapshot.exists

        xp = calculate_xp(
            daily_attempt_number=daily_attempt_number,
            quality_score=quality_score,
            first_unique_pantun=first_unique,
        )

        total_xp_after = (
            int(summary.get("totalXp", 0) or 0)
            + xp["xpAwarded"]
        )

        last_activity = str(
            summary.get("lastActivityDate", "")
        )
        previous_streak = int(
            summary.get("currentStreak", 0) or 0
        )

        if last_activity == today_id:
            current_streak = previous_streak
        else:
            try:
                previous_date = date.fromisoformat(
                    last_activity
                )
            except ValueError:
                previous_date = None

            if (
                previous_date is not None
                and previous_date
                == current_date - timedelta(days=1)
            ):
                current_streak = previous_streak + 1
            else:
                current_streak = 1

        longest_streak = max(
            int(summary.get("longestStreak", 0) or 0),
            current_streak,
        )

        unique_total = int(
            summary.get("uniquePantunCompleted", 0)
            or 0
        ) + (1 if first_unique else 0)

        total_sessions = int(
            summary.get("totalSessions", 0) or 0
        ) + 1

        weekly_xp_after = (
            int(leaderboard.get("weeklyXp", 0) or 0)
            + xp["leaderboardXpAwarded"]
        )

        unique_weekly = list(
            leaderboard.get("uniquePantunIds", [])
            or []
        )

        if (
            xp["leaderboardXpAwarded"] > 0
            and pantun_id not in unique_weekly
        ):
            unique_weekly.append(pantun_id)

        score_sum = float(
            leaderboard.get("scoreSum", 0) or 0
        )
        score_count = int(
            leaderboard.get("scoreCount", 0) or 0
        )

        if xp["leaderboardXpAwarded"] > 0:
            score_sum += quality_score
            score_count += 1

        leaderboard_opt_in = summary.get(
            "leaderboardOptIn",
            True,
        )

        transaction.set(
            summary_ref,
            {
                "totalXp": total_xp_after,
                "currentStreak": current_streak,
                "longestStreak": longest_streak,
                "uniquePantunCompleted": unique_total,
                "totalSessions": total_sessions,
                "lastActivityDate": today_id,
                "leaderboardOptIn": leaderboard_opt_in,
                "updatedAt": (
                    gcloud_firestore.SERVER_TIMESTAMP
                ),
            },
            merge=True,
        )

        transaction.set(
            daily_ref,
            {
                "date": today_id,
                "pantunId": pantun_id,
                "attemptCount": daily_attempt_number,
                "updatedAt": (
                    gcloud_firestore.SERVER_TIMESTAMP
                ),
            },
            merge=True,
        )

        if first_unique:
            transaction.set(
                pantun_user_ref,
                {
                    "pantunId": pantun_id,
                    "firstCompletedAt": (
                        gcloud_firestore.SERVER_TIMESTAMP
                    ),
                },
                merge=True,
            )

        if xp["leaderboardXpAwarded"] > 0:
            transaction.set(
                leaderboard_ref,
                {
                    "displayName": display_name,
                    "weeklyXp": weekly_xp_after,
                    "uniquePantunIds": unique_weekly,
                    "scoreSum": score_sum,
                    "scoreCount": score_count,
                    "leaderboardOptIn": leaderboard_opt_in,
                    "updatedAt": (
                        gcloud_firestore.SERVER_TIMESTAMP
                    ),
                },
                merge=True,
            )

        transaction.set(
            xp_transaction_ref,
            {
                "attemptId": attempt_id,
                "pantunId": pantun_id,
                "date": today_id,
                "weekId": current_week_id,
                "dailyAttemptNumber": daily_attempt_number,
                "qualityScore": quality_score,
                **xp,
                "totalXpAfter": total_xp_after,
                "weeklyXpAfter": weekly_xp_after,
                "currentStreak": current_streak,
                "createdAt": (
                    gcloud_firestore.SERVER_TIMESTAMP
                ),
            },
        )

        transaction.set(
            ref,
            {
                "status": "completed",
                "qualityScore": quality_score,
                "xpAwarded": xp["xpAwarded"],
                "completedAt": (
                    gcloud_firestore.SERVER_TIMESTAMP
                ),
                "updatedAt": (
                    gcloud_firestore.SERVER_TIMESTAMP
                ),
            },
            merge=True,
        )

        return {
            "attemptId": attempt_id,
            "pantunId": pantun_id,
            **xp,
            "dailyAttemptNumber": daily_attempt_number,
            "qualityScore": quality_score,
            "totalXp": total_xp_after,
            "weeklyXp": weekly_xp_after,
            "currentStreak": current_streak,
            "alreadyAwarded": False,
        }

    return award_xp(transaction)


def summary_payload(
    *,
    db,
    uid: str,
) -> dict:
    summary_ref = (
        db.collection("users")
        .document(uid)
        .collection("gamification")
        .document("summary")
    )

    snapshot = summary_ref.get()
    summary = (
        snapshot.to_dict()
        if snapshot.exists
        else {}
    ) or {}

    today = now_wib().date()
    current_week_id = week_id(today)
    leaderboard = leaderboard_payload(
        db=db,
        uid=uid,
        current_week_id=current_week_id,
    )

    current_user = (
        leaderboard.get("currentUser") or {}
    )

    current_streak = int(
        summary.get("currentStreak", 0) or 0
    )
    last_activity = str(
        summary.get("lastActivityDate", "")
    )

    if last_activity:
        try:
            last_date = date.fromisoformat(
                last_activity
            )
        except ValueError:
            last_date = None

        if (
            last_date is not None
            and last_date < today - timedelta(days=1)
        ):
            current_streak = 0

    return {
        "totalXp": int(
            summary.get("totalXp", 0) or 0
        ),
        "weeklyXp": int(
            current_user.get("weeklyXp", 0) or 0
        ),
        "weeklyRank": int(
            current_user.get("rank", 0) or 0
        ),
        "currentStreak": current_streak,
        "longestStreak": int(
            summary.get("longestStreak", 0) or 0
        ),
        "uniquePantunCompleted": int(
            summary.get("uniquePantunCompleted", 0)
            or 0
        ),
        "totalSessions": int(
            summary.get("totalSessions", 0) or 0
        ),
    }
