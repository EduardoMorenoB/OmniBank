CREATE ROLE app_reader LOGIN PASSWORD 'reader123';
CREATE ROLE app_writer LOGIN PASSWORD 'writer123';
CREATE ROLE analista LOGIN PASSWORD 'analista123';
CREATE ROLE supervisor LOGIN PASSWORD 'supervisor123';

GRANT SELECT ON core.accounts TO app_reader;
GRANT SELECT ON core.accounts TO analista;
GRANT SELECT ON core.accounts TO supervisor;
GRANT SELECT, INSERT ON core.transactions TO app_writer;
REVOKE ALL ON core.accounts FROM PUBLIC;

ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;

CREATE POLICY analista_active_accounts
ON core.accounts
FOR SELECT TO analista
USING (status = 'active');

CREATE POLICY reader_all_accounts
ON core.accounts
FOR SELECT TO app_reader
USING (true);

CREATE POLICY supervisor_high_balance
ON core.accounts
FOR SELECT TO supervisor
USING (balance > 1000);

SELECT COUNT(*) AS total_accounts FROM core.accounts;
SELECT COUNT(*) AS active_accounts FROM core.accounts WHERE status = 'active';
SELECT COUNT(*) AS high_balance_accounts FROM core.accounts WHERE balance > 1000;
