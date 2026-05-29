import pandas as pd
from sqlalchemy import create_engine, text
from dotenv import load_dotenv
import os
import time

load_dotenv()

DB_HOST = os.getenv("DB_HOST")
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_NAME = os.getenv("DB_NAME")

def get_engine():
    url = f"mysql+mysqlconnector://{DB_USER}:{DB_PASSWORD}@{DB_HOST}/{DB_NAME}"
    return create_engine(url)

def extract(filepath: str) -> pd.DataFrame:
    print(f"[EXTRACT] Читаем файл: {filepath}")
    df = pd.read_csv(filepath)
    print(f"[EXTRACT] Загружено строк: {len(df):,}")
    return df

def transform(df: pd.DataFrame) -> pd.DataFrame:
    print("[TRANSFORM] Начинаем трансформацию...")
    df = df.rename(columns={
        'step': 'step_id',
        'type': 'transaction_type',
        'nameOrig': 'orig_account_id',
        'nameDest': 'dest_account_id',
        'oldbalanceOrg': 'old_balance_orig',
        'newbalanceOrig': 'new_balance_orig',
        'oldbalanceDest': 'old_balance_dest',
        'newbalanceDest': 'new_balance_dest',
        'isFraud': 'is_fraud'
    })
    df = df.drop(columns=['isFlaggedFraud'], errors='ignore')
    df['is_fraud'] = df['is_fraud'].astype(int)
    fraud_count = df['is_fraud'].sum()
    print(f"[TRANSFORM] Мошеннических транзакций: {fraud_count:,} ({fraud_count/len(df)*100:.2f}%)")
    print(f"[TRANSFORM] Типы транзакций: {df['transaction_type'].unique().tolist()}")
    print(f"[TRANSFORM] Готово. Итого строк: {len(df):,}")
    return df

def validate(engine):
    print("[VALIDATE] Проверяем данные в БД...")
    with engine.connect() as conn:
        result = conn.execute(text("SELECT COUNT(*) FROM transactions"))
        count = result.scalar()
        print(f"[VALIDATE] Строк в transactions: {count:,}")

        result = conn.execute(text("""
            SELECT transaction_type, COUNT(*) as cnt, SUM(is_fraud) as fraud
            FROM transactions
            GROUP BY transaction_type
        """))
        print("[VALIDATE] Статистика по типам:")
        for row in result:
            print(f"  {row[0]}: всего {row[1]:,}, фрод {row[2]:,}")

def run_pipeline(csv_path: str):
    print("=== ETL PIPELINE STARTED ===")
    engine = get_engine()
    df = extract(csv_path)
    df = transform(df)
    validate(engine)
    print("=== ETL PIPELINE FINISHED ===")

if __name__ == "__main__":
    run_pipeline("PS_20174392719_1491204439457_log.csv")