CREATE OR REPLACE PROCEDURE SADMIN.UPD6_CACEL_RECEIPTS_ZED
AS
BEGIN
   FOR MEM
      IN (SELECT a.row_id,
                 b.par_payment_id,
                 A.CHECK_STATUS_CD CHECK_STATUS_CD_a,
                 a.fund_status_cd fund_status_cd_a,
                 b.fund_status_cd fund_status_cd_b,
                 b.desc_text desc_text_b,
                 b.X_CANCELLED_USERID,
                 b.txn_return_code,
                 si.x_rt_year,
                 si.x_rt_month,
                 si.invc_num,
                 si.status_cd
            FROM siebel.s_invoice si,
                 siebel.s_src_payment a,
                 siebel.s_src_payment b
           WHERE     a.row_id = b.par_payment_id
                 AND B.PAR_PAYMENT_ID = si.x_payment_id
                 AND a.accnt_id = (SELECT row_id
                                     FROM siebel.s_org_ext
                                    WHERE ou_num = '101699')
                 AND A.CHECK_STATUS_CD = 'Paid'
                 AND b.txn_return_code IN
                        (SELECT txn_return_code
                           FROM receipts_paymode_Back_Up
                          WHERE PAR_PAYMENT_ID IN
                                   (SELECT ROW_ID
                                      FROM receipts_Collections_Back_Up
                                     WHERE ACCNT_ID =
                                              (SELECT row_id
                                                 FROM SIEBEL.
                                                       S_ORG_EXT
                                                WHERE ou_num = '101699')
                                           AND CHECK_STATUS_CD = 'Cancelled' and created<'31-DEC-2018') and created<'31-DEC-2018'))
   LOOP
      ----Cancel Receipt Collection
      UPDATE siebel.s_src_payment xx
         SET xx.CHECK_STATUS_CD =
                (SELECT DISTINCT CHECK_STATUS_CD
                   FROM receipts_Collections_Back_Up
                  WHERE PAYMENT_REQ_NUM = xx.PAYMENT_REQ_NUM and created<'31-DEC-2018'),
             xx.FUND_STATUS_CD =
                (SELECT DISTINCT FUND_STATUS_CD
                   FROM receipts_Collections_Back_Up
                  WHERE PAYMENT_REQ_NUM = xx.PAYMENT_REQ_NUM and created<'31-DEC-2018')
       WHERE PAYMENT_REQ_NUM = mem.txn_return_code;

      --Cancel Receipt Paymode
      UPDATE siebel.s_src_payment yy
         SET yy.CC_NUM =
                (SELECT DISTINCT CC_NUM
                   FROM receipts_paymode_Back_Up
                  WHERE txn_return_code = yy.txn_return_code and created<'31-DEC-2018'),
             yy.FUND_STATUS_CD =
                (SELECT DISTINCT FUND_STATUS_CD
                   FROM receipts_paymode_Back_Up
                  WHERE txn_return_code = yy.txn_return_code and created<'31-DEC-2018'),
             yy.DESC_TEXT =
                (SELECT DISTINCT DESC_TEXT
                   FROM receipts_paymode_Back_Up
                  WHERE txn_return_code = yy.txn_return_code and created<'31-DEC-2018'),
             yy.X_CANCELLED_USERID =
                (SELECT DISTINCT X_CANCELLED_USERID
                   FROM receipts_paymode_Back_Up
                  WHERE txn_return_code = yy.txn_return_code and created<'31-DEC-2018')
       WHERE yy.txn_return_code = mem.txn_return_code;

      --Cancel the Return Collections Item
      UPDATE siebel.s_invoice zz
         SET zz.status_cd = 'Cancelled'
       WHERE zz.x_payment_id = (SELECT DISTINCT par_payment_id
                                  FROM SIEBEL.S_SRC_PAYMENT
                                 WHERE txn_return_code = mem.txn_return_code)
             AND zz.VENDR_INVOICE_NUM = 'Correct Collection Item'
             AND zz.INVC_TYPE_CD IN ('Billing', 'Defualt');
   END LOOP;

   COMMIT;
END;
/