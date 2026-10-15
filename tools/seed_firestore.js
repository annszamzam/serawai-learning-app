const fs = require('fs');
const path = require('path');

const {
  initializeApp,
  applicationDefault,
} = require('firebase-admin/app');

const {
  getFirestore,
  FieldValue,
} = require('firebase-admin/firestore');

// ==========================================
// KONFIGURASI FIREBASE
// ==========================================

const PROJECT_ID =
  process.env.FIREBASE_PROJECT_ID ||
  'serawailearningapp';

initializeApp({
  credential: applicationDefault(),
  projectId: PROJECT_ID,
});

const db = getFirestore();

// ==========================================
// KONFIGURASI DATASET FINAL
// ==========================================

const MAX_LEVEL = 30;

const TOTAL_CATEGORIES = 30;

const PANTUN_PER_LEVEL = 2;

const TOTAL_PANTUN =
  TOTAL_CATEGORIES * PANTUN_PER_LEVEL;

const QUESTIONS_PER_PANTUN = 2;

const OPTIONS_PER_MULTIPLE_CHOICE = 10;

// ==========================================
// MODE SEED
// ==========================================

/**
 * Default:
 * node seed_firestore.js
 * → validasi + tulis ke Firestore.
 *
 * Hanya validasi:
 *
 * Windows CMD:
 * set SEED_VALIDATE_ONLY=true
 * node seed_firestore.js
 *
 * Reset data pembelajaran sebelum seed:
 *
 * set SEED_RESET=true
 * node seed_firestore.js
 */

const VALIDATE_ONLY =
  process.env.SEED_VALIDATE_ONLY === 'true';

const RESET_BEFORE_SEED =
  process.env.SEED_RESET === 'true';

/**
 * true:
 * dataset WAJIB final:
 * 30 level
 * 60 pantun
 * 2 pantun per level
 * 2 soal per pantun
 *
 * Jika sementara ingin menguji dataset kecil:
 *
 * set SEED_STRICT=false
 */
const STRICT_FINAL_DATASET =
  process.env.SEED_STRICT !== 'false';

// ==========================================
// NILAI YANG DIPERBOLEHKAN
// ==========================================

const VALID_LEVELS = [
  'pemula',
  'menengah',
  'mahir',
];

const VALID_PANTUN_TYPES = [
  'nasihat',
  'jenaka',
  'teka_teki',
  'kiasan',
  'agama',
];

const VALID_ANSWER_MODES = [
  'multiple_choice',
  'text_input',
];

// ==========================================
// HELPER STRING
// ==========================================

function normalizeString(value) {
  return String(value ?? '')
    .trim()
    .toLowerCase();
}

function isNonEmptyString(value) {
  return (
    typeof value === 'string' &&
    value.trim().length > 0
  );
}

// ==========================================
// EXPECTED TINGKAT BERDASARKAN LEVEL
// ==========================================

function getExpectedLevel(levelNumber) {
  if (
    levelNumber >= 1 &&
    levelNumber <= 10
  ) {
    return 'pemula';
  }

  if (
    levelNumber >= 11 &&
    levelNumber <= 20
  ) {
    return 'menengah';
  }

  if (
    levelNumber >= 21 &&
    levelNumber <= 30
  ) {
    return 'mahir';
  }

  throw new Error(
    `Level ${levelNumber} berada di luar rentang 1-30.`
  );
}

// ==========================================
// EXPECTED MODE JAWABAN
// ==========================================

function getExpectedAnswerMode(levelNumber) {
  // Level 1-10:
  // Pemula → Pilih Jawaban
  if (
    levelNumber >= 1 &&
    levelNumber <= 10
  ) {
    return 'multiple_choice';
  }

  // Level 11-20:
  // Menengah → Ketik Jawaban
  if (
    levelNumber >= 11 &&
    levelNumber <= 20
  ) {
    return 'text_input';
  }

  // Level 21-25:
  // Mahir → Pilih Jawaban
  if (
    levelNumber >= 21 &&
    levelNumber <= 25
  ) {
    return 'multiple_choice';
  }

  // Level 26-30:
  // Mahir → Ketik Jawaban
  if (
    levelNumber >= 26 &&
    levelNumber <= 30
  ) {
    return 'text_input';
  }

  throw new Error(
    `Level ${levelNumber} berada di luar rentang 1-30.`
  );
}

// ==========================================
// EXPECTED JENIS PANTUN
// ==========================================

function getExpectedPantunType(
  levelNumber
) {
  /**
   * Pola setiap 10 level:
   *
   * 1-2  → Nasihat
   * 3-4  → Jenaka
   * 5-6  → Teka-Teki
   * 7-8  → Kiasan
   * 9-10 → Agama
   *
   * Pola berulang:
   * 11-20
   * 21-30
   */

  const localLevel =
    ((levelNumber - 1) % 10) + 1;

  if (
    localLevel === 1 ||
    localLevel === 2
  ) {
    return 'nasihat';
  }

  if (
    localLevel === 3 ||
    localLevel === 4
  ) {
    return 'jenaka';
  }

  if (
    localLevel === 5 ||
    localLevel === 6
  ) {
    return 'teka_teki';
  }

  if (
    localLevel === 7 ||
    localLevel === 8
  ) {
    return 'kiasan';
  }

  if (
    localLevel === 9 ||
    localLevel === 10
  ) {
    return 'agama';
  }

  throw new Error(
    `Jenis pantun Level ${levelNumber} tidak dapat ditentukan.`
  );
}

// ==========================================
// VALIDASI ARRAY STRING
// ==========================================

function validateStringArray({
  value,
  fieldName,
  parentId,
  expectedLength = null,
}) {
  if (!Array.isArray(value)) {
    throw new Error(
      `${fieldName} pada ${parentId} harus berupa array.`
    );
  }

  if (
    expectedLength !== null &&
    value.length !== expectedLength
  ) {
    throw new Error(
      `${fieldName} pada ${parentId} harus berjumlah `
      + `${expectedLength}, tetapi ditemukan ${value.length}.`
    );
  }

  for (
    let index = 0;
    index < value.length;
    index++
  ) {
    if (
      !isNonEmptyString(
        value[index]
      )
    ) {
      throw new Error(
        `${fieldName}[${index}] pada ${parentId} `
        + 'harus berupa teks dan tidak boleh kosong.'
      );
    }
  }
}

// ==========================================
// VALIDASI DUPLICATE ID
// ==========================================

function validateUniqueIds({
  items,
  typeName,
}) {
  const ids = new Set();

  for (const item of items) {
    if (!item.id) {
      throw new Error(
        `${typeName} tidak memiliki field "id".`
      );
    }

    if (ids.has(item.id)) {
      throw new Error(
        `ID duplikat ditemukan pada ${typeName}: ${item.id}`
      );
    }

    ids.add(item.id);
  }
}

// ==========================================
// VALIDASI CATEGORY
// ==========================================

function validateCategories(
  categories
) {
  if (!Array.isArray(categories)) {
    throw new Error(
      'Properti "categories" harus berupa array.'
    );
  }

  if (categories.length === 0) {
    throw new Error(
      'Dataset categories masih kosong.'
    );
  }

  if (
    STRICT_FINAL_DATASET &&
    categories.length !==
      TOTAL_CATEGORIES
  ) {
    throw new Error(
      `Dataset final wajib memiliki ${TOTAL_CATEGORIES} kategori, `
      + `tetapi ditemukan ${categories.length}.`
    );
  }

  validateUniqueIds({
    items: categories,
    typeName: 'category',
  });

  const usedOrders = new Set();

  for (const category of categories) {
    // --------------------------------------
    // ID
    // --------------------------------------

    if (!isNonEmptyString(category.id)) {
      throw new Error(
        'Setiap category wajib memiliki field "id".'
      );
    }

    // --------------------------------------
    // ORDER / LEVEL
    // --------------------------------------

    if (
      !Number.isInteger(
        category.order
      )
    ) {
      throw new Error(
        `Category ${category.id} wajib memiliki `
        + 'field "order" berupa integer.'
      );
    }

    if (
      category.order < 1 ||
      category.order > MAX_LEVEL
    ) {
      throw new Error(
        `Category ${category.id} memiliki order `
        + `${category.order}. Level hanya boleh 1-30.`
      );
    }

    if (
      usedOrders.has(
        category.order
      )
    ) {
      throw new Error(
        `Level ${category.order} digunakan lebih dari satu kategori.`
      );
    }

    usedOrders.add(
      category.order
    );

    // --------------------------------------
    // NAMA
    // --------------------------------------

    if (
      !isNonEmptyString(
        category.nama
      )
    ) {
      throw new Error(
        `Category ${category.id} wajib memiliki field "nama".`
      );
    }

    // --------------------------------------
    // DESCRIPTION
    // --------------------------------------

    if (
      category.description !==
        undefined &&
      typeof category.description !==
        'string'
    ) {
      throw new Error(
        `description pada ${category.id} harus berupa string.`
      );
    }

    // --------------------------------------
    // TINGKAT
    // --------------------------------------

    const level =
      normalizeString(
        category.level
      );

    if (
      !VALID_LEVELS.includes(
        level
      )
    ) {
      throw new Error(
        `Category ${category.id} memiliki level `
        + `"${category.level}". Nilai valid: `
        + VALID_LEVELS.join(', ')
      );
    }

    const expectedLevel =
      getExpectedLevel(
        category.order
      );

    if (
      level !== expectedLevel
    ) {
      throw new Error(
        `Category ${category.id} adalah Level ${category.order}. `
        + `Seharusnya tingkat "${expectedLevel}", `
        + `tetapi dataset berisi "${category.level}".`
      );
    }

    // --------------------------------------
    // JENIS PANTUN
    // --------------------------------------

    const pantunType =
      normalizeString(
        category.pantunType
      );

    if (
      !VALID_PANTUN_TYPES.includes(
        pantunType
      )
    ) {
      throw new Error(
        `Category ${category.id} memiliki pantunType `
        + `"${category.pantunType}". Nilai valid: `
        + VALID_PANTUN_TYPES.join(', ')
      );
    }

    const expectedPantunType =
      getExpectedPantunType(
        category.order
      );

    if (
      pantunType !==
      expectedPantunType
    ) {
      throw new Error(
        `Category ${category.id} Level ${category.order} `
        + `seharusnya menggunakan jenis pantun `
        + `"${expectedPantunType}", bukan "${category.pantunType}".`
      );
    }

    // --------------------------------------
    // MODE JAWABAN
    // --------------------------------------

    const answerMode =
      normalizeString(
        category.answerMode
      );

    if (
      !VALID_ANSWER_MODES.includes(
        answerMode
      )
    ) {
      throw new Error(
        `Category ${category.id} memiliki answerMode `
        + `"${category.answerMode}". Nilai valid: `
        + VALID_ANSWER_MODES.join(', ')
      );
    }

    const expectedAnswerMode =
      getExpectedAnswerMode(
        category.order
      );

    if (
      answerMode !==
      expectedAnswerMode
    ) {
      throw new Error(
        `Category ${category.id} Level ${category.order} `
        + `seharusnya menggunakan answerMode `
        + `"${expectedAnswerMode}", bukan "${category.answerMode}".`
      );
    }

    // --------------------------------------
    // TOTAL PANTUN
    // --------------------------------------

    if (
      !Number.isInteger(
        category.totalPantun
      )
    ) {
      throw new Error(
        `Category ${category.id} wajib memiliki `
        + 'totalPantun berupa integer.'
      );
    }

    if (
      STRICT_FINAL_DATASET &&
      category.totalPantun !==
        PANTUN_PER_LEVEL
    ) {
      throw new Error(
        `Category ${category.id} harus memiliki `
        + `${PANTUN_PER_LEVEL} pantun.`
      );
    }

    // --------------------------------------
    // ACTIVE
    // --------------------------------------

    if (
      typeof category.isActive !==
      'boolean'
    ) {
      throw new Error(
        `Category ${category.id} wajib memiliki `
        + 'field "isActive" berupa boolean.'
      );
    }
  }

  // ----------------------------------------
  // PASTIKAN LEVEL 1-30 LENGKAP
  // ----------------------------------------

  if (STRICT_FINAL_DATASET) {
    for (
      let level = 1;
      level <= MAX_LEVEL;
      level++
    ) {
      if (!usedOrders.has(level)) {
        throw new Error(
          `Level ${level} tidak ditemukan pada categories.`
        );
      }
    }
  }
}

// ==========================================
// VALIDASI QUESTION
// ==========================================

function validateQuestion({
  question,
  pantun,
  category,
  usedQuestionIds,
}) {
  // ----------------------------------------
  // ID
  // ----------------------------------------

  if (
    !isNonEmptyString(
      question.id
    )
  ) {
    throw new Error(
      `Question pada ${pantun.id} tidak memiliki field "id".`
    );
  }

  if (
    usedQuestionIds.has(
      question.id
    )
  ) {
    throw new Error(
      `Question ID duplikat "${question.id}" `
      + `pada ${pantun.id}.`
    );
  }

  usedQuestionIds.add(
    question.id
  );

  // ----------------------------------------
  // LINE INDEX
  // ----------------------------------------

  if (
    !Number.isInteger(
      question.lineIndex
    )
  ) {
    throw new Error(
      `Question ${question.id} wajib memiliki `
      + 'lineIndex berupa integer.'
    );
  }

  if (
    question.lineIndex < 0 ||
    question.lineIndex > 3
  ) {
    throw new Error(
      `lineIndex pada ${question.id} harus 0-3.`
    );
  }

  // ----------------------------------------
  // TEMPLATE
  // ----------------------------------------

  if (
    !isNonEmptyString(
      question.template
    )
  ) {
    throw new Error(
      `Question ${question.id} pada ${pantun.id} `
      + 'tidak memiliki field "template".'
    );
  }

  if (
    !question.template.includes(
      '____'
    )
  ) {
    throw new Error(
      `Template ${question.id} harus memiliki placeholder "____".`
    );
  }

  // ----------------------------------------
  // REFERENCE ANSWER
  // ----------------------------------------

  if (
    !isNonEmptyString(
      question.referenceAnswer
    )
  ) {
    throw new Error(
      `Question ${question.id} pada ${pantun.id} `
      + 'tidak memiliki referenceAnswer.'
    );
  }

  // ----------------------------------------
  // TARGET RHYME
  // ----------------------------------------

  if (
    !isNonEmptyString(
      question.targetRhyme
    )
  ) {
    throw new Error(
      `Question ${question.id} pada ${pantun.id} `
      + 'tidak memiliki targetRhyme.'
    );
  }

  // ----------------------------------------
  // OPTIONS
  // ----------------------------------------

  if (
    !Array.isArray(
      question.options
    )
  ) {
    throw new Error(
      `Field "options" pada ${question.id} harus berupa array.`
    );
  }

  const answerMode =
    normalizeString(
      category.answerMode
    );

  // ========================================
  // MULTIPLE CHOICE
  // ========================================

  if (
    answerMode ===
    'multiple_choice'
  ) {
    if (
      question.options.length === 0
    ) {
      throw new Error(
        `Question ${question.id} berada pada Level `
        + `${category.order} dengan mode Pilih, `
        + 'tetapi options kosong.'
      );
    }

    if (
      STRICT_FINAL_DATASET &&
      question.options.length !==
        OPTIONS_PER_MULTIPLE_CHOICE
    ) {
      throw new Error(
        `Question ${question.id} harus memiliki `
        + `${OPTIONS_PER_MULTIPLE_CHOICE} pilihan jawaban, `
        + `tetapi ditemukan ${question.options.length}.`
      );
    }

    const normalizedOptions =
      question.options.map(
        (option) => {
          if (
            !isNonEmptyString(
              option
            )
          ) {
            throw new Error(
              `Question ${question.id} memiliki `
              + 'option kosong.'
            );
          }

          return normalizeString(
            option
          );
        }
      );

    const uniqueOptions =
      new Set(
        normalizedOptions
      );

    if (
      uniqueOptions.size !==
      normalizedOptions.length
    ) {
      throw new Error(
        `Question ${question.id} memiliki pilihan jawaban duplikat.`
      );
    }

    const normalizedReference =
      normalizeString(
        question.referenceAnswer
      );

    if (
      !uniqueOptions.has(
        normalizedReference
      )
    ) {
      throw new Error(
        `referenceAnswer "${question.referenceAnswer}" `
        + `pada ${question.id} tidak ditemukan di options.`
      );
    }
  }

  // ========================================
  // TEXT INPUT
  // ========================================

  if (
    answerMode ===
    'text_input'
  ) {
    if (
      question.options.length !== 0
    ) {
      throw new Error(
        `Question ${question.id} berada pada Level `
        + `${category.order} dengan mode Ketik. `
        + 'Field options harus berupa array kosong [].'
      );
    }
  }
}

// ==========================================
// VALIDASI VOCABULARY
// ==========================================

function validateVocabulary({
  vocabularyItem,
  pantun,
  usedVocabularyIds,
}) {
  if (
    !isNonEmptyString(
      vocabularyItem.id
    )
  ) {
    throw new Error(
      `Vocabulary pada ${pantun.id} tidak memiliki field "id".`
    );
  }

  if (
    usedVocabularyIds.has(
      vocabularyItem.id
    )
  ) {
    throw new Error(
      `Vocabulary ID duplikat `
      + `"${vocabularyItem.id}" pada ${pantun.id}.`
    );
  }

  usedVocabularyIds.add(
    vocabularyItem.id
  );

  if (
    !isNonEmptyString(
      vocabularyItem.serawai
    )
  ) {
    throw new Error(
      `Vocabulary ${vocabularyItem.id} `
      + `pada ${pantun.id} tidak memiliki "serawai".`
    );
  }

  if (
    !isNonEmptyString(
      vocabularyItem.indonesia
    )
  ) {
    throw new Error(
      `Vocabulary ${vocabularyItem.id} `
      + `pada ${pantun.id} tidak memiliki "indonesia".`
    );
  }
}

// ==========================================
// VALIDASI PANTUN
// ==========================================

function validatePantun({
  pantunList,
  categories,
}) {
  if (
    !Array.isArray(
      pantunList
    )
  ) {
    throw new Error(
      'Properti "pantun" harus berupa array.'
    );
  }

  if (
    pantunList.length === 0
  ) {
    throw new Error(
      'Dataset pantun masih kosong.'
    );
  }

  if (
    STRICT_FINAL_DATASET &&
    pantunList.length !==
      TOTAL_PANTUN
  ) {
    throw new Error(
      `Dataset final wajib memiliki ${TOTAL_PANTUN} pantun, `
      + `tetapi ditemukan ${pantunList.length}.`
    );
  }

  validateUniqueIds({
    items: pantunList,
    typeName: 'pantun',
  });

  const categoryMap =
    new Map(
      categories.map(
        (category) => [
          category.id,
          category,
        ]
      )
    );

  const pantunByCategory =
    new Map();

  for (const pantun of pantunList) {
    // --------------------------------------
    // ID
    // --------------------------------------

    if (
      !isNonEmptyString(
        pantun.id
      )
    ) {
      throw new Error(
        'Setiap pantun wajib memiliki field "id".'
      );
    }

    // --------------------------------------
    // CATEGORY
    // --------------------------------------

    if (
      !isNonEmptyString(
        pantun.categoryId
      )
    ) {
      throw new Error(
        `Pantun ${pantun.id} wajib memiliki categoryId.`
      );
    }

    const category =
      categoryMap.get(
        pantun.categoryId
      );

    if (!category) {
      throw new Error(
        `Pantun ${pantun.id} menggunakan categoryId `
        + `"${pantun.categoryId}", tetapi kategori `
        + 'tersebut tidak ditemukan.'
      );
    }

    // --------------------------------------
    // ORDER DALAM CATEGORY
    // --------------------------------------

    if (
      !Number.isInteger(
        pantun.orderInCategory
      )
    ) {
      throw new Error(
        `Pantun ${pantun.id} wajib memiliki `
        + 'orderInCategory berupa integer.'
      );
    }

    if (
      pantun.orderInCategory < 1 ||
      pantun.orderInCategory >
        PANTUN_PER_LEVEL
    ) {
      throw new Error(
        `orderInCategory ${pantun.id} harus 1-${PANTUN_PER_LEVEL}.`
      );
    }

    if (
      !pantunByCategory.has(
        pantun.categoryId
      )
    ) {
      pantunByCategory.set(
        pantun.categoryId,
        []
      );
    }

    pantunByCategory
      .get(
        pantun.categoryId
      )
      .push(
        pantun
      );

    // --------------------------------------
    // JUDUL
    // --------------------------------------

    if (
      !isNonEmptyString(
        pantun.judul
      )
    ) {
      throw new Error(
        `Pantun ${pantun.id} wajib memiliki field "judul".`
      );
    }

    // --------------------------------------
    // LEVEL / TINGKAT
    // --------------------------------------

    if (
      !isNonEmptyString(
        pantun.level
      )
    ) {
      throw new Error(
        `Pantun ${pantun.id} wajib memiliki field "level".`
      );
    }

    if (
      normalizeString(
        pantun.level
      ) !==
      normalizeString(
        category.level
      )
    ) {
      throw new Error(
        `Pantun ${pantun.id} memiliki level `
        + `"${pantun.level}", sedangkan category `
        + `${category.id} memiliki level "${category.level}".`
      );
    }

    // --------------------------------------
    // BARIS PANTUN
    // --------------------------------------

    validateStringArray({
      value:
        pantun.baris,
      fieldName:
        'baris',
      parentId:
        pantun.id,
      expectedLength:
        4,
    });

    // --------------------------------------
    // TERJEMAHAN
    // --------------------------------------

    validateStringArray({
      value:
        pantun.terjemahan,
      fieldName:
        'terjemahan',
      parentId:
        pantun.id,
      expectedLength:
        4,
    });

    // --------------------------------------
    // POLA RIMA
    // --------------------------------------

    if (
      !isNonEmptyString(
        pantun.polaRima
      )
    ) {
      throw new Error(
        `Pantun ${pantun.id} wajib memiliki polaRima.`
      );
    }

    // --------------------------------------
    // ACTIVE
    // --------------------------------------

    if (
      typeof pantun.isActive !==
      'boolean'
    ) {
      throw new Error(
        `Pantun ${pantun.id} wajib memiliki `
        + 'field isActive berupa boolean.'
      );
    }

    // --------------------------------------
    // QUESTIONS
    // --------------------------------------

    const questions =
      pantun.questions ?? [];

    if (
      !Array.isArray(
        questions
      )
    ) {
      throw new Error(
        `"questions" pada ${pantun.id} harus berupa array.`
      );
    }

    if (
      STRICT_FINAL_DATASET &&
      questions.length !==
        QUESTIONS_PER_PANTUN
    ) {
      throw new Error(
        `Pantun ${pantun.id} harus memiliki `
        + `${QUESTIONS_PER_PANTUN} soal, `
        + `tetapi ditemukan ${questions.length}.`
      );
    }

    const usedQuestionIds =
      new Set();

    for (
      const question of questions
    ) {
      validateQuestion({
        question,
        pantun,
        category,
        usedQuestionIds,
      });
    }

    // --------------------------------------
    // VOCABULARY
    // --------------------------------------

    const vocabularies =
      pantun.vocabulary ?? [];

    if (
      !Array.isArray(
        vocabularies
      )
    ) {
      throw new Error(
        `"vocabulary" pada ${pantun.id} harus berupa array.`
      );
    }

    const usedVocabularyIds =
      new Set();

    for (
      const vocabularyItem
      of vocabularies
    ) {
      validateVocabulary({
        vocabularyItem,
        pantun,
        usedVocabularyIds,
      });
    }
  }

  // ========================================
  // VALIDASI 2 PANTUN PER LEVEL
  // ========================================

  if (STRICT_FINAL_DATASET) {
    for (
      const category of categories
    ) {
      const pantunItems =
        pantunByCategory.get(
          category.id
        ) ?? [];

      if (
        pantunItems.length !==
        PANTUN_PER_LEVEL
      ) {
        throw new Error(
          `Category ${category.id} Level ${category.order} `
          + `harus memiliki ${PANTUN_PER_LEVEL} pantun, `
          + `tetapi ditemukan ${pantunItems.length}.`
        );
      }

      const orders =
        pantunItems.map(
          (pantun) =>
            pantun.orderInCategory
        );

      if (
        !orders.includes(1) ||
        !orders.includes(2)
      ) {
        throw new Error(
          `Category ${category.id} harus memiliki `
          + 'orderInCategory 1 dan 2.'
        );
      }

      if (
        new Set(orders).size !==
        orders.length
      ) {
        throw new Error(
          `Category ${category.id} memiliki `
          + 'orderInCategory duplikat.'
        );
      }
    }
  }
}

// ==========================================
// VALIDASI SELURUH DATASET
// ==========================================

function validateDataset(data) {
  if (
    !data ||
    typeof data !== 'object'
  ) {
    throw new Error(
      'Data JSON kosong atau tidak valid.'
    );
  }

  validateCategories(
    data.categories
  );

  validatePantun({
    pantunList:
      data.pantun,
    categories:
      data.categories,
  });
}

// ==========================================
// DELETE COLLECTION DOCUMENTS
// ==========================================

async function deleteDocumentsInCollection(
  collectionRef
) {
  const snapshot =
    await collectionRef.get();

  if (snapshot.empty) {
    return;
  }

  let batch =
    db.batch();

  let operationCount =
    0;

  for (
    const document
    of snapshot.docs
  ) {
    batch.delete(
      document.ref
    );

    operationCount++;

    if (
      operationCount >= 400
    ) {
      await batch.commit();

      batch =
        db.batch();

      operationCount =
        0;
    }
  }

  if (
    operationCount > 0
  ) {
    await batch.commit();
  }
}

// ==========================================
// RESET DATA PEMBELAJARAN
// ==========================================

async function resetLearningData() {
  console.log('');
  console.log(
    '==================================='
  );
  console.log(
    'RESET DATA PEMBELAJARAN'
  );
  console.log(
    '==================================='
  );

  // ========================================
  // DELETE SUBCOLLECTION PANTUN
  // ========================================

  const pantunSnapshot =
    await db
      .collection('pantun')
      .get();

  for (
    const pantunDoc
    of pantunSnapshot.docs
  ) {
    console.log(
      `Menghapus subcollection: ${pantunDoc.id}`
    );

 await deleteDocumentsInCollection(
  pantunDoc.ref.collection(
    'questions'
  )
);

await deleteDocumentsInCollection(
  pantunDoc.ref.collection(
    'answer_keys'
  )
);

await deleteDocumentsInCollection(
  pantunDoc.ref.collection(
    'vocabulary'
  )
);
  }

  // ========================================
  // DELETE PANTUN
  // ========================================

  await deleteDocumentsInCollection(
    db.collection('pantun')
  );

  // ========================================
  // DELETE CATEGORIES
  // ========================================

  await deleteDocumentsInCollection(
    db.collection('categories')
  );

  console.log(
    '✓ categories dan pantun lama berhasil dihapus.'
  );

  console.log(
    '✓ Data users, histories, dan progress TIDAK dihapus.'
  );
}

// ==========================================
// FUNGSI UTAMA
// ==========================================

async function seedFirestore() {
  try {
    console.log('');
    console.log(
      '==================================='
    );
    console.log(
      'SEED FIRESTORE - SERAWAI LEARNING'
    );
    console.log(
      '==================================='
    );
    console.log('');

    console.log(
      `Project ID : ${PROJECT_ID}`
    );

    console.log(
      `Strict     : ${STRICT_FINAL_DATASET}`
    );

    console.log(
      `Validate   : ${VALIDATE_ONLY}`
    );

    console.log(
      `Reset      : ${RESET_BEFORE_SEED}`
    );

    console.log('');

    // ======================================
    // 1. FILE JSON
    // ======================================

    const jsonPath =
      path.join(
        __dirname,
        'seed_data.json'
      );

    if (
      !fs.existsSync(
        jsonPath
      )
    ) {
      throw new Error(
        `File seed_data.json tidak ditemukan di: ${jsonPath}`
      );
    }

    console.log(
      '✓ File seed_data.json ditemukan'
    );

    // ======================================
    // 2. BACA JSON
    // ======================================

    const rawData =
      fs.readFileSync(
        jsonPath,
        'utf8'
      );

    let data;

    try {
      data =
        JSON.parse(
          rawData
        );
    } catch (jsonError) {
      throw new Error(
        `Format JSON tidak valid: ${jsonError.message}`
      );
    }

    console.log(
      '✓ File JSON berhasil dibaca'
    );

    // ======================================
    // 3. VALIDASI SEBELUM WRITE
    // ======================================

    console.log('');
    console.log(
      'Memvalidasi dataset...'
    );

    validateDataset(
      data
    );

    console.log(
      '✓ Seluruh validasi dataset berhasil'
    );

    console.log('');
    console.log(
      `Categories : ${data.categories.length}`
    );

    console.log(
      `Pantun     : ${data.pantun.length}`
    );

    const totalQuestions =
      data.pantun.reduce(
        (
          total,
          pantun
        ) =>
          total +
          (
            pantun.questions
              ?.length ?? 0
          ),
        0
      );

    const totalVocabulary =
      data.pantun.reduce(
        (
          total,
          pantun
        ) =>
          total +
          (
            pantun.vocabulary
              ?.length ?? 0
          ),
        0
      );

    console.log(
      `Questions  : ${totalQuestions}`
    );

    console.log(
      `Vocabulary : ${totalVocabulary}`
    );

    // ======================================
    // VALIDATE ONLY
    // ======================================

    if (VALIDATE_ONLY) {
      console.log('');
      console.log(
        '==================================='
      );

      console.log(
        'VALIDASI BERHASIL'
      );

      console.log(
        '==================================='
      );

      console.log(
        'Tidak ada data yang ditulis '
        + 'ke Firestore karena '
        + 'SEED_VALIDATE_ONLY=true.'
      );

      console.log('');

      process.exit(0);
    }

    // ======================================
    // 4. RESET OPSIONAL
    // ======================================

    if (RESET_BEFORE_SEED) {
      await resetLearningData();
    }

    // ======================================
    // 5. BULK WRITER
    // ======================================

    const writer =
      db.bulkWriter();

    let categoryCount =
      0;

    let pantunCount =
      0;

    let questionCount =
      0;

    let answerKeyCount =
      0;

    let vocabularyCount =
      0;

    // ======================================
    // ERROR HANDLER
    // ======================================

    writer.onWriteError(
      (error) => {
        console.error('');
        console.error(
          `✗ Gagal menulis: ${error.documentRef.path}`
        );

        console.error(
          `  Error: ${error.message}`
        );

        if (
          error.failedAttempts < 3
        ) {
          console.log(
            `  Mencoba kembali... `
            + `(${error.failedAttempts}/3)`
          );

          return true;
        }

        return false;
      }
    );

    // ======================================
    // 6. CATEGORIES
    // ======================================

    console.log('');
    console.log(
      '==================================='
    );

    console.log(
      'MEMPROSES CATEGORIES'
    );

    console.log(
      '==================================='
    );

    const sortedCategories =
      [...data.categories]
        .sort(
          (a, b) =>
            a.order - b.order
        );

    for (
      const category
      of sortedCategories
    ) {
      console.log(
        `→ Level ${category.order}: ${category.id}`
      );

      const {
        id,
        ...categoryData
      } = category;

      const categoryRef =
        db
          .collection(
            'categories'
          )
          .doc(id);

      writer.set(
        categoryRef,
        {
          ...categoryData,

          id,

          updatedAt:
            FieldValue
              .serverTimestamp(),
        },
        {
          merge: true,
        }
      );

      categoryCount++;
    }

    // ======================================
    // 7. PANTUN
    // ======================================

    console.log('');
    console.log(
      '==================================='
    );

    console.log(
      'MEMPROSES PANTUN'
    );

    console.log(
      '==================================='
    );

    const categoryMap =
      new Map(
        data.categories.map(
          (category) => [
            category.id,
            category,
          ]
        )
      );

    const sortedPantun =
      [...data.pantun]
        .sort(
          (a, b) => {
            const categoryA =
              categoryMap.get(
                a.categoryId
              );

            const categoryB =
              categoryMap.get(
                b.categoryId
              );

            if (
              categoryA.order !==
              categoryB.order
            ) {
              return (
                categoryA.order -
                categoryB.order
              );
            }

            return (
              a.orderInCategory -
              b.orderInCategory
            );
          }
        );

    for (
      const pantun of sortedPantun
    ) {
      const category =
        categoryMap.get(
          pantun.categoryId
        );

      console.log('');
      console.log(
        `→ ${pantun.id}`
      );

      console.log(
        `  Level       : ${category.order}`
      );

      console.log(
        `  Tingkat     : ${category.level}`
      );

      console.log(
        `  Jenis       : ${category.pantunType}`
      );

      console.log(
        `  Cara Jawab  : ${category.answerMode}`
      );

      // ------------------------------------
      // PISAHKAN SUBCOLLECTION
      // ------------------------------------

      const {
        questions = [],
        vocabulary: vocabularies = [],
        ...pantunData
      } = pantun;

      const pantunRef =
        db
          .collection(
            'pantun'
          )
          .doc(
            pantun.id
          );

      // ====================================
      // DOCUMENT PANTUN
      // ====================================

      writer.set(
        pantunRef,
        {
          ...pantunData,

          id:
            pantun.id,

          categoryOrder:
            category.order,

          pantunType:
            category.pantunType,

          answerMode:
            category.answerMode,

          updatedAt:
            FieldValue
              .serverTimestamp(),
        },
        {
          merge: true,
        }
      );

      pantunCount++;

      // ====================================
      // QUESTIONS
      // ====================================

      for (
        const question
        of questions
      ) {
        const questionRef =
          pantunRef
            .collection(
              'questions'
            )
            .doc(
              question.id
            );

        writer.set(
          questionRef,
          {
            ...question,

            pantunId:
              pantun.id,

            categoryId:
              pantun.categoryId,

            categoryOrder:
              category.order,

            level:
              category.level,

            pantunType:
              category.pantunType,

            answerMode:
              category.answerMode,

            updatedAt:
              FieldValue
                .serverTimestamp(),
          },
          {
            merge: true,
          }
        );

        questionCount++;
        // ====================================
// PRIVATE ANSWER KEY
// ====================================

const answerKeyRef =
  pantunRef
    .collection(
      'answer_keys'
    )
    .doc(
      question.id
    );

writer.set(
  answerKeyRef,
  {
    questionId:
      question.id,

    pantunId:
      pantun.id,

    referenceAnswer:
      question.referenceAnswer,

    targetRhyme:
      question.targetRhyme,

    updatedAt:
      FieldValue
        .serverTimestamp(),
  },
  {
    merge: true,
  }
);

answerKeyCount++;
      }

      // ====================================
      // VOCABULARY
      // ====================================

      for (
        const vocabularyItem
        of vocabularies
      ) {
        const vocabularyRef =
          pantunRef
            .collection(
              'vocabulary'
            )
            .doc(
              vocabularyItem.id
            );

        writer.set(
          vocabularyRef,
          {
            ...vocabularyItem,

            pantunId:
              pantun.id,

            categoryId:
              pantun.categoryId,

            categoryOrder:
              category.order,

            level:
              category.level,

            pantunType:
              category.pantunType,

            updatedAt:
              FieldValue
                .serverTimestamp(),
          },
          {
            merge: true,
          }
        );

        vocabularyCount++;
      }
    }

    // ======================================
    // 8. TUNGGU WRITE
    // ======================================

    console.log('');
    console.log(
      'Menunggu proses penulisan '
      + 'ke Firestore...'
    );

    await writer.close();

    // ======================================
    // 9. HASIL IMPORT
    // ======================================

    console.log('');
    console.log(
      '==================================='
    );

    console.log(
      'IMPORT BERHASIL'
    );

    console.log(
      '==================================='
    );

    console.log(
      `Categories : ${categoryCount}`
    );

    console.log(
      `Pantun     : ${pantunCount}`
    );

    console.log(
      `Questions   : ${questionCount}`
    );

    console.log(
      `Answer Keys : ${answerKeyCount}`
    );

    console.log(
      `Vocabulary  : ${vocabularyCount}`
    );

    console.log(
      '==================================='
    );

    console.log('');

    console.log(
      'Struktur Firestore:'
    );

    console.log('');

    console.log(
      'categories/'
    );

    console.log(
      '  category_01'
    );

    console.log(
      '  ...'
    );

    console.log(
      '  category_30'
    );

    console.log('');

    console.log(
      'pantun/'
    );

    console.log(
      '  pantun_001/'
    );

    console.log(
      '    questions/'
    );

    console.log(
      '    answer_keys/'
    );

    console.log(
      '    vocabulary/'
    );

    console.log(
      '  ...'
    );

    console.log(
      '  pantun_060/'
    );

    console.log('');

    process.exit(0);
  } catch (error) {
    console.error('');

    console.error(
      '==================================='
    );

    console.error(
      'IMPORT GAGAL'
    );

    console.error(
      '==================================='
    );

    console.error(
      error.stack ||
      error.message ||
      error
    );

    console.error('');

    process.exit(1);
  }
}

// ==========================================
// JALANKAN
// ==========================================

seedFirestore();