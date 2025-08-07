CREATE OR REPLACE PACKAGE BODY BAS_EXT.PART_WITH_DRW
AS
    --Function for checking for a valid SSN, it results comes out SSN valid, No Results Invalid SSN
    FUNCTION MEMBER_SEARCH (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_SEARCH_TABLE
        PIPELINED
    IS
        CURSOR MEM_SEARCH IS
            (SELECT sc.row_id               "Mem_id",
                    sc.soc_security_num     "Social_Security_Number",
                    sc.csn                  "NRC",
                    sc.fst_name             "First_Name",
                    sc.last_name            "Last_Name",
                    sc.CELL_PH_NUM          "Primary_Phone_Number",
                    sc.HOME_PH_NUM          "Secondary_Phone_Number",
                    sc.EMAIL_ADDR           "Email_Address"
               FROM SIEBEL.s_contact sc
              WHERE     sc.con_cd = 'Member'
                    AND sc.Member_flg = 'Y'
                    AND sc.soc_security_num NOT LIKE '%P'
                    AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER);
    BEGIN
        FOR REC_MEM IN MEM_SEARCH
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END MEMBER_SEARCH;

    --A Function for checking the existance of the CLaim
    FUNCTION MEMBER_ATC_CLAIM_CHECK (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_ATC_CLAIM_TABLE
        PIPELINED
    IS
        claim_table1             NUMBER;

        claim_table2             NUMBER;

        claim_table3             NUMBER;

        claim_table4             NUMBER;

        claim_table5             NUMBER;

        claim_table6             NUMBER;

        claim_table7             NUMBER;

        SR_Status_count          NUMBER;
        pending_approval_count   NUMBER;
        approved_count           NUMBER;

        partial_claim_Status     VARCHAR (1);

        mem_id                   VARCHAR2 (100);

        claim_check              MEMBER_ATC_CLAIM_RECORD;
        SR_Status                VARCHAR2 (100);
        pending_approval_sts     VARCHAR2 (100);
        approved_sts             VARCHAR2 (100);
    BEGIN
        --get Member ID
        SELECT row_id
          INTO mem_id
          FROM siebel.s_contact sc
         WHERE     sc.soc_Security_num = SOCIAL_SECURITY_NUMBER
               AND sc.Member_flg = 'Y'
               AND sc.con_cd = 'Member';

        SELECT COUNT (1)
          INTO claim_table1
          FROM BAS_EXT.ATC_COMPUTATION_SHEET_HD
         WHERE     SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER
               AND CLAIM_STATUS != 'Cancelled';

        SELECT COUNT (1)
          INTO claim_table2
          FROM siebel.s_ins_Claim
         WHERE row_id = mem_id || '-clm' AND CONDITION != 'Cancelled';

        SELECT COUNT (1)
          INTO claim_table3
          FROM siebel.s_ins_claim_x
         WHERE row_id = mem_id || '-clm';

        SELECT COUNT (1)
          INTO claim_table4
          FROM siebel.S_PAYEE
         WHERE row_id = mem_id || '-py';

        SELECT COUNT (1)
          INTO claim_table5
          FROM SIEBEL.S_INSCLM_ELMNT
         WHERE row_id = mem_id || '-elm';

        SELECT COUNT (1)
          INTO claim_table6
          FROM siebel.s_pay_method
         WHERE row_id = mem_id || '-pm';

        SELECT COUNT (1)
          INTO claim_table7
          FROM BAS_EXT.ATC_COMPUTATION_SHEET_ITEM
         WHERE ATC_SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER;


        --        SELECT COUNT (1)
        --          INTO SR_Status_count
        --          FROM bas_ext.workflow_summary
        --         WHERE     APPROVAL_ITEM_TYPE = 'MEMBER_UNDER_PAYMENTS_CLAIM'
        --               AND CATEGORY = 'EMPLOYMENT_HISTORY'
        --               AND NARRATION1 = SOCIAL_SECURITY_NUMBER
        --               AND SUB_STATUS IN ('PENDING_APPROVAL', 'APPROVED');


        SELECT COUNT (1)
          INTO SR_Status_count
          FROM BAS_EXT.PART_WITH_DRW.UNDPYMNT_STRAY_LIST (
                   SOCIAL_SECURITY_NUMBER);



        SELECT COUNT (1)
          INTO pending_approval_count
          FROM bas_ext.workflow_summary
         WHERE     APPROVAL_ITEM_TYPE = 'MEMBER_UNDER_PAYMENTS_CLAIM'
               AND CATEGORY = 'EMPLOYMENT_HISTORY'
               AND NARRATION1 = SOCIAL_SECURITY_NUMBER
               AND SUB_STATUS IN ('PENDING_APPROVAL');


        SELECT COUNT (1)
          INTO approved_count
          FROM bas_ext.workflow_summary
         WHERE     APPROVAL_ITEM_TYPE = 'MEMBER_UNDER_PAYMENTS_CLAIM'
               AND CATEGORY = 'EMPLOYMENT_HISTORY'
               AND NARRATION1 = SOCIAL_SECURITY_NUMBER
               AND SUB_STATUS IN ('APPROVED');

        SR_Status := 'NOT ELIGIBLE';

        IF SR_Status_count > 0
        THEN
            BEGIN
                IF pending_approval_count > 0
                THEN
                    SR_Status := 'OPEN';
                END IF;

                IF approved_count > 0 AND pending_approval_count = 0
                THEN
                    SR_Status := 'CLOSED';
                END IF;
            END;
        ELSE
            SR_Status := 'NOT ELIGIBLE';
        END IF;

        IF     claim_table1 = 0
           AND claim_table2 = 0
           AND claim_table3 = 0
           AND claim_table4 = 0
           AND claim_table5 = 0
           AND claim_table6 = 0
           AND claim_table7 = 0
        THEN
            partial_claim_Status := 'N';
        ELSE
            partial_claim_Status := 'Y';
        END IF;

        SELECT sc.soc_security_num     "Social_Security_Number",
               sc.csn                  "NRC",
               sc.fst_name             "First_Name",
               sc.last_name            "Last_Name",
               partial_claim_Status    "Partial_Claim_Status",
               DECODE (
                   (SELECT DISTINCT sic.pr_con_id
                      FROM SIEBEL.s_ins_claim sic
                     WHERE     sic.pr_con_id = sc.row_id
                           AND sic.CONDITION != 'Cancelled'
                           AND sic.VISIT_TYPE_CD NOT IN ('PRB', 'PRBA')),
                   NULL, 'N',
                   'Y')                "Normal_Claim_Status",
               DECODE (
                   (SELECT DISTINCT sic.pr_con_id
                      FROM SIEBEL.s_ins_claim sic
                     WHERE     sic.pr_con_id = sc.row_id
                           AND sic.CONDITION != 'Cancelled'
                           AND sic.VISIT_TYPE_CD = 'PRBA'),
                   NULL, 'N',
                   'Y')                "Partial_Undpymnt_Claim_Status",
               SR_Status               "SR_Status"
          INTO claim_check
          FROM SIEBEL.s_contact sc
         WHERE     sc.con_cd = 'Member'
               AND sc.Member_flg = 'Y'
               AND sc.soc_security_num NOT LIKE '%P'
               AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER;

        PIPE ROW (claim_check);
        RETURN;
    END MEMBER_ATC_CLAIM_CHECK;


    FUNCTION MEMBER_ATC_KYC_CHECK (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_ATC_KYC_TABLE
        PIPELINED
    IS
        --This command enables execution of DML commands such ie(INSERT,UPDATE)
        PRAGMA AUTONOMOUS_TRANSACTION;
        Kyc_check                        MEMBER_ATC_KYC_RECORD;
        beneficiary_status               VARCHAR2 (40);
        phone_status                     VARCHAR2 (40);
        employment_history_status        VARCHAR2 (40);
        email_status                     VARCHAR2 (40);
        bank_account_status              VARCHAR2 (40);
        nrc_status                       VARCHAR2 (40);
        dob_status                       VARCHAR2 (40);
        names_status                     VARCHAR2 (40);
        employment_history_date_status   VARCHAR2 (10);
        emp_hist_overall_status          VARCHAR2 (10);



        beneficiary_count                NUMBER (1) := 0;
        phone_count                      NUMBER (1) := 0;
        employment_history_count         NUMBER (1) := 0;
        email_count                      NUMBER (1) := 0;
        bank_account_count               NUMBER (1) := 0;
        phone_status_count               NUMBER (1) := 0;
        nrc_count                        NUMBER (1) := 0;
        dob_count                        NUMBER (1) := 0;
        names_count                      NUMBER (1) := 0;
        x_ben_number                     NUMBER (10);
        x_check_for_ben                  NUMBER (10);
        x_mem_marital_status             VARCHAR2 (50);
        x_check_for_spouse               NUMBER (10);
        s_contact_row_id                 siebel.s_contact.row_id%TYPE;
    BEGIN
        x_ben_number := 0;

        SELECT COUNT (1)
          INTO beneficiary_count
          FROM BAS_EXT.ATC_PAR_CONFIG ben, BAS_EXT.ATC_KYC kyc
         WHERE     ben.TYPE = 'NPS_KYC'
               AND ben.id = 'BEN'
               AND kyc.kyc_id = ben.id
               AND kyc.EXPIRY_DATE >= SYSDATE
               AND kyc.ssn = SOCIAL_SECURITY_NUMBER;


        --Get Member Marital status
        SELECT x.MARITAL_STAT_CD, x.ROW_ID
          INTO x_mem_marital_status, s_contact_row_id
          FROM siebel.s_contact x
         WHERE     x.con_cd = 'Member'
               --AND mem.soc_security_num = '111225401'
               AND x.soc_security_num = SOCIAL_SECURITY_NUMBER
               AND x.member_flg = 'Y';

        --Get Beneficiary Count
        SELECT COUNT (1)
          INTO x_check_for_ben
          FROM                                      --siebel.s_contact    mem,
               siebel.s_contact ben, siebel.s_party_rel spr
         WHERE                                       --  mem.con_cd = 'Member'
                   ----AND mem.soc_security_num = '111225401'
                   -- AND mem.row_id = s_contact_row_id
                   ben.row_id = spr.rel_party_id
               -- AND mem.member_flg = 'Y'
               AND ben.CUST_STAT_CD = 'Active'
               AND ben.con_cd = 'Beneficiary'
               AND s_contact_row_id = spr.party_id;



        SELECT COUNT (1)
          INTO x_check_for_spouse
          FROM                                      --siebel.s_contact    mem,
               siebel.s_contact ben, siebel.s_party_rel spr
         WHERE                                       --  mem.con_cd = 'Member'
                   ----AND mem.soc_security_num = '111225401'
                   -- AND mem.row_id = s_contact_row_id
                   ben.row_id = spr.rel_party_id
               -- AND mem.member_flg = 'Y'
               AND ben.CUST_STAT_CD = 'Active'
               AND ben.con_cd = 'Beneficiary'
               AND ben.REGL_STAT_CD IN ('18', '19')
               AND s_contact_row_id = spr.party_id;


        --If Married and NO Beneficiaries
        IF x_mem_marital_status = 'Married' AND x_check_for_ben > 0
        THEN
            FOR I
                IN (SELECT ben.row_id                ben_row_id,
                           -- mem.soc_Security_num    SSN,
                           SOCIAL_SECURITY_NUMBER    SSN,
                           s_contact_row_id          mem_row_id,
                           ben.fst_name              ben_fst_name,
                           ben.last_name             ben_last_name,
                           ben.SEX_MF                Gender,
                           (CASE
                                WHEN ben.REGL_STAT_CD = '18' THEN 'WIFE'
                                WHEN ben.REGL_STAT_CD = '16' THEN 'DAUGHTER'
                                WHEN ben.REGL_STAT_CD = '17' THEN 'SON'
                                WHEN ben.REGL_STAT_CD = '19' THEN 'HUSBAND'
                            END)                     Relationship,
                           ben.CREDIT_SCORE          ben_sbl_id,
                           ben.csn                   ben_id,
                           ben.ACTIVE_FLG            ben_flg,
                           ben.CUST_STAT_CD          ben_status,
                           ben.BIRTH_DT              ben_dob,
                           TO_NUMBER (
                               SUBSTR (
                                   (  MONTHS_BETWEEN (
                                          TRUNC (SYSDATE),
                                          TO_DATE (
                                              TO_CHAR (ben.birth_dt,
                                                       'DD-MON-YYYY'),
                                              'DD-MON-YYYY'))
                                    / 12),
                                   1,
                                   2))               ben_age,
                           x_mem_marital_status      MARITAL_STAT,
                           (CASE
                                WHEN ben.csn IS NULL
                                THEN
                                    0
                                WHEN ben.csn IS NOT NULL
                                THEN
                                    CASE
                                        WHEN (TO_NUMBER (
                                                  SUBSTR (
                                                      (  MONTHS_BETWEEN (
                                                             TRUNC (SYSDATE),
                                                             TO_DATE (
                                                                 TO_CHAR (
                                                                     ben.birth_dt,
                                                                     'DD-MON-YYYY'),
                                                                 'DD-MON-YYYY'))
                                                       / 12),
                                                      1,
                                                      2))) >=
                                             16
                                        THEN
                                            CASE
                                                WHEN ben.csn LIKE '%/%/%'
                                                THEN
                                                    1
                                                ELSE
                                                    0
                                            END
                                        ELSE
                                            1
                                    END
                            END)                     BEN_CD
                      FROM                         -- siebel.s_contact    mem,
                           siebel.s_contact ben, siebel.s_party_rel spr
                     WHERE                          --   mem.con_cd = 'Member'
                               --AND mem.soc_security_num = '100880183'
                               -- AND mem.soc_security_num = SOCIAL_SECURITY_NUMBER AND
                               ben.row_id = spr.rel_party_id
                           AND ben.CUST_STAT_CD = 'Active'
                           AND ben.con_cd = 'Beneficiary'
                           AND s_contact_row_id = spr.party_id)
            LOOP
                x_ben_number := i.BEN_CD + x_ben_number;
            END LOOP;

            IF x_ben_number = x_check_for_ben
            THEN
                IF x_check_for_spouse = 0
                THEN
                    beneficiary_status := 'N';
                ELSE
                    beneficiary_status := 'Y';
                END IF;
            END IF;
        ELSE
            IF x_check_for_ben = 0
            THEN
                beneficiary_status := 'N';
            END IF;
        END IF;

        IF     x_mem_marital_status != 'Married' -- in('Single','Divorced','Widowed','Widower','Widow')
           AND x_check_for_ben = 0
           AND beneficiary_count = 1
        THEN
            beneficiary_status := 'Y';
        ELSE
            IF x_check_for_ben > 0 AND beneficiary_count = 1
            THEN
                FOR I
                    IN (SELECT ben.row_id                ben_row_id,
                               SOCIAL_SECURITY_NUMBER    SSN,
                               s_contact_row_id          mem_row_id,
                               -- ben.fst_name            ben_fst_name,
                               -- ben.last_name           ben_last_name,
                               -- ben.SEX_MF              Gender,
                               (CASE
                                    WHEN ben.REGL_STAT_CD = '18'
                                    THEN
                                        'WIFE'
                                    WHEN ben.REGL_STAT_CD = '16'
                                    THEN
                                        'DAUGHTER'
                                    WHEN ben.REGL_STAT_CD = '17'
                                    THEN
                                        'SON'
                                    WHEN ben.REGL_STAT_CD = '19'
                                    THEN
                                        'HUSBAND'
                                END)                     Relationship,
                               --  ben.CREDIT_SCORE        ben_sbl_id,
                               --  ben.csn                 ben_id,
                               --  ben.ACTIVE_FLG          ben_flg,
                               --  ben.CUST_STAT_CD        ben_status,
                               --  ben.BIRTH_DT            ben_dob,
                               TO_NUMBER (
                                   SUBSTR (
                                       (  MONTHS_BETWEEN (
                                              TRUNC (SYSDATE),
                                              TO_DATE (
                                                  TO_CHAR (ben.birth_dt,
                                                           'DD-MON-YYYY'),
                                                  'DD-MON-YYYY'))
                                        / 12),
                                       1,
                                       2))               ben_age,
                               x_mem_marital_status      MARITAL_STAT,
                               (CASE
                                    WHEN ben.csn IS NULL
                                    THEN
                                        0
                                    WHEN ben.csn IS NOT NULL
                                    THEN
                                        CASE
                                            WHEN (TO_NUMBER (
                                                      SUBSTR (
                                                          (  MONTHS_BETWEEN (
                                                                 TRUNC (
                                                                     SYSDATE),
                                                                 TO_DATE (
                                                                     TO_CHAR (
                                                                         ben.birth_dt,
                                                                         'DD-MON-YYYY'),
                                                                     'DD-MON-YYYY'))
                                                           / 12),
                                                          1,
                                                          2))) >=
                                                 16
                                            THEN
                                                CASE
                                                    WHEN ben.csn LIKE '%/%/%'
                                                    THEN
                                                        1
                                                    ELSE
                                                        0
                                                END
                                            ELSE
                                                1
                                        END
                                END)                     BEN_CD
                          FROM                     -- siebel.s_contact    mem,
                               siebel.s_contact ben, siebel.s_party_rel spr
                         WHERE                      --   mem.con_cd = 'Member'
                                   --AND mem.soc_security_num = '100880183'
                                   --  AND mem.soc_security_num = SOCIAL_SECURITY_NUMBER AND
                                   ben.row_id = spr.rel_party_id
                               AND ben.CUST_STAT_CD = 'Active'
                               AND ben.con_cd = 'Beneficiary'
                               AND s_contact_row_id = spr.party_id)
                LOOP
                    x_ben_number := i.BEN_CD + x_ben_number;
                END LOOP;

                IF x_ben_number = x_check_for_ben
                THEN
                    beneficiary_status := 'Y';
                END IF;
            END IF;
        END IF;


        -- phone mnumber KYC check
        SELECT COUNT (1)
          INTO phone_status_count
          FROM BAS_EXT.ATC_PAR_CONFIG ehh, BAS_EXT.ATC_KYC kyc
         WHERE     ehh.TYPE = 'NPS_KYC'
               AND ehh.id = 'PHN'
               AND kyc.kyc_id = ehh.id
               AND kyc.EXPIRY_DATE >= SYSDATE
               AND kyc.ssn = SOCIAL_SECURITY_NUMBER;

        IF phone_status_count > 0
        THEN
            phone_status := 'Y';
        ELSE
            phone_status := 'N';
        END IF;

        dob_status := 'Y';
        names_status := 'Y';
        email_status := 'Y';
        nrc_status := 'Y';

        --phone_status := 'Y';



        --Check  for Employment History KYC
        SELECT COUNT (1)
          INTO employment_history_count
          FROM BAS_EXT.ATC_PAR_CONFIG ehh, BAS_EXT.ATC_KYC kyc
         WHERE     ehh.TYPE = 'NPS_KYC'
               AND ehh.id = 'EHH'
               AND kyc.kyc_id = ehh.id
               AND kyc.EXPIRY_DATE >= SYSDATE
               AND kyc.ssn = SOCIAL_SECURITY_NUMBER;


        --Check for Bank Account KYC
        SELECT COUNT (1)
          INTO bank_account_count
          FROM BAS_EXT.ATC_PAR_CONFIG ban, BAS_EXT.ATC_KYC kyc
         WHERE     ban.TYPE = 'NPS_KYC'
               AND ban.id = 'BAN'
               AND kyc.kyc_id = ban.id
               AND kyc.EXPIRY_DATE >= SYSDATE
               AND kyc.ssn = SOCIAL_SECURITY_NUMBER;


        --Set flag for bank_account KYC Status
        IF bank_account_count > 0
        THEN
            bank_account_status := 'Y';
        ELSE
            bank_account_status := 'N';
        END IF;

        --Set flag for Employment History KYC Status

        SELECT EMPLYMNT_HIST_EXP_STATUS, OVERAL_STATUS
          INTO employment_history_date_status, emp_hist_overall_status
          FROM BAS_EXT.PART_WITH_DRW.MEM_CONTRIB_STATUS (
                   SOCIAL_SECURITY_NUMBER);



        IF     employment_history_date_status = 'Y'
           AND emp_hist_overall_status = 'Y'
        THEN
            employment_history_status := 'Y';
        ELSE
            employment_history_status := 'N';
        END IF;



        SELECT SOCIAL_SECURITY_NUMBER       "Social_Security_Number",
               sc.csn                       "NRC",
               sc.FST_NAME                  "First_Name",
               sc.LAST_NAME                 "Last_Name",
               TO_NUMBER (
                   SUBSTR (
                       (  MONTHS_BETWEEN (
                              TRUNC (SYSDATE),
                              TO_DATE (TO_CHAR (sc.birth_dt, 'DD-MON-YYYY'),
                                       'DD-MON-YYYY'))
                        / 12),
                       1,
                       2))                  "Age",
               phone_status                 "Phone_Number_KYC_Status",
               NULL                         "Phone_Number_Expiry_Date",
               nrc_status                   "NRC_Number_KYC_Status",
               NULL                         "NRC_Number_Expiry_Date",
               bank_account_status          "Bank_Account_KYC_Status",
               NULL                         "Bank_Account_Expiry_Date",
               employment_history_status    "Employment_History_KYC_Satus",
               NULL                         "Employment_History_Expiry_Date",
               beneficiary_status           "Beneficiary_KYC_Status",
               NULL                         "Beneficiary_Expiry_Date",
               names_status                 "Names_KYC_Status",
               NULL                         "Names_Expiry_Date",
               dob_status                   "DOB_KYC_Status",
               NULL                         "DOB_Expiry_Date"
          INTO Kyc_check
          FROM siebel.s_contact sc
         WHERE     sc.con_cd = 'Member'
               --AND mem.soc_security_num = '111225401'
               AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER
               AND sc.member_flg = 'Y';



        PIPE ROW (Kyc_Check);
        RETURN;
    END MEMBER_ATC_KYC_CHECK;

    -- End Function to check for KYC items

    FUNCTION MEMBER_ATC_ELIGIBILITY_CHECK (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_ATC_ELIGIBILITY_TABLE
        PIPELINED
    IS
        -------------------------------------------------------------------------
        Partial_Payment_Amount        MEMBER_ATC_ELIGIBILITY_RECORD;
        x                             NUMBER (3);
        x_curr_nae                    NUMBER (22, 15);
        v_contigency_nae              NUMBER (22, 15);
        v_mths_cont                   NUMBER (3) := 0;
        v_int_rate                    NUMBER (22, 15);
        v_me_rate                     NUMBER;
        v_nae_ctr                     NUMBER (22, 15);
        v_index_ratio                 NUMBER (22, 15);
        v_IMC                         NUMBER (22, 15);
        v_total_IMC                   NUMBER (22, 15);
        v_int                         NUMBER (22, 15);
        v_total_int                   NUMBER (22, 15);
        v_index_amt                   NUMBER (22, 15);
        v_total_cont                  NUMBER (22, 15);
        v_lumpsum                     NUMBER (22, 15);
        v_min_pen                     NUMBER (22, 15);
        v_soc_security_num            VARCHAR2 (10);
        v_nrc                         VARCHAR2 (20);
        v_last_name                   VARCHAR2 (500);
        v_First_name                  VARCHAR2 (500);
        v_cbr                         NUMBER (2, 2);
        v_pwr                         NUMBER (2, 2);
        total_amt_of_contri           NUMBER (22, 15) := 0.00;
        balance_amt_of_contri         NUMBER (22, 15) := 0.00;

        v_add_count                   NUMBER (22, 15) := 0.00;
        v_add_sum                     NUMBER (22, 15) := 0.00;


        additional_count_v            NUMBER (22, 15) := 0.00;

        --KCY Check Parameters
        v_phone_status                VARCHAR2 (10);
        v_nrc_status                  VARCHAR2 (10);
        v_bank_account_status         VARCHAR2 (10);
        v_employment_history_status   VARCHAR2 (10);
        v_beneficiary_status          VARCHAR2 (10);
        v_dob_status                  VARCHAR2 (10);
        v_names_status                VARCHAR2 (10);
        s_contact_row_id              siebel.s_contact.row_id%TYPE;
    BEGIN
        /*
    GET Computation parameters
    */
        BEGIN
            SELECT DURATION
              INTO v_pwr
              FROM BAS_EXT.ATC_PAR_CONFIG
             WHERE     TYPE = 'NPS_CRITERIA'
                   AND UNIT = 'Rate'
                   AND DESCRIPTION = 'Partial Withdraw Rate';

            SELECT DURATION
              INTO v_cbr
              FROM BAS_EXT.ATC_PAR_CONFIG
             WHERE     TYPE = 'NPS_CRITERIA'
                   AND UNIT = 'Rate'
                   AND DESCRIPTION = 'Contributions Balance Rate';
        END;

        BEGIN
            SELECT x.ROW_ID, x.LAST_NAME, x.FST_NAME
              INTO s_contact_row_id, v_last_name, v_First_name
              FROM siebel.s_contact x
             WHERE     x.con_cd = 'Member'
                   AND x.member_flg = 'Y'
                   AND x.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END;

        BEGIN
            /*---------------------------------------------------------------------------------------
             Early access to contributions -computation of access to contributions
            ---------------------------------------------------------------------------------------*/
            FOR I
                IN (  SELECT i.row_id
                                 Return_id,
                             t.PERSON_ID
                                 Member_id,
                             em.ou_num,
                             em.name,
                             --  x.soc_security_num,
                             t.x_csn
                                 nrc,
                             i.x_rt_year
                                 cont_Year,
                             i.x_rt_month
                                 cont_Month,
                             t.gross_amt
                                 Gross_wage,
                             t.item_amt
                                 Employer_share,
                             t.surcharge_amt
                                 employee_share,
                             (t.item_amt + t.surcharge_amt)
                                 Total_contri,
                             (t.item_amt * v_cbr)
                                 EMPLOYEE_SHARE_BAL,
                             (t.surcharge_amt * v_cbr)
                                 EMPLOYER_SHARE_BAL,
                             (t.item_amt * v_cbr) + (t.surcharge_amt * v_cbr)
                                 Cont_bal_amt,
                             (t.item_amt * v_pwr)
                                 EMPLOYEE_SHARE_PARTIAL,
                             (t.surcharge_amt * v_pwr)
                                 EMPLOYER_SHARE_PARTIAL,
                             (t.item_amt * v_pwr) + (t.surcharge_amt * v_pwr)
                                 Partial_cont_amt
                        FROM                        -- siebel.s_contact     x,
                             siebel.s_invoice_item t,
                             siebel.s_invoice     i,
                             siebel.s_org_ext     em
                       WHERE     t.PERSON_ID = s_contact_row_id
                             AND t.invoice_id = i.row_id
                             AND t.x_account_id = i.accnt_id
                             AND i.accnt_id = em.row_id
                             AND t.type_cd = 'Success'
                             AND i.status_cd = 'Success'
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI cx
                                       WHERE     (   cx.EMPLOYER_NUMBER
                                                  || cx.MEM_ID
                                                  || cx.ATC_YEAR
                                                  || LPAD (cx.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || s_contact_row_id
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cx.TYPE IN ('STRAY')
                                             AND cX.STATUS NOT IN ('CANCELLED'))
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI_WKD cy
                                       WHERE     (   cy.EMPLOYER_NUMBER
                                                  || cy.MEM_ID
                                                  || cy.ATC_YEAR
                                                  || LPAD (cy.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || s_contact_row_id
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cy.STATUS = 'OPEN'
                                             AND cy.STRAY_FLAG = 'S'
                                             AND cy.TYPE IN
                                                     ('DOUBLE',
                                                      'UNDER_PAYMENTSx',
                                                      'STRAY'))
                             -- and ((i.status_cd = 'Success' and i.row_id NOT LIKE '%-%-%')
                             -- OR  (i.status_cd in ('Success','Ready for Payment') and i.row_id like '%-%-%'))
                             -- AND x.soc_security_num = SOCIAL_SECURITY_NUMBER
                             AND t.row_id IN
                                     (  SELECT MIN (yyi.row_id)
                                          FROM siebel.s_invoice_item yyi
                                         WHERE     yyi.person_id IN
                                                       (SELECT row_id
                                                          FROM siebel.s_contact
                                                         WHERE     con_Cd =
                                                                   'Member'
                                                               AND soc_security_num =
                                                                   SOCIAL_SECURITY_NUMBER)
                                               AND yyi.type_cd = 'Success'
                                               AND EXISTS
                                                       (SELECT NULL
                                                          FROM siebel.s_invoice
                                                               siy
                                                         WHERE     siy.status_Cd =
                                                                   'Success'
                                                               AND yyi.invoice_id =
                                                                   siy.row_id)
                                      GROUP BY yyi.invoice_id)
                    GROUP BY i.row_id,
                             t.PERSON_ID,
                             em.ou_num,
                             em.name,
                             -- x.soc_security_num,
                             t.x_csn,
                             i.x_rt_year,
                             i.x_rt_month,
                             t.gross_amt,
                             t.item_amt,
                             t.surcharge_amt,
                             (t.item_amt * v_cbr),
                             (t.surcharge_amt * v_cbr),
                             (t.item_amt * v_pwr),
                             (t.surcharge_amt * v_pwr)
                    ORDER BY TO_NUMBER (
                                 i.x_rt_year || LPAD (i.x_rt_month, 2, 0)))
            LOOP
                -- v_mths_cont := v_mths_cont + 1;
                v_soc_security_num := SOCIAL_SECURITY_NUMBER;
                v_nrc := i.nrc;
                v_last_name := v_last_name;
                v_First_name := v_First_name;

                /*
                NAE for year of contribution
                */
                BEGIN
                    SELECT NAE, P_INT, MER
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM siebel.CX_SLD_SCALE
                     WHERE year = i.cont_Year;
                END;

                BEGIN
                    SELECT NAE
                      INTO x_curr_nae
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                BEGIN
                    SELECT NAE, MINPENSION
                      INTO v_contigency_nae, v_min_pen
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (SYSDATE, 'YYYY')) <
                   TO_NUMBER (i.cont_Year)
                THEN
                    v_index_ratio := 1;
                ELSE
                    IF NVL (v_nae_ctr, 0) > 0
                    THEN
                        v_index_ratio := NVL (x_curr_nae, 0) / v_nae_ctr;
                    ELSE
                        v_index_ratio := 0;
                    END IF;
                END IF;

                --monthly indexed contributions

                v_IMC := NVL (i.partial_cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions

                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --  To compute interest as at date claim processed

                -- x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||to_char(i.cont_Month)||i.cont_Year,'DDMMYYYY')) - 1);
                x :=
                    TRUNC (
                        MONTHS_BETWEEN (
                            SYSDATE,
                            TO_DATE (
                                   '01'
                                || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                || TO_CHAR (i.cont_year),
                                'DDMMYYYY')));

                -- interest computation

                v_int :=
                      (  NVL (i.partial_cont_amt, 0)
                       * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                    - NVL (i.partial_cont_amt, 0);
                --  v_int := (nvl(i.partial_cont_amt,0)* power(1 + nvl(v_int_rate,0)/(12*100),x))-nvl(i.partial_cont_amt,0);
                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont :=
                    NVL (v_total_cont, 0) + NVL (i.partial_cont_amt, 0);

                --Total Contributions
                total_amt_of_contri :=
                    NVL (total_amt_of_contri, 0) + NVL (i.Total_contri, 0);

                --Balance Amount Contributions
                balance_amt_of_contri :=
                    NVL (balance_amt_of_contri, 0) + NVL (i.Cont_bal_amt, 0);
            END LOOP;
        --  COMMIT;
        END;


          --Get Contributions Count
          --Get Contributions Count
          SELECT COUNT (DISTINCT ii.person_id || ii.x_rt_year || ii.x_Rt_month)
            INTO v_mths_cont
            FROM siebel.s_invoice     si,
                 Siebel.s_invoice_item ii,
                 Siebel.s_org_ext     em
           WHERE     ii.invoice_id = si.row_id
                 AND ii.type_cd = 'Success'
                 AND si.status_Cd = 'Success'
                 AND em.row_id = si.accnt_id
                 AND ii.person_id = (SELECT row_id
                                       FROM siebel.s_contact sc
                                      WHERE sc.row_id = s_contact_row_id)
                 AND NOT EXISTS
                         (SELECT NULL
                            FROM BAS_EXT.ATC_MEM_CONTRI cx
                           WHERE     (   cx.EMPLOYER_NUMBER
                                      || cx.MEM_ID
                                      || cx.ATC_YEAR
                                      || LPAD (cx.ATC_MONTH, 2, 0)) =
                                     (   em.ou_num
                                      || s_contact_row_id
                                      || si.x_rt_year
                                      || LPAD (si.x_rt_month, 2, 0))
                                 AND cx.TYPE IN ('STRAY')
                                 AND cX.STATUS NOT IN ('CANCELLED'))
                 AND NOT EXISTS
                         (SELECT NULL
                            FROM BAS_EXT.ATC_MEM_CONTRI_WKD cy
                           WHERE     (   cy.EMPLOYER_NUMBER
                                      || cy.MEM_ID
                                      || cy.ATC_YEAR
                                      || LPAD (cy.ATC_MONTH, 2, 0)) =
                                     (   em.ou_num
                                      || s_contact_row_id
                                      || si.x_rt_year
                                      || LPAD (si.x_rt_month, 2, 0))
                                 AND cy.STATUS = 'OPEN'
                                 AND cy.STRAY_FLAG = 'S'
                                 AND cy.TYPE IN
                                         ('DOUBLE', 'UNDER_PAYMENTSx', 'STRAY'))
        GROUP BY ii.person_id;


        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));


        --        SELECT COUNT (1)
        --          INTO additional_count_v
        --          FROM BAS_EXT.PART_WITH_DRW.MEMBER_ADD_ELIGIBILITY_CHECK (
        --                   SOCIAL_SECURITY_NUMBER);
        --
        --        IF additional_count_v > 0
        --        THEN
        --            SELECT TOTAL_CONTRIBUTIONS_AMOUNT, NUMBER_OF_CONTRIBUTIONS
        --              INTO v_add_sum, v_add_count
        --              FROM BAS_EXT.PART_WITH_DRW.MEMBER_ADD_ELIGIBILITY_CHECK (
        --                       SOCIAL_SECURITY_NUMBER);
        --        END IF;

        --  v_add_sum:=0;
        --  v_add_count:=0;
        --Check KYC and Display Values for Complete KYC
        --Get KYC Status for each KYC component
        SELECT phone_status,
               nrc_status,
               bank_account_status,
               employment_history_status,
               beneficiary_status,
               dob_status,
               names_status
          INTO v_phone_status,
               v_nrc_status,
               v_bank_account_status,
               v_employment_history_status,
               v_beneficiary_status,
               v_dob_status,
               v_names_status
          FROM BAS_EXT.PART_WITH_DRW.MEMBER_ATC_KYC_CHECK (
                   SOCIAL_SECURITY_NUMBER);

        IF     v_phone_status = 'Y'
           AND v_nrc_status = 'Y'
           AND v_bank_account_status = 'Y'
           AND v_employment_history_status = 'Y'
           AND v_beneficiary_status = 'Y'
           AND v_dob_status = 'Y'
           AND v_names_status = 'Y'
        THEN
            SELECT SOCIAL_SECURITY_NUMBER
                       "Social_Security_Number",
                   (SELECT sc.csn
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "NRC",
                   (SELECT sc.FST_NAME
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "First_Name",
                   (SELECT sc.LAST_NAME
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "Last_Name",
                   (SELECT TO_NUMBER (
                               SUBSTR (
                                   (  MONTHS_BETWEEN (
                                          TRUNC (SYSDATE),
                                          TO_DATE (
                                              TO_CHAR (sc.birth_dt,
                                                       'DD-MON-YYYY'),
                                              'DD-MON-YYYY'))
                                    / 12),
                                   1,
                                   2))
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "Age",
                   total_amt_of_contri + NVL (v_add_sum, 0)
                       Total_Contributions_Amount,
                   NVL (v_mths_cont, 0) + NVL (v_add_count, 0)
                       Number_of_Contributions,
                   NVL (v_total_cont, 0)
                       Partial_contributions_Amount,
                   NVL (v_total_IMC, 0)
                       Partial_Indexed_Amount,
                   NVL (v_total_int, 2)
                       Partial_Interest_Amount,
                   NVL (v_index_amt, 0)
                       Index_Amount,
                   NVL (v_lumpsum, 0)
                       Partial_Amount_Payable,
                   NVL (balance_amt_of_contri, 0)
                       Balance_Contributions_Amount,
                   v_contigency_nae
                       National_Average_Earnings
              INTO Partial_Payment_Amount
              FROM DUAL;
        ELSE
            SELECT SOCIAL_SECURITY_NUMBER
                       "Social_Security_Number",
                   (SELECT sc.csn
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "NRC",
                   (SELECT sc.FST_NAME
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "First_Name",
                   (SELECT sc.LAST_NAME
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "Last_Name",
                   (SELECT TO_NUMBER (
                               SUBSTR (
                                   (  MONTHS_BETWEEN (
                                          TRUNC (SYSDATE),
                                          TO_DATE (
                                              TO_CHAR (sc.birth_dt,
                                                       'DD-MON-YYYY'),
                                              'DD-MON-YYYY'))
                                    / 12),
                                   1,
                                   2))
                      FROM SIEBEL.s_contact sc
                     WHERE sc.row_id = s_contact_row_id)
                       "Age",
                   total_amt_of_contri
                       Total_Contributions_Amount,
                   NVL (v_mths_cont, 0)
                       Number_of_Contributions,
                   0
                       Partial_contributions_Amount,
                   0
                       Partial_Indexed_Amount,
                   0
                       Partial_Interest_Amount,
                   0
                       Index_Amount,
                   0
                       Partial_Amount_Payable,
                   0
                       Balance_Contributions_Amount,
                   v_contigency_nae
                       National_Average_Earnings
              INTO Partial_Payment_Amount
              FROM DUAL;
        END IF;

        PIPE ROW (Partial_Payment_Amount);
        RETURN;
    END MEMBER_ATC_ELIGIBILITY_CHECK;

    ---------------------------------------------------------------------------
    --WARNING-------
    --Do not Run With  the Function (MEMBER_ATC_COMPUTATION),it Alters Members Contributions

    FUNCTION MEMBER_ATC_COMPUTATION (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE,
        P_CLAIM_NUMBER           VARCHAR2,
        P_PAYMODE                VARCHAR2)
        RETURN MEMBER_ATC_COMPUTATION_TABLE
        PIPELINED
    IS
        --This command enables execution of DML commands such as ie(INSERT,UPDATE)
        PRAGMA AUTONOMOUS_TRANSACTION;
        -------------------------------------------------------------------------
        Partial_Payment_Amount    MEMBER_ATC_COMPUTATION_RECORD;
        x                         NUMBER (3);
        x_curr_nae                NUMBER (22, 15);
        v_contigency_nae          NUMBER (22, 15);
        v_mths_cont               NUMBER (3) := 0;
        v_int_rate                NUMBER (22, 15);
        v_me_rate                 NUMBER;
        v_nae_ctr                 NUMBER (22, 15);
        v_index_ratio             NUMBER (22, 15);
        v_IMC                     NUMBER (22, 15);
        v_total_IMC               NUMBER (22, 15);
        v_int                     NUMBER (22, 15);
        v_total_int               NUMBER (22, 15);
        v_index_amt               NUMBER (22, 15);
        v_total_cont              NUMBER (22, 15);
        v_lumpsum                 NUMBER (22, 15);
        v_min_pen                 NUMBER (22, 15);
        v_soc_security_num        VARCHAR2 (9);
        v_nrc                     VARCHAR2 (20);
        v_last_name               VARCHAR2 (500);
        v_First_name              VARCHAR2 (500);
        v_cbr                     NUMBER (2, 2);
        v_pwr                     NUMBER (2, 2);
        total_amt_of_contri       NUMBER (22, 15) := 0.00;
        balance_amt_of_contri     NUMBER (22, 15) := 0.00;
        check_comp_hd_tbl         NUMBER;
        check_payments_tbl        NUMBER;
        check_compu_sht_tbl       NUMBER;
        check_contri_tbl          NUMBER := 0;
        check_bank_dets_tbl       NUMBER;
        ins_claim_check           NUMBER;
        ins_claim_x_check         NUMBER;
        check_xm_tbl              NUMBER;
        s_payee_check             NUMBER;
        check_pay_meth_tbl        NUMBER;
        check_ins_clm_elm_tbl     NUMBER;
        mem_id                    VARCHAR (20);
        v_payee_account_number    VARCHAR2 (100);
        mem_bank_account_number   VARCHAR2 (100);
        mem_mobile_number         VARCHAR2 (100);
        mem_swift_code            VARCHAR2 (100);
        mem_bank_code             VARCHAR2 (100);
        mem_bank_name             VARCHAR2 (100);
        mem_bank_town             VARCHAR2 (100);
        mem_branch_name           VARCHAR2 (100);
        s_contact_row_id          Siebel.s_contact.row_id%TYPE;
    BEGIN
        /*
    GET Computation parameters
    */
        BEGIN
            SELECT DURATION
              INTO v_pwr
              FROM BAS_EXT.ATC_PAR_CONFIG
             WHERE     TYPE = 'NPS_CRITERIA'
                   AND UNIT = 'Rate'
                   AND DESCRIPTION IN ('Partial Withdraw Rate');

            SELECT DURATION
              INTO v_cbr
              FROM BAS_EXT.ATC_PAR_CONFIG
             WHERE     TYPE = 'NPS_CRITERIA'
                   AND UNIT = 'Rate'
                   AND DESCRIPTION IN ('Contributions Balance Rate');
        END;

        BEGIN
            SELECT x.ROW_ID, x.LAST_NAME, x.FST_NAME
              INTO s_contact_row_id, v_last_name, v_First_name
              FROM siebel.s_contact x
             WHERE     x.con_cd = 'Member'
                   AND x.member_flg = 'Y'
                   AND x.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END;

        BEGIN
            /*---------------------------------------------------------------------------------------
             Early access to contributions -computation of access to contributions
            ---------------------------------------------------------------------------------------*/
            FOR I
                IN (  SELECT i.row_id
                                 Return_id,
                             t.row_id
                                 item_id,
                             x.row_id
                                 Member_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn
                                 nrc,
                             i.x_rt_year
                                 cont_Year,
                             i.x_rt_month
                                 cont_Month,
                             x.last_name
                                 last_name,
                             x.fst_name
                                 First_name,
                             t.gross_amt
                                 Gross_wage,
                             t.item_amt
                                 Employer_share,
                             t.surcharge_amt
                                 employee_share,
                             (t.item_amt + t.surcharge_amt)
                                 Total_contri,
                             (t.item_amt * v_cbr)
                                 EMPLOYEE_SHARE_BAL,
                             (t.surcharge_amt * v_cbr)
                                 EMPLOYER_SHARE_BAL,
                             (t.item_amt * v_cbr) + (t.surcharge_amt * v_cbr)
                                 Cont_bal_amt,
                             (t.item_amt * v_pwr)
                                 EMPLOYEE_SHARE_PARTIAL,
                             (t.surcharge_amt * v_pwr)
                                 EMPLOYER_SHARE_PARTIAL,
                             (t.item_amt * v_pwr) + (t.surcharge_amt * v_pwr)
                                 Partial_cont_amt
                        FROM siebel.s_contact     x,
                             siebel.s_invoice_item t,
                             siebel.s_invoice     i,
                             siebel.s_org_ext     em
                       WHERE     x.con_cd = 'Member'
                             AND x.member_flg = 'Y'
                             AND x.row_id = t.person_id
                             AND t.invoice_id = i.row_id
                             AND t.x_account_id = i.accnt_id
                             AND i.accnt_id = em.row_id
                             AND t.type_cd = 'Success'
                             AND i.status_cd = 'Success'
                             -- and ((i.status_cd = 'Success' and i.row_id NOT LIKE '%-%-%')
                             -- OR  (i.status_cd in ('Success','Ready for Payment') and i.row_id like '%-%-%'))
                             AND x.soc_security_num = SOCIAL_SECURITY_NUMBER
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI cx
                                       WHERE     (   cx.EMPLOYER_NUMBER
                                                  || cx.MEM_SSN
                                                  || cx.ATC_YEAR
                                                  || LPAD (cx.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || x.soc_security_num
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cx.TYPE IN ('STRAY', 'DOUBLE')
                                             AND cX.STATUS NOT IN ('CANCELLED'))
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI_WKD cy
                                       WHERE     (   cy.EMPLOYER_NUMBER
                                                  || cy.MEM_SSN
                                                  || cy.ATC_YEAR
                                                  || LPAD (cy.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || x.soc_security_num
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cy.STATUS = 'OPEN'
                                             AND cy.STRAY_FLAG = 'S'
                                             AND cy.TYPE IN
                                                     ('DOUBLE',
                                                      'UNDER_PAYMENTSx',
                                                      'STRAY'))
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_COMPUTATION_SHEET_HD
                                             zz
                                       WHERE zz.SOC_SECURITY_NUM =
                                             x.soc_security_num)
                             AND t.row_id IN
                                     (  SELECT MIN (yyi.row_id)
                                          FROM siebel.s_invoice_item yyi
                                         WHERE     yyi.person_id IN
                                                       (SELECT row_id
                                                          FROM siebel.s_contact
                                                         WHERE     con_Cd =
                                                                   'Member'
                                                               AND soc_security_num =
                                                                   SOCIAL_SECURITY_NUMBER)
                                               AND yyi.type_cd = 'Success'
                                               AND EXISTS
                                                       (SELECT NULL
                                                          FROM siebel.s_invoice
                                                               siy
                                                         WHERE     siy.status_Cd =
                                                                   'Success'
                                                               AND yyi.invoice_id =
                                                                   siy.row_id)
                                      GROUP BY yyi.invoice_id)
                    GROUP BY i.row_id,
                             t.row_id,
                             x.row_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn,
                             i.x_rt_year,
                             i.x_rt_month,
                             x.last_name,
                             x.fst_name,
                             t.gross_amt,
                             t.item_amt,
                             t.surcharge_amt,
                             (t.item_amt * v_cbr),
                             (t.surcharge_amt * v_cbr),
                             (t.item_amt * v_pwr),
                             (t.surcharge_amt * v_pwr)
                    ORDER BY TO_NUMBER (
                                 i.x_rt_year || LPAD (i.x_rt_month, 2, 0)))
            LOOP
                -- v_mths_cont := v_mths_cont + 1;
                v_soc_security_num := i.soc_security_num;
                v_nrc := i.nrc;
                v_last_name := i.last_name;
                v_First_name := i.First_name;


                /*
                NAE for year of contribution
                */
                BEGIN
                    SELECT NAE, P_INT, MER
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM siebel.CX_SLD_SCALE
                     WHERE year = i.cont_Year;
                END;

                BEGIN
                    SELECT NAE
                      INTO x_curr_nae
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                BEGIN
                    SELECT NAE, MINPENSION
                      INTO v_contigency_nae, v_min_pen
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (SYSDATE, 'YYYY')) <
                   TO_NUMBER (i.cont_Year)
                THEN
                    v_index_ratio := 1;
                ELSE
                    IF NVL (v_nae_ctr, 0) > 0
                    THEN
                        v_index_ratio := NVL (x_curr_nae, 0) / v_nae_ctr;
                    ELSE
                        v_index_ratio := 0;
                    END IF;
                END IF;

                --monthly indexed contributions

                v_IMC := NVL (i.partial_cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions

                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --  To compute interest as at date claim processed
                -- x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||to_char(i.cont_Month)||i.cont_Year,'DDMMYYYY')) - 1);
                x :=
                    TRUNC (
                        MONTHS_BETWEEN (
                            SYSDATE,
                            TO_DATE (
                                   '01'
                                || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                || TO_CHAR (i.cont_year),
                                'DDMMYYYY')));

                -- interest computation

                v_int :=
                      (  NVL (i.partial_cont_amt, 0)
                       * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                    - NVL (i.partial_cont_amt, 0);
                --  v_int := (nvl(i.partial_cont_amt,0)* power(1 + nvl(v_int_rate,0)/(12*100),x))-nvl(i.partial_cont_amt,0);
                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont :=
                    NVL (v_total_cont, 0) + NVL (i.partial_cont_amt, 0);

                --Total Contributions
                total_amt_of_contri :=
                    NVL (total_amt_of_contri, 0) + NVL (i.Total_contri, 0);

                --Balance Amount Contributions
                balance_amt_of_contri :=
                    NVL (balance_amt_of_contri, 0) + NVL (i.Cont_bal_amt, 0);

                --Store Member Row_id
                mem_id := i.Member_id;

                SELECT COUNT (1)
                  INTO check_contri_tbl
                  FROM BAS_EXT.ATC_CONTRIBUTIONS
                 WHERE ROW_ID = i.item_id;

                /*
                Insert into RAW DATA INTO  PARTIAL_CONTRIB_WITHDRAWAL TABLE*/

                IF check_contri_tbl = 0
                THEN
                    INSERT INTO BAS_EXT.ATC_CONTRIBUTIONS
                         VALUES (i.item_id,
                                 SYSDATE,
                                 '0-1',
                                 SYSDATE,
                                 '0-1',
                                 i.Return_id,
                                 i.Member_id,
                                 i.ou_num,
                                 i.name,
                                 i.soc_security_num,
                                 i.nrc,
                                 i.cont_Year,
                                 i.cont_Month,
                                 i.last_name,
                                 i.First_name,
                                 i.Gross_wage,
                                 i.Employer_share,
                                 i.employee_share,
                                 i.Total_contri,
                                 i.EMPLOYEE_SHARE_BAL,
                                 i.EMPLOYER_SHARE_BAL,
                                 i.Cont_bal_amt,
                                 i.EMPLOYEE_SHARE_PARTIAL,
                                 i.EMPLOYER_SHARE_PARTIAL,
                                 i.Partial_cont_amt);
                END IF;


                SELECT COUNT (1)
                  INTO check_compu_sht_tbl
                  FROM BAS_EXT.ATC_COMPUTATION_SHEET_ITEM
                 WHERE ROW_ID = i.Return_id || '-' || i.Member_id;

                /*
                Insert into computation sheet details table
                */

                IF check_compu_sht_tbl = 0
                THEN
                    INSERT INTO BAS_EXT.ATC_COMPUTATION_SHEET_ITEM
                         VALUES (SUBSTR (i.soc_security_num, 1, 9),
                                 i.cont_year,
                                 LPAD (i.cont_month, 2, 0),
                                 i.EMPLOYEE_SHARE_PARTIAL,
                                 i.EMPLOYER_SHARE_PARTIAL,
                                 NVL (i.partial_cont_amt, 0),
                                 NVL (v_IMC, 0),
                                 NVL (v_int, 0),
                                 NVL (v_IMC, 0) + NVL (v_int, 0),
                                 SYSDATE,
                                 i.Return_id || '-' || i.Member_id);

                    /*
                    Update Member contributions in Main pension administration system
                    */
                    --         UPDATE

                    UPDATE Siebel.s_invoice_item xx
                       SET xx.LAST_UPD = SYSDATE,
                           xx.DB_LAST_UPD = SYSDATE,
                           xx.LAST_UPD_BY = '0-1',
                           xx.ITEM_AMT = i.EMPLOYEE_SHARE_BAL,
                           xx.SURCHARGE_AMT = i.EMPLOYER_SHARE_BAL,
                           xx.ELEMENT_ID = 'PRB',
                           xx.INS_CLAIM_ID = P_CLAIM_NUMBER
                     WHERE xx.row_id = i.item_id;
                END IF;
            END LOOP;
        -- COMMIT;
        END;

          --Get Correct Contribution count
          --Get Contributions Count
          SELECT COUNT (DISTINCT ii.person_id || ii.x_rt_year || ii.x_Rt_month)
            INTO v_mths_cont
            FROM siebel.s_invoice     si,
                 Siebel.s_invoice_item ii,
                 Siebel.s_org_ext     em
           WHERE     ii.invoice_id = si.row_id
                 AND ii.type_cd = 'Success'
                 AND si.status_Cd = 'Success'
                 AND em.row_id = si.accnt_id
                 AND ii.person_id = (SELECT row_id
                                       FROM siebel.s_contact sc
                                      WHERE sc.row_id = s_contact_row_id)
                 AND NOT EXISTS
                         (SELECT NULL
                            FROM BAS_EXT.ATC_MEM_CONTRI cx
                           WHERE     (   cx.EMPLOYER_NUMBER
                                      || cx.MEM_ID
                                      || cx.ATC_YEAR
                                      || LPAD (cx.ATC_MONTH, 2, 0)) =
                                     (   em.ou_num
                                      || s_contact_row_id
                                      || si.x_rt_year
                                      || LPAD (si.x_rt_month, 2, 0))
                                 AND cx.TYPE IN ('DOUBLE', 'STRAY')
                                 AND cX.STATUS NOT IN ('CANCELLED'))
                 AND NOT EXISTS
                         (SELECT NULL
                            FROM BAS_EXT.ATC_MEM_CONTRI_WKD cy
                           WHERE     (   cy.EMPLOYER_NUMBER
                                      || cy.MEM_ID
                                      || cy.ATC_YEAR
                                      || LPAD (cy.ATC_MONTH, 2, 0)) =
                                     (   em.ou_num
                                      || s_contact_row_id
                                      || si.x_rt_year
                                      || LPAD (si.x_rt_month, 2, 0))
                                 AND cy.STATUS = 'OPEN'
                                 AND cy.STRAY_FLAG = 'S'
                                 AND cy.TYPE IN
                                         ('DOUBLE', 'UNDER_PAYMENTSx', 'STRAY'))
        GROUP BY ii.person_id;


        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));


        SELECT SOCIAL_SECURITY_NUMBER
                   "Social_Security_Number",
               (SELECT sc.csn
                  FROM SIEBEL.s_contact sc
                 WHERE     sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND SOCIAL_SECURITY_NUMBER = sc.soc_security_num)
                   "NRC",
               (SELECT sc.FST_NAME
                  FROM SIEBEL.s_contact sc
                 WHERE     sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND SOCIAL_SECURITY_NUMBER = sc.soc_security_num)
                   "First_Name",
               (SELECT sc.LAST_NAME
                  FROM SIEBEL.s_contact sc
                 WHERE     sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND SOCIAL_SECURITY_NUMBER = sc.soc_security_num)
                   "Last_Name",
               ( (SELECT TO_NUMBER (
                             SUBSTR (
                                 (  MONTHS_BETWEEN (
                                        TRUNC (SYSDATE),
                                        TO_DATE (
                                            TO_CHAR (sc.birth_dt,
                                                     'DD-MON-YYYY'),
                                            'DD-MON-YYYY'))
                                  / 12),
                                 1,
                                 2))
                    FROM SIEBel.s_contact sc
                   WHERE     sc.con_cd = 'Member'
                         AND sc.member_flg = 'Y'
                         AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER))
                   "Age",
               total_amt_of_contri
                   Total_Contributions_Amount,
               NVL (v_mths_cont, 0)
                   Number_of_Contributions,
               NVL (v_total_cont, 0)
                   Partial_contributions_Amount,
               NVL (v_total_IMC, 0)
                   Partial_Indexed_Amount,
               NVL (v_total_int, 2)
                   Partial_Interest_Amount,
               NVL (v_index_amt, 0)
                   Index_Amount,
               NVL (v_lumpsum, 0)
                   Partial_Amount_Payable,
               NVL (balance_amt_of_contri, 0)
                   Balance_Contributions_Amount
          INTO Partial_Payment_Amount
          FROM DUAL;


        SELECT COUNT (1)
          INTO check_comp_hd_tbl
          FROM BAS_EXT.ATC_COMPUTATION_SHEET_HD
         WHERE ROW_ID = mem_id;

        --Insert into computation summary table
        IF check_comp_hd_tbl = 0
        THEN
            INSERT INTO BAS_EXT.ATC_COMPUTATION_SHEET_HD
                  SELECT mem_id                   ROW_ID,
                         SYSDATE                  CREATED,
                         '0-1'                    CREATED_BY,
                         SYSDATE                  LAST_UPDATED,
                         '0-1'                    LAST_UPDATED_BY,
                         P_CLAIM_NUMBER           CLAIM_NUMBER,
                         ATC_SOC_SECURITY_NUM     SOC_SECURITY_NUM,
                         'Paid'                   CLAIM_STATUS,
                         P_PAYMODE                PAY_MODE,
                         SUM (ATC_CONTR_MEM)      CONTR_MEM,
                         SUM (ATC_CONTR_EMP)      CONTR_EMP,
                         SUM (ATC_CONTR_AMT)      CONTR_AMT,
                         SUM (ATC_CONTR_IDX)      CONTR_IDX,
                         SUM (ATC_CONTR_INT)      CONTR_INT,
                         v_lumpsum                ELIGIBLE_AMT
                    --INTO ROW_ID,CREATED,CREATED_BY,LAST_UPDATED ,LAST_UPDATED_BY,CLAIM_NUMBER,SOC_SECURITY_NUM ,CLAIM_STATUS,PAY_MODE,CONTR_MEM,CONTR_EMP,CONTR_AMT,CONTR_IDX,CONTR_INT,ELIGIBLE_AMT
                    FROM BAS_EXT.ATC_COMPUTATION_SHEET_ITEM
                   WHERE ATC_SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER
                GROUP BY ATC_SOC_SECURITY_NUM;
        END IF;

        --  COMMIT;


        SELECT COUNT (1)
          INTO check_payments_tbl
          FROM BAS_EXT.ATC_PAYMENTS
         WHERE ROW_ID = mem_id;

        --mem_bank_account_number := '1234';
        -- mem_mobile_number := '1245';

        --Get Phone number
        SELECT CELL_PH_NUM
          INTO mem_mobile_number
          FROM SIEBEl.s_contact
         WHERE     soc_Security_num = SOCIAL_SECURITY_NUMBER
               AND con_cd = 'Member'
               AND Member_flg = 'Y';

        ---Check Bank Details
        SELECT COUNT (1)
          INTO check_bank_dets_tbl
          FROM BAS_EXT.ATC_BANK_DETAILS bd
         WHERE bd.mem_id = mem_id;

        IF check_bank_dets_tbl > 0
        THEN
            --            --Get Bank Details
            FOR c IN (SELECT ACCOUNT_NUMBER,
                             BANK_CODE,
                             SWIFT_CODE,
                             BANK_NAME,
                             TOWN,
                             BRANCH_NAME
                        INTO mem_bank_account_number,
                             mem_bank_code,
                             mem_swift_code,
                             mem_bank_name,
                             mem_bank_town,
                             mem_branch_name
                        FROM BAS_EXT.ATC_BANK_DETAILS bd
                       WHERE bd.SSN = SOCIAL_SECURITY_NUMBER)
            LOOP
                mem_bank_account_number := c.ACCOUNT_NUMBER;
                mem_bank_code := c.BANK_CODE;
                mem_swift_code := c.SWIFT_CODE;
                mem_bank_name := c.BANK_NAME;
                mem_bank_town := c.TOWN;
                mem_branch_name := c.BRANCH_NAME;
                EXIT;
            END LOOP;
        END IF;


        --SELECT* FROM  BAS_EXT.ATC_BANK_DETAILS bd

        --Get Mobile Money Details
        --  SELECT* FROM BAS_EXT.ATC_PAR_CONFIG WHERE TYPE='NPS_SORT_CODE'

        --SELECT* fROM BAS_EXT.ATC_BANK_DETAILS


        --SELECT substr(replace('+260971114715','+',''),1,5)  FROM DUAL


        --Check paymode and select appropriate account details to pay to
        IF P_PAYMODE = 'M'
        THEN
            v_payee_account_number := mem_mobile_number;

            --            IF (   SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
            --                   '26097'
            --                OR SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
            --                   '26077')
            --            THEN
            --                mem_bank_code := '009777';
            --                mem_swift_code := '009777';
            --                mem_bank_name := 'AIRTEL';
            --                mem_bank_town := 'LUSAKA';
            --                mem_branch_name := 'HEAD OFFICE';
            --            END IF;

            IF (   SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
                   '26096'
                OR SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
                   '26076')
            THEN
                mem_bank_code := '009666';
                mem_swift_code := '009666';
                mem_bank_name := 'MTN';
                mem_bank_town := 'LUSAKA';
                mem_branch_name := 'HEAD OFFICE';
            END IF;
        --            IF (SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) = '26095')
        --            THEN
        --                mem_bank_code := '00955';
        --                mem_swift_code := '00955';
        --                mem_bank_name := 'ZAMTEL';
        --                mem_bank_town := 'LUSAKA';
        --                mem_branch_name := 'HEAD OFFICE';
        --            END IF;
        ELSE
            v_payee_account_number := mem_bank_account_number;
        END IF;

        --mem_bank_account_number,mem_bank_code,mem_swift_code

        --        IF check_payments_tbl = 0
        --        THEN
        --            /*Insert into payment table payroll type*/
        --            INSERT INTO BAS_EXT.ATC_PAYMENTS
        --                 VALUES (mem_id,
        --                         SYSDATE,
        --                         '0-1',
        --                         SYSDATE,
        --                         '0-1',
        --                         P_CLAIM_NUMBER,
        --                         v_soc_security_num,
        --                         v_nrc,
        --                         v_last_name || ' ' || v_first_name,
        --                         'Ready for bank transfer',
        --                         mem_bank_code,
        --                         mem_swift_code,
        --                         v_payee_account_number,
        --                         v_lumpsum,
        --                         'Test run file01',
        --                         SYSDATE);
        --
        --            COMMIT;
        --        --v_lumpsum;
        --        END IF;


        --Register Claim
        --check ins claims table
        SELECT COUNT (1)
          INTO ins_claim_check
          FROM siebel.s_ins_claim sic
         WHERE sic.row_id = mem_id || '-' || 'clm';

        IF ins_claim_check = 0
        THEN
            --INsert into ins_claims table

            INSERT INTO SIEbel.s_ins_claim (ROW_ID,
                                            CREATED,
                                            CREATED_BY,
                                            LAST_UPD,
                                            LAST_UPD_BY,
                                            MODIFICATION_NUM,
                                            CONFLICT_ID,
                                            INSCLAIM_NUM,
                                            AMT_PAID_OTHRPLNS,
                                            AMT_WITHHELD,
                                            CEM_DUE_DT,
                                            CLM_RECEIVED_DT,
                                            DB_LAST_UPD,
                                            EXCH_DT,
                                            SALVG_TOTALRCVRY,
                                            BU_ID,
                                            CLAIM_SERV_LOC,
                                            CONDITION,
                                            CURCY_CD,
                                            DB_LAST_UPD_SRC,
                                            PR_CON_ID,
                                            PR_TERR_ID,
                                            REFERRAL_NUM,
                                            REVISION_NUM,
                                            SRV_REQ_ID,
                                            STATUS_CD,
                                            SUB_PARTY_CD,
                                            VISIT_TYPE_CD,
                                            XREF_POLICY,
                                            X_OWNER_NAME,
                                            X_NPS_OWNER_ID)
                SELECT sc.row_id || '-' || 'clm'             ROW_ID,
                       SYSDATE                               CREATED,
                       '0-1'                                 CREATED_BY,
                       SYSDATE                               LAST_UPD,
                       '0-1'                                 LAST_UPD_BY,
                       0                                     MODIFICATION_NUM,
                       0                                     CONFLICT_ID,
                       x.CLAIM_NUMBER                        INSCLAIM_NUM,
                       v_contigency_nae                      AMT_PAID_OTHRPLNS,
                       v_lumpsum                             AMT_WITHHELD,
                       SYSDATE                               CEM_DUE_DT,
                       SYSDATE                               CLM_RECEIVED_DT,
                       SYSDATE                               DB_LAST_UPD,
                       SYSDATE                               EXCH_DT,
                       x.CONTR_AMT                           SALVG_TOTALRCVRY,
                       '0-R9NH'                              BU_ID,
                       sc.fst_name || ' ' || sc.last_name    CLAIM_SERV_LOC,
                       x.CLAIM_STATUS                        CONDITION,
                       'ZMK'                                 CURCY_CD,
                       'PreRetirementBenefitSys'             DB_LAST_UPD_SRC,
                       sc.row_id                             PR_CON_ID,
                       '0-1'                                 PR_TERR_ID,
                       x.CONTR_IDX                           REFERRAL_NUM,
                       '0'                                   REVISION_NUM,
                       '0'                                   SRV_REQ_ID,
                       x.CLAIM_STATUS                        STATUS_CD,
                       '1-HUDF'                              SUB_PARTY_CD,
                       'PRB'                                 VISIT_TYPE_CD,
                       sc.csn                                XREF_POLICY,
                       'SADMIN'                              X_OWNER_NAME,
                       '0-1'                                 X_NPS_OWNER_ID
                  FROM BAS_EXT.ATC_COMPUTATION_SHEET_HD  x,
                       siebel.s_contact                  sc
                 WHERE     sc.row_id = x.row_id
                       AND sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END IF;


        --check ins claims_x table
        SELECT COUNT (1)
          INTO ins_claim_x_check
          FROM siebel.s_ins_claim_x six
         WHERE six.row_id = mem_id || '-' || 'clm';

        IF ins_claim_x_check = 0
        THEN
            --INsert into ins_claims_x table

            --Insert into ins_claim_x
            INSERT INTO siebel.s_ins_claim_x (ROW_ID,
                                              CREATED,
                                              CREATED_BY,
                                              LAST_UPD,
                                              LAST_UPD_BY,
                                              MODIFICATION_NUM,
                                              CONFLICT_ID,
                                              PAR_ROW_ID,
                                              ATTRIB_12,
                                              ATTRIB_14,
                                              ATTRIB_21,
                                              ATTRIB_31,
                                              ATTRIB_32,
                                              ATTRIB_33,
                                              DB_LAST_UPD,
                                              ATTRIB_46,
                                              DB_LAST_UPD_SRC)
                SELECT sc.row_id || '-' || 'clm'     ROW_ID,
                       SYSDATE                       CREATED,
                       '0-1'                         CREATED_BY,
                       SYSDATE                       LAST_UPD,
                       '0-1'                         LAST_UPD_BY,
                       '0'                           MODIFICATION_NUM,
                       '0'                           CONFLICT_ID,
                       sc.row_id || '-' || 'clm'     PAR_ROW_ID,
                       SYSDATE                       ATTRIB_12,
                       v_mths_cont                   ATTRIB_14,
                       v_total_int                   ATTRIB_21,
                       SYSDATE                       ATTRIB_31,
                       SYSDATE                       ATTRIB_32,
                       SYSDATE                       ATTRIB_33,
                       SYSDATE                       DB_LAST_UPD,
                       'SADMIN'                      ATTRIB_46,
                       'PreRetirementBenefitSys'     DB_LAST_UPD_SRC
                  FROM siebel.s_contact sc
                 WHERE     sc.soc_security_num = SOCIAL_SECURITY_NUMBER
                       AND sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y';
        END IF;


        --check  into Payee table

        SELECT COUNT (1)
          INTO s_payee_check
          FROM siebel.S_PAYEE sp
         WHERE sp.row_id = mem_id || '-' || 'py';

        IF s_payee_check = 0
        THEN
            --INsert into Payees table
            INSERT INTO siebel.S_PAYEE (ROW_ID,
                                        CREATED,
                                        CREATED_BY,
                                        LAST_UPD,
                                        LAST_UPD_BY,
                                        MODIFICATION_NUM,
                                        CONFLICT_ID,
                                        NAME,
                                        DB_LAST_UPD,
                                        BILLER_INTG_NUM,
                                        DB_LAST_UPD_SRC,
                                        EST_ENR_DLY_CD,
                                        GROUP_INTG_NUM,
                                        LOGO_URL,
                                        PAYMENT_URL,
                                        PHONE_NUM,
                                        PRES_MTHD_CD,
                                        RESTRICT_MSG,
                                        X_CLAIM_ID,
                                        X_DOB)
                SELECT sc.row_id || '-' || 'py'      ROW_ID,
                       SYSDATE                       CREATED,
                       '0-1'                         CREATED_BY,
                       SYSDATE                       LAST_UPD,
                       '0-1'                         LAST_UPD_BY,
                       0                             MODIFICATION_NUM,
                       0                             CONFLICT_ID,
                       sc.row_id || '-' || 'py'      NAME,
                       SYSDATE                       DB_LAST_UPD,
                       sc.fst_name                   BILLER_INTG_NUM,
                       'PreRetirementBenefitSys'     DB_LAST_UPD_SRC,
                       sc.PER_TITLE                  EST_ENR_DLY_CD,
                       sc.last_name                  GROUP_INTG_NUM,
                       sc.soc_Security_num           LOGO_URL,
                       sc.soc_Security_num           PAYMENT_URL,
                       sc.CELL_PH_NUM                PHONE_NUM,
                       sc.csn                        PRES_MTHD_CD,
                       sc.csn                        RESTRICT_MSG,
                       sc.row_id || '-' || 'clm'     X_CLAIM_ID,
                       sc.birth_dt                   X_DOB
                  FROM Siebel.s_contact sc
                 WHERE     sc.soc_Security_num = SOCIAL_SECURITY_NUMBER
                       AND sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y';
        END IF;


        SELECT COUNT (1)
          INTO check_pay_meth_tbl
          FROM siebel.s_pay_method
         WHERE row_id = mem_id || '-' || 'pm';


        IF check_pay_meth_tbl <= 0
        THEN
            INSERT INTO siebel.s_pay_method
                 VALUES (mem_id || '-' || 'pm',
                         SYSDATE,
                         '0-1',
                         SYSDATE,
                         '0-1',
                         0,
                         0,
                         'Active',
                         'EFT',
                         SYSDATE,
                         SYSDATE,
                         NULL,
                         NULL,
                         'N',
                         NULL,
                         NULL,
                         NULL,
                         v_payee_account_number,
                         NULL,
                         mem_branch_name,
                         mem_id || '-' || 'py',
                         NULL,
                         NULL,
                         NULL,
                         'Pre Retirement Benefit Sys',
                         NULL,
                         NULL,
                         NULL,
                         mem_bank_name,
                         NULL,
                         NULL,
                         v_payee_account_number,
                         NULL,
                         NULL,
                         mem_bank_name,
                         NULL,
                         NULL,
                         mem_branch_name,
                         mem_id,
                         mem_id || '-' || 'clm',
                         mem_bank_code,
                         SOCIAL_SECURITY_NUMBER,
                         mem_bank_code,
                         mem_bank_town,
                         'ZMW',
                         mem_swift_code,
                         NULL,
                         v_payee_account_number);
        END IF;


        SELECT COUNT (1)
          INTO check_ins_clm_elm_tbl
          FROM SIEBEL.S_INSCLM_ELMNT el
         WHERE el.row_id = mem_id || '-' || 'elm';

        --Check  S_INSCLM_ELMNT table
        IF check_ins_clm_elm_tbl = 0
        THEN
            INSERT INTO SIEBEL.S_INSCLM_ELMNT (ROW_ID,
                                               CREATED,
                                               CREATED_BY,
                                               LAST_UPD,
                                               LAST_UPD_BY,
                                               MODIFICATION_NUM,
                                               CONFLICT_ID,
                                               INSCLM_ID,
                                               SEQ_NUM,
                                               TYPE_CD,
                                               ASGN_DT,
                                               TOT_COV_LMT_AMT,
                                               CLAIMANT_REF,
                                               LIMIT,
                                               STATUS_CD,
                                               X_MEMBER_ID,
                                               X_BEN_ID,
                                               X_PAY_METHOD_ID,
                                               X_PAYEE_ID)
                (SELECT mem_id || '-' || 'elm'     ROW_ID,
                        SYSDATE                    CREATED,
                        '0-1'                      CREATED_BY,
                        SYSDATE                    LAST_UPD,
                        '0-1'                      LAST_UPD_BY,
                        '0'                        MODIFICATION_NUM,
                        '0'                        CONFLICT_ID,
                        mem_id || '-' || 'clm'     INSCLM_ID,
                        SOCIAL_SECURITY_NUMBER     SEQ_NUM,
                        'Coverage'                 TYPE_CD,
                        SYSDATE                    ASGN_DT,
                        v_lumpsum                  TOT_COV_LMT_AMT,
                        'HEAD OFFICE'              CLAIMANT_REF,
                        'PRB'                      LIMIT,
                        'Ready for Payment'        STATUS_CD,
                        mem_id                     X_MEMBER_ID,
                        mem_id                     X_BEN_ID,
                        mem_id || '-' || 'pm'      X_PAY_METHOD_ID,
                        mem_id || '-' || 'py'      X_PAYEE_ID
                   FROM DUAL);
        END IF;

        --Check claim_xm table
        SELECT COUNT (1)
          INTO check_xm_tbl
          FROM siebel.s_ins_claim_xm xm
         WHERE xm.row_id = mem_id || '-' || 'cxm';

        IF check_xm_tbl = 0
        THEN
            --insert into ins_claim_xm table
            INSERT INTO siebel.s_ins_claim_xm (ROW_ID,
                                               CREATED,
                                               CREATED_BY,
                                               LAST_UPD,
                                               LAST_UPD_BY,
                                               MODIFICATION_NUM,
                                               CONFLICT_ID,
                                               PAR_ROW_ID,
                                               NAME,
                                               TYPE,
                                               ATTRIB_11,
                                               ATTRIB_25,
                                               ATTRIB_26,
                                               ATTRIB_30,
                                               DB_LAST_UPD,
                                               ATTRIB_02,
                                               ATTRIB_04,
                                               ATTRIB_05,
                                               ATTRIB_34,
                                               ATTRIB_37,
                                               DB_LAST_UPD_SRC,
                                               X_PAYEE_ID)
                SELECT mem_id || '-' || 'cxm'        ROW_ID,
                       SYSDATE                       CREATED,
                       '0-1'                         CREATED_BY,
                       SYSDATE                       LAST_UPD,
                       '0-1'                         LAST_UPD_BY,
                       '0'                           MODIFICATION_NUM,
                       '0'                           CONFLICT_ID,
                       mem_id || '-' || 'clm'        PAR_ROW_ID,
                       mem_id || '-' || 'cxm'        NAME,
                       'Pension'                     TYPE,
                       'Y'                           ATTRIB_11,
                       v_lumpsum                     ATTRIB_25,
                       SYSDATE                       ATTRIB_26,
                       SYSDATE                       ATTRIB_30,
                       SYSDATE                       DB_LAST_UPD,
                       'Paid'                        ATTRIB_02,
                       mem_id || '-' || 'pm'         ATTRIB_04,
                       mem_id                        ATTRIB_05,
                       'HEAD OFFICE'                 ATTRIB_34,
                       'PRB'                         ATTRIB_37,
                       'PreRetirementBenefitSys'     DB_LAST_UPD_SRC,
                       mem_id || '-' || 'py'         X_PAYEE_ID
                  FROM DUAL;
        END IF;

        ----Generate Bank File (MT101) and Post to OFS Staging Table
        -- SIEBEL.CREATE_BANK_FILE_ATC_MEM (mem_id);

        COMMIT;

        PIPE ROW (Partial_Payment_Amount);
        RETURN;
    -- END MEMBER_ATC_COMPUTATION;
    END MEMBER_ATC_COMPUTATION;

    FUNCTION MEMBER_BANK_DETAILS (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE,
        p_BANK_NAME              VARCHAR2,
        p_swiftcode              VARCHAR2,
        p_branch_name            VARCHAR2,
        p_brachcode              VARCHAR2,
        p_account_number         VARCHAR2)
        RETURN MEMBER_BANK_DETAILS_TABLE
        PIPELINED
    IS
        --This command enables execution of DML commands such ie(INSERT,UPDATE)
        PRAGMA AUTONOMOUS_TRANSACTION;
        check_bank_acc_tbl     NUMBER;
        Bank_account_Details   MEMBER_BANK_DETAILS_RECORD;
        mem_id                 VARCHAR (50);
    BEGIN
        --Get member row_id
        SELECT sc.row_id
          INTO mem_id
          FROM siebel.s_contact sc
         WHERE     sc.soc_security_num = SOCIAL_SECURITY_NUMBER
               AND sc.con_cd = 'Member'
               AND sc.Member_flg = 'Y';

        SELECT COUNT (1)
          INTO check_bank_acc_tbl
          FROM siebel.s_pay_method
         WHERE row_id = mem_id || '-' || 'pm';

        IF check_bank_acc_tbl <= 0
        THEN
            INSERT INTO siebel.s_pay_method
                 VALUES (mem_id || '-' || 'pm',
                         SYSDATE,
                         '0-1',
                         SYSDATE,
                         '0-1',
                         0,
                         0,
                         'Active',
                         'EFT',
                         SYSDATE,
                         SYSDATE,
                         NULL,
                         NULL,
                         'N',
                         NULL,
                         NULL,
                         NULL,
                         p_account_number,
                         NULL,
                         p_branch_name,
                         mem_id || '-' || 'py',
                         NULL,
                         NULL,
                         NULL,
                         'Pre Retirement Benefit Sys',
                         NULL,
                         NULL,
                         NULL,
                         p_branch_name,
                         NULL,
                         NULL,
                         p_account_number,
                         NULL,
                         NULL,
                         p_BANK_NAME,
                         NULL,
                         NULL,
                         p_branch_name,
                         mem_id,
                         mem_id || '-' || 'clm',
                         p_brachcode,
                         SOCIAL_SECURITY_NUMBER,
                         p_brachcode,
                         p_branch_name,
                         'ZMW',
                         p_swiftcode,
                         NULL,
                         p_account_number);
        END IF;

        COMMIT;

        SELECT    SOCIAL_SECURITY_NUMBER
               || ' '
               || p_BANK_NAME
               || '  '
               || p_branch_name
               || ' '
               || p_brachcode
               || ' '
               || p_swiftcode
               || ' '
               || p_account_number
               || 'Bank Details Added Successfully  '
          INTO Bank_account_Details
          FROM DUAL;

        PIPE ROW (Bank_account_Details);
        RETURN;
    --END MEMBER_BANK_DETAILS;

    END;

    --start here

    FUNCTION MEMBER_ATC_COMPUTXN_SHT (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE,
        Claim_Number             VARCHAR2)
        RETURN MEMBER_ATC_COMPUTXN_SHT_TBL
        PIPELINED
    IS
        mem_computa_sht               MEMBER_ATC_COMPUTXN_SHT_REC;
        First_Name_v                  SIEBEL.s_contact.fst_name%TYPE;
        Last_Name_v                   SIEBEL.s_contact.Last_name%TYPE;
        Mem_id_v                      SIEBEL.s_contact.row_id%TYPE;
        Address_v                     VARCHAR (500);
        Age_v                         NUMBER;
        Date_of_Birth_v               SIEBEL.s_contact.birth_dt%TYPE;
        Claim_Number_v                BAS_EXT.ATC_COMPUTATION_SHEET_HD.CLAIM_NUMBER%TYPE;
        Claim_Status_v                BAS_EXT.ATC_COMPUTATION_SHEET_HD.CLAIM_STATUS%TYPE;
        Pay_Mode_v                    BAS_EXT.ATC_COMPUTATION_SHEET_HD.PAY_MODE%TYPE;
        Total_Contributions_v         BAS_EXT.ATC_COMPUTATION_SHEET_HD.CONTR_AMT%TYPE;
        Total_Indexed_amount_v        BAS_EXT.ATC_COMPUTATION_SHEET_HD.CONTR_IDX%TYPE;
        Total_Interest_v              BAS_EXT.ATC_COMPUTATION_SHEET_HD.CONTR_INT%TYPE;
        Lump_Sum_v                    BAS_EXT.ATC_COMPUTATION_SHEET_HD.ELIGIBLE_AMT%TYPE;
        Date_Of_Claim_v               BAS_EXT.ATC_COMPUTATION_SHEET_HD.CREATED%TYPE;
        Benefit_Type_v                VARCHAR (100);
        Claim_Type_v                  VARCHAR2 (100);
        Claim_Code_v                  VARCHAR2 (100);
        NRC_v                         SIEBEL.s_contact.csn%TYPE;
        SSN_v                         BAS_EXT.ATC_COMPUTATION_SHEET_ITEM.ATC_SOC_SECURITY_NUM%TYPE;
        Period_v                      VARCHAR (100);
        Employee_Amount_v             BAS_EXT.ATC_COMPUTATION_SHEET_ITEM.ATC_CONTR_MEM%TYPE;
        Employer_Amount_v             BAS_EXT.ATC_COMPUTATION_SHEET_ITEM.ATC_CONTR_EMP%TYPE;
        Contributions_v               BAS_EXT.ATC_COMPUTATION_SHEET_ITEM.ATC_CONTR_AMT%TYPE;
        Indexed_Amount_v              BAS_EXT.ATC_COMPUTATION_SHEET_ITEM.ATC_CONTR_IDX%TYPE;
        Interest_Amount_v             BAS_EXT.ATC_COMPUTATION_SHEET_ITEM.ATC_CONTR_INT%TYPE;
        Revalued_Amount_v             BAS_EXT.ATC_COMPUTATION_SHEET_ITEM.ATC_LINE_TOTAL%TYPE;
        National_Average_Earnings_v   NUMBER (22, 7);
        Contributions_Count_v         NUMBER (22, 7);
        claim_type_check              VARCHAR2 (100);
    BEGIN
        SELECT VISIT_TYPE_CD
          INTO claim_type_check
          FROM siebel.s_ins_claim
         WHERE INSCLAIM_NUM = Claim_Number;

        IF claim_type_check = 'PRBA'
        THEN
            SELECT COUNT (DISTINCT x.ATC_YEAR || LPAD (x.ATC_MONTH, 2, 0))
              INTO Contributions_Count_v
              FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_ITEM  X,
                   BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD    y,
                   Siebel.s_ins_claim                      sic
             WHERE     x.ATC_SOC_SECURITY_NUM = y.SOC_SECURITY_NUM
                   AND y.CLAIM_NUMBER = Claim_Number
                   AND x.ATC_SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER
                   AND sic.INSCLAIM_NUM = y.CLAIM_NUMBER
                   AND sic.VISIT_TYPE_CD = 'PRBA';
        END IF;

        IF claim_type_check = 'PRB'
        THEN
            SELECT COUNT (DISTINCT x.ATC_YEAR || LPAD (x.ATC_MONTH, 2, 0))
              INTO Contributions_Count_v
              FROM BAS_EXT.ATC_COMPUTATION_SHEET_ITEM  X,
                   BAS_EXT.ATC_COMPUTATION_SHEET_HD    y,
                   Siebel.s_ins_claim                  sic
             WHERE     x.ATC_SOC_SECURITY_NUM = y.SOC_SECURITY_NUM
                   AND y.CLAIM_NUMBER = Claim_Number
                   AND x.ATC_SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER
                   AND sic.INSCLAIM_NUM = y.CLAIM_NUMBER
                   AND sic.VISIT_TYPE_CD = 'PRB';
        END IF;



        FOR I
            IN (SELECT *
                  FROM ( (SELECT sc.fst_name
                                     "First_Name",
                                 sc.Last_name
                                     "Last_Name",
                                 sc.row_id
                                     "Mem_id",
                                 (SELECT    ADDR
                                         || ' '
                                         || ADDR_LINE_3
                                         || ' '
                                         || CITY
                                    FROM SIEBEL.S_ADDR_PER addr
                                   WHERE addr.row_id = sc.PR_PER_ADDR_ID)
                                     "Address",
                                 TO_NUMBER (
                                     SUBSTR (
                                         (  MONTHS_BETWEEN (
                                                TRUNC (SYSDATE),
                                                TO_DATE (
                                                    TO_CHAR (sc.birth_dt,
                                                             'DD-MON-YYYY'),
                                                    'DD-MON-YYYY'))
                                          / 12),
                                         1,
                                         2))
                                     "Age",
                                 sc.birth_dt
                                     "Date_of_Birth",
                                 y.CLAIM_NUMBER
                                     "Claim_Number",
                                 y.CLAIM_STATUS
                                     "Claim_Status",
                                 CASE
                                     WHEN y.PAY_MODE = 'M'
                                     THEN
                                         'Mobile_Money'
                                     ELSE
                                         'Bank_EFT'
                                 END
                                     "Pay_Mode",
                                 ROUND (y.CONTR_AMT, 2)
                                     "Total_Contributions",
                                 ROUND (y.CONTR_IDX, 2)
                                     "Total_Indexed_amount",
                                 ROUND (y.CONTR_INT, 2)
                                     "Total_Interest",
                                 ROUND (y.ELIGIBLE_AMT, 2)
                                     "Lump_Sum",
                                 y.CREATED
                                     "Date_Of_Claim",
                                 'Pre Retirement Benefit'
                                     "Benefit_Type",
                                 'PRB'
                                     "Claim_Code",
                                 sc.csn
                                     "NRC",
                                 x.ATC_SOC_SECURITY_NUM
                                     "SSN",
                                 TO_CHAR (
                                        x.ATC_YEAR
                                     || '/'
                                     || LPAD (x.ATC_MONTH, 2, 0))
                                     "Period",
                                 ROUND (x.ATC_CONTR_MEM, 2)
                                     "Employee_Amount",
                                 ROUND (x.ATC_CONTR_EMP, 2)
                                     "Employer_Amount",
                                 ROUND (x.ATC_CONTR_AMT, 2)
                                     "Contributions",
                                 ROUND (x.ATC_CONTR_IDX, 2)
                                     "Indexed_Amount",
                                 ROUND (x.ATC_CONTR_INT, 2)
                                     "Interest_Amount",
                                 ROUND (x.ATC_LINE_TOTAL, 2)
                                     "Revalued_Amount",
                                 (SELECT NAE
                                    FROM siebel.CX_SLD_SCALE
                                   WHERE year =
                                         TO_NUMBER (
                                             TO_CHAR (
                                                 TO_CHAR (SYSDATE, 'YYYY'))))
                                     "National_Average_Earnings"
                            FROM BAS_EXT.ATC_COMPUTATION_SHEET_ITEM  X,
                                 siebel.s_contact                    sc,
                                 BAS_EXT.ATC_COMPUTATION_SHEET_HD    y
                           WHERE     x.ATC_SOC_SECURITY_NUM =
                                     SOCIAL_SECURITY_NUMBER
                                 --    x.ATC_SOC_SECURITY_NUM = '100396788'
                                 AND sc.con_cd = 'Member'
                                 AND sc.Member_flg = 'Y'
                                 AND sc.soc_security_num NOT LIKE '%P'
                                 AND sc.soc_Security_num =
                                     x.ATC_SOC_SECURITY_NUM
                                 AND y.SOC_SECURITY_NUM =
                                     x.ATC_SOC_SECURITY_NUM)
                        UNION
                        (SELECT sc.fst_name
                                    "First_Name",
                                sc.Last_name
                                    "Last_Name",
                                sc.row_id
                                    "Mem_id",
                                (SELECT    ADDR
                                        || ' '
                                        || ADDR_LINE_3
                                        || ' '
                                        || CITY
                                   FROM SIEBEL.S_ADDR_PER addr
                                  WHERE addr.row_id = sc.PR_PER_ADDR_ID)
                                    "Address",
                                TO_NUMBER (
                                    SUBSTR (
                                        (  MONTHS_BETWEEN (
                                               TRUNC (SYSDATE),
                                               TO_DATE (
                                                   TO_CHAR (sc.birth_dt,
                                                            'DD-MON-YYYY'),
                                                   'DD-MON-YYYY'))
                                         / 12),
                                        1,
                                        2))
                                    "Age",
                                sc.birth_dt
                                    "Date_of_Birth",
                                y.CLAIM_NUMBER
                                    "Claim_Number",
                                y.CLAIM_STATUS
                                    "Claim_Status",
                                CASE
                                    WHEN y.PAY_MODE = 'M' THEN 'Mobile_Money'
                                    ELSE 'Bank_EFT'
                                END
                                    "Pay_Mode",
                                ROUND (y.CONTR_AMT, 2)
                                    "Total_Contributions",
                                ROUND (y.CONTR_IDX, 2)
                                    "Total_Indexed_amount",
                                ROUND (y.CONTR_INT, 2)
                                    "Total_Interest",
                                ROUND (y.ELIGIBLE_AMT, 2)
                                    "Lump_Sum",
                                y.CREATED
                                    "Date_Of_Claim",
                                'Pre Retirement Benefit Underpayment'
                                    "Benefit_Type",
                                'PRBA'
                                    "Claim_Code",
                                sc.csn
                                    "NRC",
                                x.ATC_SOC_SECURITY_NUM
                                    "SSN",
                                TO_CHAR (
                                       x.ATC_YEAR
                                    || '/'
                                    || LPAD (x.ATC_MONTH, 2, 0))
                                    "Period",
                                ROUND (x.ATC_CONTR_MEM, 2)
                                    "Employee_Amount",
                                ROUND (x.ATC_CONTR_EMP, 2)
                                    "Employer_Amount",
                                ROUND (x.ATC_CONTR_AMT, 2)
                                    "Contributions",
                                ROUND (x.ATC_CONTR_IDX, 2)
                                    "Indexed_Amount",
                                ROUND (x.ATC_CONTR_INT, 2)
                                    "Interest_Amount",
                                ROUND (x.ATC_LINE_TOTAL, 2)
                                    "Revalued_Amount",
                                (SELECT NAE
                                   FROM siebel.CX_SLD_SCALE
                                  WHERE year =
                                        TO_NUMBER (
                                            TO_CHAR (
                                                TO_CHAR (SYSDATE, 'YYYY'))))
                                    "National_Average_Earnings"
                           FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_ITEM  X,
                                siebel.s_contact                        sc,
                                BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD    y
                          WHERE     x.ATC_SOC_SECURITY_NUM =
                                    SOCIAL_SECURITY_NUMBER
                                --    x.ATC_SOC_SECURITY_NUM = '100396788'
                                AND sc.con_cd = 'Member'
                                AND sc.Member_flg = 'Y'
                                AND sc.soc_security_num NOT LIKE '%P'
                                AND sc.soc_Security_num =
                                    x.ATC_SOC_SECURITY_NUM
                                AND y.SOC_SECURITY_NUM =
                                    x.ATC_SOC_SECURITY_NUM)) AB
                 WHERE AB."Claim_Number" = Claim_Number)
        LOOP
            First_Name_v := I."First_Name";
            Last_Name_v := I."Last_Name";
            Mem_id_v := I."Mem_id";
            Address_v := I."Address";
            Age_v := I."Age";
            Date_of_Birth_v := I."Date_of_Birth";
            Claim_Number_v := I."Claim_Number";
            Claim_Status_v := I."Claim_Status";
            Pay_Mode_v := I."Pay_Mode";
            Total_Contributions_v := I."Total_Contributions";
            Total_Indexed_amount_v := I."Total_Indexed_amount";
            Total_Interest_v := I."Total_Interest";
            Lump_Sum_v := I."Lump_Sum";
            Date_Of_Claim_v := I."Date_Of_Claim";
            Benefit_Type_v := I."Benefit_Type";
            Claim_Code_v := I."Claim_Code";
            NRC_v := I."NRC";
            SSN_v := I."SSN";
            Period_v := I."Period";
            Employee_Amount_v := I."Employee_Amount";
            Employer_Amount_v := I."Employer_Amount";
            Contributions_v := I."Contributions";
            Indexed_Amount_v := I."Indexed_Amount";
            Interest_Amount_v := I."Interest_Amount";
            Revalued_Amount_v := I."Revalued_Amount";
            National_Average_Earnings_v := I."National_Average_Earnings";



            SELECT First_Name_v,
                   Last_Name_v,
                   Mem_id_v,
                   Address_v,
                   Age_v,
                   Date_of_Birth_v,
                   Claim_Number_v,
                   Claim_Status_v,
                   Pay_Mode_v,
                   Total_Contributions_v,
                   Total_Indexed_amount_v,
                   Total_Interest_v,
                   Lump_Sum_v,
                   Date_Of_Claim_v,
                   Benefit_Type_v,
                   Claim_Code_v,
                   NRC_v,
                   SSN_v,
                   Period_v,
                   Employee_Amount_v,
                   Employer_Amount_v,
                   Contributions_v,
                   Indexed_Amount_v,
                   Interest_Amount_v,
                   Revalued_Amount_v,
                   National_Average_Earnings_v,
                   Contributions_Count_v
              INTO mem_computa_sht
              FROM DUAL;

            PIPE ROW (mem_computa_sht);
        END LOOP;

        RETURN;
    END MEMBER_ATC_COMPUTXN_SHT;

    FUNCTION MEMBER_ATC_STATEMENT (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE,
        P_FROM_DT                DATE,
        P_to_DT                  DATE)
        RETURN MEMBER_ATC_STATMNT_TBL
        PIPELINED
    IS
        CURSOR MEM_STATMNT IS
            (SELECT x.first_name || ' ' || x.last_name
                        "Full_name",
                    x.employer_name
                        "Employer_Name",
                    x.EMPLOYER_NUMBER
                        "Employer_Number",
                    (SELECT ADDR || ' ' || ADDR_LINE_3 || ' ' || CITY
                       FROM SIEBEL.S_ADDR_PER addr
                      WHERE addr.row_id = sc.PR_PER_ADDR_ID)
                        "Address",
                    sc.csn
                        "NRC",
                    sc.soc_security_num
                        "Social_Security_Number",
                    (x.CONT_YEAR || '/' || LPAD (x.cont_month, 2, 0))
                        "Period",
                    x.EMPLOYEE_SHARE
                        "Employee_Contribution",
                    x.EMPLOYER_SHARE
                        "Employer_Contribution",
                    x.EMPLOYEE_SHARE_BAL
                        "Employee_Balance",
                    x.EMPLOYER_SHARE_BAL
                        "Employer_Balance",
                    x.TOT_CONTRIBUTIONS
                        "Initial_Amount",
                    x.PARTIAL_CONT_AMT
                        "Withdrawn_Amount",
                    x.TOT_EMPLOYEE_BAL
                        "Balance",
                    (SELECT DISTINCT TYPE
                       FROM BAS_EXT.ATC_MEM_CONTRI_WKD X
                      WHERE     x.STATUS = 'OPEN'
                            AND TYPE = 'UNDER_PAYMENTS'
                            AND (x.ATC_YEAR || LPAD (x.ATC_MONTH, 2, 0)) =
                                (x.CONT_YEAR || LPAD (x.cont_month, 2, 0)))
                        "Flag",
                    (SELECT MINPENSION * 2
                       FROM siebel.CX_SLD_SCALE x
                      WHERE x.YEAR = x.CONT_YEAR)
                        "Ceiling_Amount"
               FROM BAS_EXT.ATC_CONTRIBUTIONS x, siebel.s_contact sc
              WHERE     sc.con_cd = 'Member'
                    AND sc.Member_flg = 'Y'
                    AND sc.soc_Security_num = x.SOC_SECURITY_NUM
                    AND sc.soc_security_num NOT LIKE '%P'
                    AND sc.soc_Security_num = SOCIAL_SECURITY_NUMBER
                    AND TO_NUMBER (x.CONT_YEAR || LPAD (x.cont_month, 2, 0)) BETWEEN TO_NUMBER (
                                                                                            (EXTRACT (
                                                                                                 YEAR FROM P_FRom_DT))
                                                                                         || LPAD (
                                                                                                (EXTRACT (
                                                                                                     MONTH FROM p_from_DT)),
                                                                                                2,
                                                                                                0))
                                                                                 AND TO_NUMBER (
                                                                                            (EXTRACT (
                                                                                                 YEAR FROM P_to_DT))
                                                                                         || LPAD (
                                                                                                (EXTRACT (
                                                                                                     MONTH FROM P_to_DT)),
                                                                                                2,
                                                                                                0))
             UNION
             SELECT sc.fst_name || ' ' || sc.last_name
                        "Full_Name",
                    og.name
                        "Employer_Name",
                    og.ou_num
                        "Employer_Number",
                    (SELECT ADDR || ' ' || ADDR_LINE_3 || ' ' || CITY
                       FROM SIEBEL.S_ADDR_PER addr
                      WHERE addr.row_id = sc.PR_PER_ADDR_ID)
                        "Address",
                    sc.csn
                        "NRC",
                    sc.soc_security_num
                        "Social_Security_Number",
                    (ii.x_rt_YEAR || '/' || LPAD (ii.x_rt_month, 2, 0))
                        "Period",
                    NVL (ii.item_amt, 0)
                        "Employee_Contribution",
                    NVL (ii.SURCHARGE_AMT, 0)
                        "Employer_Contribution",
                    0
                        "Employee_Balance",
                    0
                        "Employer_Balance",
                    (NVL (ii.SURCHARGE_AMT, 0) + NVL (ii.item_amt, 0))
                        "Initial_Amount",
                    0
                        "Withdrawn_Amount",
                    (NVL (ii.SURCHARGE_AMT, 0) + NVL (ii.item_amt, 0))
                        "Balance",
                    (SELECT DISTINCT TYPE
                       FROM BAS_EXT.ATC_MEM_CONTRI_WKD X
                      WHERE     x.STATUS = 'OPEN'
                            AND TYPE = 'UNDER_PAYMENTS'
                            AND (x.ATC_YEAR || LPAD (x.ATC_MONTH, 2, 0)) =
                                (ii.x_rt_YEAR || LPAD (ii.x_rt_month, 2, 0)))
                        "Flag",
                    (SELECT MINPENSION * 2
                       FROM siebel.CX_SLD_SCALE x
                      WHERE x.YEAR = ii.x_rt_YEAR)
                        "Ceiling_Amount"
               FROM siebel.s_invoice       si,
                    siebel.s_invoice_item  ii,
                    siebel.s_contact       sc,
                    siebel.s_org_ext       og
              WHERE     si.accnt_id = og.row_id
                    AND si.row_id = ii.invoice_id
                    AND ii.person_id = sc.row_id
                    AND sc.con_cd = 'Member'
                    AND si.status_cd = 'Success'
                    AND ii.type_cd = 'Success'
                    AND sc.Member_flg = 'Y'
                    AND sc.soc_security_num NOT LIKE '%P'
                    AND sc.soc_Security_num = SOCIAL_SECURITY_NUMBER
                    AND TO_NUMBER (
                            ii.x_rt_YEAR || LPAD (ii.x_rt_month, 2, 0)) BETWEEN TO_NUMBER (
                                                                                       (EXTRACT (
                                                                                            YEAR FROM P_FRom_DT))
                                                                                    || LPAD (
                                                                                           (EXTRACT (
                                                                                                MONTH FROM p_from_DT)),
                                                                                           2,
                                                                                           0))
                                                                            AND TO_NUMBER (
                                                                                       (EXTRACT (
                                                                                            YEAR FROM P_to_DT))
                                                                                    || LPAD (
                                                                                           (EXTRACT (
                                                                                                MONTH FROM P_to_DT)),
                                                                                           2,
                                                                                           0))
                    AND NOT EXISTS
                            (SELECT NULL
                               FROM BAS_EXT.ATC_CONTRIBUTIONS x
                              WHERE x.row_id = ii.row_id)       --  order by 1
                                                         )
            ORDER BY 7 ASC;
    BEGIN
        FOR RECORD IN MEM_STATMNT
        LOOP
            PIPE ROW (RECORD);
        END LOOP;
    END MEMBER_ATC_STATEMENT;

    FUNCTION LIST_BANKS
        RETURN LIST_BANKS_TBL
        PIPELINED
    IS
        CURSOR BANK_LIST IS
              SELECT val           Branch_Code,
                     DESC_TEXT     Bank_name,
                     High          Town,
                     low           Branch_name,
                     SUB_TYPE      Swift_code
                FROM siebel.s_lst_of_val
               WHERE     TYPE = 'NPS_BANK_CODE'
                     AND val IS NOT NULL
                     AND LENGTH (val) = 6
                     AND DESC_TEXT IN (SELECT * FROM BAS_EXT.ATC_BANK_LIST)
                     AND SUB_TYPE IS NOT NULL
                     AND DESC_TEXT IS NOT NULL
                     AND ACTIVE_FLG = 'Y'
                     AND low IS NOT NULL
            -- AND TRANSLATE_FLG = 'Y'
            ORDER BY 2, 4;
    BEGIN
        FOR RECORD IN BANK_LIST
        LOOP
            PIPE ROW (RECORD);
        END LOOP;
    END LIST_BANKS;

    FUNCTION MEM_BANK_DETAILS (
        SOcial_Security_Number   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_BANK_DETAILS_TBL
        PIPELINED
    IS
        CURSOR MEM_BANK IS
            (SELECT sc.row_id              mem_id,
                    sc.CELL_PH_NUM         Phone_number,
                    sc.fst_name            FIRST_NAME,
                    sc.LAST_NAME           LAST_NAME,
                    sc.csn                 NRC,
                    sc.soc_Security_num    SSN,
                    (CASE
                         WHEN (   SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26097'
                               OR SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26077')
                         THEN
                             '009777'
                         WHEN (   SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26096'
                               OR SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26076')
                         THEN
                             '009666'
                     --                         WHEN (   SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                     --                                          1,
                     --                                          5) =
                     --                                  '26095'
                     --                               OR SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                     --                                          1,
                     --                                          5) =
                     --                                  '26095')
                     --                         THEN
                     --                             '00955'
                     END)                  mobile_sort_code,
                    (CASE
                         WHEN (   SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26097'
                               OR SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26077')
                         THEN
                             'AIRTEL'
                         WHEN (   SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26096'
                               OR SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                                          1,
                                          5) =
                                  '26076')
                         THEN
                             'MTN'
                     --                         WHEN (   SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                     --                                          1,
                     --                                          5) =
                     --                                  '26095'
                     --                               OR SUBSTR (REPLACE (sc.CELL_PH_NUM, '+', ''),
                     --                                          1,
                     --                                          5) =
                     --                                  '26095')
                     --                         THEN
                     --                             'ZAMTEL'
                     END)                  mobile_provider,
                    bd.ACCOUNT_NUMBER      Bank_Account_Number,
                    bd.BANK_CODE           SORT_CODE,
                    bd.bank_name,
                    bd.branch_name,
                    bd.town,
                    bd.swift_code
               FROM SIEBEL.s_contact  sc
                    LEFT JOIN BAS_EXT.ATC_BANK_DETAILS bd
                        ON bd.mem_id = sc.row_id
              WHERE     sc.con_cd = 'Member'
                    AND sc.Member_flg = 'Y'
                    AND sc.soc_Security_num = SOcial_Security_Number);
    BEGIN
        FOR REC_MEM IN MEM_BANK
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END MEM_BANK_DETAILS;

    FUNCTION MEM_BEN_DETAILS (
        SOcial_Security_Number   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_BEN_DETAILS_TBL
        PIPELINED
    IS
        CURSOR MEM_BEN IS
            (SELECT ben.row_id              ben_row_id,
                    mem.soc_Security_num    SSN,
                    mem.row_id              mem_row_id,
                    ben.fst_name            ben_fst_name,
                    ben.last_name           ben_last_name,
                    ben.SEX_MF              Gender,
                    (CASE
                         WHEN ben.REGL_STAT_CD = '18' THEN 'WIFE'
                         WHEN ben.REGL_STAT_CD = '16' THEN 'DAUGHTER'
                         WHEN ben.REGL_STAT_CD = '17' THEN 'SON'
                         WHEN ben.REGL_STAT_CD = '19' THEN 'HUSBAND'
                     END)                   Relationship,
                    ben.CREDIT_SCORE        ben_sbl_id,
                    ben.csn                 ben_id,
                    ben.ACTIVE_FLG          ben_flg,
                    ben.CUST_STAT_CD        ben_status,
                    ben.BIRTH_DT            ben_dob,
                    TO_NUMBER (
                        SUBSTR (
                            (  MONTHS_BETWEEN (
                                   TRUNC (SYSDATE),
                                   TO_DATE (
                                       TO_CHAR (ben.birth_dt, 'DD-MON-YYYY'),
                                       'DD-MON-YYYY'))
                             / 12),
                            1,
                            2))             ben_age,
                    mem.MARITAL_STAT_CD     MARITAL_STAT,
                    (CASE
                         WHEN ben.csn IS NULL
                         THEN
                             'N'
                         WHEN ben.csn IS NOT NULL
                         THEN
                             CASE
                                 WHEN (TO_NUMBER (
                                           SUBSTR (
                                               (  MONTHS_BETWEEN (
                                                      TRUNC (SYSDATE),
                                                      TO_DATE (
                                                          TO_CHAR (
                                                              ben.birth_dt,
                                                              'DD-MON-YYYY'),
                                                          'DD-MON-YYYY'))
                                                / 12),
                                               1,
                                               2))) >=
                                      16
                                 THEN
                                     CASE
                                         WHEN ben.csn LIKE '%/%/%' THEN 'Y'
                                         ELSE 'N'
                                     END
                                 ELSE
                                     'Y'
                             END
                     END)                   BEN_KYC_Status
               FROM siebel.s_contact    mem,
                    siebel.s_contact    ben,
                    siebel.s_party_rel  spr
              WHERE     mem.con_cd = 'Member'
                    --AND mem.soc_security_num = '100880183'
                    AND mem.soc_security_num = SOCIAL_SECURITY_NUMBER
                    AND ben.row_id = spr.rel_party_id
                    AND ben.CUST_STAT_CD = 'Active'
                    AND ben.con_cd = 'Beneficiary'
                    AND mem.row_id = spr.party_id);
    BEGIN
        FOR REC_MEM IN MEM_BEN
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END MEM_BEN_DETAILS;

    FUNCTION MEM_EMP_HISTORY (
        SOcial_Security_Number   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_EMP_HIST_TBL
        PIPELINED
    IS
        CURSOR MEM_EMP IS
              SELECT si.ACCNT_ID                "Empl_Id",
                     ii.PERSON_ID               "Mem_Id",
                     sc.soc_security_num        "Mem_SSN",
                     og.OU_NUM                  "Employer_Number",
                     og.NAME                    "Employer_Name",
                     MIN (
                         TO_DATE (
                                '01'
                             || '-'
                             || DECODE (ii.x_rt_month,
                                        1, 'JAN',
                                        2, 'FEB',
                                        3, 'MAR',
                                        4, 'APR',
                                        5, 'MAY',
                                        6, 'JUN',
                                        7, 'JUL',
                                        8, 'AUG',
                                        9, 'SEP',
                                        10, 'OCT',
                                        11, 'NOV',
                                        12, 'DEC')
                             || '-'
                             || ii.x_rt_year,
                             'DD-MON-YYYY'))    "Start_Date",
                     MAX (
                         TO_DATE (
                                DECODE (ii.x_rt_month,
                                        1, '31',
                                        2, '28',
                                        3, '31',
                                        4, '30',
                                        5, '31',
                                        6, '30',
                                        7, '31',
                                        8, '31',
                                        9, '30',
                                        10, '31',
                                        11, '30',
                                        12, '31')
                             || '-'
                             || DECODE (ii.x_rt_month,
                                        1, 'JAN',
                                        2, 'FEB',
                                        3, 'MAR',
                                        4, 'APR',
                                        5, 'MAY',
                                        6, 'JUN',
                                        7, 'JUL',
                                        8, 'AUG',
                                        9, 'SEP',
                                        10, 'OCT',
                                        11, 'NOV',
                                        12, 'DEC')
                             || '-'
                             || ii.x_rt_year,
                             'DD-MON-YYYY'))    "End_Date"
                FROM SIEBEL.S_invOICE     si,
                     SIEBEL.S_invOICE_ITEM ii,
                     SIEBEL.S_org_EXT     og,
                     Siebel.s_contact     sc
               WHERE     ii.invOICE_ID = si.ROW_ID
                     AND si.ACCNT_ID = og.ROW_ID
                     AND sc.row_id = ii.person_id
                     AND sc.soc_security_num = SOcial_Security_Number
                     AND sc.con_cd = 'Member'
                     AND sc.Member_flg = 'Y'
                     AND ii.TYPE_CD = 'Success'
                     AND si.status_cd IN ('Success')
                     AND ii.x_rt_year IS NOT NULL
                     AND ii.x_rt_MONTH IS NOT NULL
            GROUP BY si.ACCNT_ID,
                     ii.PERSON_ID,
                     sc.soc_security_num,
                     og.OU_NUM,
                     og.NAME
            ORDER BY 6;
    BEGIN
        FOR REC_MEM IN MEM_EMP
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END MEM_EMP_HISTORY;

    FUNCTION EMPLOYER_SEARCH (Employer_Name siebel.s_org_ext.name%TYPE)
        RETURN EMPLOYER_SCH_TBL
        PIPELINED
    IS
        CURSOR EMP_SEARCH IS
            SELECT og.row_id, og.OU_NUM, og.NAME
              FROM Siebel.s_org_ext og
             WHERE     og.OU_NUM IS NOT NULL
                   --AND og.CUST_STAT_CD = 'Active'
                   AND og.NAME LIKE
                           '%' || REPLACE (Employer_Name, ' ', '%') || '%'
                   AND ROWNUM <= 10;
    BEGIN
        FOR REC_MEM IN EMP_SEARCH
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END EMPLOYER_SEARCH;

    FUNCTION MEM_MISSING_MTHS (
        x_soc_security_num   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_MISSING_MTHS_TBL
        PIPELINED
    IS
        MEM_MISSING         MEM_MISSING_MTHS_REC;
        MEM_ID_v            Siebel.s_contact.row_id%TYPE;
        MEM_SSN_v           siebel.s_contact.soc_Security_num%TYPE;
        NRC_NUMBER_v        siebel.s_contact.csn%TYPE;
        FIRST_NAME_v        siebel.s_contact.fst_name%TYPE;
        LAST_NAME_v         siebel.s_contact.last_name%TYPE;
        EMPLOYER_NUMBER_v   siebel.s_org_ext.ou_num%TYPE;
        EMPLOYER_NAME_v     siebel.s_org_ext.name%TYPE;
        ZONE_NUMBER_v       siebel.s_org_ext.country_division%TYPE;
        EMPLOYER_ID_v       siebel.s_org_ext.row_id%TYPE;
        PERIOD_v            VARCHAR2 (20);
        YEAR_v              VARCHAR2 (4);
        MONTH_v             VARCHAR2 (2);
        FLAG_v              VARCHAR2 (20);
    BEGIN
        FOR I
            IN (SELECT DISTINCT *
                  FROM BAS_EXT.ATC_MISSING
                 WHERE MEM_SSN = x_soc_security_num AND MONTH NOT IN ('00'))
        LOOP
            MEM_ID_v := I.MEM_ID;
            MEM_SSN_v := I.MEM_SSN;
            NRC_NUMBER_v := I.NRC_NUMBER;
            FIRST_NAME_v := I.FIRST_NAME;
            LAST_NAME_v := I.LAST_NAME;
            EMPLOYER_NUMBER_v := I.EMPLOYER_NUMBER;
            EMPLOYER_NAME_v := I.EMPLOYER_NAME;
            ZONE_NUMBER_v := I.ZONE_NUMBER;
            EMPLOYER_ID_v := I.EMPLOYER_ID;
            PERIOD_v := I.PERIOD;
            YEAR_v := I.YEAR;
            MONTH_v := I.MONTH;
            flag_v := I.flag;

            SELECT mem_id_v,
                   MEM_SSN_v,
                   NRC_NUMBER_v,
                   First_name_v,
                   Last_Name_v,
                   Employer_Number_v,
                   Employer_name_v,
                   Zone_Number_v,
                   EMPLOYER_ID_v,
                   PERIOD_V,
                   year_v,
                   month_V,
                   flag_V
              INTO MEM_MISSING
              FROM DUAL
             WHERE MEM_SSN_v IS NOT NULL AND MEM_SSN_v = x_soc_security_num;

            PIPE ROW (MEM_MISSING);
        END LOOP;

        RETURN;
    --END;
    --RETURN;
    END MEM_MISSING_MTHS;

    -- Mem_stray_cont start

    FUNCTION MEM_STRAY_CONT (
        soc_security_num_x   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_STRAY_CONT_TBL
        PIPELINED
    IS
        --Delare the check record inf employment histotry table status
        emp_hist_count          NUMBER (2);
        emp_hist_count_status   VARCHAR2 (10);


        --Declare the variables
        mem_stray               MEM_STRAY_CONT_REC;
        mem_id_v                SIEBEL.s_contact.row_id%TYPE;
        MEM_SSN_v               SIEBEL.s_contact.soc_Security_num%TYPE;
        NRC_v                   SIEBEL.s_contact.csn%TYPE;
        First_name_v            SIEBEL.s_contact.fst_name%TYPE;
        Last_Name_v             SIEBEL.s_contact.last_name%TYPE;
        Employer_Number_v       SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_name_v         SIEBEL.s_org_ext.name%TYPE;
        Zone_Number_v           SIEBEL.s_org_ext.country_division%TYPE;
        emp_id_v                SIEBEL.s_org_ext.row_id%TYPE;
        PERIOD_v                VARCHAR2 (10);
        year_v                  VARCHAR2 (4);
        month_v                 VARCHAR2 (2);
        Employer_Share_v        NUMBER (22, 15);
        Employee_Share_v        NUMBER (22, 15);
        flag_v                  VARCHAR2 (10);
        Station_Code_v          SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE;
        Station_Name_V          VARCHAR2 (500);
    BEGIN
        SELECT COUNT (1)
          INTO emp_hist_count
          FROM BAS_EXT.ATC_EMP_HISTORY y
         WHERE y.mem_ssn = soc_security_num_x AND y.STATUS = 'SUBMITTED';

        IF emp_hist_count >= 1
        THEN
            emp_hist_count_status := 'Y';
        ELSE
            emp_hist_count_status := 'N';
        END IF;

        IF emp_hist_count_status = 'Y'
        THEN
            BEGIN
                FOR I
                    IN (SELECT sc.row_id
                                   mem_id,
                               sc.soc_security_num
                                   MEM_SSN,
                               sc.csn
                                   NRC,
                               og.ou_num
                                   Employer_Number,
                               og.NAME
                                   Employer_name,
                               sc.fst_name
                                   First_name,
                               sc.last_name
                                   Last_Name,
                               og.country_division
                                   Zone_Number,
                               og.row_id
                                   emp_id,
                               ii.SURCHARGE_AMT
                                   Employer_Share,
                               ii.ITEM_AMT
                                   Employee_Share,
                               (   si.x_rt_year
                                || '/'
                                || LPAD (si.x_rt_month, 2, 0))
                                   PERIOD,
                               si.x_rt_year
                                   year_x,
                               si.x_rt_month
                                   month_x,
                               (SELECT DISTINCT NVL (STATUS, NULL)
                                  FROM BAS_EXT.ATC_MEM_CONTRI_WKD
                                 WHERE     MEM_SSN = soc_security_num_x
                                       AND TYPE = 'STRAY'
                                       AND STATUS IN ('OPEN', 'APPROVED')
                                       AND    MEM_ID
                                           || EMPLOYER_NUMBER
                                           || ATC_YEAR
                                           || LPAD (ATC_MONTH, 2, 0) =
                                              sc.row_id
                                           || og.ou_num
                                           || TO_NUMBER (
                                                     si.x_rt_year
                                                  || LPAD (si.x_rt_month,
                                                           2,
                                                           0)))
                                   FLAG,
                               ls.name
                                   Station_name,
                               ls.val
                                   Station_code
                          FROM Siebel.s_contact       sc,
                               SIEBEL.S_INVOICE       si,
                               Siebel.s_invoice_item  ii,
                               Siebel.s_org_ext       og,
                               Siebel.s_lst_of_val    ls
                         WHERE     sc.con_cd = 'Member'
                               AND sc.Member_flg = 'Y'
                               AND sc.row_id = ii.person_id
                               AND ii.invoice_id = si.row_id
                               AND og.row_id = si.accnt_id
                               AND ls.VAL = og.PROD_DIST_CD
                               AND ls.TYPE = 'NPS_PROC_CTR'
                               AND NOT EXISTS
                                       (SELECT NULL
                                          FROM BAS_EXT.ATC_MEM_CONTRI_WKD
                                         WHERE     MEM_SSN =
                                                   soc_security_num_x
                                               AND TYPE = 'STRAY'
                                               AND STATUS IN
                                                       ('OPENx', 'APPROVED')
                                               AND    MEM_ID
                                                   || EMPLOYER_NUMBER
                                                   || ATC_YEAR
                                                   || LPAD (ATC_MONTH, 2, 0) =
                                                      sc.row_id
                                                   || og.ou_num
                                                   || TO_NUMBER (
                                                             si.x_rt_year
                                                          || LPAD (
                                                                 si.x_rt_month,
                                                                 2,
                                                                 0)))
                               AND NOT EXISTS
                                       (SELECT NULL
                                          FROM BAS_EXT.ATC_MEM_CONTRI
                                         WHERE     MEM_SSN =
                                                   soc_security_num_x
                                               AND TYPE = 'STRAY'
                                               AND STATUS = 'CLOSED'
                                               AND    MEM_ID
                                                   || EMPLOYER_NUMBER
                                                   || ATC_YEAR
                                                   || LPAD (ATC_MONTH, 2, 0) =
                                                      sc.row_id
                                                   || og.ou_num
                                                   || TO_NUMBER (
                                                             si.x_rt_year
                                                          || LPAD (
                                                                 si.x_rt_month,
                                                                 2,
                                                                 0)))
                               AND ii.type_Cd = 'Success'
                               AND si.status_Cd = 'Success'
                               AND sc.soc_security_num = soc_security_num_x
                               AND (sc.row_id,
                                    og.ou_num,
                                    TO_NUMBER (
                                           si.x_rt_year
                                        || LPAD (si.x_rt_month, 2, 0))) NOT IN
                                       (SELECT scx.row_id,
                                               A.EMPLOYER_NUMBER,
                                               TO_NUMBER (
                                                      SUBSTR (B.MONTH, 1, 4)
                                                   || LPAD (
                                                          SUBSTR (B.MONTH,
                                                                  5,
                                                                  2),
                                                          2,
                                                          0))    PERIOD
                                          FROM SADMIN.NAPSA_MEMBER_MSS   A,
                                               SADMIN.NPS_LST_OF_PERIOD  B,
                                               Siebel.s_contact          scx,
                                               siebel.s_org_ext          ogx
                                         WHERE     A.MEM_SSN =
                                                   soc_security_num_x
                                               --A.MEM_SSN = '100880183'
                                               AND TO_NUMBER (B.MONTH) BETWEEN TO_NUMBER (
                                                                                   TO_CHAR (
                                                                                       A.START_DATE,
                                                                                       'YYYYMM'))
                                                                           AND TO_NUMBER (
                                                                                   TO_CHAR (
                                                                                       A.END_DATE,
                                                                                       'YYYYMM'))
                                               AND ogx.ou_num =
                                                   A.EMPLOYER_NUMBER
                                               AND A.MEM_SSN =
                                                   scx.soc_security_num
                                               AND scx.con_cd = 'Member'
                                               AND scx.MEmber_flg = 'Y'))
                LOOP
                    mem_id_v := I.mem_id;
                    MEM_SSN_v := I.MEM_SSN;
                    NRC_v := I.NRC;
                    First_name_v := I.First_name;
                    Last_Name_v := I.Last_Name;
                    Employer_Number_v := I.Employer_Number;
                    Employer_name_v := I.Employer_name;
                    Zone_Number_v := I.Zone_Number;
                    emp_id_v := I.emp_id;
                    PERIOD_V := I.PERIOD;
                    year_v := I.year_x;
                    month_V := I.month_x;
                    flag_V := I.flag;
                    Employer_Share_v := I.Employer_Share;
                    Employee_Share_v := I.Employee_Share;
                    Station_Code_v := I.Station_Code;
                    Station_Name_V := I.Station_Name;

                    SELECT mem_id_v,
                           MEM_SSN_v,
                           NRC_v,
                           First_name_v,
                           Last_Name_v,
                           Employer_Number_v,
                           Employer_name_v,
                           Zone_Number_v,
                           emp_id_v,
                           PERIOD_V,
                           year_v,
                           month_V,
                           Employer_Share_v,
                           Employee_Share_v,
                           flag_V,
                           Station_Code_v,
                           Station_Name_V
                      INTO mem_stray
                      FROM DUAL
                     WHERE MEM_SSN_v IS NOT NULL;

                    PIPE ROW (mem_stray);
                END LOOP;
            END;
        END IF;

        IF emp_hist_count_status = 'N'
        THEN
            BEGIN
                SELECT mem_id_v,
                       MEM_SSN_v,
                       NRC_v,
                       First_name_v,
                       Last_Name_v,
                       Employer_Number_v,
                       Employer_name_v,
                       Zone_Number_v,
                       emp_id_v,
                       PERIOD_V,
                       year_v,
                       month_V,
                       Employer_Share_v,
                       Employee_Share_v,
                       flag_V,
                       Station_Code_v,
                       Station_Name_V
                  INTO mem_stray
                  FROM DUAL
                 WHERE MEM_SSN_v IS NOT NULL;

                PIPE ROW (mem_stray);
                RETURN;
            END;
        END IF;
    END MEM_STRAY_CONT;


    -- End Mem_stray_cont
    -- Start Mem_double_cont
    FUNCTION MEM_DOUBLE_CONT (
        soc_security_num_x   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_DOUBLE_CONT_TBL
        PIPELINED
    IS
        MEM_DOUBLE              MEM_DOUBLE_CONT_REC;
        MEM_ID_v                Siebel.s_contact.row_id%TYPE;
        MEM_SSN_v               Siebel.s_contact.soc_Security_num%TYPE;
        fst_name_v              siebel.s_contact.fst_name%TYPE;
        last_name_V             siebel.s_contact.last_name%TYPE;
        NRC_v                   siebel.s_contact.csn%TYPE;
        Period_v                VARCHAR2 (10);
        Employee_Share_v        NUMBER (22, 7);
        Employer_Share_v        NUMBER (22, 7);
        Employer_Number_v       siebel.s_org_ext.ou_num%TYPE;
        Employer_Name_v         siebel.s_org_ext.name%TYPE;
        Zone_Number_v           siebel.s_org_ext.country_division%TYPE;
        Station_Code_v          SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE;
        Station_Name_V          VARCHAR2 (500);
        flag_v                  VARCHAR2 (100);
        emp_hist_count          NUMBER (10);
        emp_hist_count_status   VARCHAR2 (10);
    BEGIN
        SELECT COUNT (1)
          INTO emp_hist_count
          FROM BAS_EXT.ATC_EMP_HISTORY y
         WHERE y.mem_ssn = soc_security_num_x AND y.STATUS = 'SUBMITTED';

        IF emp_hist_count >= 1
        THEN
            emp_hist_count_status := 'Y';
        ELSE
            emp_hist_count_status := 'N';
        END IF;

        IF emp_hist_count_status = 'Y'
        THEN
            BEGIN
                FOR I
                    IN (SELECT sc.row_id
                                   mem_id,
                               sc.soc_security_num
                                   MEM_SSN,
                               sc.csn
                                   NRC,
                               sc.fst_name
                                   Fst_name,
                               sc.last_name
                                   Last_Name,
                               og.ou_num
                                   Employer_Number,
                               og.NAME
                                   Employer_name,
                               og.COUNTRY_DIVISION
                                   Zone_Number,
                               og.row_id
                                   emp_id,
                                  si.x_rt_year
                               || '/'
                               || LPAD (si.x_rt_month, 2, 0)
                                   PERIOD,
                               (SELECT NVL (STATUS, NULL)
                                  FROM BAS_EXT.ATC_MEM_CONTRI_WKD
                                 WHERE     MEM_SSN = soc_security_num_x
                                       AND TYPE = 'DOUBLE'
                                       AND STATUS IN ('OPEN', 'APPROVED')
                                       AND    MEM_ID
                                           || EMPLOYER_NUMBER
                                           || ATC_YEAR
                                           || LPAD (ATC_MONTH, 2, 0) =
                                              sc.row_id
                                           || og.ou_num
                                           || TO_NUMBER (
                                                     si.x_rt_year
                                                  || LPAD (si.x_rt_month,
                                                           2,
                                                           0)))
                                   flag,
                               ls.name
                                   Station_name,
                               ls.val
                                   Station_code,
                               ii.SURCHARGE_AMT
                                   Employee_Share,
                               ii.item_amt
                                   Employer_Share
                          FROM Siebel.s_contact       sc,
                               SIEBEL.S_INVOICE       si,
                               Siebel.s_invoice_item  ii,
                               Siebel.s_org_ext       og,
                               Siebel.s_lst_of_val    ls
                         WHERE     sc.con_cd = 'Member'
                               AND sc.Member_flg = 'Y'
                               AND sc.row_id = ii.person_id
                               AND ii.invoice_id = si.row_id
                               AND og.row_id = si.accnt_id
                               AND ls.VAL = og.PROD_DIST_CD
                               AND ls.TYPE = 'NPS_PROC_CTR'
                               AND NOT EXISTS
                                       (SELECT NULL
                                          FROM bas_ext.atc_emp_history
                                         WHERE     status = 'SUBMITTED'
                                               AND EMPLOYER_NUMBER || mem_ssn =
                                                      og.ou_num
                                                   || sc.soc_security_num)
                               AND NOT EXISTS
                                       (SELECT NULL
                                          FROM BAS_EXT.ATC_MEM_CONTRI_WKD
                                         WHERE     MEM_SSN =
                                                   soc_security_num_x
                                               AND TYPE = 'DOUBLE'
                                               AND STATUS IN
                                                       ('OPEN', 'APPROVED')
                                               AND    MEM_ID
                                                   || EMPLOYER_NUMBER
                                                   || ATC_YEAR
                                                   || LPAD (ATC_MONTH, 2, 0) =
                                                      sc.row_id
                                                   || og.ou_num
                                                   || TO_NUMBER (
                                                             si.x_rt_year
                                                          || LPAD (
                                                                 si.x_rt_month,
                                                                 2,
                                                                 0)))
                               AND og.ou_num NOT IN
                                       (SELECT EMPLOYER_NUMBER
                                          FROM BAS_EXT.ATC_MEM_CONTRI
                                         WHERE     MEM_SSN =
                                                   sc.soc_security_num
                                               AND TYPE = 'STRAY'
                                               AND STATUS IN
                                                       ('OPEN',
                                                        'APPROVED',
                                                        'CLOSED'))
                               AND ii.type_Cd = 'Success'
                               AND si.status_Cd = 'Success'
                               AND sc.soc_security_num = soc_Security_num_x
                               AND (sc.soc_security_num,
                                    TO_NUMBER (
                                           si.x_rt_year
                                        || LPAD (si.x_rt_month, 2, 0))) IN
                                       (  SELECT sc.soc_security_num,
                                                 TO_NUMBER (
                                                        si.x_rt_year
                                                     || LPAD (si.x_rt_month,
                                                              2,
                                                              0))    PERIOD
                                            FROM Siebel.s_contact     sc,
                                                 SIEBEL.S_INVOICE     si,
                                                 Siebel.s_invoice_item ii
                                           WHERE     sc.con_cd = 'Member'
                                                 AND sc.Member_flg = 'Y'
                                                 AND sc.row_id = ii.person_id
                                                 AND ii.invoice_id = si.row_id
                                                 AND ii.type_Cd = 'Success'
                                                 AND si.status_Cd = 'Success'
                                                 AND sc.row_id =
                                                     (SELECT row_id
                                                        FROM siebel.s_contact
                                                       WHERE     soc_Security_num =
                                                                 soc_Security_num_x
                                                             AND con_Cd =
                                                                 'Member'
                                                             AND MEmber_flg =
                                                                 'Y')
                                        GROUP BY sc.soc_security_num,
                                                 TO_NUMBER (
                                                        si.x_rt_year
                                                     || LPAD (si.x_rt_month,
                                                              2,
                                                              0))
                                          HAVING COUNT (*) > 1))
                LOOP
                    MEM_ID_v := I.MEM_ID;
                    MEM_SSN_v := I.MEM_SSN;
                    fst_name_v := I.fst_name;
                    last_name_v := I.last_name;
                    NRC_v := I.NRC;
                    Period_v := I.period;
                    Employee_Share_v := I.Employee_Share;
                    Employer_Share_v := I.Employer_Share;
                    Employer_Number_v := I.Employer_Number;
                    Employer_Name_v := I.Employer_Name;
                    Zone_Number_v := I.Zone_Number;
                    Station_Code_v := I.Station_Code;
                    Station_Name_V := I.Station_Name;
                    flag_v := I.flag;

                    IF MEM_SSN_v IS NOT NULL
                    THEN
                        SELECT MEM_ID_v,
                               MEM_SSN_v,
                               fst_name_v,
                               last_name_v,
                               NRC_v,
                               Period_v,
                               Employee_Share_v,
                               Employer_Share_v,
                               Employer_Number_v,
                               Employer_Name_v,
                               Zone_Number_v,
                               Station_Code_v,
                               Station_Name_V,
                               flag_v
                          INTO MEM_DOUBLE
                          FROM DUAL
                         WHERE MEM_SSN_v IS NOT NULL;

                        PIPE ROW (MEM_DOUBLE);
                    END IF;
                END LOOP;
            END;
        END IF;

        IF emp_hist_count_status = 'N'
        THEN
            SELECT MEM_ID_v,
                   MEM_SSN_v,
                   fst_name_v,
                   last_name_v,
                   NRC_v,
                   Period_v,
                   Employee_Share_v,
                   Employer_Share_v,
                   Employer_Number_v,
                   Employer_Name_v,
                   Zone_Number_v,
                   Station_Code_v,
                   Station_Name_V,
                   flag_v
              INTO MEM_DOUBLE
              FROM DUAL
             WHERE MEM_SSN_v IS NOT NULL;

            PIPE ROW (MEM_DOUBLE);
            RETURN;
        END IF;
    --END;
    END MEM_DOUBLE_CONT;

    --- End Mem_double_cont
    FUNCTION MEM_UNDER_PAYMENTS_CONT (
        soc_security_num   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_UNDER_PAYMENTS_CONT_TBL
        PIPELINED
    IS
        MEM_UND                 MEM_UNDER_PAYMENTS_CONT_REC;
        MEM_SSN_v               Siebel.s_contact.soc_Security_num%TYPE;
        EMPLOYER_NUMBER_v       Siebel.s_org_ext.ou_num%TYPE;
        EMPLOYER_NAME_v         Siebel.s_org_ext.name%TYPE;
        EMPLOYER_SHARE_v        NUMBER (22, 7);
        EMPLOYEE_SHARE_v        NUMBER (22, 7);
        PERIOD_v                VARCHAR2 (10);
        Zone_code_v             siebel.s_org_ext.country_division%TYPE;
        Station_Code_v          SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE;
        Station_name_v          VARCHAR2 (100);
        flag_v                  VARCHAR2 (100);

        emp_hist_count          NUMBER (10);
        emp_hist_count_status   VARCHAR2 (10);
    BEGIN
        SELECT COUNT (1)
          INTO emp_hist_count
          FROM BAS_EXT.ATC_EMP_HISTORY y
         WHERE y.mem_ssn = soc_security_num AND y.STATUS = 'SUBMITTED';

        IF emp_hist_count >= 1
        THEN
            emp_hist_count_status := 'Y';
        ELSE
            emp_hist_count_status := 'N';
        END IF;

        IF emp_hist_count_status = 'Y'
        THEN
            BEGIN
                FOR I
                    IN (SELECT x.MEM_SSN,
                               x.EMPLOYER_NUMBER,
                               og.name
                                   EMPLOYER_NAME,
                               x.EMPLOYER_SHARE,
                               x.EMPLOYEE_SHARE,
                               (x.ATC_YEAR || '/' || LPAD (x.ATC_MONTH, 2, 0))
                                   PERIOD,
                               og.country_division
                                   Zone_code,
                               og.PROD_DIST_CD
                                   Station_Code,
                               ls.name
                                   Station_name,
                               x.flag
                          FROM BAS_EXT.ATC_MEM_CONTRI_WKD  X,
                               Siebel.s_org_ext            og,
                               Siebel.s_lst_of_val         ls
                         WHERE     x.STATUS = 'OPEN'
                               AND x.TYPE = 'UNDER_PAYMENTS'
                               AND og.ou_num = x.employer_number
                               AND ls.val = og.PROD_DIST_CD
                               AND ls.TYPE = 'NPS_PROC_CTR'
                               AND x.MEM_SSN = soc_security_num)
                LOOP
                    MEM_SSN_v := I.mem_ssn;
                    EMPLOYER_NUMBER_v := I.EMPLOYER_NUMBER;
                    EMPLOYER_NAME_v := I.EMPLOYER_NAME;
                    EMPLOYER_SHARE_v := I.EMPLOYER_SHARE;
                    EMPLOYEE_SHARE_v := I.EMPLOYEE_SHARE;
                    PERIOD_v := I.PERIOD;
                    Zone_code_v := I.Zone_code;
                    Station_Code_v := I.Station_Code;
                    Station_name_v := I.Station_name;
                    flag_v := I.flag;

                    SELECT MEM_SSN_v,
                           EMPLOYER_NUMBER_v,
                           EMPLOYER_NAME_v,
                           EMPLOYER_SHARE_v,
                           EMPLOYEE_SHARE_v,
                           PERIOD_v,
                           Zone_code_v,
                           Station_Code_v,
                           Station_name_v,
                           flag_v
                      INTO MEM_UND
                      FROM DUAL
                     WHERE MEM_SSN_v IS NOT NULL;

                    PIPE ROW (MEM_UND);
                END LOOP;
            END;
        END IF;

        IF emp_hist_count_status = 'N'
        THEN
            SELECT MEM_SSN_v,
                   EMPLOYER_NUMBER_v,
                   EMPLOYER_NAME_v,
                   EMPLOYER_SHARE_v,
                   EMPLOYEE_SHARE_v,
                   PERIOD_v,
                   Zone_code_v,
                   Station_Code_v,
                   Station_name_v,
                   flag_v
              INTO MEM_UND
              FROM DUAL
             WHERE MEM_SSN_v IS NOT NULL;

            PIPE ROW (MEM_UND);
        END IF;

        RETURN;
    END MEM_UNDER_PAYMENTS_CONT;

    FUNCTION TOWN_LIST
        RETURN TOWN_LIST_TBL
        PIPELINED
    IS
        CURSOR TOWNS IS
            SELECT name TOWN, val TOWN_CODE
              FROM siebel.s_lst_of_val twn
             WHERE TYPE = 'NPS_TOWN_CODE';
    BEGIN
        FOR REC_MEM IN TOWNS
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END TOWN_LIST;

    -- Start MEM_CONTRIB_STATUS
    FUNCTION MEM_CONTRIB_STATUS (
        SOCIAL_SECURITY_NUMBER   siebel.s_contact.soc_security_num%TYPE)
        RETURN MEM_CONTRIB_STATUS_TBL
        PIPELINED
    IS
        contributions_status       MEM_CONTRIB_STATUS_REC;
        double_contrib_status      VARCHAR2 (100);
        stray_contrib_status       VARCHAR2 (100);
        missing_contri_status      VARCHAR2 (100);
        underpeyment_status        VARCHAR2 (100);
        emplymnt_hist_exp_status   VARCHAR2 (100);
        overal_status              VARCHAR2 (100);

        double_contrib_count       NUMBER;
        stray_contrib_count        NUMBER;
        missing_contri_count       NUMBER;
        underpeyment_count         NUMBER;
        emplymnt_hist_exp_count    NUMBER;
        stray_contrib_count_tb     NUMBER;

        ssn_v                      Siebel.s_contact.soc_Security_num%TYPE;
        nrc_v                      Siebel.s_contact.csn%TYPE;
        first_name_v               Siebel.s_contact.fst_name%TYPE;
        last_name_v                Siebel.s_contact.last_name%TYPE;
    BEGIN
        --Get Member Details
        SELECT sc.soc_security_num,
               sc.csn,
               sc.FST_NAME,
               sc.LAST_NAME
          INTO ssn_v,
               nrc_v,
               first_name_v,
               last_name_v
          FROM SIEBEL.s_contact sc
         WHERE     sc.con_cd = 'Member'
               AND sc.Member_flg = 'Y'
               AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER;


        --Chech for stray Contributions
        --        SELECT COUNT (1)
        --          INTO stray_contrib_count
        --          FROM TABLE (
        --                   BAS_EXT.PART_WITH_DRW.MEM_STRAY_CONT (
        --                       SOCIAL_SECURITY_NUMBER));

        --                SELECT COUNT (1)
        --                  INTO stray_contrib_count_tb
        --                  FROM BAS_EXT.ATC_MEM_CONTRI_WKD
        --                 WHERE     MEM_SSN = SOCIAL_SECURITY_NUMBER
        --                       AND STATUS = 'OPEN'
        --                       AND TYPE = 'STRAY';
        --
        --        IF stray_contrib_count = 0
        --        --AND stray_contrib_count_tb = 0
        --        THEN
        --            stray_contrib_status := 'Y';
        --        ELSE
        --            stray_contrib_status := 'Y';
        --
        --        END IF;


        stray_contrib_status := 'Y';

        --check for double contributions
        SELECT COUNT (1)
          INTO double_contrib_count
          FROM TABLE (
                   BAS_EXT.PART_WITH_DRW.MEM_DOUBLE_CONT (
                       SOCIAL_SECURITY_NUMBER));

        IF double_contrib_count = 0
        THEN
            double_contrib_status := 'Y';
        ELSE
            double_contrib_status := 'N';
        END IF;


        --check for underpayments
        SELECT COUNT (1)
          INTO underpeyment_count
          FROM BAS_EXT.ATC_MEM_CONTRI_WKD
         WHERE     TYPE = 'UNDER_PAYMENTS'
               AND STATUS = 'OPEN'
               AND MEM_SSN = SOCIAL_SECURITY_NUMBER;

        IF underpeyment_count = 0
        THEN
            underpeyment_status := 'Y';
        ELSE
            underpeyment_status := 'N';
        END IF;


        --Check for missing contributions
        SELECT COUNT (1)
          INTO missing_contri_count
          FROM TABLE (
                   BAS_EXT.PART_WITH_DRW.MEM_MISSING_MTHS (
                       SOCIAL_SECURITY_NUMBER));

        IF missing_contri_count = 0
        THEN
            missing_contri_status := 'Y';
        ELSE
            missing_contri_status := 'N';
        END IF;


        --SELECT COUNT (1)
        --INTO emplymnt_hist_exp_count
        --FROM BAS_EXT.ATC_KYC ehh
        --WHERE     ehh.KYC_ID = 'EHH'
        --    AND ehh.EXPIRY_DATE > SYSDATE
        --  AND SSN = SOCIAL_SECURITY_NUMBER;


        SELECT COUNT (1)
          INTO emplymnt_hist_exp_count
          FROM BAS_EXT.ATC_EMP_HISTORY
         WHERE mem_ssn = SOCIAL_SECURITY_NUMBER AND STATUS = 'SUBMITTED';

        IF emplymnt_hist_exp_count > 0
        THEN
            emplymnt_hist_exp_status := 'Y';
        ELSE
            emplymnt_hist_exp_status := 'N';
        END IF;

        IF     double_contrib_status = 'Y'
           AND stray_contrib_status = 'Y'
           AND emplymnt_hist_exp_status = 'Y'
           AND underpeyment_status = 'Y'
        THEN
            overal_status := 'Y';
        ELSE
            overal_status := 'N';
        END IF;

        SELECT ssn_v,
               nrc_v,
               first_name_v,
               last_name_v,
               double_contrib_status,
               stray_contrib_status,
               missing_contri_status,
               underpeyment_status,
               emplymnt_hist_exp_status,
               overal_status
          INTO contributions_status
          FROM DUAL;

        PIPE ROW (contributions_status);
        RETURN;
    END MEM_CONTRIB_STATUS;

    -- END MEM_CONTRIB_STATUS
    FUNCTION MEMBER_PROJECTED_ATC (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE,
        Salary                   FLOAT)
        RETURN MEMBER_PROJECTED_ATC_TBL
        PIPELINED
    IS
        -------------------------------------------------------------------------
        Partial_Payment_Amount         MEMBER_PROJECTED_ATC_REC;
        x                              NUMBER (3);
        x_curr_nae                     NUMBER (22, 15);
        v_contigency_nae               NUMBER (22, 15);
        v_mths_cont                    NUMBER (3) := 0;
        v_int_rate                     NUMBER (5, 4);
        v_me_rate                      NUMBER;
        v_nae_ctr                      NUMBER (22, 15);
        v_index_ratio                  NUMBER (22, 15);
        v_IMC                          NUMBER (22, 15);
        v_total_IMC                    NUMBER (22, 15);
        v_int                          NUMBER (22, 15);
        v_total_int                    NUMBER (22, 15);
        v_index_amt                    NUMBER (22, 15);
        v_total_cont                   NUMBER (22, 15);
        v_lumpsum                      NUMBER (22, 15);
        v_min_pen                      NUMBER (22, 15);
        v_soc_security_num             VARCHAR2 (10);
        v_nrc                          VARCHAR2 (20);
        v_last_name                    VARCHAR2 (500);
        v_First_name                   VARCHAR2 (500);
        v_cbr                          NUMBER (2, 2);
        v_pwr                          NUMBER (2, 2);
        total_amt_of_contri            NUMBER (22, 15) := 0.00;
        balance_amt_of_contri          NUMBER (22, 15) := 0.00;

        --Projected Values
        -- GROWTH_FACTOR                  NUMBER (30, 10) := 1.09837944017024;
        GROWTH_FACTOR                  NUMBER (22, 15) := 1.05;
        Next_NAE_1                     NUMBER (22, 15) := 0;
        Next_NAE_2                     NUMBER (22, 15) := 0;
        Next_NAE_3                     NUMBER (22, 15) := 0;
        Next_NAE_4                     NUMBER (22, 15) := 0;
        Next_NAE_5                     NUMBER (22, 15) := 0;
        Next_NAE_6                     NUMBER (22, 15) := 0;

        salary1                        NUMBER (22, 15) := 0;
        salary2                        NUMBER (22, 15) := 0;
        salary3                        NUMBER (22, 15) := 0;
        salary4                        NUMBER (22, 15) := 0;
        salary5                        NUMBER (22, 15) := 0;
        salary6                        NUMBER (22, 15) := 0;

        Total_Contribution_for_Year1   NUMBER (22, 15) := 0;
        Total_Contribution_for_Year2   NUMBER (22, 15) := 0;
        Total_Contribution_for_Year3   NUMBER (22, 15) := 0;
        Total_Contribution_for_Year4   NUMBER (22, 15) := 0;
        Total_Contribution_for_Year5   NUMBER (22, 15) := 0;
        Total_Contribution_for_Year6   NUMBER (22, 15) := 0;

        Year1_Indexed_Amount           NUMBER (22, 15) := 0;
        Year2_Indexed_Amount           NUMBER (22, 15) := 0;
        Year3_Indexed_Amount           NUMBER (22, 15) := 0;
        Year4_Indexed_Amount           NUMBER (22, 15) := 0;
        Year5_Indexed_Amount           NUMBER (22, 15) := 0;
        Year6_Indexed_Amount           NUMBER (22, 15) := 0;

        year1_interest                 NUMBER (22, 15);
        year2_interest                 NUMBER (22, 15);
        year3_interest                 NUMBER (22, 15);
        year4_interest                 NUMBER (22, 15);
        year5_interest                 NUMBER (22, 15);
        year6_interest                 NUMBER (22, 15);
    --Salary NUMBER (30, 4) := 0;
    BEGIN
        /*
    GET Computation parameters
    */

        --Salary:=Salary
        BEGIN
            SELECT DURATION
              INTO v_pwr
              FROM BAS_EXT.ATC_PAR_CONFIG
             WHERE     TYPE = 'NPS_CRITERIA'
                   AND UNIT = 'Rate'
                   AND DESCRIPTION IN ('Partial Withdraw Rate');

            SELECT DURATION
              INTO v_cbr
              FROM BAS_EXT.ATC_PAR_CONFIG
             WHERE     TYPE = 'NPS_CRITERIA'
                   AND UNIT = 'Rate'
                   AND DESCRIPTION IN ('Contributions Balance Rate');
        END;

        BEGIN
            /*---------------------------------------------------------------------------------------
             Early access to contributions -computation of access to contributions
            ---------------------------------------------------------------------------------------*/
            FOR I
                IN (  SELECT i.row_id
                                 Return_id,
                             x.row_id
                                 Member_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn
                                 nrc,
                             i.x_rt_year
                                 cont_Year,
                             i.x_rt_month
                                 cont_Month,
                             x.last_name
                                 last_name,
                             x.fst_name
                                 First_name,
                             t.gross_amt
                                 Gross_wage,
                             t.item_amt
                                 Employer_share,
                             t.surcharge_amt
                                 employee_share,
                             (t.item_amt + t.surcharge_amt)
                                 Total_contri,
                             (t.item_amt * v_cbr)
                                 EMPLOYEE_SHARE_BAL,
                             (t.surcharge_amt * v_cbr)
                                 EMPLOYER_SHARE_BAL,
                             (t.item_amt * v_cbr) + (t.surcharge_amt * v_cbr)
                                 Cont_bal_amt,
                             (t.item_amt * v_pwr)
                                 EMPLOYEE_SHARE_PARTIAL,
                             (t.surcharge_amt * v_pwr)
                                 EMPLOYER_SHARE_PARTIAL,
                             (t.item_amt * v_pwr) + (t.surcharge_amt * v_pwr)
                                 Partial_cont_amt
                        FROM siebel.s_contact     x,
                             siebel.s_invoice_item t,
                             siebel.s_invoice     i,
                             siebel.s_org_ext     em
                       WHERE     x.con_cd = 'Member'
                             AND x.member_flg = 'Y'
                             AND x.row_id = t.person_id
                             AND t.invoice_id = i.row_id
                             AND t.x_account_id = i.accnt_id
                             AND i.accnt_id = em.row_id
                             AND t.type_cd = 'Success'
                             AND i.status_cd = 'Success'
                             AND x.soc_security_num = SOCIAL_SECURITY_NUMBER
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI cx
                                       WHERE     (   cx.EMPLOYER_NUMBER
                                                  || cx.MEM_SSN
                                                  || cx.ATC_YEAR
                                                  || LPAD (cx.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || x.soc_security_num
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cx.TYPE IN ('STRAY', 'DOUBLE')
                                             AND cX.STATUS NOT IN ('CANCELLED'))
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI_WKD cy
                                       WHERE     (   cy.EMPLOYER_NUMBER
                                                  || cy.MEM_SSN
                                                  || cy.ATC_YEAR
                                                  || LPAD (cy.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || x.soc_security_num
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cy.STATUS = 'OPEN'
                                             AND cy.STRAY_FLAG = 'S'
                                             AND cy.TYPE IN
                                                     ('DOUBLE',
                                                      'UNDER_PAYMENTSx',
                                                      'STRAY'))
                             AND t.row_id IN
                                     (  SELECT MIN (yyi.row_id)
                                          FROM siebel.s_invoice_item yyi
                                         WHERE     yyi.person_id IN
                                                       (SELECT row_id
                                                          FROM siebel.s_contact
                                                         WHERE     con_Cd =
                                                                   'Member'
                                                               AND soc_security_num =
                                                                   SOCIAL_SECURITY_NUMBER)
                                               AND yyi.type_cd = 'Success'
                                               AND EXISTS
                                                       (SELECT NULL
                                                          FROM siebel.s_invoice
                                                               siy
                                                         WHERE     siy.status_Cd =
                                                                   'Success'
                                                               AND yyi.invoice_id =
                                                                   siy.row_id)
                                      GROUP BY yyi.invoice_id)
                    GROUP BY i.row_id,
                             x.row_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn,
                             i.x_rt_year,
                             i.x_rt_month,
                             x.last_name,
                             x.fst_name,
                             t.gross_amt,
                             t.item_amt,
                             t.surcharge_amt,
                             (t.item_amt * v_cbr),
                             (t.surcharge_amt * v_cbr),
                             (t.item_amt * v_pwr),
                             (t.surcharge_amt * v_pwr)
                    ORDER BY TO_NUMBER (
                                 i.x_rt_year || LPAD (i.x_rt_month, 2, 0)))
            LOOP
                v_mths_cont := v_mths_cont + 1;
                v_soc_security_num := i.soc_security_num;
                v_nrc := i.nrc;
                v_last_name := i.last_name;
                v_First_name := i.First_name;

                /*
                NAE for year of contribution
                */
                BEGIN
                    SELECT NAE, P_INT, MER
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM siebel.CX_SLD_SCALE
                     WHERE year = i.cont_Year;
                END;

                BEGIN
                    SELECT NAE
                      INTO x_curr_nae
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                BEGIN
                    SELECT NAE, MINPENSION
                      INTO v_contigency_nae, v_min_pen
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (SYSDATE, 'YYYY')) <
                   TO_NUMBER (i.cont_Year)
                THEN
                    v_index_ratio := 1;
                ELSE
                    IF NVL (v_nae_ctr, 0) > 0
                    THEN
                        v_index_ratio := NVL (x_curr_nae, 0) / v_nae_ctr;
                    ELSE
                        v_index_ratio := 0;
                    END IF;
                END IF;

                --Monthly indexed contributions
                v_IMC := NVL (i.partial_cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions
                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --  To compute interest as at date claim processed
                x :=
                    TRUNC (
                        MONTHS_BETWEEN (
                            SYSDATE,
                            TO_DATE (
                                   '01'
                                || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                || TO_CHAR (i.cont_year),
                                'DDMMYYYY')));

                -- interest computation

                v_int :=
                      (  NVL (i.partial_cont_amt, 0)
                       * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                    - NVL (i.partial_cont_amt, 0);


                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont :=
                    NVL (v_total_cont, 0) + NVL (i.partial_cont_amt, 0);

                --Total Contributions
                total_amt_of_contri :=
                    NVL (total_amt_of_contri, 0) + NVL (i.Total_contri, 0);

                --Balance Amount Contributions
                balance_amt_of_contri :=
                    NVL (balance_amt_of_contri, 0) + NVL (i.Cont_bal_amt, 0);
            END LOOP;
        END;

        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)


        ----Compute the Projected Values
        --Compute New Average earnings
        Next_NAE_1 := v_contigency_nae;

        Next_NAE_2 := Next_NAE_1 * GROWTH_FACTOR;

        Next_NAE_3 := Next_NAE_2 * GROWTH_FACTOR;

        Next_NAE_4 := Next_NAE_3 * GROWTH_FACTOR;

        Next_NAE_5 := Next_NAE_4 * GROWTH_FACTOR;

        Next_NAE_6 := Next_NAE_5 * GROWTH_FACTOR;

        --Compute New Salaries
        salary1 := salary;

        salary2 := salary1 * GROWTH_FACTOR;

        salary3 := salary2 * GROWTH_FACTOR;

        salary4 := salary3 * GROWTH_FACTOR;

        salary5 := salary4 * GROWTH_FACTOR;

        salary6 := salary5 * GROWTH_FACTOR;


        --Compute total contribution for the year1 to Year 5
        IF Salary1 >= (Next_NAE_1 * 4)
        THEN
            Total_Contribution_for_Year1 := total_amt_of_contri;
        ELSE
            Total_Contribution_for_Year1 := total_amt_of_contri;
        END IF;

        IF Salary2 >= (Next_NAE_2 * 4)
        THEN
            Total_Contribution_for_Year2 :=
                ((Next_NAE_2 * 0.2) * 12) + Total_Contribution_for_Year1;
        ELSE
            Total_Contribution_for_Year2 :=
                ((Salary2 * 0.1) * 12) + Total_Contribution_for_Year1;
        END IF;


        IF Salary3 >= (Next_NAE_3 * 4)
        THEN
            Total_Contribution_for_Year3 :=
                ((Next_NAE_3 * 0.2) * 12) + Total_Contribution_for_Year2;
        ELSE
            Total_Contribution_for_Year3 :=
                ((Salary3 * 0.1) * 12) + Total_Contribution_for_Year2;
        END IF;

        IF Salary4 >= (Next_NAE_4 * 4)
        THEN
            Total_Contribution_for_Year4 :=
                ((Next_NAE_4 * 0.2) * 12) + Total_Contribution_for_Year3;
        ELSE
            Total_Contribution_for_Year4 :=
                ((Salary4 * 0.1) * 12) + Total_Contribution_for_Year3;
        END IF;

        IF Salary5 >= (Next_NAE_5 * 4)
        THEN
            Total_Contribution_for_Year5 :=
                ((Next_NAE_5 * 0.2) * 12) + Total_Contribution_for_Year4;
        ELSE
            Total_Contribution_for_Year5 :=
                ((Salary5 * 0.1) * 12) + Total_Contribution_for_Year4;
        END IF;

        IF Salary6 >= (Next_NAE_6 * 4)
        THEN
            Total_Contribution_for_Year6 :=
                ((Next_NAE_5 * 0.2) * 12) + Total_Contribution_for_Year5;
        ELSE
            Total_Contribution_for_Year6 :=
                ((Salary5 * 0.1) * 12) + Total_Contribution_for_Year5;
        END IF;


        --compute the interest
        year1_interest := Total_Contribution_for_Year1 * (0.01);

        year2_interest := Total_Contribution_for_Year2 * (0.01);

        year3_interest := Total_Contribution_for_Year3 * (0.01);

        year4_interest := Total_Contribution_for_Year4 * (0.01);

        year5_interest := Total_Contribution_for_Year5 * (0.01);

        year6_interest := Total_Contribution_for_Year6 * (0.01);



        --Compute total indexed Amount for Year 1 to Year 5
        Year1_Indexed_Amount := v_lumpsum;

        Year2_Indexed_Amount :=
                (Total_Contribution_for_Year2 - Total_Contribution_for_Year1)
              * (0.2)
            + (Year1_Indexed_Amount - v_total_int) * GROWTH_FACTOR;

        Year3_Indexed_Amount :=
                (Total_Contribution_for_Year3 - Total_Contribution_for_Year2)
              * (0.2)
            + (Year2_Indexed_Amount) * GROWTH_FACTOR;


        Year4_Indexed_Amount :=
                (Total_Contribution_for_Year4 - Total_Contribution_for_Year3)
              * (0.2)
            + (Year3_Indexed_Amount) * GROWTH_FACTOR;


        Year5_Indexed_Amount :=
                (Total_Contribution_for_Year5 - Total_Contribution_for_Year4)
              * (0.2)
            + (Year4_Indexed_Amount) * GROWTH_FACTOR;


        Year6_Indexed_Amount :=
                (Total_Contribution_for_Year6 - Total_Contribution_for_Year5)
              * (0.2)
            + (Year5_Indexed_Amount) * GROWTH_FACTOR;


        SELECT SOCIAL_SECURITY_NUMBER
                   "Social_Security_Number",
               (SELECT sc.csn
                  FROM SIEBEL.s_contact sc
                 WHERE     sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER)
                   "NRC",
               (SELECT sc.FST_NAME
                  FROM SIEBEL.s_contact sc
                 WHERE     sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER)
                   "First_Name",
               (SELECT sc.LAST_NAME
                  FROM SIEBEL.s_contact sc
                 WHERE     sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER)
                   "Last_Name",
               (SELECT TO_NUMBER (
                           SUBSTR (
                               (  MONTHS_BETWEEN (
                                      TRUNC (SYSDATE),
                                      TO_DATE (
                                          TO_CHAR (sc.birth_dt,
                                                   'DD-MON-YYYY'),
                                          'DD-MON-YYYY'))
                                / 12),
                               1,
                               2))
                  FROM SIEBEL.s_contact sc
                 WHERE     sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER)
                   "Age",
               total_amt_of_contri
                   Total_Contributions_Amount,
               NVL (v_mths_cont, 0)
                   Number_of_Contributions,
               NVL (v_total_cont, 0)
                   Partial_contributions_Amount,
               NVL (v_total_IMC, 0)
                   Partial_Indexed_Amount,
               NVL (v_total_int, 2)
                   Partial_Interest_Amount,
               NVL (v_index_amt, 0)
                   Index_Amount,
               NVL (v_lumpsum, 0)
                   Partial_Amount_Payable,
               NVL (balance_amt_of_contri, 0)
                   Balance_Contributions_Amount,
               Year2_Indexed_Amount,
               Year3_Indexed_Amount,
               Year4_Indexed_Amount,
               Year5_Indexed_Amount,
               Year6_Indexed_Amount,
               Total_Contribution_for_Year2,
               Total_Contribution_for_Year3,
               Total_Contribution_for_Year4,
               Total_Contribution_for_Year5,
               Total_Contribution_for_Year6
          INTO Partial_Payment_Amount
          FROM DUAL;

        PIPE ROW (Partial_Payment_Amount);
        RETURN;
    END MEMBER_PROJECTED_ATC;



    ---  MEMBER_ATC_KYC_CHECK
    FUNCTION MEMBER_DASHBOARD_X (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_DASHBOARD_X_TBL
        PIPELINED
    IS
        Mem_dash_board_X               MEMBER_DASHBOARD_X_REC;
        Mem_Statement_count_v          NUMBER (22, 7);
        Mem_Statement_Sum_v            NUMBER (22, 7);
        Mem_Missing_Contri_count_v     NUMBER (22, 7);
        Mem_Stray_Contri_count_v       NUMBER (22, 7);
        Mem_Double_Contri_count_v      NUMBER (22, 7);
        Mem_Underpaid_Contri_count_V   NUMBER (22, 7);
    BEGIN
        --Get the sum of Contribution
        SELECT SUM (INITIAL_AMOUNT)
          INTO Mem_Statement_Sum_v
          FROM BAS_EXT.PART_WITH_DRW.MEMBER_ATC_STATEMENT (
                   SOCIAL_SECURITY_NUMBER,
                   '1-JAN-2000',
                   SYSDATE);

        --Get the count of contributions
        SELECT COUNT (DISTINCT PERIOD)
          INTO Mem_Statement_count_v
          FROM BAS_EXT.PART_WITH_DRW.MEMBER_ATC_STATEMENT (
                   SOCIAL_SECURITY_NUMBER,
                   '1-JAN-2000',
                   SYSDATE);

        --Get the count of missing months
        SELECT COUNT (1)
          INTO Mem_Missing_Contri_count_v
          FROM BAS_EXT.PART_WITH_DRW.MEM_MISSING_MTHS (
                   SOCIAL_SECURITY_NUMBER);

        --Get the count of stray contirbutions
        SELECT COUNT (1)
          INTO Mem_Stray_Contri_count_v
          FROM BAS_EXT.PART_WITH_DRW.MEM_STRAY_CONT (SOCIAL_SECURITY_NUMBER);

        --Get the count of double contributions
        SELECT COUNT (1)
          INTO Mem_Double_Contri_count_v
          FROM BAS_EXT.PART_WITH_DRW.MEM_DOUBLE_CONT (SOCIAL_SECURITY_NUMBER);

        --Get the count of underpayments
        SELECT COUNT (1)
          INTO Mem_Underpaid_Contri_count_V
          FROM BAS_EXT.PART_WITH_DRW.MEM_UNDER_PAYMENTS_CONT (
                   SOCIAL_SECURITY_NUMBER);

        SELECT Mem_Statement_count_v,
               Mem_Statement_Sum_v,
               Mem_Missing_Contri_count_v,
               Mem_Stray_Contri_count_v,
               Mem_Double_Contri_count_v,
               Mem_Underpaid_Contri_count_V
          INTO Mem_dash_board_X
          FROM DUAL;

        PIPE ROW (Mem_dash_board_X);
        RETURN;
    END MEMBER_DASHBOARD_X;

    ---  MEMBER_Manage_Account
    FUNCTION MEMBER_MANAGE_ACCOUNT_X (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_MANAGE_ACCOUNT_X_TBL
        PIPELINED
    IS
        Mem_manage_acount_X          MEMBER_MANAGE_ACCOUNT_X_REC;
        Mem_Bank_Dets_count_v        NUMBER (22, 7);
        Mem_Ben_Dets_count_v         NUMBER (22, 7);
        Mem_Employ_History_count_v   NUMBER (22, 7);
    BEGIN
        --Get count of Bank Details
        SELECT COUNT (1)
          INTO Mem_Bank_Dets_count_v
          FROM BAS_EXT.ATC_BANK_DETAILS b
         WHERE b.SSN = SOCIAL_SECURITY_NUMBER;

        --Get count of Beneficiaries
        SELECT COUNT (1)
          INTO Mem_Ben_Dets_count_v
          FROM BAS_EXT.PART_WITH_DRW.MEM_BEN_DETAILS (SOCIAL_SECURITY_NUMBER);

        --Get number of employers declared
        SELECT COUNT (DISTINCT EMPLOYER_NUMBER)
          INTO Mem_Employ_History_count_V
          FROM BAS_EXT.ATC_EMP_HISTORY y
         WHERE y.MEM_SSN = SOCIAL_SECURITY_NUMBER AND y.STATUS = 'SUBMITTED';


        SELECT Mem_Bank_Dets_count_v,
               Mem_Ben_Dets_count_v,
               Mem_Employ_History_count_v
          INTO Mem_manage_acount_X
          FROM DUAL;

        PIPE ROW (Mem_manage_acount_X);
        RETURN;
    END MEMBER_MANAGE_ACCOUNT_X;

    ---  MEMBER_ATC_KYC_CHECK
    FUNCTION MEMBER_CONTRI_X (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_CONTRI_X_TBL
        PIPELINED
    IS
        Mem_contri              MEMBER_CONTRI_X_REC;
        Mem_Statement_count_v   NUMBER (22, 7);
        Mem_Statement_Sum_v     NUMBER (22, 7);
    BEGIN
        --Get the sum of Contribution
        SELECT SUM (INITIAL_AMOUNT)
          INTO Mem_Statement_Sum_v
          FROM BAS_EXT.PART_WITH_DRW.MEMBER_ATC_STATEMENT (
                   SOCIAL_SECURITY_NUMBER,
                   '1-JAN-2000',
                   SYSDATE);

        --Get the count of contributions
        SELECT COUNT (1)
          INTO Mem_Statement_count_v
          FROM BAS_EXT.PART_WITH_DRW.MEMBER_ATC_STATEMENT (
                   SOCIAL_SECURITY_NUMBER,
                   '1-JAN-2000',
                   SYSDATE);

        SELECT Mem_Statement_count_v, Mem_Statement_Sum_v
          INTO Mem_contri
          FROM DUAL
         WHERE Mem_Statement_count_v IS NOT NULL;

        PIPE ROW (Mem_contri);
        RETURN;
    END MEMBER_CONTRI_X;

    FUNCTION MEM_CLAIM_COUNT_X (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEM_CLAIM_COUNT_X_TBL
        PIPELINED
    IS
        Mem_Claims        MEM_CLAIM_COUNT_X_REC;
        Mem_claim_count   NUMBER (10);
    BEGIN
        --get Claim count
        SELECT COUNT (1)
          INTO Mem_claim_count
          FROM siebel.s_contact sc, Siebel.s_ins_claim sic
         WHERE     sc.con_Cd = 'Member'
               AND sc.Member_flg = 'Y'
               AND sic.pr_con_id = sc.row_id
               AND sic.CONDITION NOT IN ('Terminated', 'Cancelled')
               AND sic.STATUS_CD NOT IN ('Terminated', 'Cancelled')
               AND sc.soc_Security_num = SOCIAL_SECURITY_NUMBER;


        SELECT Mem_claim_count
          INTO Mem_Claims
          FROM DUAL
         WHERE Mem_claim_count IS NOT NULL;

        PIPE ROW (Mem_Claims);
        RETURN;
    END MEM_CLAIM_COUNT_X;

    -- Start Member Get Contrib Balance
    -- Start Member Get Contrib Balance
    FUNCTION MEMBER_GET_CONTRIB_BALANCE (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_GET_CONTRIB_BALANCE_TBL
        PIPELINED
    IS
        -------------------------------------------------------------------------
        Partial_Payment_Amount   MEMBER_GET_CONTRIB_BALANCE_RC;
        x                        NUMBER (3);
        x_curr_nae               NUMBER (22, 4);
        v_contigency_nae         NUMBER (22, 4);
        v_mths_cont              NUMBER (3) := 0;
        x_cont                   NUMBER (10) := 0;
        v_int_rate               NUMBER (5, 4);
        v_me_rate                NUMBER;
        v_nae_ctr                NUMBER (22, 2) := 0.00;
        v_index_ratio            NUMBER (20, 8);
        v_IMC                    NUMBER (30, 4);
        v_total_IMC              NUMBER (30, 4) := 0.00;
        v_int                    NUMBER (30, 4) := 0.00;
        v_total_int              NUMBER (30, 4) := 0.00;
        v_index_amt              NUMBER (30, 4) := 0.00;
        v_total_cont             NUMBER (30, 4) := 0.00;
        v_lumpsum                NUMBER (30, 4) := 0.00;
        v_min_pen                NUMBER (30, 4) := 0.00;
        v_soc_security_num       VARCHAR2 (10);
        v_nrc                    VARCHAR2 (20);
        v_last_name              VARCHAR2 (500);
        v_First_name             VARCHAR2 (500);
        v_cbr                    NUMBER (2, 2);
        v_pwr                    NUMBER (2, 2);
        total_amt_of_contri      NUMBER (30, 4) := 0.00;
        balance_amt_of_contri    NUMBER (30, 4) := 0.00;
        s_nrc                    siebel.s_contact.csn%TYPE;
        s_birth_dt               siebel.s_contact.birth_dt%TYPE;
        s_contact_row_id         siebel.s_contact.row_id%TYPE;

        x_nrc                    siebel.s_contact.csn%TYPE;
        x_birth_dt               siebel.s_contact.birth_dt%TYPE;
        x_contact_row_id         siebel.s_contact.row_id%TYPE;
        x_soc_security_num       VARCHAR2 (10);
        x_last_name              VARCHAR2 (500);
        x_First_name             VARCHAR2 (500);
        v_normal_claim           VARCHAR2 (10);
        v_partial_claim          VARCHAR2 (10);
    BEGIN
        BEGIN
            SELECT x.ROW_ID,
                   x.LAST_NAME,
                   x.FST_NAME,
                   x.BIRTH_DT,
                   x.CSN
              INTO s_contact_row_id,
                   v_last_name,
                   v_First_name,
                   s_birth_dt,
                   v_nrc
              FROM siebel.s_contact x
             WHERE     x.con_cd = 'Member'
                   AND x.member_flg = 'Y'
                   AND x.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END;


        --Claim Check
        BEGIN
            SELECT PARTIAL_CLAIM_STATUS, NORMAL_CLAIM_STATUS
              INTO v_partial_claim, v_normal_claim
              FROM BAS_EXT.PART_WITH_DRW.MEMBER_ATC_CLAIM_CHECK (
                       SOCIAL_SECURITY_NUMBER);
        END;


          --          SELECT a."Social_Security_Number"
          --                     SOCIAL_SECURITY_NUMBER,
          --                 a."NRC"
          --                     NRC_NUMBER,
          --                 a."First_Name"
          --                     FIRST_NAME,
          --                 a."Last_Name"
          --                     LAST_NAME,
          --                 a."Age"
          --                     AGE,
          --                 NVL (SUM (c."Total_Contributions"), 0)
          --                     TOTAL_CONTRIBUTIONS_AMOUNT,
          --                 NVL (SUM (c."Contribution_Count"), 0)
          --                     NUMBER_OF_CONTRIBUTIONS,
          --                 v_partial_claim,
          --                 v_normal_claim
          --            INTO Partial_Payment_Amount
          --            FROM (  SELECT NVL (SUM (ii.item_Amt + ii.SURCHARGE_AMT), 0)
          --                               "Total_Contributions",
          --                           NVL (
          --                               COUNT (
          --                                   DISTINCT
          --                                          ii.person_id
          --                                       || ii.x_rt_year
          --                                       || ii.x_Rt_month),
          --                               0)
          --                               "Contribution_Count",
          --                           ii.person_id
          --                               row_id
          --                      --  INTO total_amt_of_contri,v_mths_cont
          --                      FROM siebel.s_invoice   si,
          --                           Siebel.s_invoice_item ii,
          --                           Siebel.s_org_ext   em
          --                     WHERE     ii.invoice_id = si.row_id
          --                           AND ii.type_cd = 'Success'
          --                           AND si.status_Cd = 'Success'
          --                           AND em.row_id = si.accnt_id
          --                           AND ii.person_id =
          --                               (SELECT row_id
          --                                  FROM siebel.s_contact sc
          --                                 WHERE sc.row_id = s_contact_row_id)
          --                           AND NOT EXISTS
          --                                   (SELECT NULL
          --                                      FROM BAS_EXT.ATC_MEM_CONTRI cx
          --                                     WHERE     (   cx.EMPLOYER_NUMBER
          --                                                || cx.MEM_ID
          --                                                || cx.ATC_YEAR
          --                                                || LPAD (cx.ATC_MONTH, 2, 0)) =
          --                                               (   em.ou_num
          --                                                || s_contact_row_id
          --                                                || si.x_rt_year
          --                                                || LPAD (si.x_rt_month, 2, 0))
          --                                           AND cx.TYPE IN ('STRAY')
          --                                           AND cX.STATUS NOT IN ('CANCELLED'))
          --                  GROUP BY ii.person_id) C
          --                 RIGHT JOIN
          --                 (SELECT sc.row_id              "Mem_id",
          --                         sc.soc_security_num    "Social_Security_Number",
          --                         sc.csn                 "NRC",
          --                         sc.fst_name            "First_Name",
          --                         sc.last_name           "Last_Name",
          --                         sc.CELL_PH_NUM         "Primary_Phone_Number",
          --                         sc.HOME_PH_NUM         "Secondary_Phone_Number",
          --                         sc.EMAIL_ADDR          "Email_Address",
          --                         TO_NUMBER (
          --                             SUBSTR (
          --                                 (  MONTHS_BETWEEN (
          --                                        TRUNC (SYSDATE),
          --                                        TO_DATE (
          --                                            TO_CHAR (s_birth_dt, 'DD-MON-YYYY'),
          --                                            'DD-MON-YYYY'))
          --                                  / 12),
          --                                 1,
          --                                 2))            "Age"
          --                    FROM SIEBEL.s_contact sc
          --                   WHERE     sc.con_cd = 'Member'
          --                         AND sc.Member_flg = 'Y'
          --                         AND sc.row_id = s_contact_row_id
          --                         AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER
          --                         AND sc.soc_security_num NOT LIKE '%P' --AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER
          --                                                              ) A
          --                     ON C.row_id = A."Mem_id"
          --        GROUP BY a."Social_Security_Number",
          --                 a."NRC",
          --                 a."First_Name",
          --                 a."Last_Name",
          --                 a."Age";

          SELECT z."SOCIAL_SECURITY_NUMBER",
                 z."NRC_NUMBER",
                 z."FIRST_NAME",
                 z."LAST_NAME",
                 z."AGE",
                 SUM (z."TOTAL_CONTRIBUTIONS_AMOUNT")
                     "TOTAL_CONTRIBUTIONS_AMOUNT",
                 SUM (z."NUMBER_OF_CONTRIBUTIONS")
                     "NUMBER_OF_CONTRIBUTIONS",
                 v_partial_claim,
                 v_normal_claim
            INTO Partial_Payment_Amount
            FROM (  SELECT a."Social_Security_Number"
                               "SOCIAL_SECURITY_NUMBER",
                           a."NRC"
                               "NRC_NUMBER",
                           a."First_Name"
                               "FIRST_NAME",
                           a."Last_Name"
                               "LAST_NAME",
                           a."Age"
                               "AGE",
                           NVL (SUM (c."Total_Contributions"), 0)
                               "TOTAL_CONTRIBUTIONS_AMOUNT",
                           NVL (SUM (c."Contribution_Count"), 0)
                               "NUMBER_OF_CONTRIBUTIONS"
                      --,
                      -- v_partial_claim,
                      --v_normal_claim
                      --   INTO Partial_Payment_Amount
                      FROM (  SELECT NVL (SUM (ii.item_Amt + ii.SURCHARGE_AMT), 0)
                                         "Total_Contributions",
                                     NVL (
                                         COUNT (
                                             DISTINCT
                                                    ii.person_id
                                                 || ii.x_rt_year
                                                 || ii.x_Rt_month),
                                         0)
                                         "Contribution_Count",
                                     ii.person_id
                                         row_id
                                --  INTO total_amt_of_contri,v_mths_cont
                                FROM siebel.s_invoice si,
                                     Siebel.s_invoice_item ii,
                                     Siebel.s_org_ext em
                               WHERE     ii.invoice_id = si.row_id
                                     AND ii.type_cd = 'Success'
                                     AND si.status_Cd = 'Success'
                                     AND em.row_id = si.accnt_id
                                     AND ii.person_id =
                                         (SELECT row_id
                                            FROM siebel.s_contact sc
                                           WHERE sc.row_id = s_contact_row_id)
                                     AND NOT EXISTS
                                             (SELECT NULL
                                                FROM BAS_EXT.ATC_MEM_CONTRI cx
                                               WHERE     (   cx.EMPLOYER_NUMBER
                                                          || cx.MEM_ID
                                                          || cx.ATC_YEAR
                                                          || LPAD (cx.ATC_MONTH,
                                                                   2,
                                                                   0)) =
                                                         (   em.ou_num
                                                          || s_contact_row_id
                                                          || si.x_rt_year
                                                          || LPAD (si.x_rt_month,
                                                                   2,
                                                                   0))
                                                     AND cx.TYPE IN ('STRAY')
                                                     AND cX.STATUS NOT IN
                                                             ('CANCELLED'))
                                     AND NOT EXISTS
                                             (SELECT NULL
                                                FROM BAS_EXT.ATC_MEM_CONTRI_WKD cy
                                               WHERE     (   cy.EMPLOYER_NUMBER
                                                          || cy.MEM_ID
                                                          || cy.ATC_YEAR
                                                          || LPAD (cy.ATC_MONTH,
                                                                   2,
                                                                   0)) =
                                                         (   em.ou_num
                                                          || s_contact_row_id
                                                          || si.x_rt_year
                                                          || LPAD (si.x_rt_month,
                                                                   2,
                                                                   0))
                                                     AND cy.STATUS = 'OPEN'
                                                     AND cy.STRAY_FLAG = 'S'
                                                     AND cy.TYPE IN
                                                             ('DOUBLE',
                                                              'UNDER_PAYMENTSx',
                                                              'UNDER_PAYMENTS_CLAIM',
                                                              'STRAY'))
                            --                                                              AND  NOT EXISTS (SELECT NULL
                            --                                                FROM BAS_EXT.ATC_MEM_CONTRI_WKD cy
                            --                                               WHERE     (   cy.EMPLOYER_NUMBER
                            --                                                          || cy.MEM_ID
                            --                                                          || cy.ATC_YEAR
                            --                                                          || LPAD (cy.ATC_MONTH,
                            --                                                                   2,
                            --                                                                   0)) =
                            --                                                         (   em.ou_num
                            --                                                          || s_contact_row_id
                            --                                                          || si.x_rt_year
                            --                                                          || LPAD (si.x_rt_month,
                            --                                                                   2,
                            --                                                                   0))
                            --                                                                       AND cy.TYPE IN ('UNDER_PAYMENTS_CLAIM')
                            --                           AND cy.STATUS = 'APPROVED'
                            --                                                     --AND cy.STATUS = 'OPEN'
                            --                                                     --AND cy.STRAY_FLAG = 'S'
                            --                                                     AND cy.TYPE IN
                            --                                                             ('UNDER_PAYMENTS_CLAIM'))
                            GROUP BY ii.person_id) C
                           RIGHT JOIN
                           (SELECT sc.row_id
                                       "Mem_id",
                                   sc.soc_security_num
                                       "Social_Security_Number",
                                   sc.csn
                                       "NRC",
                                   sc.fst_name
                                       "First_Name",
                                   sc.last_name
                                       "Last_Name",
                                   sc.CELL_PH_NUM
                                       "Primary_Phone_Number",
                                   sc.HOME_PH_NUM
                                       "Secondary_Phone_Number",
                                   sc.EMAIL_ADDR
                                       "Email_Address",
                                   TO_NUMBER (
                                       SUBSTR (
                                           (  MONTHS_BETWEEN (
                                                  TRUNC (SYSDATE),
                                                  TO_DATE (
                                                      TO_CHAR (s_birth_dt,
                                                               'DD-MON-YYYY'),
                                                      'DD-MON-YYYY'))
                                            / 12),
                                           1,
                                           2))
                                       "Age"
                              FROM SIEBEL.s_contact sc
                             WHERE     sc.con_cd = 'Member'
                                   AND sc.Member_flg = 'Y'
                                   AND sc.row_id = s_contact_row_id
                                   AND sc.soc_security_num =
                                       SOCIAL_SECURITY_NUMBER
                                   AND sc.soc_security_num NOT LIKE '%P' --AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER
                                                                        ) A
                               ON C.row_id = A."Mem_id"
                  GROUP BY a."Social_Security_Number",
                           a."NRC",
                           a."First_Name",
                           a."Last_Name",
                           a."Age"--                 UNION
                                  --                    SELECT sc.soc_security_num,
                                  --                           sc.csn          NRC_NUMBER,
                                  --                           sc.fst_name     FIRST_NAME,
                                  --                           sc.last_name    LAST_NAME,
                                  --                           TO_NUMBER (
                                  --                               SUBSTR (
                                  --                                   (  MONTHS_BETWEEN (
                                  --                                          TRUNC (SYSDATE),
                                  --                                          TO_DATE (
                                  --                                              TO_CHAR (sc.birth_dt,
                                  --                                                       'DD-MON-YYYY'),
                                  --                                              'DD-MON-YYYY'))
                                  --                                    / 12),
                                  --                                   1,
                                  --                                   2))     AGE,
                                  --                           SUM (ii.item_amt + ii.surcharge_amt),
                                  --                           COUNT (DISTINCT ATC_YEAR || LPAD (ATC_MONTH, 2, 0))
                                  --                      --INTO v_mths_cont
                                  --                      FROM BAS_EXT.ATC_MEM_CONTRI_WKD cx,
                                  --                           siebel.s_invoice        si,
                                  --                           siebel.s_invoice_item   ii,
                                  --                           siebel.s_contact        sc
                                  --                     WHERE     cx.TYPE IN ('UNDER_PAYMENTS_CLAIM')
                                  --                           AND cX.STATUS = 'APPROVED'
                                  --                           AND cx.MEM_SSN = SOCIAL_SECURITY_NUMBER
                                  --                           AND cx.MEM_SSN = sc.soc_security_num
                                  --                           AND sc.row_id = ii.person_id
                                  --                           AND cx.ATC_YEAR = ii.x_Rt_year
                                  --                           AND LPAD (cx.ATC_MONTH, 2, 0) =
                                  --                               LPAD (ii.x_rt_month, 2, 0)
                                  --                           AND sc.con_cd = 'Member'
                                  --                           AND sc.Member_flg = 'Y'
                                  --                           AND ii.invoice_id = si.row_id
                                  --                           AND ii.type_Cd = 'Success'
                                  --                           AND si.status_cd = 'Success'
                                  --                           AND NOT EXISTS
                                  --                                   (SELECT NULL
                                  --                                      FROM BAS_EXT.ATC_MEM_CONTRI cy
                                  --                                     WHERE     cx.MEM_SSN = cy.MEM_SSN
                                  --                                           AND cy.TYPE = 'UNDER_PAYMENTS_CLAIM'
                                  --                                           AND    cy.ATC_YEAR
                                  --                                               || LPAD (cy.ATC_MONTH, 2, 0)
                                  --                                               || cy.MEM_SSN
                                  --                                               || cy.EMPLOYER_NUMBER =
                                  --                                                  cx.ATC_YEAR
                                  --                                               || LPAD (cx.ATC_MONTH, 2, 0)
                                  --                                               || cx.MEM_SSN
                                  --                                               || cx.EMPLOYER_NUMBER)
                                  --                           AND cx.IS_GENUINE = 'Y'
                                  --                  GROUP BY sc.soc_security_num,
                                  --                           sc.csn,
                                  --                           sc.fst_name,
                                  --                           sc.last_name,
                                  --                           TO_NUMBER (
                                  --                               SUBSTR (
                                  --                                   (  MONTHS_BETWEEN (
                                  --                                          TRUNC (SYSDATE),
                                  --                                          TO_DATE (
                                  --                                              TO_CHAR (sc.birth_dt,
                                  --                                                       'DD-MON-YYYY'),
                                  --                                              'DD-MON-YYYY'))
                                  --                                    / 12),
                                  --                                   1,
                                  --                                   2))
                                  ) z
        GROUP BY z."SOCIAL_SECURITY_NUMBER",
                 z."NRC_NUMBER",
                 z."FIRST_NAME",
                 z."LAST_NAME",
                 z."AGE";

        PIPE ROW (Partial_Payment_Amount);
        RETURN;
    END MEMBER_GET_CONTRIB_BALANCE;

    FUNCTION EMP_STRAY_CONT (
        soc_security_num    siebel.s_contact.soc_security_num%TYPE,
        v_employer_number   SIEBEL.S_ORG_EXT.OU_NUM%TYPE)
        RETURN EMP_STRAY_CONT_TBL
        PIPELINED
    IS
        --Delare the check record inf employment histotry table status
        emp_hist_count          NUMBER (2);
        emp_hist_count_status   VARCHAR2 (10);


        --Declare the variables
        mem_stray               EMP_STRAY_CONT_REC;
        mem_id_v                SIEBEL.s_contact.row_id%TYPE;
        MEM_SSN_v               SIEBEL.s_contact.soc_Security_num%TYPE;
        NRC_v                   SIEBEL.s_contact.csn%TYPE;
        First_name_v            SIEBEL.s_contact.fst_name%TYPE;
        Last_Name_v             SIEBEL.s_contact.last_name%TYPE;
        Employer_Number_v       SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_name_v         SIEBEL.s_org_ext.name%TYPE;
        Zone_Number_v           SIEBEL.s_org_ext.country_division%TYPE;
        emp_id_v                SIEBEL.s_org_ext.row_id%TYPE;
        PERIOD_v                VARCHAR2 (10);
        year_v                  VARCHAR2 (4);
        month_v                 VARCHAR2 (2);
        flag_v                  VARCHAR2 (10);
        Station_v               siebel.s_lst_of_val.name%TYPE;
    BEGIN
        SELECT COUNT (1)
          INTO emp_hist_count
          FROM BAS_EXT.ATC_EMP_HISTORY y
         WHERE y.mem_ssn = soc_security_num AND y.STATUS = 'SUBMITTED';

        IF emp_hist_count >= 1
        THEN
            emp_hist_count_status := 'Y';
        ELSE
            emp_hist_count_status := 'N';
        END IF;

        IF emp_hist_count_status = 'N'
        THEN
            BEGIN
                SELECT mem_id_v,
                       MEM_SSN_v,
                       NRC_v,
                       First_name_v,
                       Last_Name_v,
                       Employer_Number_v,
                       Employer_name_v,
                       Zone_Number_v,
                       emp_id_v,
                       PERIOD_V,
                       year_v,
                       month_V,
                       flag_V,
                       Station_v
                  INTO mem_stray
                  FROM DUAL
                 WHERE MEM_SSN_v IS NOT NULL;

                PIPE ROW (mem_stray);
                RETURN;
            END;
        END IF;

        IF emp_hist_count_status = 'Y'
        THEN
            BEGIN
                FOR I
                    IN (SELECT mem_id,
                               MEM_SSN,
                               NRC,
                               First_name,
                               Last_Name,
                               Employer_Number,
                               Employer_name,
                               Zone_Number,
                               emp_id,
                               PERIOD,
                               year_x,
                               month_x,
                               (SELECT DISTINCT x.STATUS
                                  FROM BAS_EXT.ATC_MEM_CONTRI_WKD X
                                 WHERE        x.MEM_SSN
                                           || x.EMPLOYER_NUMBER
                                           || x.ATC_YEAR
                                           || LPAD (x.ATC_MONTH, 2, 0) =
                                              Y.MEM_SSN
                                           || Y.EMPLOYER_NUMBER
                                           || Y.YEAR_X
                                           || LPAD (Y.MONTH_X, 2, 0)
                                       AND x.STATUS = 'OPEN'
                                       AND X.TYPE = 'STRAY'
                                       AND x.EMPLOYER_NUMBER =
                                           v_employer_number)    flag,
                               name_x
                          FROM (SELECT sc.row_id
                                           mem_id,
                                       sc.soc_security_num
                                           MEM_SSN,
                                       sc.csn
                                           NRC,
                                       sc.fst_name
                                           First_name,
                                       sc.last_name
                                           Last_Name,
                                       og.ou_num
                                           Employer_Number,
                                       og.name
                                           Employer_name,
                                       og.COUNTRY_DIVISION
                                           Zone_Number,
                                       ii.x_account_id
                                           emp_id,
                                          A.x_rt_year
                                       || '/'
                                       || LPAD (A.x_rt_month, 2, 0)
                                           PERIOD,
                                       TO_CHAR (A.x_rt_year)
                                           year_x,
                                       LPAD (TO_CHAR (A.x_rt_month), 2, 0)
                                           month_x,
                                       ls.name
                                           name_x
                                  FROM SIEBEL.S_INVOICE       A,
                                       SIEBEL.S_INVOICE_ITEM  ii,
                                       SIEBEL.S_CONTACT       SC,
                                       siebel.s_org_ext       og,
                                       siebel.s_lst_of_val    ls
                                 WHERE     a.status_cd IN ('Success')
                                       AND sc.row_id = ii.person_id
                                       AND og.row_id = ii.x_account_id
                                       AND A.row_id = ii.invoice_id
                                       AND ii.type_Cd = 'Success'
                                       AND sc.con_cd = 'Member'
                                       AND sc.MEmber_flg = 'Y'
                                       AND og.ou_num = v_employer_number
                                       AND ls.TYPE = 'NPS_PROC_CTR'
                                       AND og.PROD_DIST_CD = ls.val
                                       AND sc.soc_security_num NOT LIKE '%P'
                                       AND sc.soc_security_num =
                                           soc_security_num     -- '100303408'
                                       AND NOT EXISTS
                                               (SELECT *
                                                  FROM BAS_EXT.ATC_EMP_HISTORY
                                                       x
                                                 WHERE     x.MEM_SSN =
                                                           soc_security_num -- '100303408'
                                                       AND x.MEM_SSN =
                                                           sc.soc_security_num
                                                       AND x.EMPLOYER_NUMBER =
                                                           og.ou_num
                                                       AND X.STATUS =
                                                           'SUBMITTED'
                                                       AND x.EMPLOYER_NUMBER =
                                                           v_employer_number
                                                       --AND ii.x_account_id = x.EMPL_ID
                                                       AND TO_NUMBER (
                                                                  A.x_rt_year
                                                               || LPAD (
                                                                      A.x_rt_month,
                                                                      2,
                                                                      0)) BETWEEN TO_NUMBER (
                                                                                         EXTRACT (
                                                                                             YEAR FROM x.START_DATE)
                                                                                      || LPAD (
                                                                                             EXTRACT (
                                                                                                 MONTH FROM x.START_DATE),
                                                                                             2,
                                                                                             0))
                                                                              AND TO_NUMBER (
                                                                                         EXTRACT (
                                                                                             YEAR FROM x.END_DATE)
                                                                                      || LPAD (
                                                                                             EXTRACT (
                                                                                                 MONTH FROM x.END_DATE),
                                                                                             2,
                                                                                             0))))
                               Y
                         WHERE     Y.MEM_SSN = soc_security_num
                               AND NOT EXISTS
                                       (SELECT NULL
                                          FROM BAS_EXT.ATC_MEM_CONTRI_WKD X
                                         WHERE        x.MEM_SSN
                                                   || x.EMPLOYER_NUMBER
                                                   || x.ATC_YEAR
                                                   || LPAD (x.ATC_MONTH,
                                                            2,
                                                            0) =
                                                      Y.MEM_SSN
                                                   || Y.EMPLOYER_NUMBER
                                                   || Y.YEAR_X
                                                   || LPAD (Y.MONTH_X, 2, 0)
                                               -- AND x.STATUS = 'APPROVED'
                                               AND X.TYPE = 'STRAY'
                                               AND X.STATUS NOT IN
                                                       ('CANCELLED')
                                               AND x.EMPLOYER_NUMBER =
                                                   v_employer_number)
                               AND NOT EXISTS
                                       (SELECT NULL
                                          FROM BAS_EXT.ATC_MEM_CONTRI X
                                         WHERE        x.MEM_SSN
                                                   || x.EMPLOYER_NUMBER
                                                   || x.ATC_YEAR
                                                   || LPAD (x.ATC_MONTH,
                                                            2,
                                                            0) =
                                                      Y.MEM_SSN
                                                   || Y.EMPLOYER_NUMBER
                                                   || Y.YEAR_X
                                                   || LPAD (Y.MONTH_X, 2, 0)
                                               AND X.TYPE = 'STRAY'
                                               AND X.STATUS NOT IN
                                                       ('CANCELLED')
                                               AND x.EMPLOYER_NUMBER =
                                                   v_employer_number)  --UNION
                                                                     --SELECT y.MEM_ID,
                                                                     --       y.MEM_SSN,
                                                                     --       sc.csn                                           NRC,
                                                                     --       sc.fst_name,
                                                                     --       sc.last_name,
                                                                     --       y.EMPLOYER_NUMBER,
                                                                     --       (SELECT og.name
                                                                     --          FROM Siebel.s_org_ext og
                                                                     --         WHERE og.ou_num = y.EMPLOYER_NUMBER)           EMPLOYER_NAME,
                                                                     --       y.ZONE_NUMBER,
                                                                     --       y.EMPL_ID,
                                                                     --       y.ATC_YEAR || '/' || LPAD (y.ATC_MONTH, 2, 0)    Period,
                                                                     --       y.ATC_YEAR,
                                                                     --       y.ATC_MONTH,
                                                                     --       y.STATUS                                         FLAG
                                                                     --  FROM BAS_EXT.ATC_MEM_CONTRI_WKD y, siebel.s_contact sc
                                                                     -- WHERE     sc.soc_Security_num = y.mem_ssn
                                                                     --       AND sc.con_cd = 'Member'
                                                                     --       AND sc.Member_flg = 'Y'
                                                                     --       AND y.STATUS = 'OPEN'
                                                                     --       AND MEM_SSN =soc_security_num
                                                                     --       AND y.TYPE = 'STRAY'
                                                                     )
                LOOP
                    mem_id_v := I.mem_id;
                    MEM_SSN_v := I.MEM_SSN;
                    NRC_v := I.NRC;
                    First_name_v := I.First_name;
                    Last_Name_v := I.Last_Name;
                    Employer_Number_v := I.Employer_Number;
                    Employer_name_v := I.Employer_name;
                    Zone_Number_v := I.Zone_Number;
                    emp_id_v := I.emp_id;
                    PERIOD_V := I.PERIOD;
                    year_v := I.year_x;
                    month_V := I.month_x;
                    flag_V := I.flag;
                    Station_v := I.name_x;


                    SELECT mem_id_v,
                           MEM_SSN_v,
                           NRC_v,
                           First_name_v,
                           Last_Name_v,
                           Employer_Number_v,
                           Employer_name_v,
                           Zone_Number_v,
                           emp_id_v,
                           PERIOD_V,
                           year_v,
                           month_V,
                           flag_V,
                           Station_v
                      INTO mem_stray
                      FROM DUAL
                     WHERE MEM_SSN_v IS NOT NULL;

                    PIPE ROW (mem_stray);
                END LOOP;
            END;
        END IF;

        RETURN;
    END EMP_STRAY_CONT;

    FUNCTION UNDPYMNT_STRAY_LIST (
        soc_security_num_X   siebel.s_contact.soc_security_num%TYPE)
        RETURN UNDPYMNT_STRAY_TBL
        PIPELINED
    IS
        MEM_STRAYS                 UNDPYMNT_STRAY_REC;
        Date_Created_v             BAS_EXT.ATC_MEM_CONTRI.CREATED%TYPE;
        Date_Claim_Paid_v          SIEBEL.S_INSCLM_ELMNT.ASGN_DT%TYPE;
        Social_Security_Number_v   BAS_EXT.ATC_MEM_CONTRI.MEM_SSN%TYPE;
        Employer_Number_v          BAS_EXT.ATC_MEM_CONTRI.EMPLOYER_NUMBER%TYPE;
        Employer_Name_v            Siebel.s_org_ext.name%TYPE;
        Period_v                   VARCHAR2 (100);
        Year_v                     BAS_EXT.ATC_MEM_CONTRI.ATC_YEAR%TYPE;
        Month_v                    BAS_EXT.ATC_MEM_CONTRI.ATC_MONTH%TYPE;
        Employee_Share_v           Siebel.s_invoice_item.ITEM_AMT%TYPE;
        Employer_Share_v           Siebel.s_invoice_item.SURCHARGE_AMT%TYPE;
        Station_Name_v             Siebel.s_org_ext.NAME%TYPE;
        Zone_code_v                Siebel.s_org_ext.COUNTRY_DIVISION%TYPE;
    BEGIN
        --Get the date the claims was Paid


        SELECT el.ASGN_DT
          INTO Date_Claim_Paid_v
          FROM Siebel.s_ins_claim     sic,
               Siebel.s_contact       sc,
               SIEBEL.S_INSCLM_ELMNT  el
         WHERE     sc.row_id = sic.pr_con_id
               AND sc.con_cd = 'Member'
               AND sc.soc_Security_num NOT LIKE '%P'
               AND sc.soc_Security_num = soc_security_num_X
               AND sc.Member_flg = 'Y'
               AND sic.VISIT_TYPE_CD = 'PRB'
               AND el.x_member_id = sc.row_id
               AND el.LIMIT = 'PRB';


        FOR I
            IN (  SELECT *
                    FROM (SELECT x.CREATED
                                     "Date_Created",
                                 x.MEM_SSN
                                     "Social_Security_Number",
                                 x.EMPLOYER_NUMBER
                                     "Employer_Number",
                                 og.name
                                     "Employer_Name",
                                 x.ATC_YEAR || '/' || LPAD (x.ATC_MONTH, 2, 0)
                                     "Period",
                                 LPAD (x.ATC_YEAR, 2, 0)
                                     "Year",
                                 x.ATC_MONTH
                                     "Month",
                                 ii.ITEM_AMT
                                     "Employee_Share",
                                 ii.SURCHARGE_AMT
                                     "Employer_Share",
                                 ls.NAME
                                     "Station_Name",
                                 og.COUNTRY_DIVISION
                                     "Zone_code"
                            FROM BAS_EXT.ATC_MEM_CONTRI x,
                                 Siebel.s_org_ext      og,
                                 Siebel.s_invoice      si,
                                 Siebel.s_invoice_item ii,
                                 Siebel.s_contact      sc,
                                 Siebel.s_lst_of_val   ls
                           WHERE     x.MEM_SSN = soc_security_num_X
                                 AND x.TYPE = 'STRAY'
                                 AND ii.invoice_id = si.row_id
                                 AND ii.ELEMENT_ID IS NULL
                                 AND si.accnt_id = og.row_id
                                 AND og.PROD_DIST_CD = ls.VAL
                                 AND ls.TYPE = 'NPS_PROC_CTR'
                                 AND ii.type_Cd = 'Success'
                                 AND si.status_Cd = 'Success'
                                 AND sc.row_id = ii.person_id
                                 AND sc.soc_security_num = x.MEM_SSN
                                 AND si.x_Rt_year || LPAD (si.x_Rt_month, 2, 0) =
                                     x.ATC_YEAR || LPAD (x.ATC_MONTH, 2, 0)
                                 AND sc.con_cd = 'Member'
                                 AND sc.Member_flg = 'Y'
                                 AND x.EMPLOYER_NUMBER = og.ou_num
                                 AND TO_NUMBER (
                                         TO_CHAR (x.CREATED, 'DDMMYYYY')) IN
                                         (SELECT TO_NUMBER (cy.DATES)
                                            FROM BAS_EXT.ATC_UNDPYMT_DATES cy)
                                 AND x.STATUS = 'CLOSED'
                          UNION
                          SELECT ii.CREATED
                                     "Date_Created",
                                 sc.soc_Security_num
                                     "Social_Security_Number",
                                 og.ou_num
                                     "Employer_Number",
                                 og.name
                                     "Employer_Name",
                                    ii.x_RT_year
                                 || '/'
                                 || LPAD (ii.x_RT_month, 2, 0)
                                     "Period",
                                 ii.x_RT_year
                                     "Year",
                                 LPAD (ii.x_RT_month, 2, 0)
                                     "Month",
                                 ii.ITEM_AMT
                                     "Employee_Share",
                                 ii.SURCHARGE_AMT
                                     "Employer_Share",
                                 ls.NAME
                                     "Station_Name",
                                 og.COUNTRY_DIVISION
                                     "Zone_code"
                            FROM Siebel.s_org_ext     og,
                                 Siebel.s_invoice     si,
                                 Siebel.s_invoice_item ii,
                                 Siebel.s_contact     sc,
                                 Siebel.s_lst_of_val  ls
                           WHERE     sc.soc_Security_num = soc_security_num_X
                                 AND ii.invoice_id = si.row_id
                                 AND si.accnt_id = og.row_id
                                 AND NVL (og.PROD_DIST_CD, 91) = ls.VAL
                                 AND ls.TYPE = 'NPS_PROC_CTR'
                                 AND ii.type_Cd = 'Success'
                                 AND si.status_Cd = 'Success'
                                 AND sc.row_id = ii.person_id
                                 AND sc.con_cd = 'Member'
                                 AND ii.ELEMENT_ID IS NULL
                                 AND sc.Member_flg = 'Y'
                                 AND TO_NUMBER (
                                         TO_CHAR (ii.CREATED, 'YYYYMMDD')) <=
                                     TO_NUMBER (
                                         TO_CHAR (Date_Claim_Paid_v,
                                                  'YYYYMMDD'))
                                 AND NOT EXISTS
                                         (SELECT *
                                            FROM bas_ext.atc_contributions ac
                                           WHERE ac.row_id = ii.row_id)
                                 AND NOT EXISTS
                                         (SELECT *
                                            FROM bas_ext.atc_contributions_add
                                                 ac
                                           WHERE ac.row_id = ii.row_id)
                                 AND NOT EXISTS
                                         (SELECT NULL
                                            FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD
                                                 zz
                                           WHERE     zz.SOC_SECURITY_NUM =
                                                     sc.soc_security_num
                                                 AND zz.CLAIM_NUMBER LIKE
                                                         'CLP-A-%')
                                 AND EXISTS
                                         (SELECT NULL
                                            FROM BAS_EXT.ATC_COMPUTATION_SHEET_HD
                                                 zz
                                           WHERE     zz.SOC_SECURITY_NUM =
                                                     sc.soc_security_num
                                                 AND zz.CLAIM_NUMBER LIKE
                                                         'CLP-%')
                                 AND ii.row_id IN
                                         (  SELECT MIN (yyi.row_id)
                                              FROM siebel.s_invoice_item yyi
                                             WHERE     yyi.person_id IN
                                                           (SELECT row_id
                                                              FROM siebel.s_contact
                                                             WHERE     con_Cd =
                                                                       'Member'
                                                                   AND soc_security_num =
                                                                       soc_security_num_X --'108000828'
                                                                                         )
                                                   AND yyi.type_cd = 'Success'
                                                   AND yyi.ELEMENT_ID IS NULL
                                                   AND TO_NUMBER (
                                                           TO_CHAR (yyi.CREATED,
                                                                    'YYYYMMDD')) <=
                                                       TO_NUMBER (
                                                           TO_CHAR (
                                                               Date_Claim_Paid_v,
                                                               'YYYYMMDD'))
                                                   AND EXISTS
                                                           (SELECT NULL
                                                              FROM siebel.s_invoice
                                                                   siy
                                                             WHERE     siy.status_Cd =
                                                                       'Success'
                                                                   AND yyi.invoice_id =
                                                                       siy.row_id)
                                          GROUP BY yyi.invoice_id))
                ORDER BY "Year" + 0, "Month" + 0 ASC)
        LOOP
            Date_Created_v := I."Date_Created";
            Social_Security_Number_v := I."Social_Security_Number";
            Employer_Number_v := I."Employer_Number";
            Employer_Name_v := I."Employer_Name";
            Period_v := I."Period";
            Year_v := I."Year";
            Month_v := I."Month";
            Employee_Share_v := I."Employee_Share";
            Employer_Share_v := I."Employer_Share";
            Station_Name_v := I."Station_Name";
            Zone_code_v := I."Zone_code";

            SELECT Date_Created_v,
                   Social_Security_Number_v,
                   Employer_Number_v,
                   Employer_Name_v,
                   Period_v,
                   Year_v,
                   Month_v,
                   Employee_Share_v,
                   Employer_Share_v,
                   Station_Name_v,
                   Zone_code_v
              INTO MEM_STRAYS
              FROM DUAL;

            PIPE ROW (MEM_STRAYS);
        END LOOP;

        RETURN;
    END UNDPYMNT_STRAY_LIST;

    FUNCTION MEMBER_UNDPYMT_COMPUTATION (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE,
        P_CLAIM_NUMBER           VARCHAR2,
        P_PAYMODE                VARCHAR2)
        RETURN MEMBER_ATC_COMPUTATION_TABLE
        PIPELINED
    IS
        --This command enables execution of DML commands such as ie(INSERT,UPDATE)
        PRAGMA AUTONOMOUS_TRANSACTION;
        -------------------------------------------------------------------------
        Partial_Payment_Amount       MEMBER_ATC_COMPUTATION_RECORD;
        x                            NUMBER (3);
        x_curr_nae                   NUMBER (22, 15);
        v_contigency_nae             NUMBER (22, 15);
        v_mths_cont                  NUMBER (3) := 0;
        v_int_rate                   NUMBER (22, 15);
        v_me_rate                    NUMBER;
        v_nae_ctr                    NUMBER (22, 15);
        v_index_ratio                NUMBER (22, 15);
        v_IMC                        NUMBER (22, 15);
        v_total_IMC                  NUMBER (22, 15);
        v_int                        NUMBER (22, 15);
        v_total_int                  NUMBER (22, 15);
        v_index_amt                  NUMBER (22, 15);
        v_total_cont                 NUMBER (22, 15);
        v_lumpsum                    NUMBER (22, 15);
        v_min_pen                    NUMBER (22, 15);
        v_mths_cont_2                NUMBER (22, 15);
        v_soc_security_num           VARCHAR2 (9);
        v_nrc                        VARCHAR2 (20);
        v_age                        NUMBER;
        v_last_name                  VARCHAR2 (500);
        v_First_name                 VARCHAR2 (500);
        v_cbr                        NUMBER (2, 2);
        v_pwr                        NUMBER (2, 2);
        total_amt_of_contri          NUMBER (22, 15) := 0.00;
        balance_amt_of_contri        NUMBER (22, 15) := 0.00;
        check_comp_hd_tbl            NUMBER;
        check_payments_tbl           NUMBER;
        check_compu_sht_tbl          NUMBER;
        check_contri_tbl             NUMBER := 0;
        check_bank_dets_tbl          NUMBER;
        ins_claim_check              NUMBER;
        ins_claim_x_check            NUMBER;
        check_xm_tbl                 NUMBER;
        s_payee_check                NUMBER;
        check_pay_meth_tbl           NUMBER;
        check_ins_clm_elm_tbl        NUMBER;
        mem_id                       VARCHAR (20);
        v_payee_account_number       VARCHAR2 (100);
        mem_bank_account_number      VARCHAR2 (100);
        mem_mobile_number            VARCHAR2 (100);
        mem_swift_code               VARCHAR2 (100);
        mem_bank_code                VARCHAR2 (100);
        mem_bank_name                VARCHAR2 (100);
        mem_bank_town                VARCHAR2 (100);
        mem_branch_name              VARCHAR2 (100);
        s_contact_row_id             Siebel.s_contact.row_id%TYPE;
        S_PAYEE_v                    NUMBER;
        s_pay_method_v               NUMBER;
        S_INSCLM_ELMNT_v             NUMBER;
        s_ins_claim_xm_v             NUMBER;
        ATC_COMPUTATION_SHEET_HD_v   NUMBER;
        s_ins_claim_v                NUMBER;
        prb_claim_date               DATE;
    BEGIN
        /*
    GET Computation parameters
    */
        BEGIN
            SELECT a.DURATION, b.DURATION
              INTO v_pwr, v_cbr
              FROM BAS_EXT.ATC_PAR_CONFIG a, BAS_EXT.ATC_PAR_CONFIG b
             WHERE     a.TYPE = 'NPS_CRITERIA'
                   AND a.TYPE = b.TYPE
                   AND a.UNIT = 'Rate'
                   AND b.UNIT = 'Rate'
                   AND a.DESCRIPTION IN ('Partial Withdraw Rate')
                   AND b.DESCRIPTION IN ('Contributions Balance Rate');



            --Get Date Paid
            SELECT DISTINCT TRUNC (sic.created)
              INTO prb_claim_date
              FROM siebel.s_contact sc, siebel.s_ins_claim sic
             WHERE     sic.pr_con_id = sc.row_id
                   AND sc.con_cd = 'Member'
                   AND sc.Member_flg = 'Y'
                   AND sic.VISIT_TYPE_CD = 'PRB'
                   AND sic.STATUS_CD = 'Paid'
                   AND sc.SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER;
        END;


        BEGIN
            SELECT x.ROW_ID,
                   x.LAST_NAME,
                   x.FST_NAME,
                   x.csn,
                   TO_NUMBER (
                       SUBSTR (
                           (  MONTHS_BETWEEN (
                                  TRUNC (SYSDATE),
                                  TO_DATE (
                                      TO_CHAR (x.birth_dt, 'DD-MON-YYYY'),
                                      'DD-MON-YYYY'))
                            / 12),
                           1,
                           2))
              INTO s_contact_row_id,
                   v_last_name,
                   v_First_name,
                   v_nrc,
                   v_age
              FROM siebel.s_contact x
             WHERE     x.con_cd = 'Member'
                   AND x.member_flg = 'Y'
                   AND x.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END;

        BEGIN
            /*---------------------------------------------------------------------------------------
             Early access to contributions -computation of access to contributions
            ---------------------------------------------------------------------------------------*/
            FOR I
                IN (  SELECT i.row_id
                                 Return_id,
                             t.row_id
                                 item_id,
                             x.row_id
                                 Member_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn
                                 nrc,
                             i.x_rt_year
                                 cont_Year,
                             i.x_rt_month
                                 cont_Month,
                             x.last_name
                                 last_name,
                             x.fst_name
                                 First_name,
                             t.gross_amt
                                 Gross_wage,
                             t.item_amt
                                 Employer_share,
                             t.surcharge_amt
                                 employee_share,
                             (t.item_amt + t.surcharge_amt)
                                 Total_contri,
                             (t.item_amt * v_cbr)
                                 EMPLOYEE_SHARE_BAL,
                             (t.surcharge_amt * v_cbr)
                                 EMPLOYER_SHARE_BAL,
                             (t.item_amt * v_cbr) + (t.surcharge_amt * v_cbr)
                                 Cont_bal_amt,
                             (t.item_amt * v_pwr)
                                 EMPLOYEE_SHARE_PARTIAL,
                             (t.surcharge_amt * v_pwr)
                                 EMPLOYER_SHARE_PARTIAL,
                             (t.item_amt * v_pwr) + (t.surcharge_amt * v_pwr)
                                 Partial_cont_amt
                        FROM siebel.s_contact     x,
                             siebel.s_invoice_item t,
                             siebel.s_invoice     i,
                             siebel.s_org_ext     em
                       WHERE     x.con_cd = 'Member'
                             AND x.member_flg = 'Y'
                             AND x.row_id = t.person_id
                             AND t.invoice_id = i.row_id
                             AND t.x_account_id = i.accnt_id
                             AND i.accnt_id = em.row_id
                             AND t.type_cd = 'Success'
                             AND i.status_cd = 'Success'
                             AND t.element_id IS NULL
                             AND x.soc_security_num = SOCIAL_SECURITY_NUMBER
                             AND EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI_WKD cx
                                       WHERE     (   cx.EMPLOYER_NUMBER
                                                  || cx.MEM_SSN
                                                  || cx.ATC_YEAR
                                                  || LPAD (cx.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || x.soc_security_num
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cx.TYPE IN
                                                     ('UNDER_PAYMENTS_CLAIM')
                                             AND cX.STATUS = 'APPROVED' ---Added portion to correct the Count of Eligible Contributions
                                             AND cx.IS_GENUINE = 'Y')
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD
                                             zz
                                       WHERE     zz.SOC_SECURITY_NUM =
                                                 x.soc_security_num
                                             AND zz.CLAIM_NUMBER LIKE 'CLP-A-%')
                             AND EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_COMPUTATION_SHEET_HD
                                             zz
                                       WHERE     zz.SOC_SECURITY_NUM =
                                                 x.soc_security_num
                                             AND zz.CLAIM_NUMBER LIKE 'CLP-%')
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_CONTRIBUTIONS ct
                                       WHERE ct.row_id = t.row_id)
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_CONTRIBUTIONS_ADD ctz
                                       WHERE ctz.row_id = t.row_id)
                             AND TO_NUMBER (TO_CHAR (t.CREATED, 'YYYYMMDD')) <=
                                 TO_NUMBER (
                                     TO_CHAR (prb_claim_date, 'YYYYMMDD'))
                             AND t.row_id IN
                                     (  SELECT MIN (yyi.row_id)
                                          FROM siebel.s_invoice_item yyi
                                         WHERE     yyi.person_id IN
                                                       (SELECT row_id
                                                          FROM siebel.s_contact
                                                         WHERE     con_Cd =
                                                                   'Member'
                                                               AND soc_security_num =
                                                                   SOCIAL_SECURITY_NUMBER --SOCIAL_SECURITY_NUMBER
                                                                                         )
                                               AND yyi.type_cd = 'Success'
                                               AND EXISTS
                                                       (SELECT NULL
                                                          FROM siebel.s_invoice
                                                               siy
                                                         WHERE     siy.status_Cd =
                                                                   'Success'
                                                               AND yyi.invoice_id =
                                                                   siy.row_id)
                                      GROUP BY yyi.invoice_id)
                    GROUP BY i.row_id,
                             t.row_id,
                             x.row_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn,
                             i.x_rt_year,
                             i.x_rt_month,
                             x.last_name,
                             x.fst_name,
                             t.gross_amt,
                             t.item_amt,
                             t.surcharge_amt,
                             (t.item_amt * v_cbr),
                             (t.surcharge_amt * v_cbr),
                             (t.item_amt * v_pwr),
                             (t.surcharge_amt * v_pwr))
            LOOP
                -- v_mths_cont := v_mths_cont + 1;
                v_soc_security_num := i.soc_security_num;
                v_nrc := i.nrc;
                v_last_name := i.last_name;
                v_First_name := i.First_name;


                /*
                NAE for year of contribution
                */
                BEGIN
                    SELECT NAE, P_INT, MER
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM siebel.CX_SLD_SCALE
                     WHERE year = i.cont_Year;
                END;



                BEGIN
                    SELECT NAE, NAE, MINPENSION
                      INTO x_curr_nae, v_contigency_nae, v_min_pen
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (
                               TO_CHAR (TO_CHAR (prb_claim_date, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (prb_claim_date, 'YYYY')) <
                   TO_NUMBER (i.cont_Year)
                THEN
                    v_index_ratio := 1;
                ELSE
                    IF NVL (v_nae_ctr, 0) > 0
                    THEN
                        v_index_ratio := NVL (x_curr_nae, 0) / v_nae_ctr;
                    ELSE
                        v_index_ratio := 0;
                    END IF;
                END IF;

                --monthly indexed contributions

                v_IMC := NVL (i.partial_cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions

                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --  To compute interest as at date claim processed
                -- x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||to_char(i.cont_Month)||i.cont_Year,'DDMMYYYY')) - 1);
                x :=
                    TRUNC (
                        MONTHS_BETWEEN (
                            prb_claim_date,
                            TO_DATE (
                                   '01'
                                || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                || TO_CHAR (i.cont_year),
                                'DDMMYYYY')));

                -- interest computation

                v_int :=
                      (  NVL (i.partial_cont_amt, 0)
                       * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                    - NVL (i.partial_cont_amt, 0);
                --  v_int := (nvl(i.partial_cont_amt,0)* power(1 + nvl(v_int_rate,0)/(12*100),x))-nvl(i.partial_cont_amt,0);
                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont :=
                    NVL (v_total_cont, 0) + NVL (i.partial_cont_amt, 0);

                --Total Contributions
                total_amt_of_contri :=
                    NVL (total_amt_of_contri, 0) + NVL (i.Total_contri, 0);

                --Balance Amount Contributions
                balance_amt_of_contri :=
                    NVL (balance_amt_of_contri, 0) + NVL (i.Cont_bal_amt, 0);

                --Store Member Row_id
                mem_id := i.Member_id;

                SELECT COUNT (1)
                  INTO check_contri_tbl
                  FROM BAS_EXT.ATC_CONTRIBUTIONS_ADD
                 WHERE ROW_ID = i.item_id;

                /*
                Insert into RAW DATA INTO  PARTIAL_CONTRIB_WITHDRAWAL TABLE*/

                IF check_contri_tbl = 0
                THEN
                    INSERT INTO BAS_EXT.ATC_CONTRIBUTIONS_ADD
                         VALUES (i.item_id,
                                 SYSDATE,
                                 '0-1',
                                 SYSDATE,
                                 '0-1',
                                 i.Return_id,
                                 i.Member_id,
                                 i.ou_num,
                                 i.name,
                                 i.soc_security_num,
                                 i.nrc,
                                 i.cont_Year,
                                 i.cont_Month,
                                 i.last_name,
                                 i.First_name,
                                 i.Gross_wage,
                                 i.Employer_share,
                                 i.employee_share,
                                 i.Total_contri,
                                 i.EMPLOYEE_SHARE_BAL,
                                 i.EMPLOYER_SHARE_BAL,
                                 i.Cont_bal_amt,
                                 i.EMPLOYEE_SHARE_PARTIAL,
                                 i.EMPLOYER_SHARE_PARTIAL,
                                 i.Partial_cont_amt);
                END IF;


                SELECT COUNT (1)
                  INTO check_compu_sht_tbl
                  FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_ITEM
                 WHERE ROW_ID = i.Return_id || '-' || i.Member_id;

                /*
                Insert into computation sheet details table
                */

                IF check_compu_sht_tbl = 0
                THEN
                    INSERT INTO BAS_EXT.ATC_COMPUTATION_SHEET_ADD_ITEM
                         VALUES (SUBSTR (i.soc_security_num, 1, 9),
                                 i.cont_year,
                                 LPAD (i.cont_month, 2, 0),
                                 i.EMPLOYEE_SHARE_PARTIAL,
                                 i.EMPLOYER_SHARE_PARTIAL,
                                 NVL (i.partial_cont_amt, 0),
                                 NVL (v_IMC, 0),
                                 NVL (v_int, 0),
                                 NVL (v_IMC, 0) + NVL (v_int, 0),
                                 SYSDATE,
                                 i.Return_id || '-' || i.Member_id);

                    /*
                    Update Member contributions in Main pension administration system
                    */
                    --         UPDATE

                    UPDATE Siebel.s_invoice_item xx
                       SET xx.LAST_UPD = SYSDATE,
                           xx.DB_LAST_UPD = SYSDATE,
                           xx.LAST_UPD_BY = '0-1',
                           xx.ITEM_AMT = i.EMPLOYEE_SHARE_BAL,
                           xx.SURCHARGE_AMT = i.EMPLOYER_SHARE_BAL,
                           xx.ELEMENT_ID = 'PRBA',
                           xx.INS_CLAIM_ID = P_CLAIM_NUMBER
                     WHERE xx.row_id = i.item_id;
                END IF;
            END LOOP;
        -- COMMIT;
        END;

        --Get the sequence values
        SELECT BAS_EXT.S_PAYEE_seq.NEXTVAL INTO S_PAYEE_v FROM DUAL;

        SELECT BAS_EXT.s_pay_method_seq.NEXTVAL INTO s_pay_method_v FROM DUAL;

        SELECT BAS_EXT.S_INSCLM_ELMNT_seq.NEXTVAL
          INTO S_INSCLM_ELMNT_v
          FROM DUAL;

        SELECT BAS_EXT.s_ins_claim_xm_seq.NEXTVAL
          INTO s_ins_claim_xm_v
          FROM DUAL;

        SELECT BAS_EXT.ATC_COMPUTATION_SHEET_HD_SEQ.NEXTVAL
          INTO ATC_COMPUTATION_SHEET_HD_v
          FROM DUAL;

        SELECT BAS_EXT.s_ins_claim_seq.NEXTVAL INTO s_ins_claim_v FROM DUAL;


        SELECT COUNT (DISTINCT ATC_YEAR || LPAD (ATC_MONTH, 2, 0))
          INTO v_mths_cont
          FROM BAS_EXT.ATC_MEM_CONTRI_WKD cx
         WHERE     cx.TYPE IN ('UNDER_PAYMENTS_CLAIM')
               AND cX.STATUS = 'APPROVED'
               AND cx.MEM_SSN = SOCIAL_SECURITY_NUMBER
               AND NOT EXISTS
                       (SELECT NULL
                          FROM BAS_EXT.ATC_MEM_CONTRI cy
                         WHERE     cx.MEM_SSN = cy.MEM_SSN
                               AND cy.TYPE = 'UNDER_PAYMENTS_CLAIM'
                               AND    cy.ATC_YEAR
                                   || LPAD (cy.ATC_MONTH, 2, 0)
                                   || cy.MEM_SSN
                                   || cy.EMPLOYER_NUMBER =
                                      cx.ATC_YEAR
                                   || LPAD (cx.ATC_MONTH, 2, 0)
                                   || cx.MEM_SSN
                                   || cx.EMPLOYER_NUMBER)
               AND cx.IS_GENUINE = 'Y';


        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));

        SELECT SOCIAL_SECURITY_NUMBER
                   "Social_Security_Number",
               v_nrc
                   "NRC",
               v_First_name
                   "First_Name",
               v_last_name
                   "Last_Name",
               v_age
                   "Age",
               total_amt_of_contri
                   Total_Contributions_Amount,
               NVL (v_mths_cont, 0) + NVL (v_mths_cont_2, 0)
                   Number_of_Contributions,
               NVL (v_total_cont, 0)
                   Partial_contributions_Amount,
               NVL (v_total_IMC, 0)
                   Partial_Indexed_Amount,
               NVL (v_total_int, 2)
                   Partial_Interest_Amount,
               NVL (v_index_amt, 0)
                   Index_Amount,
               NVL (v_lumpsum, 0)
                   Partial_Amount_Payable,
               NVL (balance_amt_of_contri, 0)
                   Balance_Contributions_Amount
          INTO Partial_Payment_Amount
          FROM DUAL;


        SELECT COUNT (1)
          INTO check_comp_hd_tbl
          FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD
         WHERE ROW_ID = mem_id;

        --Insert into computation summary table
        IF check_comp_hd_tbl = 0
        THEN
            INSERT INTO BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD
                  SELECT mem_id || '-ADD-' || ATC_COMPUTATION_SHEET_HD_v
                             ROW_ID,
                         SYSDATE
                             CREATED,
                         '0-1'
                             CREATED_BY,
                         SYSDATE
                             LAST_UPDATED,
                         '0-1'
                             LAST_UPDATED_BY,
                         P_CLAIM_NUMBER
                             CLAIM_NUMBER,
                         ATC_SOC_SECURITY_NUM
                             SOC_SECURITY_NUM,
                         'Paid'
                             CLAIM_STATUS,
                         P_PAYMODE
                             PAY_MODE,
                         SUM (ATC_CONTR_MEM)
                             CONTR_MEM,
                         SUM (ATC_CONTR_EMP)
                             CONTR_EMP,
                         SUM (ATC_CONTR_AMT)
                             CONTR_AMT,
                         SUM (ATC_CONTR_IDX)
                             CONTR_IDX,
                         SUM (ATC_CONTR_INT)
                             CONTR_INT,
                         v_lumpsum
                             ELIGIBLE_AMT
                    --INTO ROW_ID,CREATED,CREATED_BY,LAST_UPDATED ,LAST_UPDATED_BY,CLAIM_NUMBER,SOC_SECURITY_NUM ,CLAIM_STATUS,PAY_MODE,CONTR_MEM,CONTR_EMP,CONTR_AMT,CONTR_IDX,CONTR_INT,ELIGIBLE_AMT
                    FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_ITEM
                   WHERE ATC_SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER
                GROUP BY ATC_SOC_SECURITY_NUM;
        END IF;

        --  COMMIT;

        --mem_bank_account_number := '1234';
        -- mem_mobile_number := '1245';

        --Get Phone number
        SELECT CELL_PH_NUM
          INTO mem_mobile_number
          FROM SIEBEl.s_contact
         WHERE     soc_Security_num = SOCIAL_SECURITY_NUMBER
               AND con_cd = 'Member'
               AND Member_flg = 'Y';

        ---Check Bank Details
        SELECT COUNT (1)
          INTO check_bank_dets_tbl
          FROM BAS_EXT.ATC_BANK_DETAILS bd
         WHERE bd.mem_id = mem_id;

        IF check_bank_dets_tbl > 0
        THEN
            --            --Get Bank Details
            FOR c IN (SELECT ACCOUNT_NUMBER,
                             BANK_CODE,
                             SWIFT_CODE,
                             BANK_NAME,
                             TOWN,
                             BRANCH_NAME
                        INTO mem_bank_account_number,
                             mem_bank_code,
                             mem_swift_code,
                             mem_bank_name,
                             mem_bank_town,
                             mem_branch_name
                        FROM BAS_EXT.ATC_BANK_DETAILS bd
                       WHERE bd.SSN = SOCIAL_SECURITY_NUMBER)
            LOOP
                mem_bank_account_number := c.ACCOUNT_NUMBER;
                mem_bank_code := c.BANK_CODE;
                mem_swift_code := c.SWIFT_CODE;
                mem_bank_name := c.BANK_NAME;
                mem_bank_town := c.TOWN;
                mem_branch_name := c.BRANCH_NAME;
                EXIT;
            END LOOP;
        END IF;


        --Check paymode and select appropriate account details to pay to
        IF P_PAYMODE = 'M'
        THEN
            v_payee_account_number := mem_mobile_number;

            --            IF (   SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
            --                   '26097'
            --                OR SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
            --                   '26077')
            --            THEN
            --                mem_bank_code := '009777';
            --                mem_swift_code := '009777';
            --                mem_bank_name := 'AIRTEL';
            --                mem_bank_town := 'LUSAKA';
            --                mem_branch_name := 'HEAD OFFICE';
            --            END IF;

            IF (   SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
                   '26096'
                OR SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) =
                   '26076')
            THEN
                mem_bank_code := '009666';
                mem_swift_code := '009666';
                mem_bank_name := 'MTN';
                mem_bank_town := 'LUSAKA';
                mem_branch_name := 'HEAD OFFICE';
            END IF;
        --            IF (SUBSTR (REPLACE (mem_mobile_number, '+', ''), 1, 5) = '26095')
        --            THEN
        --                mem_bank_code := '00955';
        --                mem_swift_code := '00955';
        --                mem_bank_name := 'ZAMTEL';
        --                mem_bank_town := 'LUSAKA';
        --                mem_branch_name := 'HEAD OFFICE';
        --            END IF;
        ELSE
            v_payee_account_number := mem_bank_account_number;
        END IF;



        --Register Claim in Siebel Claim Tables
        --check ins claims table
        SELECT COUNT (1)
          INTO ins_claim_check
          FROM siebel.s_ins_claim sic
         WHERE sic.row_id = s_ins_claim_v || '-clm';

        IF ins_claim_check = 0
        THEN
            --INsert into ins_claims table

            INSERT INTO SIEbel.s_ins_claim (ROW_ID,
                                            CREATED,
                                            CREATED_BY,
                                            LAST_UPD,
                                            LAST_UPD_BY,
                                            MODIFICATION_NUM,
                                            CONFLICT_ID,
                                            INSCLAIM_NUM,
                                            AMT_PAID_OTHRPLNS,
                                            AMT_WITHHELD,
                                            CEM_DUE_DT,
                                            CLM_RECEIVED_DT,
                                            DB_LAST_UPD,
                                            EXCH_DT,
                                            SALVG_TOTALRCVRY,
                                            BU_ID,
                                            CLAIM_SERV_LOC,
                                            CONDITION,
                                            CURCY_CD,
                                            DB_LAST_UPD_SRC,
                                            PR_CON_ID,
                                            PR_TERR_ID,
                                            REFERRAL_NUM,
                                            REVISION_NUM,
                                            SRV_REQ_ID,
                                            STATUS_CD,
                                            SUB_PARTY_CD,
                                            VISIT_TYPE_CD,
                                            XREF_POLICY,
                                            X_OWNER_NAME,
                                            X_NPS_OWNER_ID)
                SELECT s_ins_claim_v || '-clm'               ROW_ID,
                       SYSDATE                               CREATED,
                       '0-1'                                 CREATED_BY,
                       SYSDATE                               LAST_UPD,
                       '0-1'                                 LAST_UPD_BY,
                       0                                     MODIFICATION_NUM,
                       0                                     CONFLICT_ID,
                       P_CLAIM_NUMBER                        INSCLAIM_NUM,
                       v_contigency_nae                      AMT_PAID_OTHRPLNS,
                       v_lumpsum                             AMT_WITHHELD,
                       SYSDATE                               CEM_DUE_DT,
                       SYSDATE                               CLM_RECEIVED_DT,
                       SYSDATE                               DB_LAST_UPD,
                       SYSDATE                               EXCH_DT,
                       x.CONTR_AMT                           SALVG_TOTALRCVRY,
                       '0-R9NH'                              BU_ID,
                       sc.fst_name || ' ' || sc.last_name    CLAIM_SERV_LOC,
                       x.CLAIM_STATUS                        CONDITION,
                       'ZMK'                                 CURCY_CD,
                       'PreRetirementBenefitSys'             DB_LAST_UPD_SRC,
                       sc.row_id                             PR_CON_ID,
                       '0-1'                                 PR_TERR_ID,
                       x.CONTR_IDX                           REFERRAL_NUM,
                       '0'                                   REVISION_NUM,
                       '0'                                   SRV_REQ_ID,
                       x.CLAIM_STATUS                        STATUS_CD,
                       '1-HUDF'                              SUB_PARTY_CD,
                       'PRBA'                                VISIT_TYPE_CD,
                       sc.csn                                XREF_POLICY,
                       'SADMIN'                              X_OWNER_NAME,
                       '0-1'                                 X_NPS_OWNER_ID
                  FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD  x,
                       siebel.s_contact                      sc
                 WHERE     sc.row_id || '-ADD-' || ATC_COMPUTATION_SHEET_HD_v =
                           x.row_id
                       AND sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y'
                       AND sc.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END IF;

        --check ins claims_x table
        SELECT COUNT (1)
          INTO ins_claim_x_check
          FROM siebel.s_ins_claim_x six
         WHERE six.row_id = s_ins_claim_v || '-clm';

        IF ins_claim_x_check = 0
        THEN
            --INsert into ins_claims_x table

            --Insert into ins_claim_x
            INSERT INTO siebel.s_ins_claim_x (ROW_ID,
                                              CREATED,
                                              CREATED_BY,
                                              LAST_UPD,
                                              LAST_UPD_BY,
                                              MODIFICATION_NUM,
                                              CONFLICT_ID,
                                              PAR_ROW_ID,
                                              ATTRIB_12,
                                              ATTRIB_14,
                                              ATTRIB_21,
                                              ATTRIB_31,
                                              ATTRIB_32,
                                              ATTRIB_33,
                                              DB_LAST_UPD,
                                              ATTRIB_46,
                                              DB_LAST_UPD_SRC)
                SELECT s_ins_claim_v || '-clm'       ROW_ID,
                       SYSDATE                       CREATED,
                       '0-1'                         CREATED_BY,
                       SYSDATE                       LAST_UPD,
                       '0-1'                         LAST_UPD_BY,
                       '0'                           MODIFICATION_NUM,
                       '0'                           CONFLICT_ID,
                       s_ins_claim_v || '-clm'       PAR_ROW_ID,
                       SYSDATE                       ATTRIB_12,
                       v_mths_cont                   ATTRIB_14,
                       v_total_int                   ATTRIB_21,
                       SYSDATE                       ATTRIB_31,
                       SYSDATE                       ATTRIB_32,
                       SYSDATE                       ATTRIB_33,
                       SYSDATE                       DB_LAST_UPD,
                       'SADMIN'                      ATTRIB_46,
                       'PreRetirementBenefitSys'     DB_LAST_UPD_SRC
                  FROM siebel.s_contact sc
                 WHERE     sc.soc_security_num = SOCIAL_SECURITY_NUMBER
                       AND sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y';
        END IF;


        --check  into Payee table

        SELECT COUNT (1)
          INTO s_payee_check
          FROM siebel.S_PAYEE sp
         WHERE sp.row_id = S_PAYEE_v || '-py';

        IF s_payee_check = 0
        THEN
            --INsert into Payees table
            INSERT INTO siebel.S_PAYEE (ROW_ID,
                                        CREATED,
                                        CREATED_BY,
                                        LAST_UPD,
                                        LAST_UPD_BY,
                                        MODIFICATION_NUM,
                                        CONFLICT_ID,
                                        NAME,
                                        DB_LAST_UPD,
                                        BILLER_INTG_NUM,
                                        DB_LAST_UPD_SRC,
                                        EST_ENR_DLY_CD,
                                        GROUP_INTG_NUM,
                                        LOGO_URL,
                                        PAYMENT_URL,
                                        PHONE_NUM,
                                        PRES_MTHD_CD,
                                        RESTRICT_MSG,
                                        X_CLAIM_ID,
                                        X_DOB)
                SELECT S_PAYEE_v || '-py'            ROW_ID,
                       SYSDATE                       CREATED,
                       '0-1'                         CREATED_BY,
                       SYSDATE                       LAST_UPD,
                       '0-1'                         LAST_UPD_BY,
                       0                             MODIFICATION_NUM,
                       0                             CONFLICT_ID,
                       S_PAYEE_v || '-py'            NAME,
                       SYSDATE                       DB_LAST_UPD,
                       sc.fst_name                   BILLER_INTG_NUM,
                       'PreRetirementBenefitSys'     DB_LAST_UPD_SRC,
                       sc.PER_TITLE                  EST_ENR_DLY_CD,
                       sc.last_name                  GROUP_INTG_NUM,
                       sc.soc_Security_num           LOGO_URL,
                       sc.soc_Security_num           PAYMENT_URL,
                       sc.CELL_PH_NUM                PHONE_NUM,
                       sc.csn                        PRES_MTHD_CD,
                       sc.csn                        RESTRICT_MSG,
                       s_ins_claim_v || '-clm'       X_CLAIM_ID,
                       sc.birth_dt                   X_DOB
                  FROM Siebel.s_contact sc
                 WHERE     sc.soc_Security_num = SOCIAL_SECURITY_NUMBER
                       AND sc.con_cd = 'Member'
                       AND sc.Member_flg = 'Y';
        END IF;


        SELECT COUNT (1)
          INTO check_pay_meth_tbl
          FROM siebel.s_pay_method
         WHERE row_id = s_pay_method_v || '-pm';


        IF check_pay_meth_tbl <= 0
        THEN
            INSERT INTO siebel.s_pay_method
                 VALUES (s_pay_method_v || '-pm',
                         SYSDATE,
                         '0-1',
                         SYSDATE,
                         '0-1',
                         0,
                         0,
                         'Active',
                         'EFT',
                         SYSDATE,
                         SYSDATE,
                         NULL,
                         NULL,
                         'N',
                         NULL,
                         NULL,
                         NULL,
                         v_payee_account_number,
                         NULL,
                         mem_branch_name,
                         S_PAYEE_v || '-py',
                         NULL,
                         NULL,
                         NULL,
                         'Pre Retirement Benefit Sys',
                         NULL,
                         NULL,
                         NULL,
                         mem_bank_name,
                         NULL,
                         NULL,
                         v_payee_account_number,
                         NULL,
                         NULL,
                         mem_bank_name,
                         NULL,
                         NULL,
                         mem_branch_name,
                         mem_id,
                         s_ins_claim_v || '-clm',
                         mem_bank_code,
                         SOCIAL_SECURITY_NUMBER,
                         mem_bank_code,
                         mem_bank_town,
                         'ZMW',
                         mem_swift_code,
                         NULL,
                         v_payee_account_number);
        END IF;


        SELECT COUNT (1)
          INTO check_ins_clm_elm_tbl
          FROM SIEBEL.S_INSCLM_ELMNT el
         WHERE el.row_id = S_INSCLM_ELMNT_v || '-elm';

        --Check  S_INSCLM_ELMNT table
        IF check_ins_clm_elm_tbl = 0
        THEN
            INSERT INTO SIEBEL.S_INSCLM_ELMNT (ROW_ID,
                                               CREATED,
                                               CREATED_BY,
                                               LAST_UPD,
                                               LAST_UPD_BY,
                                               MODIFICATION_NUM,
                                               CONFLICT_ID,
                                               INSCLM_ID,
                                               SEQ_NUM,
                                               TYPE_CD,
                                               ASGN_DT,
                                               TOT_COV_LMT_AMT,
                                               CLAIMANT_REF,
                                               LIMIT,
                                               STATUS_CD,
                                               X_MEMBER_ID,
                                               X_BEN_ID,
                                               X_PAY_METHOD_ID,
                                               X_PAYEE_ID)
                (SELECT S_INSCLM_ELMNT_v || '-elm'     ROW_ID,
                        SYSDATE                        CREATED,
                        '0-1'                          CREATED_BY,
                        SYSDATE                        LAST_UPD,
                        '0-1'                          LAST_UPD_BY,
                        '0'                            MODIFICATION_NUM,
                        '0'                            CONFLICT_ID,
                        s_ins_claim_v || '-clm'        INSCLM_ID,
                        SOCIAL_SECURITY_NUMBER         SEQ_NUM,
                        'Coverage'                     TYPE_CD,
                        SYSDATE                        ASGN_DT,
                        v_lumpsum                      TOT_COV_LMT_AMT,
                        'HEAD OFFICE'                  CLAIMANT_REF,
                        'PRBA'                         LIMIT,
                        'Ready for Payment'            STATUS_CD,
                        mem_id                         X_MEMBER_ID,
                        mem_id                         X_BEN_ID,
                        s_pay_method_v || '-pm'        X_PAY_METHOD_ID,
                        S_PAYEE_v || '-py'             X_PAYEE_ID
                   FROM DUAL);
        END IF;

        --Check claim_xm table
        SELECT COUNT (1)
          INTO check_xm_tbl
          FROM siebel.s_ins_claim_xm xm
         WHERE xm.row_id = s_ins_claim_xm_v || '-cxm';

        IF check_xm_tbl = 0
        THEN
            --insert into ins_claim_xm table
            INSERT INTO siebel.s_ins_claim_xm (ROW_ID,
                                               CREATED,
                                               CREATED_BY,
                                               LAST_UPD,
                                               LAST_UPD_BY,
                                               MODIFICATION_NUM,
                                               CONFLICT_ID,
                                               PAR_ROW_ID,
                                               NAME,
                                               TYPE,
                                               ATTRIB_11,
                                               ATTRIB_25,
                                               ATTRIB_26,
                                               ATTRIB_30,
                                               DB_LAST_UPD,
                                               ATTRIB_02,
                                               ATTRIB_04,
                                               ATTRIB_05,
                                               ATTRIB_34,
                                               ATTRIB_37,
                                               DB_LAST_UPD_SRC,
                                               X_PAYEE_ID)
                SELECT s_ins_claim_xm_v || '-cxm'     ROW_ID,
                       SYSDATE                        CREATED,
                       '0-1'                          CREATED_BY,
                       SYSDATE                        LAST_UPD,
                       '0-1'                          LAST_UPD_BY,
                       '0'                            MODIFICATION_NUM,
                       '0'                            CONFLICT_ID,
                       s_ins_claim_v || '-clm'        PAR_ROW_ID,
                       s_ins_claim_xm_v || '-cxm'     NAME,
                       'Pension'                      TYPE,
                       'Y'                            ATTRIB_11,
                       v_lumpsum                      ATTRIB_25,
                       SYSDATE                        ATTRIB_26,
                       SYSDATE                        ATTRIB_30,
                       SYSDATE                        DB_LAST_UPD,
                       'Paid'                         ATTRIB_02,
                       s_pay_method_v || '-pm'        ATTRIB_04,
                       mem_id                         ATTRIB_05,
                       'HEAD OFFICE'                  ATTRIB_34,
                       'PRBA'                         ATTRIB_37,
                       'PreRetirementBenefitSys'      DB_LAST_UPD_SRC,
                       S_PAYEE_v || '-py'             X_PAYEE_ID
                  FROM DUAL;
        END IF;

        COMMIT;

        PIPE ROW (Partial_Payment_Amount);
        RETURN;
    END MEMBER_UNDPYMT_COMPUTATION;

    FUNCTION MEMBER_ADD_ELIGIBILITY_CHECK (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_ADD_ELIGIBILITY_TBL
        PIPELINED
    IS
        -------------------------------------------------------------------------
        Partial_Payment_Amount       MEMBER_ADD_ELIGIBILITY_RECORD;
        x                            NUMBER (3);
        x_curr_nae                   NUMBER (22, 15);
        v_contigency_nae             NUMBER (22, 15);
        v_mths_cont                  NUMBER (3) := 0;
        v_int_rate                   NUMBER (22, 15);
        v_me_rate                    NUMBER;
        v_nae_ctr                    NUMBER (22, 15);
        v_index_ratio                NUMBER (22, 15);
        v_IMC                        NUMBER (22, 15);
        v_total_IMC                  NUMBER (22, 15);
        v_int                        NUMBER (22, 15);
        v_total_int                  NUMBER (22, 15);
        v_index_amt                  NUMBER (22, 15);
        v_total_cont                 NUMBER (22, 15);
        v_lumpsum                    NUMBER (22, 15);
        v_min_pen                    NUMBER (22, 15);
        v_mths_cont_2                NUMBER (22, 15);
        v_soc_security_num           VARCHAR2 (9);
        v_nrc                        VARCHAR2 (20);
        v_age                        NUMBER;
        v_last_name                  VARCHAR2 (500);
        v_First_name                 VARCHAR2 (500);
        v_cbr                        NUMBER (2, 2);
        v_pwr                        NUMBER (2, 2);
        total_amt_of_contri          NUMBER (22, 15) := 0.00;
        balance_amt_of_contri        NUMBER (22, 15) := 0.00;
        check_comp_hd_tbl            NUMBER;
        check_payments_tbl           NUMBER;
        check_compu_sht_tbl          NUMBER;
        check_contri_tbl             NUMBER := 0;
        check_bank_dets_tbl          NUMBER;
        ins_claim_check              NUMBER;
        ins_claim_x_check            NUMBER;
        check_xm_tbl                 NUMBER;
        s_payee_check                NUMBER;
        check_pay_meth_tbl           NUMBER;
        check_ins_clm_elm_tbl        NUMBER;
        mem_id                       VARCHAR (20);
        v_payee_account_number       VARCHAR2 (100);
        mem_bank_account_number      VARCHAR2 (100);
        mem_mobile_number            VARCHAR2 (100);
        mem_swift_code               VARCHAR2 (100);
        mem_bank_code                VARCHAR2 (100);
        mem_bank_name                VARCHAR2 (100);
        mem_bank_town                VARCHAR2 (100);
        mem_branch_name              VARCHAR2 (100);
        s_contact_row_id             Siebel.s_contact.row_id%TYPE;
        S_PAYEE_v                    NUMBER;
        s_pay_method_v               NUMBER;
        S_INSCLM_ELMNT_v             NUMBER;
        s_ins_claim_xm_v             NUMBER;
        ATC_COMPUTATION_SHEET_HD_v   NUMBER;
        s_ins_claim_v                NUMBER;
        prb_claim_date               DATE;
    BEGIN
        /*
    GET Computation parameters
    */
        BEGIN
            SELECT a.DURATION, b.DURATION
              INTO v_pwr, v_cbr
              FROM BAS_EXT.ATC_PAR_CONFIG a, BAS_EXT.ATC_PAR_CONFIG b
             WHERE     a.TYPE = 'NPS_CRITERIA'
                   AND a.TYPE = b.TYPE
                   AND a.UNIT = 'Rate'
                   AND b.UNIT = 'Rate'
                   AND a.DESCRIPTION IN ('Partial Withdraw Rate')
                   AND b.DESCRIPTION IN ('Contributions Balance Rate');



            --Get Date Paid
            SELECT DISTINCT TRUNC (sic.created)
              INTO prb_claim_date
              FROM siebel.s_contact sc, siebel.s_ins_claim sic
             WHERE     sic.pr_con_id = sc.row_id
                   AND sc.con_cd = 'Member'
                   AND sc.Member_flg = 'Y'
                   AND sic.VISIT_TYPE_CD = 'PRB'
                   AND sic.STATUS_CD = 'Paid'
                   AND sc.SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER;
        END;


        BEGIN
            SELECT x.ROW_ID,
                   x.LAST_NAME,
                   x.FST_NAME,
                   x.csn,
                   TO_NUMBER (
                       SUBSTR (
                           (  MONTHS_BETWEEN (
                                  TRUNC (SYSDATE),
                                  TO_DATE (
                                      TO_CHAR (x.birth_dt, 'DD-MON-YYYY'),
                                      'DD-MON-YYYY'))
                            / 12),
                           1,
                           2))
              INTO s_contact_row_id,
                   v_last_name,
                   v_First_name,
                   v_nrc,
                   v_age
              FROM siebel.s_contact x
             WHERE     x.con_cd = 'Member'
                   AND x.member_flg = 'Y'
                   AND x.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END;

        BEGIN
            /*---------------------------------------------------------------------------------------
             Early access to contributions -computation of access to contributions
            ---------------------------------------------------------------------------------------*/
            FOR I
                IN (  SELECT i.row_id
                                 Return_id,
                             t.row_id
                                 item_id,
                             x.row_id
                                 Member_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn
                                 nrc,
                             i.x_rt_year
                                 cont_Year,
                             i.x_rt_month
                                 cont_Month,
                             x.last_name
                                 last_name,
                             x.fst_name
                                 First_name,
                             t.gross_amt
                                 Gross_wage,
                             t.item_amt
                                 Employer_share,
                             t.surcharge_amt
                                 employee_share,
                             (t.item_amt + t.surcharge_amt)
                                 Total_contri,
                             (t.item_amt * v_cbr)
                                 EMPLOYEE_SHARE_BAL,
                             (t.surcharge_amt * v_cbr)
                                 EMPLOYER_SHARE_BAL,
                             (t.item_amt * v_cbr) + (t.surcharge_amt * v_cbr)
                                 Cont_bal_amt,
                             (t.item_amt * v_pwr)
                                 EMPLOYEE_SHARE_PARTIAL,
                             (t.surcharge_amt * v_pwr)
                                 EMPLOYER_SHARE_PARTIAL,
                             (t.item_amt * v_pwr) + (t.surcharge_amt * v_pwr)
                                 Partial_cont_amt
                        FROM siebel.s_contact     x,
                             siebel.s_invoice_item t,
                             siebel.s_invoice     i,
                             siebel.s_org_ext     em
                       WHERE     x.con_cd = 'Member'
                             AND x.member_flg = 'Y'
                             AND x.row_id = t.person_id
                             AND t.invoice_id = i.row_id
                             AND t.x_account_id = i.accnt_id
                             AND i.accnt_id = em.row_id
                             AND t.type_cd = 'Success'
                             AND i.status_cd = 'Success'
                             AND x.soc_security_num = SOCIAL_SECURITY_NUMBER
                             AND EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_MEM_CONTRI_WKD cx
                                       WHERE     (   cx.EMPLOYER_NUMBER
                                                  || cx.MEM_SSN
                                                  || cx.ATC_YEAR
                                                  || LPAD (cx.ATC_MONTH, 2, 0)) =
                                                 (   em.ou_num
                                                  || x.soc_security_num
                                                  || i.x_rt_year
                                                  || LPAD (i.x_rt_month, 2, 0))
                                             AND cx.TYPE IN
                                                     ('UNDER_PAYMENTS_CLAIM')
                                             AND cX.STATUS = 'APPROVED' ---Added portion to correct the Count of Eligible Contributions
                                             AND cx.IS_GENUINE = 'Y')
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_COMPUTATION_SHEET_ADD_HD
                                             zz
                                       WHERE     zz.SOC_SECURITY_NUM =
                                                 x.soc_security_num
                                             AND zz.CLAIM_NUMBER LIKE 'CLP-A-%')
                             AND EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_COMPUTATION_SHEET_HD
                                             zz
                                       WHERE     zz.SOC_SECURITY_NUM =
                                                 x.soc_security_num
                                             AND zz.CLAIM_NUMBER LIKE 'CLP-%')
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_CONTRIBUTIONS ct
                                       WHERE ct.row_id = t.row_id)
                             AND NOT EXISTS
                                     (SELECT NULL
                                        FROM BAS_EXT.ATC_CONTRIBUTIONS_ADD ctz
                                       WHERE ctz.row_id = t.row_id)
                             AND TO_NUMBER (TO_CHAR (t.CREATED, 'YYYYMMDD')) <=
                                 TO_NUMBER (
                                     TO_CHAR (prb_claim_date, 'YYYYMMDD'))
                             AND t.row_id IN
                                     (  SELECT MIN (yyi.row_id)
                                          FROM siebel.s_invoice_item yyi
                                         WHERE     yyi.person_id IN
                                                       (SELECT row_id
                                                          FROM siebel.s_contact
                                                         WHERE     con_Cd =
                                                                   'Member'
                                                               AND soc_security_num =
                                                                   SOCIAL_SECURITY_NUMBER --SOCIAL_SECURITY_NUMBER
                                                                                         )
                                               AND yyi.type_cd = 'Success'
                                               AND EXISTS
                                                       (SELECT NULL
                                                          FROM siebel.s_invoice
                                                               siy
                                                         WHERE     siy.status_Cd =
                                                                   'Success'
                                                               AND yyi.invoice_id =
                                                                   siy.row_id)
                                      GROUP BY yyi.invoice_id)
                    GROUP BY i.row_id,
                             t.row_id,
                             x.row_id,
                             em.ou_num,
                             em.name,
                             x.soc_security_num,
                             t.x_csn,
                             i.x_rt_year,
                             i.x_rt_month,
                             x.last_name,
                             x.fst_name,
                             t.gross_amt,
                             t.item_amt,
                             t.surcharge_amt,
                             (t.item_amt * v_cbr),
                             (t.surcharge_amt * v_cbr),
                             (t.item_amt * v_pwr),
                             (t.surcharge_amt * v_pwr))
            LOOP
                -- v_mths_cont := v_mths_cont + 1;
                v_soc_security_num := i.soc_security_num;
                v_nrc := i.nrc;
                v_last_name := i.last_name;
                v_First_name := i.First_name;


                /*
                NAE for year of contribution
                */
                BEGIN
                    SELECT NAE, P_INT, MER
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM siebel.CX_SLD_SCALE
                     WHERE year = i.cont_Year;
                END;



                BEGIN
                    SELECT NAE, NAE, MINPENSION
                      INTO x_curr_nae, v_contigency_nae, v_min_pen
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (
                               TO_CHAR (TO_CHAR (prb_claim_date, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (prb_claim_date, 'YYYY')) <
                   TO_NUMBER (i.cont_Year)
                THEN
                    v_index_ratio := 1;
                ELSE
                    IF NVL (v_nae_ctr, 0) > 0
                    THEN
                        v_index_ratio := NVL (x_curr_nae, 0) / v_nae_ctr;
                    ELSE
                        v_index_ratio := 0;
                    END IF;
                END IF;

                --monthly indexed contributions

                v_IMC := NVL (i.partial_cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions

                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --  To compute interest as at date claim processed
                -- x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||to_char(i.cont_Month)||i.cont_Year,'DDMMYYYY')) - 1);
                x :=
                    TRUNC (
                        MONTHS_BETWEEN (
                            prb_claim_date,
                            TO_DATE (
                                   '01'
                                || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                || TO_CHAR (i.cont_year),
                                'DDMMYYYY')));

                -- interest computation

                v_int :=
                      (  NVL (i.partial_cont_amt, 0)
                       * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                    - NVL (i.partial_cont_amt, 0);
                --  v_int := (nvl(i.partial_cont_amt,0)* power(1 + nvl(v_int_rate,0)/(12*100),x))-nvl(i.partial_cont_amt,0);
                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont :=
                    NVL (v_total_cont, 0) + NVL (i.partial_cont_amt, 0);

                --Total Contributions
                total_amt_of_contri :=
                    NVL (total_amt_of_contri, 0) + NVL (i.Total_contri, 0);

                --Balance Amount Contributions
                balance_amt_of_contri :=
                    NVL (balance_amt_of_contri, 0) + NVL (i.Cont_bal_amt, 0);

                --Store Member Row_id
                mem_id := i.Member_id;
            END LOOP;
        -- COMMIT;
        END;

        --Get Correct Contribution count
        --Get Contributions Count
        SELECT COUNT (DISTINCT ATC_YEAR || LPAD (ATC_MONTH, 2, 0))
          INTO v_mths_cont
          FROM BAS_EXT.ATC_MEM_CONTRI_WKD cx, bas_ext.workflow_summary y
         WHERE     cx.TYPE IN ('UNDER_PAYMENTS_CLAIM')
               AND cX.STATUS = 'APPROVED'
               --AND cx.MEM_SSN = '108000828'
               AND y.SUB_STATUS = 'APPROVED'
               AND y.APPROVAL_ITEM_REFERENCE_ID = cx.REFERENCE
               AND y.APPROVAL_ITEM_TYPE = 'MEMBER_UNDER_PAYMENTS_CLAIM'
               AND y.CATEGORY = 'EMPLOYMENT_HISTORY'
               AND cx.MEM_SSN = SOCIAL_SECURITY_NUMBER
               AND y.NARRATION1 = cx.MEM_SSN;


        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));

        SELECT SOCIAL_SECURITY_NUMBER
                   "Social_Security_Number",
               v_nrc
                   "NRC",
               v_First_name
                   "First_Name",
               v_last_name
                   "Last_Name",
               v_age
                   "Age",
               total_amt_of_contri
                   Total_Contributions_Amount,
               ROUND (NVL (v_mths_cont, 0), 2)
                   Number_of_Contributions,
               ROUND (NVL (v_total_cont, 0), 2)
                   Partial_contributions_Amount,
               ROUND (NVL (v_total_IMC, 0), 2)
                   Partial_Indexed_Amount,
               ROUND (NVL (v_total_int, 2), 2)
                   Partial_Interest_Amount,
               ROUND (NVL (v_index_amt, 0), 2)
                   Index_Amount,
               ROUND (NVL (v_lumpsum, 0), 2)
                   Partial_Amount_Payable,
               ROUND (NVL (balance_amt_of_contri, 0), 2)
                   Balance_Contributions_Amount
          INTO Partial_Payment_Amount
          FROM DUAL;



        --  COMMIT;

        --mem_bank_account_number := '1234';
        -- mem_mobile_number := '1245';

        --Get Phone number
        SELECT CELL_PH_NUM
          INTO mem_mobile_number
          FROM SIEBEl.s_contact
         WHERE     soc_Security_num = SOCIAL_SECURITY_NUMBER
               AND con_cd = 'Member'
               AND Member_flg = 'Y';

        PIPE ROW (Partial_Payment_Amount);
        RETURN;
    END MEMBER_ADD_ELIGIBILITY_CHECK;

    FUNCTION MEMBER_INITIAL_CLAIM_DETAILS (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_ADD_ELIGIBILITY_TBL
        PIPELINED
    IS
        -------------------------------------------------------------------------
        Partial_Payment_Amount       MEMBER_ADD_ELIGIBILITY_RECORD;
        x                            NUMBER (3);
        x_curr_nae                   NUMBER (22, 15);
        v_contigency_nae             NUMBER (22, 15);
        v_mths_cont                  NUMBER (3) := 0;
        v_int_rate                   NUMBER (22, 15);
        v_me_rate                    NUMBER;
        v_nae_ctr                    NUMBER (22, 15);
        v_index_ratio                NUMBER (22, 15);
        v_IMC                        NUMBER (22, 15);
        v_total_IMC                  NUMBER (22, 15);
        v_int                        NUMBER (22, 15);
        v_total_int                  NUMBER (22, 15);
        v_index_amt                  NUMBER (22, 15);
        v_total_cont                 NUMBER (22, 15);
        v_lumpsum                    NUMBER (22, 15);
        v_min_pen                    NUMBER (22, 15);
        v_soc_security_num           VARCHAR2 (9);
        v_nrc                        VARCHAR2 (20);
        v_age                        NUMBER;
        v_last_name                  VARCHAR2 (500);
        v_First_name                 VARCHAR2 (500);
        v_cbr                        NUMBER (2, 2);
        v_pwr                        NUMBER (2, 2);
        total_amt_of_contri          NUMBER (22, 15) := 0.00;
        balance_amt_of_contri        NUMBER (22, 15) := 0.00;
        check_comp_hd_tbl            NUMBER;
        check_payments_tbl           NUMBER;
        check_compu_sht_tbl          NUMBER;
        check_contri_tbl             NUMBER := 0;
        check_bank_dets_tbl          NUMBER;
        ins_claim_check              NUMBER;
        ins_claim_x_check            NUMBER;
        check_xm_tbl                 NUMBER;
        s_payee_check                NUMBER;
        check_pay_meth_tbl           NUMBER;
        check_ins_clm_elm_tbl        NUMBER;
        mem_id                       VARCHAR (20);
        v_payee_account_number       VARCHAR2 (100);
        mem_bank_account_number      VARCHAR2 (100);
        mem_mobile_number            VARCHAR2 (100);
        mem_swift_code               VARCHAR2 (100);
        mem_bank_code                VARCHAR2 (100);
        mem_bank_name                VARCHAR2 (100);
        mem_bank_town                VARCHAR2 (100);
        mem_branch_name              VARCHAR2 (100);
        s_contact_row_id             Siebel.s_contact.row_id%TYPE;
        S_PAYEE_v                    NUMBER;
        s_pay_method_v               NUMBER;
        S_INSCLM_ELMNT_v             NUMBER;
        s_ins_claim_xm_v             NUMBER;
        ATC_COMPUTATION_SHEET_HD_v   NUMBER;
        s_ins_claim_v                NUMBER;
        prb_claim_date               DATE;
    BEGIN
        /*
    GET Computation parameters
    */
        BEGIN
            SELECT a.DURATION, b.DURATION
              INTO v_pwr, v_cbr
              FROM BAS_EXT.ATC_PAR_CONFIG a, BAS_EXT.ATC_PAR_CONFIG b
             WHERE     a.TYPE = 'NPS_CRITERIA'
                   AND a.TYPE = b.TYPE
                   AND a.UNIT = 'Rate'
                   AND b.UNIT = 'Rate'
                   AND a.DESCRIPTION IN ('Partial Withdraw Rate')
                   AND b.DESCRIPTION IN ('Contributions Balance Rate');



            --Get Date Paid
            SELECT DISTINCT TRUNC (sic.created)
              INTO prb_claim_date
              FROM siebel.s_contact sc, siebel.s_ins_claim sic
             WHERE     sic.pr_con_id = sc.row_id
                   AND sc.con_cd = 'Member'
                   AND sc.Member_flg = 'Y'
                   AND sic.VISIT_TYPE_CD = 'PRB'
                   AND sic.STATUS_CD = 'Paid'
                   AND sc.SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER;
        END;


        BEGIN
            SELECT x.ROW_ID,
                   x.LAST_NAME,
                   x.FST_NAME,
                   x.csn,
                   TO_NUMBER (
                       SUBSTR (
                           (  MONTHS_BETWEEN (
                                  TRUNC (SYSDATE),
                                  TO_DATE (
                                      TO_CHAR (x.birth_dt, 'DD-MON-YYYY'),
                                      'DD-MON-YYYY'))
                            / 12),
                           1,
                           2))
              INTO s_contact_row_id,
                   v_last_name,
                   v_First_name,
                   v_nrc,
                   v_age
              FROM siebel.s_contact x
             WHERE     x.con_cd = 'Member'
                   AND x.member_flg = 'Y'
                   AND x.soc_security_num = SOCIAL_SECURITY_NUMBER;
        END;

        BEGIN
            /*---------------------------------------------------------------------------------------
             Early access to contributions -computation of access to contributions
            ---------------------------------------------------------------------------------------*/
            FOR I IN (SELECT return_id,
                             row_id                item_id,
                             member_id,
                             employer_number       ou_num,
                             employer_name         name,
                             soc_security_num      soc_security_num,
                             nrc,
                             cont_year,
                             cont_month,
                             last_name,
                             first_name,
                             gross_wage,
                             employer_share,
                             employee_share,
                             TOT_CONTRIBUTIONS     Total_contri,
                             EMPLOYEE_SHARE_BAL,
                             EMPLOYER_SHARE_BAL,
                             TOT_EMPLOYEE_BAL      Cont_bal_amt,
                             EMPLOYEE_SHARE_PARTIAL,
                             EMPLOYER_SHARE_PARTIAL,
                             PARTIAL_CONT_AMT
                        FROM BAS_EXT.ATC_CONTRIBUTIONS
                       WHERE SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER)
            LOOP
                -- v_mths_cont := v_mths_cont + 1;
                v_soc_security_num := i.soc_security_num;
                v_nrc := i.nrc;
                v_last_name := i.last_name;
                v_First_name := i.First_name;


                /*
                NAE for year of contribution
                */
                BEGIN
                    SELECT NAE, P_INT, MER
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM siebel.CX_SLD_SCALE
                     WHERE year = i.cont_Year;
                END;



                BEGIN
                    SELECT NAE, NAE, MINPENSION
                      INTO x_curr_nae, v_contigency_nae, v_min_pen
                      FROM siebel.CX_SLD_SCALE
                     WHERE year =
                           TO_NUMBER (
                               TO_CHAR (TO_CHAR (prb_claim_date, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (prb_claim_date, 'YYYY')) <
                   TO_NUMBER (i.cont_Year)
                THEN
                    v_index_ratio := 1;
                ELSE
                    IF NVL (v_nae_ctr, 0) > 0
                    THEN
                        v_index_ratio := NVL (x_curr_nae, 0) / v_nae_ctr;
                    ELSE
                        v_index_ratio := 0;
                    END IF;
                END IF;

                --monthly indexed contributions

                v_IMC := NVL (i.partial_cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions

                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --  To compute interest as at date claim processed
                -- x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||to_char(i.cont_Month)||i.cont_Year,'DDMMYYYY')) - 1);
                x :=
                    TRUNC (
                        MONTHS_BETWEEN (
                            prb_claim_date,
                            TO_DATE (
                                   '01'
                                || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                || TO_CHAR (i.cont_year),
                                'DDMMYYYY')));

                -- interest computation

                v_int :=
                      (  NVL (i.partial_cont_amt, 0)
                       * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                    - NVL (i.partial_cont_amt, 0);
                --  v_int := (nvl(i.partial_cont_amt,0)* power(1 + nvl(v_int_rate,0)/(12*100),x))-nvl(i.partial_cont_amt,0);
                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont :=
                    NVL (v_total_cont, 0) + NVL (i.partial_cont_amt, 0);

                --Total Contributions
                total_amt_of_contri :=
                    NVL (total_amt_of_contri, 0) + NVL (i.Total_contri, 0);

                --Balance Amount Contributions
                balance_amt_of_contri :=
                    NVL (balance_amt_of_contri, 0) + NVL (i.Cont_bal_amt, 0);

                --Store Member Row_id
                mem_id := i.Member_id;
            END LOOP;
        -- COMMIT;
        END;


        --Get Correct Contribution count
        --Get Contributions Count
        SELECT COUNT (DISTINCT cx.CONT_YEAR || LPAD (cx.CONT_MONTH, 2, 0))
          INTO v_mths_cont
          FROM BAS_EXT.ATC_CONTRIBUTIONS cx
         WHERE cx.SOC_SECURITY_NUM = SOCIAL_SECURITY_NUMBER;



        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));

        SELECT SOCIAL_SECURITY_NUMBER
                   "Social_Security_Number",
               v_nrc
                   "NRC",
               v_First_name
                   "First_Name",
               v_last_name
                   "Last_Name",
               v_age
                   "Age",
               total_amt_of_contri
                   Total_Contributions_Amount,
               ROUND (NVL (v_mths_cont, 0), 2)
                   Number_of_Contributions,
               ROUND (NVL (v_total_cont, 0), 2)
                   Partial_contributions_Amount,
               ROUND (NVL (v_total_IMC, 0), 2)
                   Partial_Indexed_Amount,
               ROUND (NVL (v_total_int, 2), 2)
                   Partial_Interest_Amount,
               ROUND (NVL (v_index_amt, 0), 2)
                   Index_Amount,
               ROUND (NVL (v_lumpsum, 0), 2)
                   Partial_Amount_Payable,
               ROUND (NVL (balance_amt_of_contri, 0), 2)
                   Balance_Contributions_Amount
          INTO Partial_Payment_Amount
          FROM DUAL;



        --  COMMIT;

        --mem_bank_account_number := '1234';
        -- mem_mobile_number := '1245';

        --Get Phone number
        SELECT CELL_PH_NUM
          INTO mem_mobile_number
          FROM SIEBEl.s_contact
         WHERE     soc_Security_num = SOCIAL_SECURITY_NUMBER
               AND con_cd = 'Member'
               AND Member_flg = 'Y';

        PIPE ROW (Partial_Payment_Amount);
        RETURN;
    END MEMBER_INITIAL_CLAIM_DETAILS;

    FUNCTION MEMBER_CLAIM_SUMMARY (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_CLAIM_SUMMARY_TBL
        PIPELINED
    IS
        CURSOR mem_summary IS
            (SELECT a.*, 'PRB_UNDERPAYMENT_CLAIM' Claim_type
               FROM BAS_EXT.PART_WITH_DRW.MEMBER_ADD_ELIGIBILITY_CHECK (
                        SOCIAL_SECURITY_NUMBER) a
             UNION
             SELECT b.*, 'PRB_INITIAL_CLAIM'
               FROM BAS_EXT.PART_WITH_DRW.MEMBER_INITIAL_CLAIM_DETAILS (
                        SOCIAL_SECURITY_NUMBER) b);
    BEGIN
        FOR REC_MEM IN mem_summary
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END MEMBER_CLAIM_SUMMARY;

    FUNCTION MEMBER_CLAIM_LIST (
        SOCIAL_SECURITY_NUMBER   SIEBEL.s_contact.soc_security_num%TYPE)
        RETURN MEMBER_CLAIM_LIST_TBL
        PIPELINED
    IS
        CURSOR mem_claims IS
            (SELECT sc.csn                            "Nrc_Number",
                    sc.soc_Security_num               "Social_Security_Number",
                    fst_name                          "First_Name",
                    sc.last_name                      "Last_Name",
                    sic.INSCLAIM_NUM                  "Claim_Number",
                    ROUND (et.TOT_COV_LMT_AMT, 2)     "Amount_Paid",
                    sic.VISIT_TYPE_CD                 "Claim_Type",
                    sic.STATUS_CD                     "Status"
               FROM siebel.s_ins_claim     sic,
                    siebel.s_contact       sc,
                    SIEBEL.S_INSCLM_ELMNT  et
              WHERE     sc.row_id = sic.pr_con_id
                    AND sc.con_cd = 'Member'
                    AND sc.Member_flg = 'Y'
                    AND et.INSCLM_ID = sic.ROW_ID
                    --AND sic.INSCLAIM_NUM='CLP-A-104044395'
                    AND sc.soc_Security_num = SOCIAL_SECURITY_NUMBER
                    AND sic.CONDITION NOT IN ('Cancelled'));
    BEGIN
        FOR REC_MEM IN mem_claims
        LOOP
            PIPE ROW (REC_MEM);
        END LOOP;

        RETURN;
    END MEMBER_CLAIM_LIST;
END;
/