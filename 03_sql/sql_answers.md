# SQL Answers

## Q1
### Query
Count transactions by status using `GROUP BY status` on `cleaned_transactions`.

---

## Q2
### Query
`SUM(amount_usd)` filtered to `status = 'captured'`, grouped by merchant.

---

## Q3
### Query
Same as Q2 with `LIMIT 10` and `ROW_NUMBER()` ranking window function.

---

## Q4
### Query
`GROUP BY transaction_date` with separate counts/sums for each status.

---

## Q5
### Query
`HAVING chargeback_count * 100.0 / total_count > 1.0` on merchants.

---

## Q6
### Query
`HAVING AVG(risk_score) > 50 AND COUNT(*) > 20`.

---

## Q7
### Query
Filter `status IN ('failed', 'chargeback')`, group by `(user_id, transaction_date)`, `HAVING COUNT >= 3`.

---

## Q8
### Query
Filter `status = 'chargeback'`, group by merchant, compute count, distinct users, and total amount.

