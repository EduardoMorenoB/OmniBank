EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'old_balance';
CREATE INDEX IF NOT EXISTS idx_cdc_payload
ON audit.universal_cdc_ledger USING GIN(payload);
CREATE INDEX IF NOT EXISTS idx_cdc_recorded_brin
ON audit.universal_cdc_ledger USING BRIN(recorded_at);
CREATE INDEX IF NOT EXISTS idx_cdc_recorded_gist
ON audit.universal_cdc_ledger USING GiST(recorded_at);
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'old_balance';
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'old_balance'
  AND recorded_at>=TIMESTAMPTZ '2025-09-01 00:00:00Z'
  AND recorded_at<TIMESTAMPTZ '2025-10-01 00:00:00Z';
REFRESH MATERIALIZED VIEW analytics.mv_customer_flow;
SELECT COUNT(*) AS materialized_count FROM analytics.mv_customer_flow;
