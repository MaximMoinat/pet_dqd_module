/*********
FIELD LEVEL check:
PLAUSIBLE_CONCEPT - number of records not conformant to the specified concepts

Parameters used in this template:
cdmDatabaseSchema = @cdmDatabaseSchema
cdmTableName = @cdmTableName
cdmFieldName = @cdmFieldName
plausibleConceptIds = @plausibleConcept
**********/

SELECT 
  num_violated_rows, 
  CASE 
    WHEN denominator.num_rows = 0 THEN 0 
    ELSE 1.0*num_violated_rows/denominator.num_rows 
  END AS pct_violated_rows, 
  denominator.num_rows AS num_denominator_rows
FROM
(
  SELECT 
    COUNT_BIG(*) AS num_violated_rows
  FROM
  (
    /*violatedRowsBegin*/
    SELECT * 
    FROM @cdmDatabaseSchema.@cdmTableName AS cdmTable
    WHERE cdmTable.@cdmFieldName IS NOT NULL
      AND cdmTable.@cdmFieldName != 0
      AND cdmTable.@cdmFieldName NOT IN (
        @plausibleConcept
      )
    /*violatedRowsEnd*/
  ) violated_rows
) violated_row_count,
( 
  SELECT 
    COUNT_BIG(*) AS num_rows
  FROM @cdmDatabaseSchema.@cdmTableName AS cdmTable
  WHERE cdmTable.@cdmFieldName IS NOT NULL
    AND cdmTable.@cdmFieldName != 0
) denominator
;