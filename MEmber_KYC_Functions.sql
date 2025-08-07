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
	
	

