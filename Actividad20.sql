WITH RECURSIVE paths AS (
SELECT a.account_id AS start_id,
       ARRAY[a.account_number] AS path,
       0 AS depth
FROM core.accounts a
WHERE a.account_number='ACCT-1001'
UNION ALL
SELECT p.start_id,
       p.path || nxt.account_number,
       p.depth+1
FROM paths p
JOIN core.account_links l
  ON l.from_account_id=p.path[array_length(p.path,1)]
JOIN core.accounts nxt
  ON nxt.account_id=l.to_account_id
WHERE p.depth+1 < 4
) CYCLE start_id IS CYCLE MARK 'is_cycle' SET 'is_cycle' USING path
SELECT start_id,path,depth FROM paths ORDER BY depth,path;
SELECT COUNT(*) AS found_cycles FROM cyclic_routes WHERE is_cycle;
