-- ============================================
-- Fraud Detection Analytics
-- Dataset: PaySim Synthetic Financial Dataset
-- ============================================

-- Query 1: Общая статистика по типам транзакций
SELECT 
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_count,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(AVG(amount), 2) AS avg_amount
FROM transactions
GROUP BY transaction_type
ORDER BY fraud_count DESC;

-- Query 2: Топ-10 аккаунтов по сумме мошеннических транзакций
SELECT 
    t.orig_account_id,
    c.client_type,
    COUNT(*) AS fraud_transactions,
    ROUND(SUM(t.amount), 2) AS total_fraud_amount
FROM transactions t
JOIN accounts a ON t.orig_account_id = a.account_id
JOIN clients c ON a.client_id = c.client_id
WHERE t.is_fraud = 1
GROUP BY t.orig_account_id, c.client_type
ORDER BY total_fraud_amount DESC
LIMIT 10;

-- Query 3: Оконные функции - ранжирование по сумме внутри типа
SELECT 
    transaction_type,
    transaction_id,
    amount,
    is_fraud,
    RANK() OVER (PARTITION BY transaction_type ORDER BY amount DESC) AS amount_rank,
    ROUND(AVG(amount) OVER (PARTITION BY transaction_type), 2) AS avg_type_amount
FROM transactions
WHERE is_fraud = 1
LIMIT 100;

-- Query 4: CTE - анализ баланса мошеннических транзакций
WITH fraud_analysis AS (
    SELECT 
        transaction_type,
        amount,
        old_balance_orig,
        new_balance_orig,
        CASE 
            WHEN old_balance_orig = 0 THEN 'zero_balance'
            WHEN amount > old_balance_orig THEN 'overdraft'
            ELSE 'normal'
        END AS account_status
    FROM transactions
    WHERE is_fraud = 1
)
SELECT 
    transaction_type,
    account_status,
    COUNT(*) AS cnt,
    ROUND(AVG(amount), 2) AS avg_amount,
    ROUND(SUM(amount), 2) AS total_amount
FROM fraud_analysis
GROUP BY transaction_type, account_status
ORDER BY total_amount DESC;

-- Query 5: Хранимая процедура - отчёт по типу транзакции
DELIMITER //
CREATE PROCEDURE fraud_report(IN p_type VARCHAR(20))
BEGIN
    SELECT 
        t.transaction_type,
        COUNT(*) AS total_fraud,
        ROUND(SUM(t.amount), 2) AS total_amount,
        ROUND(AVG(t.amount), 2) AS avg_amount,
        ROUND(MAX(t.amount), 2) AS max_amount
    FROM transactions t
    WHERE t.is_fraud = 1
      AND (p_type IS NULL OR t.transaction_type = p_type)
    GROUP BY t.transaction_type;
END //
DELIMITER ;