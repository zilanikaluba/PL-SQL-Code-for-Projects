  SELECT A.OU_NUM EMP_NO,
         A.NAME NAME,
         C.X_RT_YEAR YEAR,
         C.X_RT_MONTH MONTH,
         C.X_RT_YEAR || '/' || C.X_RT_MONTH PERIOD,
         C.X_PAYMENT_ID PAYMENT_ID,
         D.TXN_RETURN_CODE RECIEPT_NO,
         TO_CHAR (B.request_DT, 'dd-Mon-yyyy') DATE_PAID,
         B.EFT_FNINST_NAME EFT_FIN_NAME,
         (SELECT NAME
            FROM SADMIN.NPS_PC
           WHERE VAL = B.EFT_FNINST_NAME)
            PROCESSING_CENTER,
         (SUM (c.balance_fwd)
          / (  SELECT COUNT (par_payment_id)
                 FROM siebel.s_src_payment x
                WHERE x.par_payment_id = d.par_payment_id
                      AND x.FUND_STATUS_CD NOT IN ('Cancelled')
             GROUP BY par_payment_id, txn_return_code))
            Amount,
         c.x_penalty_amt penalty_due,
         (SUM (c.ttl_nonrec_amt)
          / NVL (
               (  SELECT COUNT (z.X_PAYMENT_MODE)
                    FROM siebel.s_src_payment y, siebel.s_src_payment z
                   WHERE     z.row_id LIKE '1-%-%'
                         AND y.row_id = z.par_payment_id
                         AND z.par_payment_id = d.par_payment_id
                GROUP BY z.txn_return_code),
               1))
            penalty_paid
    FROM SIEBEL.S_INVOICE C,
         SIEBEL.S_ORG_EXT A,
         SIEBEL.S_SRC_PAYMENT B,
         SIEBEL.S_SRC_PAYMENT D
   WHERE     c.accnt_id = a.row_id
        -- AND a.ou_num = :P_EmpNo
         AND c.x_payment_id IS NOT NULL
         AND b.row_id = d.par_payment_id
         AND D.FUND_STATUS_CD NOT IN ('Cancelled')
         AND c.x_payment_id = d.par_payment_id
         AND b.type_cd IN ('Payment', 'Pay Mode')
         AND b.pay_stat_dt IS NULL
         AND c.status_cd = 'Success'
         --and d.txn_return_code='35821'
         AND NVL (c.balance_fwd, 0) + NVL (c.ttl_nonrec_amt, 0) > 0
GROUP BY A.OU_NUM,
         C.X_RT_YEAR,
         C.X_RT_MONTH,
         C.X_RT_MONTH || '/' || C.X_RT_YEAR,
         C.X_PAYMENT_ID,
         D.TXN_RETURN_CODE,
         B.request_DT,
         B.EFT_FNINST_NAME,
         C.X_PENALTY_AMT,
         A.NAME,
         d.par_payment_id