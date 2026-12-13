-- Run sections individually, not as a single batch. Wait for task completion
-- and inspect 05_monitoring.sql after each EXECUTE TASK before proceeding.
USE DATABASE FCC_PORTFOLIO_LAB;
-- A: valid change batch; expected FP=6 TP=5 REVIEW=3 (14 total).
UPDATE BRONZE.SCREENING_ALERTS_RAW SET DECISION='REVIEW' WHERE ALERTID=1;
INSERT INTO BRONZE.SCREENING_ALERTS_RAW VALUES
 (13,'2026-12-11','SWIFT','TP'),(14,'2026-12-11','SEPA','FP');
EXECUTE TASK SILVER.UPDATE_SILVER_TASK;
-- B: invalid record; Silver should fail, Gold should not run.
INSERT INTO BRONZE.SCREENING_ALERTS_RAW VALUES (15,'2026-12-12','SWIFT','UNKNOWN');
EXECUTE TASK SILVER.UPDATE_SILVER_TASK;
-- After confirmed failure: the stream should still contain alert 15.
SELECT * FROM BRONZE.SCREENING_ALERTS_STREAM;
-- C: recover; expected FP=6 TP=6 REVIEW=3 (15 total).
UPDATE BRONZE.SCREENING_ALERTS_RAW SET DECISION='TP' WHERE ALERTID=15;
EXECUTE TASK SILVER.UPDATE_SILVER_TASK;
-- D: empty-stream repeat; expected unchanged totals.
EXECUTE TASK SILVER.UPDATE_SILVER_TASK;
-- After final verification, suspend child.
ALTER TASK SILVER.REFRESH_GOLD_TASK SUSPEND;
