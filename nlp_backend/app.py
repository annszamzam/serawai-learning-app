from typing import Optional

import firebase_admin

from fastapi import FastAPI
from fastapi import Header
from fastapi import HTTPException

from fastapi.middleware.cors import (
    CORSMiddleware,
)

from firebase_admin import auth
from firebase_admin import firestore

from pydantic import BaseModel
from pydantic import Field

from nlp_engine import analyze_answer

from gamification_service import GamificationError
from gamification_service import complete_attempt
from gamification_service import leaderboard_payload
from gamification_service import now_wib
from gamification_service import prepare_attempt
from gamification_service import save_attempt_answer
from gamification_service import summary_payload
from gamification_service import week_id



# ==========================================
# FIREBASE ADMIN
# ==========================================

try:
    firebase_admin.get_app()
except ValueError:
    firebase_admin.initialize_app()


db = firestore.client()


# ==========================================
# FASTAPI
# ==========================================

app = FastAPI(
    title="Serawai NLP API",
    version="3.0.0",
)


# ==========================================
# CORS
# ==========================================

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ==========================================
# REQUEST MODEL
# ==========================================

class AnalyzeRequest(BaseModel):
    pantunId: str = Field(
        min_length=1,
        max_length=100,
    )

    questionId: str = Field(
        min_length=1,
        max_length=100,
    )

    userAnswer: str = Field(
        min_length=1,
        max_length=500,
    )

    attemptId: str = Field(
        min_length=8,
        max_length=150,
    )


class CompleteAttemptRequest(BaseModel):
    attemptId: str = Field(
        min_length=8,
        max_length=150,
    )

    pantunId: str = Field(
        min_length=1,
        max_length=100,
    )


# ==========================================
# FIREBASE AUTH
# ==========================================

def verify_firebase_user(
    authorization: Optional[str],
) -> dict:

    if not authorization:
        raise HTTPException(
            status_code=401,
            detail=(
                "Authorization token "
                "tidak tersedia."
            ),
        )

    prefix = "Bearer "

    if not authorization.startswith(prefix):
        raise HTTPException(
            status_code=401,
            detail=(
                "Format Authorization "
                "tidak valid."
            ),
        )

    token = authorization[
        len(prefix):
    ].strip()

    if not token:
        raise HTTPException(
            status_code=401,
            detail=(
                "Firebase ID token kosong."
            ),
        )

    try:
        decoded_token = (
            auth.verify_id_token(
                token
            )
        )

        return decoded_token

    except Exception:
        raise HTTPException(
            status_code=401,
            detail=(
                "Firebase ID token "
                "tidak valid."
            ),
        )


# ==========================================
# ROOT
# ==========================================

@app.get("/")
def root():
    return {
        "status": "ok",
        "message": (
            "Serawai NLP API berjalan"
        ),
        "version": "3.0.0",
    }


# ==========================================
# HEALTH CHECK
# ==========================================

@app.get("/health")
def health():
    return {
        "status": "healthy",
    }


# ==========================================
# ANALISIS NLP
# ==========================================

@app.post("/analyze")
def analyze(
    request: AnalyzeRequest,
    authorization: Optional[str] = Header(
        default=None,
    ),
):
    # ======================================
    # VALIDASI USER FIREBASE
    # ======================================

    user = verify_firebase_user(
        authorization
    )

    uid = user.get("uid")

    if not uid:
        raise HTTPException(
            status_code=401,
            detail=(
                "UID pengguna "
                "tidak ditemukan."
            ),
        )

    # ======================================
    # ATTEMPT GAMIFIKASI
    # ======================================

    try:
        saved_result = prepare_attempt(
            db=db,
            uid=uid,
            attempt_id=request.attemptId,
            pantun_id=request.pantunId,
            question_id=request.questionId,
        )
    except GamificationError as error:
        raise HTTPException(
            status_code=error.status_code,
            detail=error.message,
        )

    if saved_result is not None:
        return saved_result

    # ======================================
    # AMBIL QUESTION DARI FIRESTORE
    # ======================================

    question_ref = (
        db
        .collection("pantun")
        .document(request.pantunId)
        .collection("questions")
        .document(request.questionId)
    )

    try:
        question_snapshot = (
            question_ref.get()
        )

    except Exception as error:
        print(
            "ERROR FIRESTORE QUESTION:",
            error,
        )

        raise HTTPException(
            status_code=503,
            detail=(
                "Gagal mengakses "
                "database soal."
            ),
        )

    if not question_snapshot.exists:
        raise HTTPException(
            status_code=404,
            detail="Soal tidak ditemukan.",
        )

    question = (
        question_snapshot.to_dict()
    )

    if question is None:
        raise HTTPException(
            status_code=500,
            detail=(
                "Data soal tidak valid."
            ),
        )

    # ======================================
    # AMBIL PRIVATE ANSWER KEY
    # ======================================

    answer_key_ref = (
        db
        .collection("pantun")
        .document(request.pantunId)
        .collection("answer_keys")
        .document(request.questionId)
    )

    try:
        answer_key_snapshot = (
            answer_key_ref.get()
        )

    except Exception as error:
        print(
            "ERROR FIRESTORE ANSWER KEY:",
            error,
        )

        raise HTTPException(
            status_code=503,
            detail=(
                "Gagal mengakses "
                "kunci jawaban."
            ),
        )

    if not answer_key_snapshot.exists:
        raise HTTPException(
            status_code=500,
            detail=(
                "Kunci jawaban soal "
                "belum tersedia."
            ),
        )

    answer_key = (
        answer_key_snapshot.to_dict()
    )

    if answer_key is None:
        raise HTTPException(
            status_code=500,
            detail=(
                "Data kunci jawaban "
                "tidak valid."
            ),
        )

    # ======================================
    # AMBIL DATA QUESTION
    # ======================================

    template = str(
        question.get(
            "template",
            "",
        )
    ).strip()

    stored_pantun_id = str(
        question.get(
            "pantunId",
            "",
        )
    ).strip()

    stored_question_id = str(
        question.get(
            "id",
            request.questionId,
        )
    ).strip()

    # ======================================
    # AMBIL DATA PRIVATE ANSWER KEY
    # ======================================

    reference_answer = str(
        answer_key.get(
            "referenceAnswer",
            "",
        )
    ).strip()

    target_rhyme = str(
        answer_key.get(
            "targetRhyme",
            "",
        )
    ).strip()

    answer_key_pantun_id = str(
        answer_key.get(
            "pantunId",
            "",
        )
    ).strip()

    answer_key_question_id = str(
        answer_key.get(
            "questionId",
            "",
        )
    ).strip()

    # ======================================
    # VALIDASI RELASI QUESTION
    # ======================================

    if (
        stored_pantun_id
        and
        stored_pantun_id
        != request.pantunId
    ):
        raise HTTPException(
            status_code=409,
            detail=(
                "Question tidak sesuai "
                "dengan pantun."
            ),
        )

    if (
        stored_question_id
        and
        stored_question_id
        != request.questionId
    ):
        raise HTTPException(
            status_code=409,
            detail=(
                "ID question tidak "
                "sesuai."
            ),
        )

    # ======================================
    # VALIDASI RELASI ANSWER KEY
    # ======================================

    if (
        answer_key_pantun_id
        and
        answer_key_pantun_id
        != request.pantunId
    ):
        raise HTTPException(
            status_code=409,
            detail=(
                "Answer key tidak sesuai "
                "dengan pantun."
            ),
        )

    if (
        answer_key_question_id
        and
        answer_key_question_id
        != request.questionId
    ):
        raise HTTPException(
            status_code=409,
            detail=(
                "Answer key tidak sesuai "
                "dengan question."
            ),
        )

    # ======================================
    # VALIDASI DATA NLP
    # ======================================

    if not template:
        raise HTTPException(
            status_code=500,
            detail=(
                "Template soal "
                "belum tersedia."
            ),
        )

    if not reference_answer:
        raise HTTPException(
            status_code=500,
            detail=(
                "Reference answer "
                "belum tersedia."
            ),
        )

    if not target_rhyme:
        raise HTTPException(
            status_code=500,
            detail=(
                "Target rhyme "
                "belum tersedia."
            ),
        )

    # ======================================
    # LOG AMAN
    # ======================================

    print(
        "=================================="
    )

    print(
        "NLP REQUEST"
    )

    print(
        f"UID         : {uid}"
    )

    print(
        f"Pantun ID   : "
        f"{request.pantunId}"
    )

    print(
        f"Question ID : "
        f"{request.questionId}"
    )

    print(
        "Answer key  : "
        "private/server-side"
    )

    print(
        "=================================="
    )

    # ======================================
    # ANALISIS NLP
    # ======================================

    try:
        result = analyze_answer(
            template=template,
            user_answer=(
                request.userAnswer
            ),
            reference_answer=(
                reference_answer
            ),
            target_rhyme=(
                target_rhyme
            ),
        )

    except Exception as error:
        print(
            "ERROR NLP ENGINE:",
            error,
        )

        raise HTTPException(
            status_code=500,
            detail=(
                "Terjadi kesalahan "
                "saat analisis NLP."
            ),
        )

    # ======================================
    # SIMPAN HASIL ATTEMPT + RESPONSE
    # ======================================

    return save_attempt_answer(
        db=db,
        uid=uid,
        attempt_id=request.attemptId,
        pantun_id=request.pantunId,
        question_id=request.questionId,
        result=result,
    )


# ==========================================
# GAMIFICATION - COMPLETE
# ==========================================

@app.post("/gamification/complete")
def gamification_complete(
    request: CompleteAttemptRequest,
    authorization: Optional[str] = Header(
        default=None,
    ),
):
    decoded_token = verify_firebase_user(
        authorization
    )

    uid = str(
        decoded_token.get("uid", "")
    ).strip()

    if not uid:
        raise HTTPException(
            status_code=401,
            detail="UID pengguna tidak ditemukan.",
        )

    try:
        return complete_attempt(
            db=db,
            uid=uid,
            decoded_token=decoded_token,
            attempt_id=request.attemptId,
            pantun_id=request.pantunId,
        )
    except GamificationError as error:
        raise HTTPException(
            status_code=error.status_code,
            detail=error.message,
        )
    except Exception as error:
        print(
            "ERROR GAMIFICATION COMPLETE:",
            error,
        )
        raise HTTPException(
            status_code=500,
            detail=(
                "Gagal menyimpan poin gamifikasi."
            ),
        )


# ==========================================
# GAMIFICATION - SUMMARY
# ==========================================

@app.get("/gamification/summary")
def gamification_summary(
    authorization: Optional[str] = Header(
        default=None,
    ),
):
    decoded_token = verify_firebase_user(
        authorization
    )

    uid = str(
        decoded_token.get("uid", "")
    ).strip()

    if not uid:
        raise HTTPException(
            status_code=401,
            detail="UID pengguna tidak ditemukan.",
        )

    return summary_payload(
        db=db,
        uid=uid,
    )


# ==========================================
# GAMIFICATION - LEADERBOARD
# ==========================================

@app.get("/gamification/leaderboard")
def gamification_leaderboard(
    authorization: Optional[str] = Header(
        default=None,
    ),
):
    decoded_token = verify_firebase_user(
        authorization
    )

    uid = str(
        decoded_token.get("uid", "")
    ).strip()

    if not uid:
        raise HTTPException(
            status_code=401,
            detail="UID pengguna tidak ditemukan.",
        )

    current_week_id = week_id(
        now_wib().date()
    )

    return leaderboard_payload(
        db=db,
        uid=uid,
        current_week_id=current_week_id,
    )