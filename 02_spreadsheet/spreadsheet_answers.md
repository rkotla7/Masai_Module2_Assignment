# Spreadsheet Answers

## Cleaning Steps

1. **Stripped whitespace** from all string columns (merchant names, status, risk_score, gateway_region).
2. **Removed rows with critical nulls**: No rows were removed — all 30 rows were retained after fixing missing values.
3. **Fixed duplicate merchant names**: Variations like "Alpha  Mart", "ALPHA MART", " alpha mart " were all unified to their canonical form.
4. **Extracted numeric risk scores**: Fields like `score:62`, `risk-83`, `75 ` were cleaned to plain floats. Two rows (T011) had no risk score — left as blank/NaN.
5. **Standardized gateway regions**: Values like `" APAC "`, `"apac"`, `"us"`, `" EU "` normalized to uppercase `APAC`, `EU`, `US`. Missing regions were filled from `merchant_master.default_region`.
6. **Standardized status values**: Normalized to three canonical statuses: `captured`, `failed`, `chargeback`. Phrases like `"failed E05 timeout"`, `"FAILED e05 TIMEOUT"` → `failed`; `" chargeback "` → `chargeback`.
7. **Standardized dates**: All `transaction_date` values confirmed as YYYY-MM-DD format (no reformatting needed).

## Standardization Rules

| Field | Raw Format Examples | Cleaned Format |
|---|---|---|
| merchant_name | `" alpha mart "`, `ALPHA MART`, `Alpha  Mart` | `Alpha Mart` |
| transaction_date | `2026-03-01` | `2026-03-01` (ISO 8601) |
| status | `Captured `, `CAPTURED`, `failed E05 TIMEOUT`, ` chargeback ` | `captured`, `failed`, `chargeback` |
| risk_score | `score:62`, `risk-83`, `75 `, `` | `62.0`, `83.0`, `75.0`, `NaN` |
| gateway_region | `" APAC "`, `apac`, `us`, ` EU ` | `APAC`, `EU`, `US` |
| amount_usd | raw_amount (INR/EUR/USD) | Converted via daily exchange rate |

## Lookup and Enrichment Logic

### Currency Conversion
- Joined `transactions_raw.csv` with `exchange_rates.csv` on `(transaction_date, currency)`.
- `amount_usd = raw_amount × usd_rate`
- Exchange rates used: INR ~0.0118–0.0121, EUR ~1.07–1.09, USD = 1.0

### Merchant Enrichment
- Joined cleaned `merchant_name` with `merchant_master.csv` to add:
  - `merchant_id` (M001–M005)
  - `merchant_category` (Grocery, Electronics, Healthcare, Travel, Home)
  - `account_manager`

### Missing Gateway Region
- Where `gateway_region` was blank, used `merchant_master.default_region` as fallback.
  - T002, T005, T006 (Alpha Mart / Beta Stores) → `APAC`

## Final Answers

| Metric | Value |
|---|---|
| Total raw rows | 30 |
| Total cleaned rows | 30 |
| Invalid or missing rows handled | 0 removed; 3 region nulls filled; 2 risk score nulls retained |
| Top region by GMV | APAC ($82,594.00) |
| Number of high value transactions | 7 |
| Number of high risk transactions | 9 |
| Top merchant by captured GMV | Beta Stores ($33,431.00) |

## Formula Samples

### Amount USD
```
=raw_amount × VLOOKUP(transaction_date & currency, exchange_rates, usd_rate)
```
In Excel (Cleaned Transactions sheet), column I (`amount_usd`) uses:
```excel
=H2 * VLOOKUP(B2 & E2, ExchangeRates!A:C, 3, 0)
```

### High Value Flag
```excel
=IF(AND(N2="APAC", I2>5000), 1, IF(AND(N2="EU", I2>6000), 1, IF(AND(N2="US", I2>7000), 1, 0)))
```

### High Risk Flag
```excel
=IF(OR(K2>=70, ISNUMBER(SEARCH("chargeback", J2))), 1, 0)
```

### Chargeback Rate (Merchant Risk Summary)
```excel
=COUNTIF(status_range, "chargeback") / COUNT(status_range)
```
