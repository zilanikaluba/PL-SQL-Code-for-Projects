CREATE OR REPLACE FORCE VIEW SADMIN.ENAPSA_MEMBER_ALL_ONB
(SIEBEL_RID, MEMBER_SSN, MEMBER_NRC, EYEE_TITLE, FST_NAME, 
 LAST_NAME, GENDER, DOB, MARITAL_STATUS, DATE_JOINED, 
 FATHER_OTHER_NAME, FATHER_SURNAME, MOTHER_SURNAME, MOTHER_OTHER_NAME, MOBILE_NUM, 
 OCC_CODE, OCC_DESC, STATION_CD, EMPLOYER_NO, EMPLOYER_NAME, 
 EMAIL, ADDR, ADDR_LINE_2, ADDR_LINE_3, ADDR_LINE_5, 
 COUNTY, CROSS_ST, PROVINCE)
BEQUEATH DEFINER
AS 
SELECT DISTINCT a.row_id                      siebel_rid,
                    A.SOC_SECURITY_NUM            member_ssn,
                    CASE
                        WHEN a.csn IS NULL THEN TRIM (a.CITIZENSHIP_CD)
                        ELSE TRIM (a.csn)
                    END                           AS member_nrc,
                    a.PER_TITLE                   eyee_title,
                    a.fst_name,
                    a.last_name,
                    a.SEX_MF                      gender,
                    a.birth_dt                    dob,
                    a.MARITAL_STAT_CD             marital_status,
                    a.cust_since_dt               date_joined,
                    a.SPOUSE_LAST_NAME            father_other_name,
                    a.PATERNAL_LAST_NAME          father_surname,
                    a.MOTHER_MAIDEN_NAME          mother_surname,
                    a.NICK_NAME                   mother_other_name,
                    A.cell_PH_NUM                 mobile_num,
                    a.OCCUPATION                  occ_code,
                    (SELECT description
                       FROM sadmin.enapsa_occupation
                      WHERE OCCUPATION = code)    occ_desc,
                    a.WEATHR_LOC_PREF             station_cd,
                    b.ou_num                      employer_no,
                    b.name                        employer_name,
                    a.EMAIL_ADDR                  EMAIL,
                    ''                            ADDR,
                    -- adrs.ADDR,
                    ''                            ADDR_LINE_2,
                    -- adrs.ADDR_LINE_2,
                    ''                            ADDR_LINE_3,
                    -- adrs.ADDR_LINE_3,
                    ''                            ADDR_LINE_5,
                    -- adrs.ADDR_LINE_5,
                    ''                            COUNTY,
                    -- adrs.COUNTY,
                    ''                            CROSS_ST,
                    -- adrs.CROSS_ST,
                    ''                            PROVINCE
      FROM siebel.s_contact a, siebel.s_org_ext b
     WHERE     a.PR_DEPT_OU_ID = b.row_id(+)
           AND a.con_cd = 'Member'
           AND a.member_flg NOT IN ('N')
           AND a.SOC_SECURITY_NUM NOT LIKE '%P'
--AND a.csn = '987688/11/1'
       AND NOT EXISTS (SELECT NULL
    FROM siebel.s_contact sc
   WHERE     sc.Member_flg = 'Y'
         AND sc.con_cd = 'Member'
         AND sc.csn=a.csn
  HAVING COUNT (sc.csn) > 1
GROUP BY csn);
