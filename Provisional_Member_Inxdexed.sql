/* Formatted on 04/10/2022 1:29:34 pm (QP5 v5.354) */
--with Provisional Numbers

SELECT '1-10'                              "Number_of_Contributions",
       SUM (x."Indexed_Contributions")     "Total Indexed Amount",
       COUNT (row_id)                      "Number_of_Contributors"
  FROM sadmin.mem_contri_count_p Y, Mem_Indexed_Contri X
 WHERE     NOT EXISTS
               (SELECT sic.pr_con_id
                  FROM siebel.s_ins_claim sic
                 WHERE sic.pr_con_id = y.row_id)
       AND y."Contribution_Count" BETWEEN 1 AND 10
       AND X."SSN" = Y."SSN"
UNION
SELECT '11-20'                             "Number_of_Contributions",
       SUM (x."Indexed_Contributions")     "Total Indexed Amount",
       COUNT (row_id)                      "Number_of_Contributors"
  FROM sadmin.mem_contri_count_p Y, Mem_Indexed_Contri X
 WHERE     NOT EXISTS
               (SELECT sic.pr_con_id
                  FROM siebel.s_ins_claim sic
                 WHERE sic.pr_con_id = y.row_id)
       AND y."Contribution_Count" BETWEEN 11 AND 20
       AND X."SSN" = Y."SSN"
UNION
SELECT '21-30'                             "Number_of_Contributions",
       SUM (x."Indexed_Contributions")     "Total Indexed Amount",
       COUNT (row_id)                      "Number_of_Contributors"
  FROM sadmin.mem_contri_count_p Y, Mem_Indexed_Contri X
 WHERE     NOT EXISTS
               (SELECT sic.pr_con_id
                  FROM siebel.s_ins_claim sic
                 WHERE sic.pr_con_id = y.row_id)
       AND y."Contribution_Count" BETWEEN 21 AND 30
       AND X."SSN" = Y."SSN"
UNION
SELECT '31-35'                             "Number_of_Contributions",
       SUM (x."Indexed_Contributions")     "Total Indexed Amount",
       COUNT (row_id)                      "Number_of_Contributors"
  FROM sadmin.mem_contri_count_p Y, Mem_Indexed_Contri X
 WHERE     NOT EXISTS
               (SELECT sic.pr_con_id
                  FROM siebel.s_ins_claim sic
                 WHERE sic.pr_con_id = y.row_id)
       AND y."Contribution_Count" BETWEEN 31 AND 35
       AND X."SSN" = Y."SSN"