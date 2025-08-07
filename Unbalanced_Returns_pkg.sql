SELECT *
                  FROM (  SELECT a.ou_num
                                     Employer_Number,
                                 a.name
                                     Employer_Name,
                                 ROUND (SUM (a."Return Total"), 2)
                                     Return_Due_Amount,
                                 ROUND (SUM (a."Return Paid"), 2)
                                     Return_Paid_Amount,
                                 a.YEAR,
                                 LPAD (a.Month, 2, 0)
                                     Month,
                                 a.year || '/' || LPAD (a.Month, 2, 0)
                                     Period
                            FROM (  SELECT ou_num,
                                           name,
                                           CUST_STAT_CD,
                                           yr
                                               Year,
                                           mnth
                                               Month,
                                           ADDR,
                                           ADDR_LINE_2,
                                           ADDR_LINE_3,
                                           ADDR_LINE_5,
                                           CITY,
                                           COUNTY,
                                           CROSS_ST,
                                           PROVINCE,
                                           SUM (NVL (eye_shr, 0))
                                               "Employer Share",
                                           SUM (NVL (eyer_shr, 0))
                                               "Employee Share",
                                           SUM (NVL (ret_tot, 0))
                                               "Return Total",
                                           SUM (NVL (ret_paid, 0))
                                               "Return Paid",
                                           SUM (NVL (penalty_tot, 0))
                                               "Penalty Total",
                                           SUM (NVL (pen_paid, 0))
                                               "Penalty Paid",
                                           SUM (NVL (adj_amt, 0))
                                               "Penalty Discount"
                                      FROM (  SELECT b.ou_num,
                                                     b.name,
                                                     b.CUST_STAT_CD,
                                                     x_rt_year     yr,
                                                     x_rt_month    mnth,
                                                     d.ADDR,
                                                     d.ADDR_LINE_2,
                                                     d.ADDR_LINE_3,
                                                     d.ADDR_LINE_5,
                                                     d.CITY,
                                                     d.COUNTY,
                                                     d.CROSS_ST,
                                                     d.PROVINCE,
                                                     NVL (
                                                         CASE
                                                             WHEN     (   (    A.VENDR_INVOICE_NUM IN
                                                                                   ('Correct Return',
                                                                                    'Correct Collection Item')
                                                                           AND a.row_id LIKE
                                                                                   '%-%-%')
                                                                       OR (    A.VENDR_INVOICE_NUM
                                                                                   IS NULL
                                                                           AND a.row_id NOT LIKE
                                                                                   '%-%-%'))
                                                                  AND A.status_Cd IN
                                                                          ('Success',
                                                                           'Paid - No Return')
                                                                  AND A.ROW_ID NOT LIKE
                                                                          '1-PENL-%'
                                                                  AND A.ROW_ID NOT LIKE
                                                                          '1-UNPY-%'
                                                                  AND a.invc_type_cd IN
                                                                          ('Default',
                                                                           'Receivable')
                                                             THEN
                                                                 TAX_AMT
                                                         END,
                                                         0)        eye_shr,
                                                     NVL (
                                                         CASE
                                                             WHEN     (   (    A.VENDR_INVOICE_NUM IN
                                                                                   ('Correct Return',
                                                                                    'Correct Collection Item')
                                                                           AND a.row_id LIKE
                                                                                   '%-%-%')
                                                                       OR (    A.VENDR_INVOICE_NUM
                                                                                   IS NULL
                                                                           AND a.row_id NOT LIKE
                                                                                   '%-%-%'))
                                                                  AND A.status_Cd IN
                                                                          ('Success',
                                                                           'Paid - No Return')
                                                                  AND A.ROW_ID NOT LIKE
                                                                          '1-PENL-%'
                                                                  AND A.ROW_ID NOT LIKE
                                                                          '1-UNPY-%'
                                                                  AND a.invc_type_cd IN
                                                                          ('Default',
                                                                           'Receivable')
                                                             THEN
                                                                 GROSS_AMT
                                                         END,
                                                         0)        eyer_shr,
                                                     NVL (
                                                         CASE
                                                             WHEN    ((    A.VENDR_INVOICE_NUM IN
                                                                               ('Correct Return')
                                                                       AND a.row_id LIKE
                                                                               '%-%-%'
                                                                       AND A.ROW_ID NOT LIKE
                                                                               '1-PENL-%'
                                                                       AND A.ROW_ID NOT LIKE
                                                                               '1-UNPY-%'
                                                                       AND a.invc_type_cd IN
                                                                               ('Default')
                                                                       AND a.void_reason_text
                                                                               IS NULL
                                                                       AND A.status_Cd IN
                                                                               ('Success',
                                                                                'Ready for Payment')))
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND a.row_id NOT LIKE
                                                                              '%-%-%'
                                                                      AND A.ROW_ID NOT LIKE
                                                                              '1-PENL-%'
                                                                      AND A.ROW_ID NOT LIKE
                                                                              '1-UNPY-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Receivable')
                                                                      AND A.status_Cd IN
                                                                              ('Success',
                                                                               'Ready for Payment')
                                                                      AND a.void_reason_text
                                                                              IS NULL)
                                                                  OR (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Collection Item')
                                                                      AND a.status_cd IN
                                                                              ('Success')
                                                                      AND a.invc_type_cd IN
                                                                              ('Receivable')
                                                                      AND a.row_id LIKE
                                                                              '%-%-%'
                                                                      AND a.x_payment_id NOT LIKE
                                                                              '%-%-%')
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND A.ROW_ID LIKE
                                                                              '1-UNPY-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.x_payment_id
                                                                              IS NOT NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success'))
                                                             THEN
                                                                 TTL_PD_AMT
                                                         END,
                                                         0)        ret_tot,
                                                     NVL (
                                                         CASE
                                                             WHEN    (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Collection Item')
                                                                      AND a.row_id LIKE
                                                                              '%-%-%'
                                                                      AND A.status_Cd IN
                                                                              ('Success')
                                                                      AND A.ROW_ID NOT LIKE
                                                                              '1-PENL-%'
                                                                      AND A.ROW_ID NOT LIKE
                                                                              '1-UNPY-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Billing',
                                                                               'Receivable'))
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success')
                                                                      AND a.invc_type_cd IN
                                                                              ('Receivable'))
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND A.ROW_ID LIKE
                                                                              '1-UNPY-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.x_payment_id
                                                                              IS NOT NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success'))
                                                                  OR ((    A.VENDR_INVOICE_NUM IN
                                                                               ('Correct Return')
                                                                       AND a.row_id LIKE
                                                                               '%-%-%'
                                                                       AND A.ROW_ID NOT LIKE
                                                                               '1-PENL-%'
                                                                       AND A.ROW_ID NOT LIKE
                                                                               '1-UNPY-%'
                                                                       AND a.invc_type_cd IN
                                                                               ('Default')
                                                                       AND a.void_reason_text
                                                                               IS NULL
                                                                       AND A.X_PAYMENT_ID NOT LIKE
                                                                               '%-%-%'
                                                                       AND A.status_Cd IN
                                                                               ('Success')))
                                                                  OR ((    A.INVC_TYPE_CD =
                                                                           'Receivable' --Added 10th Aug 2022
                                                                       AND a.STATUS_CD =
                                                                           'Paid - No Return' --Added 10th Aug 2022
                                                                       AND a.ROW_ID LIKE
                                                                               '%-%-%')) --Added 10th Aug 2022
                                                             THEN
                                                                 BALANCE_FWD
                                                         END,
                                                         0)        ret_paid,
                                                     NVL (
                                                         CASE
                                                             WHEN    (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Penalty')
                                                                      AND a.status_cd IN
                                                                              ('Success',
                                                                               'Ready for Payment')
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.row_id LIKE
                                                                              '%-%-%'
                                                                      AND A.INVC_NUM NOT LIKE
                                                                              'eN-Pen%'
                                                                      AND A.INVC_NUM NOT LIKE
                                                                              'PNLT-%'
                                                                      AND a.VOID_REASON_TEXT IN
                                                                              ('Penalty'))
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND a.status_cd IN
                                                                              ('Success')
                                                                      AND a.invc_type_cd IN
                                                                              ('Receivable',
                                                                               'Default')
                                                                      AND a.x_payment_id
                                                                              IS NOT NULL
                                                                      AND a.VOID_REASON_TEXT
                                                                              IS NULL)
                                                                  OR (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Return')
                                                                      AND A.X_PAYMENT_ID NOT LIKE
                                                                              '%-%-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.x_payment_id
                                                                              IS NOT NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success'))
                                                                  OR (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Collection Item')
                                                                      AND a.status_cd IN
                                                                              ('Success')
                                                                      AND a.invc_type_cd IN
                                                                              ('Receivable')
                                                                      AND a.row_id LIKE
                                                                              '%-%-%'
                                                                      AND a.x_payment_id NOT LIKE
                                                                              '%-%-%')
                                                             THEN
                                                                 X_PENALTY_AMT
                                                         END,
                                                         0)        penalty_tot,
                                                     NVL (
                                                         CASE
                                                             WHEN        A.VENDR_INVOICE_NUM IN
                                                                             ('Correct Collection Item')
                                                                     AND a.status_cd IN
                                                                             ('Success')
                                                                     AND a.invc_type_cd IN
                                                                             ('Default',
                                                                              'Billing')
                                                                     AND A.ROW_ID NOT LIKE
                                                                             '1-PENL-%'
                                                                     AND A.ROW_ID NOT LIKE
                                                                             '1-UNPY-%'
                                                                     AND a.row_id LIKE
                                                                             '%-%-%'
                                                                     AND a.VOID_REASON_TEXT IN
                                                                             ('Penalty')
                                                                  OR (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Penalty')
                                                                      AND a.status_cd IN
                                                                              ('Success')
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND A.ROW_ID NOT LIKE
                                                                              '1-PENL-%'
                                                                      AND A.ROW_ID NOT LIKE
                                                                              '1-UNPY-%'
                                                                      AND a.row_id LIKE
                                                                              '%-%-%'
                                                                      AND a.VOID_REASON_TEXT IN
                                                                              ('Penalty'))
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND A.ROW_ID LIKE
                                                                              '1-UNPY-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.x_payment_id
                                                                              IS NOT NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success'))
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND A.ROW_ID LIKE
                                                                              '1-PENL-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.x_payment_id
                                                                              IS NOT NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success'))
                                                                  OR (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Return')
                                                                      AND A.X_PAYMENT_ID NOT LIKE
                                                                              '%-%-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.x_payment_id
                                                                              IS NOT NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success'))
                                                                  OR (    A.VENDR_INVOICE_NUM
                                                                              IS NULL
                                                                      AND A.status_Cd IN
                                                                              ('Success')
                                                                      AND A.ROW_ID LIKE
                                                                              '1-%'
                                                                      AND a.invc_type_cd IN
                                                                              ('Receivable'))
                                                                  OR (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Collection Item')
                                                                      AND a.status_cd IN
                                                                              ('Success')
                                                                      AND a.invc_type_cd IN
                                                                              ('Receivable')
                                                                      AND a.row_id LIKE
                                                                              '%-%-%'
                                                                      AND a.x_payment_id NOT LIKE
                                                                              '%-%-%')
                                                             THEN
                                                                 TTL_NONREC_AMT
                                                         END,
                                                         0)        pen_paid,
                                                     NVL (
                                                         CASE
                                                             WHEN    (    a.status_cd IN
                                                                              ('Success',
                                                                               'Paid - No Return')
                                                                      AND X_ADJUST_STATUS =
                                                                          'Approved'
                                                                      AND a.invc_type_cd IN
                                                                              ('Default',
                                                                               'Receivable')
                                                                      AND a.row_id NOT LIKE
                                                                              '1-UNPY-%')
                                                                  OR (    A.VENDR_INVOICE_NUM IN
                                                                              ('Correct Penalty')
                                                                      AND a.status_cd IN
                                                                              ('Success')
                                                                      AND a.invc_type_cd IN
                                                                              ('Default')
                                                                      AND a.row_id LIKE
                                                                              '%-%-%'
                                                                      AND A.INVC_NUM NOT LIKE
                                                                              'eN-Pen%'
                                                                      AND A.INVC_NUM NOT LIKE
                                                                              'PNLT-%'
                                                                      AND a.VOID_REASON_TEXT IN
                                                                              ('Penalty'))
                                                             THEN
                                                                 discount_amt
                                                         END,
                                                         0)        adj_amt
                                                FROM siebel.s_invoice a,
                                                     siebel.s_org_ext b,
                                                     siebel.s_addr_per d
                                               WHERE     a.accnt_id = b.row_id
                                                     AND b.PR_BL_ADDR_ID =
                                                         d.row_id(+)
                                                     AND b.ou_num = :Employer_Num
                                                     AND TO_NUMBER (
                                                                A.x_rt_year
                                                             || LPAD (A.x_rt_month,
                                                                      2,
                                                                      0)) BETWEEN 200002
                                                                              AND TO_NUMBER (
                                                                                      TO_CHAR (
                                                                                          SYSDATE,
                                                                                          'YYYYMM'))
                                            ORDER BY 1,
                                                     2,
                                                     4,
                                                     5)
                                  GROUP BY ou_num,
                                           name,
                                           CUST_STAT_CD,
                                           yr,
                                           mnth,
                                           ADDR,
                                           ADDR_LINE_2,
                                           ADDR_LINE_3,
                                           ADDR_LINE_5,
                                           CITY,
                                           COUNTY,
                                           CROSS_ST,
                                           PROVINCE) a,
                                 (  SELECT b.ou_num,
                                           SUM (
                                                 NVL (a.ttl_pd_amt, 0)
                                               - NVL (a.DISCOUNT_AMT, 0)
                                               - NVL (BALANCE_FWD, 0)
                                               + NVL (X_PENALTY_AMT, 0)
                                               - NVL (TTL_NONREC_AMT, 0)
                                               - NVL (TTL_REC_AMT, 0))    "BF"
                                      FROM siebel.s_invoice a, siebel.s_org_ext b
                                     WHERE     a.accnt_id = b.row_id
                                           AND b.ou_num = :Employer_Num
                                           AND a.invc_type_cd IN
                                                   ('Default', 'Receivable')
                                           AND (   A.VENDR_INVOICE_NUM =
                                                   'Correct Return'
                                                OR a.created_by IN
                                                       ('1-69QUF', '0-1'))
                                           AND TO_NUMBER (
                                                      A.x_rt_year
                                                   || LPAD (A.x_rt_month, 2, 0)) <
                                               200002
                                  -- AND TO_NUMBER (A.x_rt_year || LPAD (A.x_rt_month, 2, 0)) < 200002
                                  GROUP BY ou_num) b,
                                 (  SELECT ou_num,
                                             (  SUM (NVL (ret_tot, 0))
                                              - SUM (NVL (ret_paid, 0))
                                              - SUM (NVL (adj_amt, 0)))
                                           + (  SUM (NVL (penalty_tot, 0))
                                              - SUM (NVL (pen_paid, 0)))    "CF"
                                      FROM (SELECT b.ou_num,
                                                   NVL (
                                                       CASE
                                                           WHEN    ((    A.VENDR_INVOICE_NUM IN
                                                                             ('Correct Return')
                                                                     AND a.row_id LIKE
                                                                             '%-%-%'
                                                                     AND A.ROW_ID NOT LIKE
                                                                             '1-PENL-%'
                                                                     AND A.ROW_ID NOT LIKE
                                                                             '1-UNPY-%'
                                                                     AND a.invc_type_cd IN
                                                                             ('Default')
                                                                     AND a.void_reason_text
                                                                             IS NULL
                                                                     AND A.status_Cd IN
                                                                             ('Success',
                                                                              'Ready for Payment')))
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND a.row_id NOT LIKE
                                                                            '%-%-%'
                                                                    AND A.ROW_ID NOT LIKE
                                                                            '1-PENL-%'
                                                                    AND A.ROW_ID NOT LIKE
                                                                            '1-UNPY-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Receivable')
                                                                    AND A.status_Cd IN
                                                                            ('Success',
                                                                             'Ready for Payment')
                                                                    AND a.void_reason_text
                                                                            IS NULL)
                                                                OR (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Collection Item')
                                                                    AND a.status_cd IN
                                                                            ('Success')
                                                                    AND a.invc_type_cd IN
                                                                            ('Receivable')
                                                                    AND a.row_id LIKE
                                                                            '%-%-%'
                                                                    AND a.x_payment_id NOT LIKE
                                                                            '%-%-%')
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND A.ROW_ID LIKE
                                                                            '1-UNPY-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.x_payment_id
                                                                            IS NOT NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success'))
                                                           THEN
                                                               TTL_PD_AMT
                                                       END,
                                                       0)    ret_tot,
                                                   NVL (
                                                       CASE
                                                           WHEN    (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Collection Item')
                                                                    AND a.row_id LIKE
                                                                            '%-%-%'
                                                                    AND A.status_Cd IN
                                                                            ('Success')
                                                                    AND A.ROW_ID NOT LIKE
                                                                            '1-PENL-%'
                                                                    AND A.ROW_ID NOT LIKE
                                                                            '1-UNPY-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Billing',
                                                                             'Receivable'))
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success')
                                                                    AND a.invc_type_cd IN
                                                                            ('Receivable'))
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND A.ROW_ID LIKE
                                                                            '1-UNPY-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.x_payment_id
                                                                            IS NOT NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success'))
                                                                OR ((    A.VENDR_INVOICE_NUM IN
                                                                             ('Correct Return')
                                                                     AND a.row_id LIKE
                                                                             '%-%-%'
                                                                     AND A.ROW_ID NOT LIKE
                                                                             '1-PENL-%'
                                                                     AND A.ROW_ID NOT LIKE
                                                                             '1-UNPY-%'
                                                                     AND a.invc_type_cd IN
                                                                             ('Default')
                                                                     AND a.void_reason_text
                                                                             IS NULL
                                                                     AND A.X_PAYMENT_ID NOT LIKE
                                                                             '%-%-%'
                                                                     AND A.status_Cd IN
                                                                             ('Success')))
                                                                OR ((    A.INVC_TYPE_CD =
                                                                         'Receivable' ----Added 10th Aug 2022
                                                                     AND a.STATUS_CD =
                                                                         'Paid - No Return' ----Added 10th Aug 2022
                                                                     AND a.ROW_ID LIKE
                                                                             '1-%-%')) ----Added 10th Aug 2022
                                                           THEN
                                                               BALANCE_FWD
                                                       END,
                                                       0)    ret_paid,
                                                   NVL (
                                                       CASE
                                                           WHEN    (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Penalty')
                                                                    AND a.status_cd IN
                                                                            ('Success',
                                                                             'Ready for Payment')
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.row_id LIKE
                                                                            '%-%-%'
                                                                    AND A.INVC_NUM NOT LIKE
                                                                            'eN-Pen%'
                                                                    AND A.INVC_NUM NOT LIKE
                                                                            'PNLT-%'
                                                                    AND a.VOID_REASON_TEXT IN
                                                                            ('Penalty'))
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND a.status_cd IN
                                                                            ('Success')
                                                                    AND a.invc_type_cd IN
                                                                            ('Receivable',
                                                                             'Default')
                                                                    AND a.x_payment_id
                                                                            IS NOT NULL
                                                                    AND a.VOID_REASON_TEXT
                                                                            IS NULL)
                                                                OR (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Return')
                                                                    AND A.X_PAYMENT_ID NOT LIKE
                                                                            '%-%-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.x_payment_id
                                                                            IS NOT NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success'))
                                                                OR (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Collection Item')
                                                                    AND a.status_cd IN
                                                                            ('Success')
                                                                    AND a.invc_type_cd IN
                                                                            ('Receivable')
                                                                    AND a.row_id LIKE
                                                                            '%-%-%'
                                                                    AND a.x_payment_id NOT LIKE
                                                                            '%-%-%')
                                                           THEN
                                                               X_PENALTY_AMT
                                                       END,
                                                       0)    penalty_tot,
                                                   NVL (
                                                       CASE
                                                           WHEN        A.VENDR_INVOICE_NUM IN
                                                                           ('Correct Collection Item')
                                                                   AND a.status_cd IN
                                                                           ('Success')
                                                                   AND a.invc_type_cd IN
                                                                           ('Default',
                                                                            'Billing')
                                                                   AND A.ROW_ID NOT LIKE
                                                                           '1-PENL-%'
                                                                   AND A.ROW_ID NOT LIKE
                                                                           '1-UNPY-%'
                                                                   AND a.row_id LIKE
                                                                           '%-%-%'
                                                                   AND a.VOID_REASON_TEXT IN
                                                                           ('Penalty')
                                                                OR (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Penalty')
                                                                    AND a.status_cd IN
                                                                            ('Success')
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND A.ROW_ID NOT LIKE
                                                                            '1-PENL-%'
                                                                    AND A.ROW_ID NOT LIKE
                                                                            '1-UNPY-%'
                                                                    AND a.row_id LIKE
                                                                            '%-%-%'
                                                                    AND a.VOID_REASON_TEXT IN
                                                                            ('Penalty'))
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND A.ROW_ID LIKE
                                                                            '1-UNPY-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.x_payment_id
                                                                            IS NOT NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success'))
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND A.ROW_ID LIKE
                                                                            '1-PENL-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.x_payment_id
                                                                            IS NOT NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success'))
                                                                OR (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Return')
                                                                    AND A.X_PAYMENT_ID NOT LIKE
                                                                            '%-%-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.x_payment_id
                                                                            IS NOT NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success'))
                                                                OR (    A.VENDR_INVOICE_NUM
                                                                            IS NULL
                                                                    AND A.status_Cd IN
                                                                            ('Success')
                                                                    AND A.ROW_ID LIKE
                                                                            '1-%'
                                                                    AND a.invc_type_cd IN
                                                                            ('Receivable'))
                                                                OR (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Collection Item')
                                                                    AND a.status_cd IN
                                                                            ('Success')
                                                                    AND a.invc_type_cd IN
                                                                            ('Receivable')
                                                                    AND a.row_id LIKE
                                                                            '%-%-%'
                                                                    AND a.x_payment_id NOT LIKE
                                                                            '%-%-%')
                                                           THEN
                                                               TTL_NONREC_AMT
                                                       END,
                                                       0)    pen_paid,
                                                   NVL (
                                                       CASE
                                                           WHEN    (    a.status_cd IN
                                                                            ('Success',
                                                                             'Paid - No Return')
                                                                    AND X_ADJUST_STATUS =
                                                                        'Approved'
                                                                    AND a.invc_type_cd IN
                                                                            ('Default',
                                                                             'Receivable')
                                                                    AND a.row_id NOT LIKE
                                                                            '1-UNPY-%')
                                                                OR (    A.VENDR_INVOICE_NUM IN
                                                                            ('Correct Penalty')
                                                                    AND a.status_cd IN
                                                                            ('Success')
                                                                    AND a.invc_type_cd IN
                                                                            ('Default')
                                                                    AND a.row_id LIKE
                                                                            '%-%-%'
                                                                    AND A.INVC_NUM NOT LIKE
                                                                            'eN-Pen%'
                                                                    AND A.INVC_NUM NOT LIKE
                                                                            'PNLT-%'
                                                                    AND a.VOID_REASON_TEXT IN
                                                                            ('Penalty'))
                                                           THEN
                                                               discount_amt
                                                       END,
                                                       0)    adj_amt
                                              FROM siebel.s_invoice a,
                                                   siebel.s_org_ext b,
                                                   siebel.s_addr_per d
                                             WHERE     a.accnt_id = b.row_id
                                                   AND b.PR_BL_ADDR_ID =
                                                       d.row_id(+)
                                                   AND b.ou_num = :Employer_Num
                                                   AND TO_NUMBER (
                                                              A.x_rt_year
                                                           || LPAD (A.x_rt_month,
                                                                    2,
                                                                    0)) <=
                                                       TO_NUMBER (
                                                           TO_CHAR (SYSDATE,
                                                                    'YYYYMM')))
                                  GROUP BY ou_num) c
                           WHERE     a.ou_num = b.ou_num(+)
                                 AND a.ou_num = c.ou_num
                                 AND ("Return Paid" - a."Return Total") >= 1.5
                                 AND ROUND (a."Return Total", 0) > 0
                                 AND ROUND (a."Return Paid", 0) > 0
                                 AND a."Return Paid" > a."Return Total"
                                 AND a.ou_num = :Employer_Num
                        GROUP BY a.ou_num,
                                 a.name,
                                 a.Year,
                                 a.Month,
                                 a.year || '/' || LPAD (a.Month, 2, 0)
                        ORDER BY a.ou_num,
                                 a.name,
                                 a.year,
                                 a.Month)
                 WHERE     Employer_Number = :Employer_Num
                       AND Return_Paid_Amount > Return_Due_Amount