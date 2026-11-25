import unittest
from datetime import date

from gamification_service import calculate_xp
from gamification_service import quality_bonus
from gamification_service import week_id


class GamificationRulesTest(unittest.TestCase):
    def test_quality_bonus_boundaries(self):
        self.assertEqual(quality_bonus(49.99), 0)
        self.assertEqual(quality_bonus(50), 2)
        self.assertEqual(quality_bonus(70), 4)
        self.assertEqual(quality_bonus(85), 6)
        self.assertEqual(quality_bonus(95), 8)

    def test_first_attempt_low_score_new_pantun(self):
        result = calculate_xp(
            daily_attempt_number=1,
            quality_score=45,
            first_unique_pantun=True,
        )

        self.assertEqual(result["baseXp"], 10)
        self.assertEqual(result["qualityBonusXp"], 0)
        self.assertEqual(result["discoveryBonusXp"], 3)
        self.assertEqual(result["xpAwarded"], 13)
        self.assertEqual(
            result["leaderboardXpAwarded"],
            13,
        )

    def test_second_attempt_high_score(self):
        result = calculate_xp(
            daily_attempt_number=2,
            quality_score=96,
            first_unique_pantun=False,
        )

        self.assertEqual(result["baseXp"], 5)
        self.assertEqual(result["qualityBonusXp"], 4)
        self.assertEqual(result["xpAwarded"], 9)
        self.assertEqual(
            result["leaderboardXpAwarded"],
            9,
        )

    def test_third_attempt_still_gets_personal_xp(self):
        result = calculate_xp(
            daily_attempt_number=3,
            quality_score=100,
            first_unique_pantun=False,
        )

        self.assertEqual(result["xpAwarded"], 2)
        self.assertEqual(
            result["leaderboardXpAwarded"],
            0,
        )

    def test_week_starts_on_monday(self):
        # Wednesday, 25 November 2026.
        self.assertEqual(
            week_id(date(2026, 11, 25)),
            "2026-11-23",
        )


if __name__ == "__main__":
    unittest.main()
