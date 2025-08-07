 SELECT* fROM BAS_EXT.ATC_CLAIM_QUALIFY
 
 
Number of claims paid in zero days
Number of claims paid in 1 to 5 days
Number of claims paid in 6 to 10 days
Number of claims paid in over 10 days


SELECT* FROM BAS_EXT.ATC_KYC X

SELECT  count("Social_Security_Number") FROM DAYS_PRB WHERE  "Days"=0--92,944

SELECT  count("Social_Security_Number") FROM DAYS_PRB WHERE  "Days" between 1 and 5--151,566

SELECT  count("Social_Security_Number") FROM DAYS_PRB WHERE  "Days" between 6 and 10--47,605

SELECT  count("Social_Security_Number") FROM DAYS_PRB WHERE  "Days" >10--63,280

Description                           Count
PRB Claims Paid in 0 days             92,944
PRB Claims Paid in 1-5 days           151,566
PRB Claims Paid in 6-10 days          47,605
PRB Claims Paid in more than 10 days  63,280


select trunc(sysdate - to_date('2023-07-18', 'yyyy-mm-dd')) as dayss from dual


CREATE TABLE DAYS_PRB AS (SELECT distinct  sc.soc_Security_num
           "Social_Security_Number",
           sc.csn "NRC",
       sic.INSCLAIM_NUM
           "Claim_Number",
           to_date(to_char(x.CREATED,'YYYY-MON-DD'),'yyyy-mm-dd') "Date_Onboarded",
       TO_date(to_char(el.ASGN_DT,'YYYY-MON-DD'), 'yyyy-mm-dd')
           "Date_Paid",
                      trunc(to_date(to_char(el.ASGN_DT,'YYYY-MON-DD'),'yyyy-mm-dd')-
       TO_date(to_char(x.CREATED,'YYYY-MON-DD'), 'yyyy-mm-dd')) "Days",
       sc.fst_name || ' ' || sc.last_name
           "Member_Name",
       sic.VISIT_TYPE_CD
           "Claim_Type",
       ROUND (sic.AMT_WITHHELD, 2)
           "Amount_Paid"
  FROM Siebel.s_ins_claim                       sic,
       Siebel.s_contact                         sc,
       siebel.s_ins_claim_xm                    xm,
       SIEBEL.S_INSCLM_ELMNT                    el,BAS_EXT.ATC_KYC X
 WHERE     sc.row_id = sic.pr_con_id
       AND sc.con_cd = 'Member'
       AND sc.soc_Security_num NOT LIKE '%P'
       AND x.SSN=sc.soc_Security_num
       AND sc.Member_flg = 'Y'
       AND sic.row_id=xm.PAR_ROW_ID
       --AND sc.soc_Security_num  in ('114916562','107544601','902766814','102348826','308153352','109389819','714331853') 
       AND el.INSCLM_ID = sic.row_id
       AND sic.VISIT_TYPE_CD = 'PRB'
       AND el.LIMIT='PRB')
       --AND trunc(el.ASGN_DT) ='1-MAY-2023'



