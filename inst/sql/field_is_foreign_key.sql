/*********
FIELD_IS_FOREIGN_KEY

Foreign key check. Reimplements the regular foreign key check to allow all fk tables regardless of schema.

Parameters used in this template:
schema = @cdmDatabaseSchema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
fkTableName = @fkTableName
fkFieldName = @fkFieldName
**********/

SELECT 
  num_violated_rows,
  CASE
    WHEN denominator.num_rows = 0 THEN 0 
    ELSE 1.0*num_violated_rows/denominator.num_rows
  END AS pct_violated_rows,
  denominator.num_rows AS num_denominator_rows
FROM (
  SELECT 
    COUNT_BIG(*) AS num_violated_rows
  FROM (
    /*violatedRowsBegin*/
    SELECT *
    FROM @cdmDatabaseSchema.@cdmTableName AS cdmTable
    LEFT JOIN @cdmDatabaseSchema.@checkParameter_TableName AS fkTable
      ON cdmTable.@cdmFieldName = fkTable.@checkParameter_FieldName
    WHERE fkTable.@checkParameter_FieldName IS NULL 
      AND cdmTable.@cdmFieldName IS NOT NULL
    /*violatedRowsEnd*/
  ) violated_rows
) violated_row_count,
(
  SELECT 
    COUNT_BIG(*) AS num_rows
  FROM @cdmDatabaseSchema.@cdmTableName cdmTable
) denominator
;