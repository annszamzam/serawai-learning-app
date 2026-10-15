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
    version="2.0.0",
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


# ==========================================
# FIREBASE AUTH
# ==========================================

def verify_firebase_user(
    authorization: Optional[str],
) -> dict:

    if not authorization:
        raise HTTPException(
            status_code=401,
            detail="Authorization token tidak tersedia.",
        )

    prefix = "Bearer "

    if not authorization.startswith(prefix):
        raise HTTPException(
            status_code=401,
            detail="Format Authorization tidak valid.",
        )

    token = authorization[len(prefix):].strip()

    if not token:
        raise HTTPException(
            status_code=401,
            detail="Firebase ID token kosong.",
        )

    try:
        decoded_token = auth.verify_id_token(
            token
        )

        return decoded_token

    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Firebase ID token tidak valid.",
        )


# ==========================================
# ROOT
# ==========================================

@app.get("/")
def root():
    return {
        "status": "ok",
        "message": "Serawai NLP API berjalan",
        "version": "2.0.0",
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
        default=None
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
            detail="UID pengguna tidak ditemukan.",
        )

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
        snapshot = question_ref.get()
    except Exception:
        raise HTTPException(
            status_code=503,
            detail="Gagal mengakses database soal.",
        )

    if not snapshot.exists:
        raise HTTPException(
            status_code=404,
            detail="Soal tidak ditemukan.",
        )

    question = snapshot.to_dict()

    if question is None:
        raise HTTPException(
            status_code=500,
            detail="Data soal tidak valid.",
        )

    # ======================================
    # AMBIL DATA RAHASIA DARI SERVER
    # ======================================

    template = str(
        question.get(
            "template",
            "",
        )
    ).strip()

    reference_answer = str(
        question.get(
            "referenceAnswer",
            "",
        )
    ).strip()

    target_rhyme = str(
        question.get(
            "targetRhyme",
            "",
        )
    ).strip()

    stored_pantun_id = str(
        question.get(
            "pantunId",
            "",
        )
    ).strip()

    # ======================================
    # VALIDASI RELASI QUESTION
    # ======================================

    if (
        stored_pantun_id
        and stored_pantun_id != request.pantunId
    ):
        raise HTTPException(
            status_code=409,
            detail="Question tidak sesuai dengan pantun.",
        )

    # ======================================
    # VALIDASI DATA NLP
    # ======================================

    if not template:
        raise HTTPException(
            status_code=500,
            detail="Template soal belum tersedia.",
        )

    if not reference_answer:
        raise HTTPException(
            status_code=500,
            detail="Reference answer belum tersedia.",
        )

    if not target_rhyme:
        raise HTTPException(
            status_code=500,
            detail="Target rhyme belum tersedia.",
        )

    # ======================================
    # ANALISIS NLP
    # ======================================

    result = analyze_answer(
        template=template,
        user_answer=request.userAnswer,
        reference_answer=reference_answer,
        target_rhyme=target_rhyme,
    )

    return result