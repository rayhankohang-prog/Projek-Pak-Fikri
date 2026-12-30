# Latih model chatbot (TF-IDF + Logistic Regression).
# Jalankan dari folder proyek: python ml/latih_chatbot.py
# Butuh: pip install scikit-learn pandas
# Hasil: lib/chat/model_data.dart (dibaca oleh lib/chat/model_intent.dart)
import json
import re

import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import StratifiedKFold, cross_val_score
from sklearn.pipeline import FeatureUnion, Pipeline

# Singkatan umum. Daftar yang sama ikut diekspor ke aplikasi.
KAMUS = {"brp": "berapa", "gmn": "gimana", "gak": "tidak", "ga": "tidak",
         "gk": "tidak", "yg": "yang", "sy": "saya", "bb": "berat badan", "sehri": "sehari"}


def normalisasi(teks):
    kata = re.sub(r"[^a-z0-9\s]", " ", teks.lower()).split()
    return " ".join(KAMUS.get(k, k) for k in kata)


data = pd.read_csv("ml/data.csv")
X, y = data.kalimat.map(normalisasi), data.maksud

fitur = FeatureUnion([
    ("kata", TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True, token_pattern=r"\S+")),
    ("huruf", TfidfVectorizer(analyzer="char_wb", ngram_range=(2, 4), sublinear_tf=True)),
])
model = Pipeline([("fitur", fitur), ("lr", LogisticRegression(C=10, max_iter=2000))])

skor = cross_val_score(model, X, y, cv=StratifiedKFold(5, shuffle=True, random_state=42), scoring="f1_macro")
print(f"Data: {len(data)} kalimat, F1 macro (5-fold): {skor.mean():.2f}")

model.fit(X, y)
lr = model.named_steps["lr"]
blok = [{
    "huruf": nama == "huruf",
    "ngram": list(v.ngram_range),
    "vocab": {k: int(i) for k, i in v.vocabulary_.items()},
    "idf": [round(float(a), 5) for a in v.idf_],
} for nama, v in model.named_steps["fitur"].transformer_list]

hasil = {
    "kamus": KAMUS, "ambang": 0.3, "blok": blok, "kelas": list(lr.classes_),
    "bobot": [[round(float(a), 5) for a in baris] for baris in lr.coef_],
    "bias": [round(float(a), 5) for a in lr.intercept_],
}
with open("lib/chat/model_data.dart", "w", encoding="utf-8") as f:
    f.write("// Dibuat otomatis oleh ml/latih_chatbot.py. Jangan diedit manual.\n")
    f.write("const String dataModel = r'''" + json.dumps(hasil, separators=(",", ":")) + "''';\n")
print("Tersimpan: lib/chat/model_data.dart")
