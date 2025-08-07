/* Formatted on 20/05/2024 1:42:27 pm (QP5 v5.391) */
  SELECT sc.soc_Security_num                    Social_Security_Number,
         sc.csn                                 NRC,
         sic.INSCLAIM_NUM                       Claim_Number,
         el.ASGN_DT                             Date_Paid,
         sc.fst_name || ' ' || sc.last_name     Member_Name,
         sic.VISIT_TYPE_CD                      Claim_Type,
         el.TOT_COV_LMT_AMT                     Amount_Paid,
         sic.SALVG_TOTALRCVRY                   Contributions,
         sic.REFERRAL_NUM                       indexed_Amount
    FROM Siebel.s_ins_claim sic, Siebel.s_contact sc, SIEBEL.S_INSCLM_ELMNT el
   WHERE     sc.row_id = sic.pr_con_id
         AND sc.con_cd = 'Member'
         AND sc.soc_Security_num NOT LIKE '%P'
         AND sc.Member_flg = 'Y'
         AND sic.VISIT_TYPE_CD = 'PRB'
        AND sc.soc_security_num = '109688433'
         AND el.x_member_id = sc.row_id
         AND el.LIMIT = 'PRB'
         AND NOT EXISTS
                 (SELECT NULL
                    FROM Siebel.s_invoice si, Siebel.s_invoice_item ii
                   WHERE     si.row_id = ii.INVOICE_ID
                         AND ii.type_Cd = 'Success'
                         AND si.status_cd = 'Success'
                         AND ii.person_id = sc.row_id
                         AND TO_NUMBER (
                                 ii.x_Rt_year || LPAD (ii.x_Rt_month, 2, 0)) >=
                             202004)
ORDER BY 7