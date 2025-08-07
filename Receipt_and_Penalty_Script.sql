SELECT a.ou_num, 
            c.x_rt_year,
            c.x_rt_month,
            c.x_rt_month || '/' || c.x_rt_year  "Period",
            c.x_payment_id "Payment ID",
            d.txn_Return_code "Reciept Num",
             TO_CHAR (b.actl_pay_dt, 'dd-Mon-yyyy') "Date_Paid"  ,
            b.eft_fninst_name,
            (SELECT name
              FROM sadmin.nps_pc
              WHERE val = b.EFT_FNINST_NAME) "Processing Center Name",
            --sum(c.balance_fwd) amount ,
            (select count(par_payment_id) from siebel.s_src_payment x  where  x.par_payment_id=d.par_payment_id   group by  par_payment_id,txn_return_code) counts ,
            (sum(c.balance_fwd)/(select count(par_payment_id) from siebel.s_src_payment x  where  x.par_payment_id=d.par_payment_id  group by  par_payment_id,txn_return_code)) Amount ,
            c.x_penalty_amt penalty_due,
            sum(c.ttl_nonrec_amt) penalty_paid,
             a.name
FROM siebel.s_invoice c,
         siebel.s_org_ext a,
         siebel.S_SRC_PAYMENT b,
       siebel.s_src_payment d
where c.accnt_id = a.row_id
and a.ou_num = :P_EmpNo
and c.x_payment_id is not null
and b.row_id = d.par_payment_id
and c.x_payment_id = d.par_payment_id
and b.type_cd  IN ('Payment','Pay Mode')
and b.pay_stat_dt is null
--and d.txn_return_code='2141823'
and c.status_cd = 'Success' 
--and ( (c.invc_type_cd IN ('Billing') and c.row_id LIKE '%-%-%' and c.status_cd = 'Success' )
---or (c.invc_type_cd = 'Receivable' and c.row_id NOT LIKE '%-%-%' and c.status_cd = 'Success' ))
and nvl(c.balance_fwd ,0) + nvl(c.ttl_nonrec_amt,0) > 0
--and c.x_rt_year || '/' ||lpad(c.x_rt_month,2,0) <= '2019/08'
and ( (:FROM_DT IS NULL AND :TO_DT IS NULL AND 1 = 1)
            OR TO_NUMBER (x_rt_year || LPAD (x_rt_month, 2, 0)) BETWEEN TO_NUMBER (
                                                                           TO_CHAR (
                                                                              :FROM_DT,
                                                                              'YYYYMM'))
                                                                    AND TO_NUMBER (
                                                                           TO_CHAR (
                                                                              :TO_DT,
                                                                              'YYYYMM')))  
group by  a.ou_num, 
            c.x_rt_year,
            c.x_rt_month,
            c.x_rt_month || '/' || c.x_rt_year,
            c.x_payment_id,
            d.txn_Return_code,
            b.actl_pay_dt,
            b.eft_fninst_name,
            c.x_penalty_amt,
             a.name,
             d.par_payment_id,
             c.balance_fwd
order by 2,3,7