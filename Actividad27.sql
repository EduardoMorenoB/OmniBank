CREATE ROLE omnibank_customer LOGIN PASSWORD 'change_me';
GRANT USAGE ON SCHEMA core TO omnibank_customer;
GRANT SELECT ON core.accounts TO omnibank_customer;
ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;
CREATE POLICY customer_owns_accounts ON core.accounts
USING (customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid);
SET LOCAL omnibank.customer_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
SELECT account_number,customer_id FROM core.accounts ORDER BY account_number;
RESET omnibank.customer_id;
SELECT COUNT(*) AS without_context FROM core.accounts;
