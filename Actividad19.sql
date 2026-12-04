WITH RECURSIVE tree AS (
SELECT unit_id,parent_unit_id,unit_name,0 AS depth,
       unit_name::text AS path
FROM review_units
WHERE unit_id=1
UNION ALL
SELECT child.unit_id,child.parent_unit_id,child.unit_name,tree.depth+1,
       tree.path || ' > ' || child.unit_name
FROM tree JOIN review_units child
  ON child.parent_unit_id=tree.unit_id
WHERE tree.depth+1 <= 3
)
SELECT unit_id,unit_name,depth,path FROM tree ORDER BY path;
