/* Formatted on 03/02/2024 4:57:08 pm (QP5 v5.391) */
CREATE OR REPLACE PACKAGE BODY BAS_EXT.PENALTY_WAIVER
AS
    --- EMPLOYER WEAVER FUNCTION
    FUNCTION EMPLOYER_WAIVER_STATUS (
        Employer_num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_WAIVER_STATUS_TBL
        PIPELINED
    IS
        Employer_Weaver_status       EMPLOYER_WAIVER_STATUS_RC;
        Employer_Number_v            SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v              SIEBEL.s_org_ext.name%TYPE;
        Employer_Existance_status    VARCHAR2 (100);
        outstanding_Penalty_Status   VARCHAR2 (100);
        unposted_Status              VARCHAR2 (100);
        unbalanced_Status            VARCHAR2 (100);
        missing_periods_status       VARCHAR2 (100);
        unpaid_periods_status        VARCHAR2 (100);
        agreement_status             VARCHAR2 (100);
        Penalty_Weaver_status        VARCHAR2 (100);

        Employer_Existance_count     NUMBER;
        outstanding_Penalty_count    NUMBER;
        unposted_count               NUMBER;
        unbalanced_count             NUMBER;
        unpaid_periods_count         NUMBER;
        missing_periods_count        NUMBER;
        agreement_count              NUMBER;
    BEGIN
        --Check for Employer Existance
        SELECT COUNT (1)
          INTO Employer_Existance_count
          FROM TABLE (BAS_EXT.PENALTY_WAIVER.EMPLOYER_SEARCH (Employer_num))
         WHERE EMPLOYER_NUMBER IS NOT NULL;

        IF Employer_Existance_count = 0
        THEN
            Employer_Existance_status := 'Employer_Does_Not_Exists';
        ELSE
            Employer_Existance_status := 'Employer_Exists';
        END IF;

        --Check for oustanding Penalty on an Employer
        SELECT COUNT (1)
          INTO outstanding_Penalty_count
          FROM TABLE (BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY (Employer_num))
         WHERE EMPLOYER_NUMBER IS NOT NULL;

        IF outstanding_Penalty_count = 0
        THEN
            outstanding_Penalty_status := 'Fail';
        ELSE
            outstanding_Penalty_status := 'Pass';
        END IF;

        --Check for any Unposted Return on an Employer
        SELECT COUNT (1)
          INTO unposted_count
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.EMPLOYER_UNPOSTED_RT (Employer_num))
         WHERE EMPLOYER_NUMBER IS NOT NULL;

        IF unposted_count = 0
        THEN
            unposted_status := 'Pass';
        ELSE
            unposted_status := 'Fail';
        END IF;

        --Check for any Unbalanced Return Periods Per Employer
        SELECT COUNT (1)
          INTO unbalanced_count
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.EMPLOYER_UNBALANCED_RT (
                       Employer_num))
         WHERE     EMPLOYER_NUMBER IS NOT NULL
               AND RETURN_DUE_AMOUNT <> RETURN_PAID_AMOUNT;

        IF unbalanced_count = 0
        THEN
            unbalanced_status := 'Pass';
        ELSE
            unbalanced_status := 'Fail';
        END IF;


        --Check for any Missing  Periods Per Employer
        SELECT COUNT (1)
          INTO missing_periods_count
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.Emplyr_Missg_Prds_LST (
                       Employer_num))
         WHERE EMPLOYER_NUMBER IS NOT NULL;

        --missing_periods_count:=0;

        IF missing_periods_count = 0
        THEN
            missing_periods_status := 'Pass';
        ELSE
            missing_periods_status := 'Fail';
        END IF;


        --Check for any Unpaid Periods
        --        SELECT COUNT (1)
        --          INTO unpaid_periods_count
        --          FROM TABLE (
        --                   BAS_EXT.PENALTY_WAIVER.Emplyr_unpaid_Prds_LST (
        --                       Employer_num))
        --         WHERE EMPLOYER_NUMBER IS NOT NULL;

        --This has been changed to allow employers with unpaid periods to apply for waiver
        unpaid_periods_status := 'Pass';


        --        IF unpaid_periods_count = 0
        --        THEN
        --            unpaid_periods_status := 'Pass';
        --        ELSE
        --            unpaid_periods_status := 'Pass';
        --        END IF;

        --Todo
        --        --Check Agreement Status
        SELECT COUNT (1)
          INTO agreement_count
          FROM BAS_EXT.PNW_AGREEMENTS_HEADER
         WHERE STATUS = 'Active' AND EMPLOYER_NUMBER = Employer_num;

        IF agreement_count = 0
        THEN
            agreement_status := 'Pass';
        ELSE
            agreement_status := 'Fail';
        END IF;

        IF Employer_Existance_status = 'Employer_Exists'
        THEN
            FOR I
                IN (SELECT EMPLOYER_NUMBER, EMPLOYER_NAME
                      FROM TABLE (
                               BAS_EXT.PENALTY_WAIVER.EMPLOYER_SEARCH (
                                   Employer_num))
                     WHERE EMPLOYER_NUMBER IS NOT NULL)
            LOOP
                Employer_Number_v := I.EMPLOYER_NUMBER;
                Employer_Name_v := I.EMPLOYER_NAME;
            END LOOP;
        END IF;

        IF outstanding_Penalty_Status = 'Pass'
        THEN
            IF     unposted_Status = 'Pass'
               AND unbalanced_Status = 'Pass'
               AND missing_periods_status = 'Pass'
               AND unpaid_periods_status = 'Pass'
            THEN
                Penalty_Weaver_status := 'Pass';
            ELSE
                Penalty_Weaver_status := 'Fail';
            END IF;
        ELSE
            Penalty_Weaver_status := 'Employer_Has_No_Outstanding_Penalty';
        END IF;

        --To do
        --agreement_status := 'N/A';

        IF Employer_Existance_status = 'Employer_Exists'
        THEN
            SELECT Employer_Number_v,
                   Employer_Name_v,
                   unposted_Status,
                   unbalanced_Status,
                   missing_periods_status,
                   unpaid_periods_status,
                   agreement_status,
                   Employer_Existance_status,
                   Penalty_Weaver_status
              INTO Employer_Weaver_status
              FROM DUAL;
        ELSE
            unposted_Status := 'Fail';
            unbalanced_Status := 'Fail';
            Penalty_Weaver_status := 'Fail';
            missing_periods_status := 'Fail';
            unpaid_periods_status := 'Fail';
            agreement_status := 'Fail';
            Employer_Number_v := Employer_Num;

            IF Employer_Name_v IS NOT NULL
            THEN
                SELECT Employer_Number_v,
                       Employer_Name_v,
                       unposted_Status,
                       unbalanced_Status,
                       Employer_Existance_status,
                       missing_periods_status,
                       unpaid_periods_status,
                       agreement_status,
                       Penalty_Weaver_status
                  INTO Employer_Weaver_status
                  FROM DUAL
                 WHERE Employer_Name_v IS NOT NULL;
            ELSE
                SELECT Employer_Number_v,
                       Employer_Name_v,
                       unposted_Status,
                       unbalanced_Status,
                       Employer_Existance_status,
                       missing_periods_status,
                       unpaid_periods_status,
                       agreement_status,
                       Penalty_Weaver_status
                  INTO Employer_Weaver_status
                  FROM DUAL
                 WHERE Employer_Name_v IS NOT NULL;
            END IF;
        END IF;

        PIPE ROW (Employer_Weaver_status);
        RETURN;
    END EMPLOYER_WAIVER_STATUS;

    --Check for Employer KYC
    FUNCTION EMPLOYER_KYC_STATUS (Employer_num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_KYC_STATUS_TBL
        PIPELINED
    IS
        --Declare Variables
        Employer_kyc               EMPLOYER_KYC_STATUS_RC;
        Employer_Number_v          SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v            SIEBEL.s_org_ext.name%TYPE;

        contact_status_v           VARCHAR (10);
        entity_status_V            VARCHAR (10);
        return_status_v            VARCHAR (10);
        unposted_Status_v          VARCHAR2 (10);
        unbalanced_Status_v        VARCHAR2 (10);
        missing_periods_status_v   VARCHAR2 (10);
        unpaid_periods_status_v    VARCHAR2 (10);
        employer_kyc_status_v      VARCHAR2 (10);



        entity_count               NUMBER;
        return_count               NUMBER;
        employer_contact_count     NUMBER;
    BEGIN
        --Get Employer Name and EMployer Number
        SELECT ou_num
          INTO Employer_number_v
          FROM siebel.s_org_ext
         WHERE ou_num = employer_num;

        SELECT name
          INTO Employer_name_v
          FROM siebel.s_org_ext
         WHERE ou_num = employer_num;

        SELECT UNPOSTED_STATUS
          INTO unposted_Status_v
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.EMPLOYER_WAIVER_STATUS (
                       Employer_num));

        SELECT UNBALANCED_STATUS
          INTO unbalanced_Status_v
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.EMPLOYER_WAIVER_STATUS (
                       Employer_num));

        SELECT MISSING_PERIODS_STATUS
          INTO missing_periods_status_v
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.EMPLOYER_WAIVER_STATUS (
                       Employer_num));


        unpaid_periods_status_v := 'Pass';

        --Stop Checking for unpaid periods
        --        SELECT UNPAID_PERIODS_STATUS
        --          INTO unpaid_periods_status_v
        --          FROM TABLE (
        --                   BAS_EXT.PENALTY_WAIVER.EMPLOYER_WAIVER_STATUS (
        --                       Employer_num));


        --check for email and phone number
        SELECT COUNT (1)
          INTO employer_contact_count
          FROM BAS_EXT.PNW_CONTACT_DETAILS
         WHERE EMPLOYER_NUMBER = Employer_num;


        IF employer_contact_count > 0
        THEN
            contact_status_v := 'Pass';
        ELSE
            contact_status_v := 'Fail';
        END IF;


        --Check return kyc
        IF     unposted_Status_v = 'Pass'
           AND unbalanced_Status_v = 'Pass'
           AND missing_periods_status_v = 'Pass'
           AND unpaid_periods_status_v = 'Pass'
        THEN
            return_status_v := 'Pass';
        ELSE
            return_status_v := 'Fail';
        END IF;


        --Check Entity kyc
        SELECT COUNT (1)
          INTO entity_count
          FROM BAS_EXT.PNW_TPIN_DETAILS
         WHERE EMPLOYER_NUMBER = Employer_num;

        IF entity_count = 0
        THEN
            entity_status_v := 'Fail';
        ELSE
            entity_status_v := 'Pass';
        END IF;

        IF     contact_status_v = 'Pass'
           AND entity_status_v = 'Pass'
           AND return_status_v = 'Pass'
        THEN
            employer_kyc_status_v := 'Pass';
        ELSE
            employer_kyc_status_v := 'Fail';
        END IF;

        SELECT Employer_Number_v,
               Employer_Name_v,
               contact_status_v,
               entity_status_v,
               return_status_v,
               employer_kyc_status_v
          INTO Employer_kyc
          FROM DUAL;

        PIPE ROW (Employer_kyc);
        RETURN;
    END EMPLOYER_KYC_STATUS;

    --Function to Check Employer Existance
    FUNCTION EMPLOYER_SEARCH (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN SEARCH_EMPLOYER_TABLE
        PIPELINED
    IS
        --Declare Variables
        Employer            SEARCH_EMPLOYER_REC;
        Employer_Number_v   SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v     SIEBEL.s_org_ext.name%TYPE;
        Employer_Status_V   SIEBEL.s_org_ext.CUST_STAT_CD%TYPE;
        Zone_Number_v       SIEBEL.S_ORG_EXT.COUNTRY_DIVISION%TYPE;
        Station_Name_v      SIEBEl.s_lst_of_val.name%TYPE;
        Email_v             SIEBEL.S_ORG_EXT.EMAIL_ADDR%TYPE;
        Phone_v             SIEBEL.S_ORG_EXT.MAIN_PH_NUM%TYPE;
    BEGIN
        FOR I
            IN (SELECT og.OU_NUM               Employer_Number,
                       og.name                 Employer_Name,
                       og.CUST_STAT_CD         Employer_Status,
                       og.COUNTRY_DIVISION     Zone_Number,
                       lst.name                Station_Name,
                       og.EMAIL_ADDR           Email,
                       og.MAIN_PH_NUM          Phone
                  FROM Siebel.s_org_ext og, siebel.s_lst_of_val lst
                 WHERE     lst.val = NVL (og.PROD_DIST_CD, '91')
                       AND lst.TYPE = 'NPS_PROC_CTR'
                       AND og.ou_num = Employer_Num)
        LOOP
            Employer_Number_v := I.Employer_Number;
            Employer_Name_v := I.Employer_Name;
            Employer_Status_v := I.Employer_Status;
            Zone_Number_v := I.Zone_Number;
            Station_Name_v := I.Station_Name;
            Email_v := I.Email;
            Phone_v := I.Phone;
        END LOOP;

        SELECT Employer_Number_v,
               Employer_Name_v,
               Employer_Status_v,
               Zone_Number_v,
               Station_Name_v,
               Email_v,
               Phone_v
          INTO Employer
          FROM DUAL
         WHERE Employer_Name_v IS NOT NULL;

        PIPE ROW (Employer);
        RETURN;
    END EMPLOYER_SEARCH;

    --Function to Check for Employer Penalty
    FUNCTION EMPLOYER_PENALTY (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_PENALTIES_TABLE
        PIPELINED
    IS
        --Declare variables
        Employer_Penalty             EMPLOYER_PENALTIES_REC;
        Employer_Number_v            SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v              SIEBEL.s_org_ext.name%TYPE;
        Oustanding_Penalty_v         NUMBER (24, 2);
        Oustanding_Penalty_Lines_v   NUMBER (24, 2);
        waivable_penalty_V           NUMBER (24, 2);
        count_wv_penalty             NUMBER (24, 2);
    BEGIN
        --Get the value for the oustanding penalty lines
        SELECT NVL (SUM (si.x_penalty_amt), 0)
          INTO Oustanding_Penalty_Lines_v
          FROM siebel.s_invoice si, Siebel.s_org_ext og
         WHERE     si.accnt_id = og.row_id
               AND si.status_cd = 'Ready for Payment'
               AND si.void_reason_text = 'Penalty'
               AND og.ou_num = Employer_Num;

        --Get the value for the waivable penalty

        SELECT COUNT (1)
          INTO count_wv_penalty
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.Emplyr_Penalty_Lst_w (Employer_Num));

        IF count_wv_penalty > 0
        THEN
            SELECT SUM (WAIVABLE_PENALTY)
              INTO waivable_penalty_V
              FROM TABLE (
                       BAS_EXT.PENALTY_WAIVER.Emplyr_Penalty_Lst_w (
                           Employer_Num));
        ELSE
            waivable_penalty_V := 0;
        END IF;


        FOR I
            IN (  SELECT ou_num    Employer_Number,
                         name      Employer_Name,
                         ROUND (
                             NVL (
                                 (SUM (
                                        "Penalty Total"
                                      - "Penalty Paid"
                                      - "Penalty Discount")),
                                 0),
                             2)    PEN_AMT_OUT
                    FROM (  SELECT a.ou_num,
                                   a.name,
                                   a.CUST_STAT_CD,
                                   a.year_,
                                   a.month,
                                   a.ADDR,
                                   a.ADDR_LINE_2,
                                   a.ADDR_LINE_3,
                                   ADDR_LINE_5,
                                   COUNTY,
                                   CROSS_ST,
                                   PROVINCE,
                                   "Employer Share",
                                   "Employee Share",
                                   a."Return Total",
                                   "Return Paid",
                                   "Penalty Total",
                                   "Penalty Paid",
                                   "Penalty Discount",
                                   b."BF",
                                   c."CF"
                              FROM (  SELECT ou_num,
                                             name,
                                             CUST_STAT_CD,
                                             yr
                                                 Year_,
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
                                                       AND b.ou_num = Employer_Num
                                                       AND TO_NUMBER (
                                                                  A.x_rt_year
                                                               || LPAD (A.x_rt_month,
                                                                        2,
                                                                        0)) BETWEEN TO_NUMBER (
                                                                                        '200002')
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
                                             AND b.ou_num = Employer_Num
                                             AND a.invc_type_cd IN
                                                     ('Default', 'Receivable')
                                             AND (   A.VENDR_INVOICE_NUM =
                                                     'Correct Return'
                                                  OR a.created_by IN
                                                         ('1-69QUF', '0-1'))
                                             AND TO_NUMBER (
                                                        A.x_rt_year
                                                     || LPAD (A.x_rt_month, 2, 0)) <
                                                 TO_NUMBER ('200002')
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
                                                     AND b.ou_num = Employer_Num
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
                                   --AND (a."Return Total" + "Return Paid") > 0
                                   AND (  ("Penalty Total")
                                        - ("Penalty Paid")
                                        - ("Penalty Discount")) >
                                       0
                          ORDER BY A.YEAR_ || '/' || LPAD (A.MONTH, 2, 0) DESC)
                GROUP BY ou_num, name)
        LOOP
            Employer_Number_v := I.Employer_Number;
            Employer_Name_v := I.Employer_Name;
            oustanding_Penalty_v := I.PEN_AMT_OUT;
        END LOOP;

        SELECT Employer_Number_v,
               Employer_Name_v,
               ROUND (oustanding_Penalty_v, 0),
               ROUND (Oustanding_Penalty_Lines_v, 0),
               ROUND (waivable_penalty_V, 2)
          INTO Employer_Penalty
          FROM DUAL
         WHERE Employer_Name_v IS NOT NULL;

        PIPE ROW (Employer_Penalty);
        RETURN;
    END EMPLOYER_PENALTY;

    FUNCTION EMPLOYER_UNPOSTED_RT (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_UNPOSTED_TBL
        PIPELINED
    IS
        --Declare variables
        Employer_Unposted          EMPLOYER_UNPOSTED_REC;
        Employer_Number_v          SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v            SIEBEL.s_org_ext.name%TYPE;
        Unposted_Return_Amount_v   NUMBER (24, 2);
    BEGIN
        FOR I
            IN (  SELECT a.ou_num                            Employer_Number,
                         a.name                              Employer_Name,
                         ROUND (SUM (a."Return Paid"), 2)    Unposted_Return_Amount
                    FROM (  SELECT ou_num,
                                   name,
                                   CUST_STAT_CD,
                                   yr                            Year,
                                   mnth                          Month,
                                   ADDR,
                                   ADDR_LINE_2,
                                   ADDR_LINE_3,
                                   ADDR_LINE_5,
                                   CITY,
                                   COUNTY,
                                   CROSS_ST,
                                   PROVINCE,
                                   SUM (NVL (eye_shr, 0))        "Employer Share",
                                   SUM (NVL (eyer_shr, 0))       "Employee Share",
                                   SUM (NVL (ret_tot, 0))        "Return Total",
                                   SUM (NVL (ret_paid, 0))       "Return Paid",
                                   SUM (NVL (penalty_tot, 0))    "Penalty Total",
                                   SUM (NVL (pen_paid, 0))       "Penalty Paid",
                                   SUM (NVL (adj_amt, 0))        "Penalty Discount"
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
                                             AND b.PR_BL_ADDR_ID = d.row_id(+)
                                             AND b.ou_num = Employer_Num
                                             AND TO_NUMBER (
                                                        A.x_rt_year
                                                     || LPAD (A.x_rt_month, 2, 0)) BETWEEN 200002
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
                                   AND b.ou_num = Employer_Num
                                   AND a.invc_type_cd IN
                                           ('Default', 'Receivable')
                                   AND (   A.VENDR_INVOICE_NUM = 'Correct Return'
                                        OR a.created_by IN ('1-69QUF', '0-1'))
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
                                           AND b.PR_BL_ADDR_ID = d.row_id(+)
                                           AND b.ou_num = Employer_Num
                                           AND TO_NUMBER (
                                                      A.x_rt_year
                                                   || LPAD (A.x_rt_month, 2, 0)) <=
                                               TO_NUMBER (
                                                   TO_CHAR (SYSDATE, 'YYYYMM')))
                          GROUP BY ou_num) c
                   WHERE     a.ou_num = b.ou_num(+)
                         AND a.ou_num = c.ou_num
                         AND (a."Return Total" + "Return Paid") > 0
                         AND ROUND (a."Return Total", 0) = 0
                         AND ROUND (a."Return Paid", 0) > 0
                         AND a.ou_num = Employer_Num
                --AND a.ou_num NOT IN ('100005')
                GROUP BY a.ou_num, a.name
                ORDER BY a.ou_num, a.name)
        LOOP
            Employer_Number_v := I.Employer_Number;
            Employer_Name_V := I.Employer_Name;
            Unposted_Return_Amount_v := I.Unposted_Return_Amount;
        END LOOP;

        SELECT Employer_Number_v, Employer_Name_V, Unposted_Return_Amount_v
          INTO Employer_Unposted
          FROM DUAL
         WHERE Employer_Name_v IS NOT NULL;

        PIPE ROW (Employer_Unposted);
        RETURN;
    END EMPLOYER_UNPOSTED_RT;

    FUNCTION EMPLOYER_UNBALANCED_RT (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_UNBALANCED_TBL
        PIPELINED
    IS
        --Declare variables
        Employer_Unbalanced    EMPLOYER_UNBALANCED_REC;
        Employer_Number_v      SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v        SIEBEL.s_org_ext.name%TYPE;
        Return_Due_Amount_v    NUMBER (24, 2);
        Return_Paid_Amount_v   NUMBER (24, 2);
        Balance_v              NUMBER (24, 2);
    BEGIN
        FOR I
            IN (SELECT Employer_Number,
                       Employer_Name,
                       Return_Due_Amount,
                       Return_Paid_Amount,
                       Return_Paid_Amount - Return_Due_Amount     Balance
                  FROM BAS_EXT.PENALTY_WAIVER.Emplyr_unblcd_Prds_LST (
                           Employer_Num))
        LOOP
            Employer_Number_v := I.Employer_Number;
            Employer_Name_V := I.Employer_Name;
            Return_Due_Amount_v := I.Return_Due_Amount;
            Return_Paid_Amount_v := I.Return_Paid_Amount;
            Balance_v := I.Balance;
        END LOOP;

        SELECT Employer_Number_v,
               Employer_Name_V,
               Return_Due_Amount_v,
               Return_Paid_Amount_v,
               Balance_v
          INTO Employer_Unbalanced
          FROM DUAL
         WHERE Employer_Name_v IS NOT NULL;

        PIPE ROW (Employer_Unbalanced);
        RETURN;
    END EMPLOYER_UNBALANCED_RT;


    --List EMployer Missing Periods
    FUNCTION Emplyr_Missg_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_Missg_Prds_LST_tbl
        PIPELINED
    IS
        --Delcare Varaiables
        Emplyr_Missg_Prds_LST   Emplyr_Missg_Prds_LST_Rec;
        EMPL_ID_V               Siebel.s_org_ext.row_id%TYPE;
        EMPLOYER_NUMBER_v       Siebel.s_org_ext.ou_num%TYPE;
        EMPLOYER_NAME_v         Siebel.s_org_ext.name%TYPE;
        PERIOD_V                VARCHAR2 (10);
        YEAR_V                  VARCHAR2 (4);
        MONTH_V                 VARCHAR2 (2);
        Member_Missing          NUMBER (22, 7);
    BEGIN
        FOR I
            IN (SELECT *
                  FROM (SELECT ROW_ID
                                   EMPL_ID,
                               ou_num
                                   Employer_Number,
                               name
                                   Employer_Name,
                                  (SUBSTR (MONTH, 1, 4))
                               || '/'
                               || LPAD ((SUBSTR (MONTH, 5, 6)), 2, 0)
                                   PERIOD,
                               SUBSTR (MONTH, 1, 4)
                                   x_YEAR,
                               LPAD ((SUBSTR (MONTH, 5, 6)), 2, 0)
                                   x_MONTH
                          FROM (SELECT ROW_ID,
                                       MONTH,
                                       ou_num,
                                       name
                                  FROM (SELECT DISTINCT
                                               A.ROW_ID,
                                               -- B.MONTH,
                                               A.ou_num,
                                               A.Name,
                                               CASE
                                                   WHEN     TO_CHAR (
                                                                A.REFERENCE_START_DT,
                                                                'YYYYMM') <=
                                                            MONTH
                                                        AND TO_CHAR (
                                                                SYSDATE - 31,
                                                                'YYYYMM') >=
                                                            MONTH
                                                   THEN
                                                       'MATCH'
                                                   ELSE
                                                       'UM'
                                               END    COND,
                                               B.MONTH
                                          FROM (SELECT og.row_id,
                                                       og.REFERENCE_START_DT,
                                                       og.ou_num,
                                                       og.name
                                                  FROM SIEBEL.S_ORG_EXT OG
                                                 WHERE   -- OG.CUST_STAT_CD IN
                                                       --                                                               ('Active',
                                                       --                                                                'Registered')
                                                                         --AND
                                                       og.ou_num =
                                                       Employer_Num) A,
                                               (SELECT MONTH
                                                  FROM SADMIN.NPS_LST_OF_PERIOD)
                                               B
                                         WHERE     B.MONTH IS NOT NULL
                                               AND A.ROW_ID IS NOT NULL)
                                 WHERE     TO_NUMBER (month) BETWEEN 200002
                                                                 AND TO_NUMBER (
                                                                            EXTRACT (
                                                                                YEAR FROM   SYSDATE
                                                                                          - 31)
                                                                         || LPAD (
                                                                                EXTRACT (
                                                                                    MONTH FROM   SYSDATE
                                                                                               - 31),
                                                                                2,
                                                                                0))
                                       AND COND = 'MATCH'
                                MINUS
                                SELECT og.row_id,
                                       TO_NUMBER (
                                              A.x_rt_year
                                           || LPAD (A.x_rt_month, 2, 0))
                                           PERIOD,
                                       og.ou_num
                                           Employer_Number,
                                       og.name
                                           Employer_Name
                                  FROM SIEBEL.S_INVOICE  A,
                                       SIEBEL.S_ORG_EXT  OG
                                 WHERE     a.status_cd IN
                                               ('Success',
                                                'Ready for Payment')
                                       AND NVL (VOID_REASON_TEXT, 'Other') !=
                                           'Manual' --VOID_REASON_TEXT Siebel.s_invoice where VOID_REASON_TEXT='Manual' and row_id like '1-%-%'
                                       AND og.row_id = A.accnt_id
                                       AND TO_NUMBER (
                                                  A.x_rt_year
                                               || LPAD (A.x_rt_month, 2, 0)) BETWEEN 200002
                                                                                 AND TO_NUMBER (
                                                                                            EXTRACT (
                                                                                                YEAR FROM   SYSDATE
                                                                                                          - 31)
                                                                                         || LPAD (
                                                                                                EXTRACT (
                                                                                                    MONTH FROM   SYSDATE
                                                                                                               - 31),
                                                                                                2,
                                                                                                0)))
                         WHERE ou_num = Employer_Num) xe
                 WHERE TO_NUMBER (Xe.x_YEAR || LPAD (Xe.x_MONTH, 2, 0)) NOT IN
                           (SELECT year || LPAD (month, 2, 0)
                              FROM BAS_EXT.PNW_NILL_RETURN ye
                             WHERE EMPLOYER_NUMBER = Employer_Num))
        LOOP
            EMPL_ID_V := I.EMPL_ID;
            EMPLOYER_NUMBER_v := I.EMPLOYER_NUMBER;
            EMPLOYER_NAME_v := I.EMPLOYER_NAME;
            PERIOD_V := I.PERIOD;
            YEAR_V := I.x_YEAR;
            MONTH_V := I.x_MONTH;



            SELECT COUNT (1)
              INTO Member_Missing
              FROM BAS_EXT.ATC_MEM_CONTRI_WKD x
             WHERE     x.TYPE = 'MISSING'
                   AND x.STATUS = 'OPEN'
                   AND x.EMPLOYER_NUMBER = I.EMPLOYER_NUMBER
                   AND x.ATC_YEAR = I.x_YEAR
                   AND LPAD (x.ATC_MONTH, 2, 0) = I.x_MONTH;

            SELECT EMPL_ID_V,
                   EMPLOYER_NUMBER_v,
                   EMPLOYER_NAME_v,
                   PERIOD_V,
                   YEAR_V,
                   MONTH_V,
                   Member_Missing
              INTO Emplyr_Missg_Prds_LST
              FROM DUAL
             WHERE Employer_Name_v IS NOT NULL;

            PIPE ROW (Emplyr_Missg_Prds_LST);
        END LOOP;


        RETURN;
    END Emplyr_Missg_Prds_LST;

    FUNCTION Emplyr_UNPAID_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_unpaid_Prds_LST_tbl
        PIPELINED
    IS
        --Declare Vairbles
        --Delcare Varaiables
        Emplyr_unpaid_Prds_LST   Emplyr_unpaid_Prds_LST_Rec;
        EMPL_ID_V                Siebel.s_org_ext.row_id%TYPE;
        EMPLOYER_NUMBER_v        Siebel.s_org_ext.ou_num%TYPE;
        EMPLOYER_NAME_v          Siebel.s_org_ext.name%TYPE;
        PERIOD_V                 VARCHAR2 (10);
        YEAR_V                   VARCHAR2 (4);
        MONTH_V                  VARCHAR2 (2);
        UNPAID_AMOUNT_V          NUMBER (22, 7);
        RETURN_POSTED_V          NUMBER (22, 7);
        RETURN_PAID_V            NUMBER (22, 7);
    BEGIN
        FOR I
            IN (  SELECT og.row_id
                             emplyr_id,
                         og.ou_num
                             Employer_Number,
                         og.name
                             Employer_Name,
                         (si.x_rt_year || '/' || LPAD (si.x_rt_month, 2, 0))
                             Period,
                         si.x_rt_year
                             YEAR,
                         si.x_Rt_month
                             Month,
                         SUM (si.TTL_PD_AMT)
                             UNPAID_AMOUNT
                    FROM Siebel.s_org_ext og, siebel.s_invoice si
                   WHERE     si.accnt_id = og.row_id
                         AND si.status_cd = 'Ready for Payment'
                         AND si.TTL_PD_AMT > 0
                         AND og.ou_num = Employer_Num
                GROUP BY og.row_id,
                         og.ou_num,
                         og.name,
                         (si.x_rt_year || '/' || LPAD (si.x_rt_month, 2, 0)),
                         si.x_rt_year,
                         si.x_Rt_month)
        LOOP
            EMPL_ID_V := I.emplyr_id;
            EMPLOYER_NUMBER_v := I.Employer_Number;
            EMPLOYER_NAME_v := I.Employer_Name;
            PERIOD_V := I.Period;
            YEAR_V := I.YEAR;
            MONTH_V := I.MONTH;
            UNPAID_AMOUNT_V := I.UNPAID_AMOUNT;


            SELECT x.RETURN_TOTAL, x.RETURN_PAID
              INTO RETURN_POSTED_V, RETURN_PAID_V
              FROM bas_ext.PENALTY_WAIVER.Employer_Statement (
                       EMPLOYER_NUMBER_v,
                       '2-FEB-2000',
                       SYSDATE) X
             WHERE     x.PERIOD_X = PERIOD_V
                   AND x.EMPLOYER_NUMBER = EMPLOYER_NUMBER_v;

            SELECT EMPL_ID_V,
                   EMPLOYER_NUMBER_v,
                   EMPLOYER_NAME_v,
                   PERIOD_V,
                   YEAR_V,
                   MONTH_V,
                   UNPAID_AMOUNT_V,
                   NVL (RETURN_POSTED_V, 0),
                   NVL (RETURN_PAID_V, 0)
              INTO Emplyr_unpaid_Prds_LST
              FROM DUAL
             WHERE Employer_Name_v IS NOT NULL;

            PIPE ROW (Emplyr_unpaid_Prds_LST);
        END LOOP;

        RETURN;
    END Emplyr_UNPAID_Prds_LST;


    FUNCTION Emplyr_unblcd_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_unblcd_Prds_LST_tbl
        PIPELINED
    IS
        --Declare variables
        Employer_Unbalanced_list   Emplyr_unblcd_Prds_LST_REC;
        Employer_Number_v          SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v            SIEBEL.s_org_ext.name%TYPE;
        Return_Due_Amount_v        NUMBER (24, 2);
        Return_Paid_Amount_v       NUMBER (24, 2);
        PERIOD_v                   VARCHAR2 (10);
        YEAR_v                     VARCHAR2 (4);
        MONTH_v                    VARCHAR2 (2);
        COUNT_EMPLOYEES_V          NUMBER;
    BEGIN
        FOR I
            IN (SELECT *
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
                                                     AND b.ou_num = Employer_Num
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
                                           AND b.ou_num = Employer_Num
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
                                                   AND b.ou_num = Employer_Num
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
                                 AND a.ou_num = Employer_Num
                        GROUP BY a.ou_num,
                                 a.name,
                                 a.Year,
                                 a.Month,
                                 a.year || '/' || LPAD (a.Month, 2, 0)
                        ORDER BY a.ou_num,
                                 a.name,
                                 a.year,
                                 a.Month)
                 WHERE     Employer_Number = Employer_Num
                       AND Return_Paid_Amount > Return_Due_Amount)
        LOOP
              ----Get the Number of Items Per Period
              SELECT COUNT (ii.person_id)
                INTO COUNT_EMPLOYEES_V
                FROM Siebel.s_invoice_item ii,
                     siebel.s_invoice     si,
                     siebel.s_org_ext     og
               WHERE     si.row_id = ii.invoice_id
                     AND si.accnt_id = og.row_id
                     AND si.status_cd IN ('Success', 'Ready for Payment')
                     AND ii.type_Cd = 'Success'
                     AND ii.DTRMN_DISP_CD IS NULL
                     AND og.ou_num = I.Employer_Number
                     AND TO_NUMBER (si.x_Rt_year || LPAD (si.x_rt_month, 2, 0)) =
                         TO_NUMBER (I.Year || LPAD (I.MOnth, 2, 0))
            GROUP BY si.x_Rt_year, si.x_rt_month, og.ou_num;

            Employer_Number_v := I.Employer_Number;
            Employer_Name_V := I.Employer_Name;
            Return_Due_Amount_v := I.Return_Due_Amount;
            Return_Paid_Amount_v := I.Return_Paid_Amount;
            Year_v := I.Year;
            MOnth_V := I.MOnth;
            Period_v := I.Period;

            SELECT Employer_Number_v,
                   Employer_Name_V,
                   Return_Due_Amount_v,
                   Return_Paid_Amount_v,
                   Year_v,
                   MOnth_V,
                   Period_v,
                   COUNT_EMPLOYEES_V
              INTO Employer_Unbalanced_list
              FROM DUAL
             WHERE Employer_Number_v IS NOT NULL;

            PIPE ROW (Employer_Unbalanced_list);
        END LOOP;

        RETURN;
    END Emplyr_unblcd_Prds_LST;

    FUNCTION Emplyr_unposted_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_unposted_Prds_LST_tbl
        PIPELINED
    IS
        --Declare variables
        Employer_Unposted_Lst      Emplyr_unposted_Prds_LST_REC;
        Employer_Number_v          SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v            SIEBEL.s_org_ext.name%TYPE;
        Unposted_Return_Amount_v   NUMBER (24, 2);
        YEAR_v                     VARCHAR2 (4);
        MONTH_v                    VARCHAR2 (2);
        PERIOD_V                   VARCHAR2 (10);
    BEGIN
        FOR I
            IN (  SELECT a.ou_num
                             Employer_Number,
                         a.name
                             Employer_Name,
                         ROUND (SUM (a."Return Paid"), 2)
                             Unposted_Return_Amount,
                         a.Year,
                         a.Month,
                         a.year || '/' || LPAD (a.Month, 2, 0)
                             Period
                    FROM (  SELECT ou_num,
                                   name,
                                   CUST_STAT_CD,
                                   yr                            Year,
                                   mnth                          Month,
                                   ADDR,
                                   ADDR_LINE_2,
                                   ADDR_LINE_3,
                                   ADDR_LINE_5,
                                   CITY,
                                   COUNTY,
                                   CROSS_ST,
                                   PROVINCE,
                                   SUM (NVL (eye_shr, 0))        "Employer Share",
                                   SUM (NVL (eyer_shr, 0))       "Employee Share",
                                   SUM (NVL (ret_tot, 0))        "Return Total",
                                   SUM (NVL (ret_paid, 0))       "Return Paid",
                                   SUM (NVL (penalty_tot, 0))    "Penalty Total",
                                   SUM (NVL (pen_paid, 0))       "Penalty Paid",
                                   SUM (NVL (adj_amt, 0))        "Penalty Discount"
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
                                             AND b.PR_BL_ADDR_ID = d.row_id(+)
                                             AND b.ou_num = Employer_Num
                                             AND TO_NUMBER (
                                                        A.x_rt_year
                                                     || LPAD (A.x_rt_month, 2, 0)) BETWEEN 200002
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
                                   AND b.ou_num = Employer_Num
                                   AND a.invc_type_cd IN
                                           ('Default', 'Receivable')
                                   AND (   A.VENDR_INVOICE_NUM = 'Correct Return'
                                        OR a.created_by IN ('1-69QUF', '0-1'))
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
                                           AND b.PR_BL_ADDR_ID = d.row_id(+)
                                           AND b.ou_num = Employer_Num
                                           AND TO_NUMBER (
                                                      A.x_rt_year
                                                   || LPAD (A.x_rt_month, 2, 0)) <=
                                               TO_NUMBER (
                                                   TO_CHAR (SYSDATE, 'YYYYMM')))
                          GROUP BY ou_num) c
                   WHERE     a.ou_num = b.ou_num(+)
                         AND a.ou_num = c.ou_num
                         AND (a."Return Total" + "Return Paid") > 0
                         AND ROUND (a."Return Total", 0) = 0
                         AND ROUND (a."Return Paid", 0) > 0
                         AND a.ou_num = Employer_Num
                -- AND a.ou_num NOT IN ('100005')
                GROUP BY a.ou_num,
                         a.name,
                         a.year,
                         a.Month,
                         a.year || '/' || LPAD (a.Month, 2, 0)
                ORDER BY a.ou_num,
                         a.name,
                         a.year,
                         a.month)
        LOOP
            Employer_Number_v := I.Employer_Number;
            Employer_Name_V := I.Employer_Name;
            Unposted_Return_Amount_v := I.Unposted_Return_Amount;
            Year_v := I.Year;
            Month_V := I.MOnth;
            Period_v := I.Period;

            SELECT Employer_Number_v,
                   Employer_Name_V,
                   Unposted_Return_Amount_v,
                   Year_v,
                   Month_V,
                   Period_v
              INTO Employer_Unposted_Lst
              FROM DUAL
             WHERE Employer_Name_v IS NOT NULL;

            PIPE ROW (Employer_Unposted_Lst);
        END LOOP;

        RETURN;
    END Emplyr_unposted_Prds_LST;

    /*List Periods With Penalties*/
    FUNCTION Emplyr_Penalty_Lst (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_Penalty_Lst_Tbl
        PIPELINED
    IS
        Emplyr_Penalty_Lst_x    Emplyr_Penalty_Lst_Rec;
        Employer_Number_v       SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v         SIEBEL.s_org_ext.name%TYPE;
        Return_Due_Amount_v     NUMBER (24, 2);
        Return_Paid_Amount_v    NUMBER (24, 2);
        Penalty_Due_v           NUMBER (24, 2);
        Penalty_Paid_v          NUMBER (24, 2);
        PEnalty_Adjusted_v      NUMBER (24, 2);
        PEnaltty_oustanding_v   NUMBER (24, 2);
        Waivable_Penalty_v      NUMBER (24, 2);
        Reduced_Penalty_v       NUMBER (24, 2);
        Seventy_percent         NUMBER (10) := 75;
        Hundred_percent         NUMBER (10) := 100;
        YEAR_v                  VARCHAR2 (4);
        MONTH_v                 VARCHAR2 (2);
        PERIOD_V                VARCHAR2 (10);
        from_covid_period       NUMBER (10) := 202003;
        to_covid_period         NUMBER (10) := 202209;
        twenty_percent_period   NUMBER (10) := 202211;
        napsa_start_period      NUMBER (10) := 200002;
    BEGIN
        --
        --    Select* from Siebel.s_invoice where accnt_id=(select row_id from Siebel.s_org_ext where ou_num='100005')  and X_NPS_REJ_REASON in('Waived_Penalty_100%','Waived_Penalty_70%')


        FOR I
            IN (SELECT Employer_Number,
                       Employer_Name,
                       Return_Due,
                       Return_Paid,
                       Penalty_Due,
                       Penalty_Paid,
                       Penalty_Adjusted,
                       Outstanding_Penalty,
                       Waivable_Penalty,
                       (Outstanding_Penalty - Waivable_Penalty)
                           Reduced_Penalty,
                       Year,
                       month,
                       Period
                  FROM (SELECT Employer_Number,
                               Employer_Name,
                               Return_Due,
                               Return_Paid,
                               Penalty_Due,
                               Penalty_Paid,
                               Penalty_Adjusted,
                               Outstanding_Penalty,
                               CASE
                                   WHEN TO_NUMBER (
                                            Year || LPAD (month, 2, 0)) BETWEEN from_covid_period
                                                                            AND to_covid_period
                                   THEN
                                         Outstanding_Penalty
                                       * (Hundred_percent / 100)
                                   WHEN TO_NUMBER (
                                            Year || LPAD (month, 2, 0)) BETWEEN   to_covid_period
                                                                                + 1
                                                                            AND twenty_percent_period
                                   THEN
                                         Outstanding_Penalty
                                       * (Seventy_percent / 100)
                                   WHEN TO_NUMBER (
                                            Year || LPAD (month, 2, 0)) BETWEEN napsa_start_period
                                                                            AND   from_covid_period
                                                                                - 1
                                   THEN
                                         Outstanding_Penalty
                                       * (Seventy_percent / 100)
                                   ELSE
                                       0
                               END    Waivable_Penalty,
                               --                       --Outstanding_Penalty -
                               --                       to_number(CASE
                               --                                WHEN TO_NUMBER (Year || LPAD (month, 2, 0)) BETWEEN 20203
                               --                                                                                AND 202209
                               --                                THEN
                               --                                   -- (Outstanding_Penalty * (Hundred_percent / 100))
                               --                                   0
                               --                                ELSE
                               --                                Outstanding_Penalty*((100-Seventy_percent)/100)
                               --                                    --(Outstanding_Penalty * (Seventy_percent / 100))
                               --                            END)   Reduced_Penalty,
                               Year,
                               month,
                               Period
                          FROM (SELECT EMPLOYER_NUMBER,
                                       EMPLOYER_NAME,
                                       RETURN_TOTAL
                                           Return_Due,
                                       RETURN_PAID
                                           Return_Paid,
                                       PENALTY_TOTAL
                                           Penalty_Due,
                                       Penalty_Paid,
                                       PENALTY_DISCOUNT
                                           Penalty_Adjusted,
                                       YEAR_X
                                           YEAR,
                                       MONTH_X
                                           MONTH,
                                       YEAR_X || '/' || LPAD (MONTH_X, 2, 0)
                                           PERIOD,
                                       ROUND (
                                             A.PENALTY_TOTAL
                                           - A.PENALTY_PAID
                                           - A.PENALTY_DISCOUNT,
                                           2)
                                           Outstanding_Penalty
                                  FROM BAS_EXT.PENALTY_WAIVER.Employer_Statement (
                                           Employer_Num,
                                           '1-FEB-2000',
                                           SYSDATE) A
                                 WHERE ROUND (
                                             A.PENALTY_TOTAL
                                           - A.PENALTY_PAID
                                           - A.PENALTY_DISCOUNT,
                                           2) >
                                       0)))
        LOOP
            Employer_Number_v := I.Employer_Number;
            Employer_Name_v := I.Employer_Name;
            Return_Due_Amount_v := I.Return_Due;
            Return_Paid_Amount_v := I.Return_Paid;
            Penalty_Due_v := I.Penalty_Due;
            Penalty_Paid_v := I.Penalty_Paid;
            PEnalty_Adjusted_v := I.PEnalty_Adjusted;
            PEnaltty_oustanding_v := I.Outstanding_Penalty;
            YEAR_v := I.YEAR;
            MONTH_v := I.MONTH;
            PERIOD_V := I.PERIOD;
            Waivable_Penalty_v := I.Waivable_Penalty;
            Reduced_Penalty_v := I.Reduced_Penalty;



            SELECT Employer_Number_v,
                   Employer_Name_v,
                   Return_Due_Amount_v,
                   Return_Paid_Amount_v,
                   Penalty_Due_v,
                   Penalty_Paid_v,
                   PEnalty_Adjusted_v,
                   PEnaltty_oustanding_v,
                   YEAR_v,
                   MONTH_v,
                   PERIOD_V,
                   Waivable_Penalty_v,
                   Reduced_Penalty_v
              INTO Emplyr_Penalty_Lst_X
              FROM DUAL
             WHERE Employer_Name_v IS NOT NULL AND PEnaltty_oustanding_v > 0;

            PIPE ROW (Emplyr_Penalty_Lst_x);
        END LOOP;

        RETURN;
    END Emplyr_Penalty_Lst;

    FUNCTION SUBMIT_GEN_WAIVER_APPL (
        Application_Reference   VARCHAR2,
        Waiver_type             VARCHAR2,
        Status                  VARCHAR2,
        Created_id              VARCHAR2,
        Employer_Number         SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN SUBMIT_GEN_WAIVER_APPL_TBL
        PIPELINED
    IS
        --Declare Variables
        --This command enables execution of DML commands such ie(INSERT,UPDATE)
        PRAGMA AUTONOMOUS_TRANSACTION;
        Employer_application_Waiver   SUBMIT_GEN_WAIVER_APPL_REC;
        Application_Reference_v       VARCHAR2 (100);
        Waiver_type_v                 VARCHAR2 (100);
        Created_id_V                  VARCHAR2 (100);
        Employer_Number_V             SIEBEL.s_org_ext.ou_num%TYPE;
        STATUS_V                      PNW_APPLICATION.STATUS%TYPE;
        APPL_REASON_V                 PNW_APPLICATION.APPL_REASON%TYPE;
        MONTH_FROM_v                  PNW_APPLICATION.MONTH_FROM%TYPE;
        MONTH_TO_v                    PNW_APPLICATION.MONTH_TO%TYPE;
        YEAR_FROM_v                   PNW_APPLICATION.YEAR_FROM%TYPE;
        YEAR_TO_v                     PNW_APPLICATION.YEAR_TO%TYPE;
        TYPE_v                        PNW_APPLICATION.APPL_REASON%TYPE;
        check_reference_count         NUMBER;
        twenty_percent_period_v       NUMBER;
    BEGIN
        twenty_percent_period_v := 202211;

        --Assign the input into the defined variables
        Application_Reference_v := Application_Reference;
        Waiver_type_v := Waiver_type;
        Status_v := Status;
        Created_id_V := Created_id;
        Employer_Number_V := Employer_Number;
        APPL_REASON_V := Waiver_type;
        TYPE_v := Waiver_type;



        --Get From Period from the oustanding Penalties
        FOR I
            IN (SELECT x_rt_year, x_Rt_month
                  FROM Siebel.s_invoice six, Siebel.s_org_ext ogx
                 WHERE     six.accnt_id = ogx.row_id
                       AND ogx.ou_num = Employer_Number_V
                       AND six.Status_cd = 'Ready for Payment'
                       AND six.x_penalty_amt > 0
                       AND six.void_reason_text = 'Penalty'
                       AND six.row_id NOT LIKE '1-pnw-g-%'
                       AND TO_NUMBER (
                               (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) <=
                           twenty_percent_period_v
                       AND TO_NUMBER (
                               six.x_rt_year || LPAD (six.x_Rt_month, 2, 0)) IN
                               (SELECT MIN (
                                           TO_NUMBER (
                                                  x_rt_year
                                               || LPAD (x_Rt_month, 2, 0)))
                                  FROM siebel.s_invoice  si,
                                       Siebel.s_org_ext  og
                                 WHERE     og.row_id = si.accnt_id
                                       AND og.ou_num = Employer_Number_V
                                       AND si.Status_cd = 'Ready for Payment'
                                       AND si.row_id NOT LIKE '1-pnw-g-%'
                                       AND TO_NUMBER (
                                                  (si.x_rt_year)
                                               || LPAD (si.x_rt_month, 2, 0)) <=
                                           twenty_percent_period_v
                                       AND x_penalty_amt > 0
                                       AND si.void_reason_text = 'Penalty'))
        LOOP
            MONTH_FROM_v := I.x_Rt_month;
            YEAR_FROM_v := I.x_rt_year;
        END LOOP;

        --Get The To Period from the oustanding Penalties
        FOR I
            IN (SELECT x_rt_year, x_Rt_month
                  FROM Siebel.s_invoice six, Siebel.s_org_ext ogx
                 WHERE     six.accnt_id = ogx.row_id
                       AND ogx.ou_num = Employer_Number_V
                       AND six.Status_cd = 'Ready for Payment'
                       AND six.x_penalty_amt > 0
                       AND six.void_reason_text = 'Penalty'
                       AND six.row_id NOT LIKE '1-pnw-g-%'
                       AND TO_NUMBER (
                               (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) <=
                           twenty_percent_period_v
                       AND TO_NUMBER (
                               six.x_rt_year || LPAD (six.x_Rt_month, 2, 0)) IN
                               (SELECT MAX (
                                           TO_NUMBER (
                                                  x_rt_year
                                               || LPAD (x_Rt_month, 2, 0)))
                                  FROM siebel.s_invoice  si,
                                       Siebel.s_org_ext  og
                                 WHERE     og.row_id = si.accnt_id
                                       AND og.ou_num = Employer_Number_V
                                       AND si.row_id NOT LIKE '1-pnw-g-%'
                                       AND si.Status_cd = 'Ready for Payment'
                                       AND x_penalty_amt > 0
                                       AND TO_NUMBER (
                                                  (si.x_rt_year)
                                               || LPAD (si.x_rt_month, 2, 0)) <=
                                           twenty_percent_period_v
                                       AND si.void_reason_text = 'Penalty'))
        LOOP
            MONTH_TO_v := I.x_Rt_month;
            YEAR_TO_v := I.x_rt_year;
        END LOOP;


        --Check if the reference is existing
        SELECT COUNT (1)
          INTO check_reference_count
          FROM BAS_EXT.PNW_APPLICATION
         WHERE APPLICATION_REF = Application_Reference;

        IF MONTH_TO_v IS NOT NULL AND check_reference_count = 0
        THEN
            --Insert the Passed Values into the Waiver application table
            INSERT INTO BAS_EXT.PNW_APPLICATION (APPLICATION_REF,
                                                 ATTACHMENT_LINK,
                                                 STATUS,
                                                 APPL_REASON,
                                                 MONTH_FROM,
                                                 MONTH_TO,
                                                 YEAR_FROM,
                                                 YEAR_TO,
                                                 CREATED,
                                                 CREATED_BY,
                                                 LAST_UPDATED,
                                                 LAST_UPDATED_BY,
                                                 EMPLOYER_NO,
                                                 TYPE)
                 VALUES (Application_Reference_v,
                         Application_Reference_v,
                         Status_v,
                         APPL_REASON_v,
                         MONTH_FROM_v,
                         MONTH_TO_v,
                         YEAR_FROM_v,
                         YEAR_TO_v,
                         SYSDATE,
                         Created_id_V,
                         SYSDATE,
                         Created_id_V,
                         Employer_Number_V,
                         Type_v);

            COMMIT;
        END IF;

        --Display the Submitted Records
        SELECT Application_Reference_v,
               Status_v,
               APPL_REASON_v,
               MONTH_FROM_v,
               MONTH_TO_v,
               YEAR_FROM_v,
               YEAR_TO_v,
               Employer_Number_V,
               Type_v
          INTO Employer_application_Waiver
          FROM DUAL
         WHERE Application_Reference_v = Application_Reference;

        PIPE ROW (Employer_application_Waiver);
        RETURN;
    END SUBMIT_GEN_WAIVER_APPL;

    FUNCTION ID_DESC
        RETURN ID_DESC_TBL
        PIPELINED
    IS
        --Declare Variables
        id_desc    ID_DESC_REC;
        id_v       VARCHAR2 (100);
        values_v   VARCHAR2 (100);
    BEGIN
        FOR I IN (SELECT ID, VALUE Description
                    FROM BAS_EXT.PNW_CONFIG_PAR
                   WHERE TYPE IN ('NPS_PNW_REASONS'))
        LOOP
            id_v := I.ID;
            values_v := I.Description;

            SELECT id_v, values_v
              INTO id_desc
              FROM DUAL
             WHERE values_v IS NOT NULL;

            PIPE ROW (id_desc);
        END LOOP;

        RETURN;
    END ID_DESC;

    FUNCTION EMPLOYER_ADDRESS (Employer_Number SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_ADDRESS_TBL
        PIPELINED
    IS
        --Declare Variables
        EMPLOYER_ADDRESS_List   EMPLOYER_ADDRESS_REC;
        EMPLOYER_NO_v           Siebel.s_org_ext.ou_num%TYPE;
        EMPLOYEE_NAME_v         Siebel.s_org_ext.name%TYPE;
        PACRA_ID_v              Siebel.s_org_ext.VAT_REGN_NUM%TYPE;
        DATE_INCORPORATED_v     Siebel.s_org_ext.TRGT_IMPL_DT%TYPE;
        DATE_REGISTERED_V       Siebel.s_org_ext.CUST_SINCE_DT%TYPE;
        DATE_EMPLOYING_V        Siebel.s_org_ext.REFERENCE_START_DT%TYPE;
        COTACT_NO_V             Siebel.s_org_ext.MAIN_PH_NUM%TYPE;
        EMAIL_ADDRESS_V         Siebel.s_org_ext.MAIN_EMAIL_ADDR%TYPE;
        ADDR_v                  SIEBEL.S_ADDR_PER.ADDR%TYPE;
        ADDR_LINE_2_V           SIEBEL.S_ADDR_PER.ADDR_LINE_2%TYPE;
        ADDR_LINE_3_V           SIEBEL.S_ADDR_PER.ADDR_LINE_3%TYPE;
        ADDR_LINE_5_V           SIEBEL.S_ADDR_PER.ADDR_LINE_5%TYPE;
        CITY_V                  SIEBEL.S_ADDR_PER.CITY%TYPE;
        COUNTY_V                SIEBEL.S_ADDR_PER.COUNTY%TYPE;
        CROSS_ST_V              SIEBEL.S_ADDR_PER.CROSS_ST%TYPE;
        PROVINCE_v              SIEBEL.S_ADDR_PER.PROVINCE%TYPE;
        ROW_ID_V                Siebel.s_org_ext.ROW_ID%TYPE;
        SECTOR_CODE_V           Siebel.s_org_ext.ACCNT_TYPE_CD%TYPE;
        SECTOR_DESCRIPTION_V    VARCHAR2 (100);
        STATUS_V                Siebel.s_org_ext.CUST_STAT_CD%TYPE;
        ZONE_CODE_V             Siebel.s_org_ext.COUNTRY_DIVISION%TYPE;
        DISTRICT_CODE_V         Siebel.s_org_ext.DIST_CHANNEL_CD%TYPE;
        DISTRICT_NAME_V         VARCHAR2 (100);
        PROVINCE_CODE_V         Siebel.s_org_ext.EVT_LOC_CD%TYPE;
        PROVINCE_NAME_V         VARCHAR2 (100);
        STATION_CODE_V          Siebel.s_org_ext.PROD_DIST_CD%TYPE;
        STATION_NAME_V          VARCHAR2 (100);
        AREA_CODE_V             Siebel.s_org_ext.COUNTRY_DIVISION%TYPE;
        AREA_NAME_V             VARCHAR2 (100);
        REGION_CODE_V           Siebel.s_org_ext.COUNTRY_REGION%TYPE;
        REGION_NAME_V           VARCHAR2 (100);
    BEGIN
        FOR I
            IN (SELECT EMP.OU_NUM
                           EMPLOYER_NO,
                       EMP.NAME
                           EMPLOYEE_NAME,
                       EMP.VAT_REGN_NUM
                           PACRA_ID,
                       EMP.TRGT_IMPL_DT
                           DATE_INCORPORATED,
                       EMP.CUST_SINCE_DT
                           DATE_REGISTERED,
                       EMP.REFERENCE_START_DT
                           DATE_EMPLOYING,
                       EMP.MAIN_PH_NUM
                           COTACT_NO,
                       UPPER (EMP.MAIN_EMAIL_ADDR)
                           EMAIL_ADDRESS,
                       ADRS.ADDR,
                       ADRS.ADDR_LINE_2,
                       ADRS.ADDR_LINE_3,
                       ADRS.ADDR_LINE_5,
                       ADRS.CITY,
                       ADRS.COUNTY,
                       ADRS.CROSS_ST,
                       ADRS.PROVINCE,
                       EMP.ROW_ID,
                       EMP.ACCNT_TYPE_CD
                           SECTOR_CODE,
                       (SELECT SEC_DESC
                          FROM SADMIN.ENAPSA_SECTOR
                         WHERE SEC_CD = ACCNT_TYPE_CD)
                           SECTOR_DESCRIPTION,
                       EMP.CUST_STAT_CD
                           STATUS,
                       EMP.COUNTRY_DIVISION
                           ZONE_CODE,
                       EMP.DIST_CHANNEL_CD
                           DISTRICT_CODE,
                       (SELECT DISTINCT DESCRIPTION
                          FROM SADMIN.ENAPSA_DISTRICT
                         WHERE CODE = EMP.DIST_CHANNEL_CD)
                           DISTRICT_NAME,
                       EMP.EVT_LOC_CD
                           PROVINCE_CODE,
                       (SELECT DISTINCT DESCRIPTION
                          FROM SADMIN.ENAPSA_PROVINCE
                         WHERE CODE = EMP.EVT_LOC_CD AND ROWNUM = 1)
                           PROVINCE_NAME,
                       EMP.PROD_DIST_CD
                           STATION_CODE,
                       (SELECT DISTINCT DESCRIPTION
                          FROM SADMIN.ENAPSA_PROVINCE
                         WHERE CODE = EMP.PROD_DIST_CD)
                           STATION_NAME,
                       EMP.COUNTRY_DIVISION
                           AREA_CODE,
                       (SELECT NAME
                          FROM SIEBEL.S_LST_OF_VAL
                         WHERE     CODE = EMP.COUNTRY_DIVISION
                               AND TYPE = 'NPS_ZONE_CODE')
                           AREA_NAME,
                       EMP.COUNTRY_REGION
                           REGION_CODE,
                       (SELECT DESCRIPTION
                          FROM SADMIN.ENAPSA_REGION
                         WHERE CODE = EMP.COUNTRY_REGION)
                           REGION_NAME
                  FROM SIEBEL.S_ORG_EXT   EMP,
                       SIEBEL.S_CONTACT   CON,
                       SIEBEL.S_CONTACT   PRO,
                       SIEBEL.S_ADDR_PER  ADRS
                 WHERE     EMP.PR_CON_ID = CON.ROW_ID(+)
                       AND EMP.PR_BL_PER_ID = PRO.ROW_ID(+)
                       AND EMP.PR_ADDR_ID = ADRS.ROW_ID(+)
                       AND EMP.OU_NUM = Employer_Number)
        LOOP
            EMPLOYER_NO_v := I.EMPLOYER_NO;
            EMPLOYEE_NAME_V := I.EMPLOYEE_NAME;
            PACRA_ID_V := I.PACRA_ID;
            DATE_INCORPORATED_v := I.DATE_INCORPORATED;
            DATE_REGISTERED_V := I.DATE_REGISTERED;
            DATE_EMPLOYING_V := I.DATE_EMPLOYING;
            COTACT_NO_V := I.COTACT_NO;
            EMAIL_ADDRESS_V := I.EMAIL_ADDRESS;
            ADDR_V := I.ADDR;
            ADDR_LINE_2_V := I.ADDR_LINE_2;
            ADDR_LINE_3_V := I.ADDR_LINE_3;
            ADDR_LINE_5_V := I.ADDR_LINE_5;
            CITY_v := I.CITY;
            COUNTY_V := I.COUNTY;
            CROSS_ST_V := I.CROSS_ST;
            PROVINCE_V := I.PROVINCE;
            ROW_ID_V := I.ROW_ID;
            SECTOR_CODE_V := I.SECTOR_CODE;
            SECTOR_DESCRIPTION_V := I.SECTOR_DESCRIPTION;
            STATUS_V := I.STATUS;
            ZONE_CODE_V := I.ZONE_CODE;
            DISTRICT_CODE_V := I.DISTRICT_CODE;
            DISTRICT_NAME_v := I.DISTRICT_NAME;
            PROVINCE_CODE_v := I.PROVINCE_CODE;
            PROVINCE_NAME_V := I.PROVINCE_NAME;
            STATION_CODE_V := I.STATION_CODE;
            STATION_NAME_V := I.STATION_NAME;
            AREA_CODE_V := I.AREA_CODE;
            AREA_NAME_V := I.AREA_NAME;
            REGION_CODE_V := I.REGION_CODE;
            REGION_NAME_V := I.REGION_NAME;


            SELECT EMPLOYER_NO_v,
                   EMPLOYEE_NAME_V,
                   PACRA_ID_V,
                   DATE_INCORPORATED_v,
                   DATE_REGISTERED_V,
                   DATE_EMPLOYING_V,
                   COTACT_NO_V,
                   EMAIL_ADDRESS_V,
                   ADDR_V,
                   ADDR_LINE_2_V,
                   ADDR_LINE_3_V,
                   ADDR_LINE_5_V,
                   CITY_v,
                   COUNTY_V,
                   CROSS_ST_V,
                   PROVINCE_V,
                   ROW_ID_V,
                   SECTOR_CODE_V,
                   SECTOR_DESCRIPTION_V,
                   STATUS_V,
                   ZONE_CODE_V,
                   DISTRICT_CODE_V,
                   DISTRICT_NAME_v,
                   PROVINCE_CODE_v,
                   PROVINCE_NAME_V,
                   STATION_CODE_V,
                   STATION_NAME_V,
                   AREA_CODE_V,
                   AREA_NAME_V,
                   REGION_CODE_V,
                   REGION_NAME_V
              INTO EMPLOYER_ADDRESS_List
              FROM DUAL
             WHERE EMPLOYEE_NAME_V IS NOT NULL;

            PIPE ROW (EMPLOYER_ADDRESS_List);
        END LOOP;

        RETURN;
    END EMPLOYER_ADDRESS;

    /*Descriptive os IDS*/
    FUNCTION ID_DESC_LIST (ID_P PNW_CONFIG_PAR.ID%TYPE)
        RETURN ID_DESC_LIST_TBL
        PIPELINED
    IS
        --Declare Variables
        id_desc    ID_DESC_LIST_REC;
        id_v       VARCHAR2 (100);
        values_v   VARCHAR2 (100);
    BEGIN
        FOR I IN (SELECT ID, VALUE Description
                    FROM BAS_EXT.PNW_CONFIG_PAR
                   WHERE ID = ID_P)
        LOOP
            id_v := I.ID;
            values_v := I.Description;

            SELECT id_v, values_v
              INTO id_desc
              FROM DUAL
             WHERE values_v IS NOT NULL;

            PIPE ROW (id_desc);
        END LOOP;

        RETURN;
    END ID_DESC_LIST;

    FUNCTION EXECUTE_PENALLTY_WAIVER (
        Application_Reference   VARCHAR2,
        Employer_Number         SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EXECUTE_PENALLTY_WAIVER_TBL
        PIPELINED
    IS
        --This command enables execution of DML commands such ie(INSERT,UPDATE)
        PRAGMA AUTONOMOUS_TRANSACTION;
        --Delcare Variables
        display_message           EXECUTE_PENALLTY_WAIVER_REC;
        seventy_Percentage_v      NUMBER;
        hundred_Percentage_V      NUMBER;
        enactment_start_date_V    DATE;
        enactment_end_date_v      DATE;
        covid_from_date_v         DATE;
        covid_to_date_v           DATE;
        twenty_percent_period_v   NUMBER;
        Application_Reference_v   VARCHAR2 (100);
        Employer_Number_v         SIEBEL.s_org_ext.ou_num%TYPE;
        Application_status_v      VARCHAR2 (100);
        waiver_type_v             VARCHAR2 (100);
        from_period_special       NUMBER;
        to_period_special         NUMBER;
    BEGIN
        --Assign the Values
        Application_Reference_v := Application_Reference;
        Employer_Number_v := Employer_Number;

        --Get the Status of the Application
        SELECT STATUS
          INTO Application_status_v
          FROM BAS_EXT.PNW_APPLICATION
         WHERE APPLICATION_REF = Application_Reference_v;

        --Get the type of Waiver
        SELECT TYPE
          INTO waiver_type_v
          FROM BAS_EXT.PNW_APPLICATION
         WHERE APPLICATION_REF = Application_Reference_v;


        --Get the 20% rate Last Period
        SELECT TO_NUMBER (VALUE)
          INTO twenty_percent_period_v
          FROM BAS_EXT.PNW_CONFIG_PAR
         WHERE TYPE = 'NPS_LST_TW_PC';

        --Get the Enactment Start Date
        SELECT TO_DATE (VALUE)
          INTO enactment_start_date_V
          FROM BAS_EXT.PNW_CONFIG_PAR
         WHERE TYPE = 'NPS_ENACTMENT_START_DATE';

        --Get the Enactment End Date
        SELECT TO_DATE (VALUE)
          INTO enactment_end_date_V
          FROM BAS_EXT.PNW_CONFIG_PAR
         WHERE TYPE = 'NPS_ENACTMENT_END_DATE';

        --Get the from Covid Date
        SELECT TO_DATE (VALUE)
          INTO covid_from_date_v
          FROM BAS_EXT.PNW_CONFIG_PAR
         WHERE TYPE = 'NPS_COVID_FROM_DATE';

        --Get the to Covid Date
        SELECT TO_DATE (VALUE)
          INTO covid_to_date_v
          FROM BAS_EXT.PNW_CONFIG_PAR
         WHERE TYPE = 'NPS_COVID_TO_DATE';

        --Get the 100% Percentage Waiver
        SELECT TO_NUMBER (VALUE)
          INTO hundred_Percentage_V
          FROM BAS_EXT.PNW_CONFIG_PAR
         WHERE TYPE = 'NPS_PNW_PCTG1';

        --Get the 70% Percentage Waiver
        SELECT TO_NUMBER (VALUE)
          INTO seventy_Percentage_v
          FROM BAS_EXT.PNW_CONFIG_PAR
         WHERE TYPE = 'NPS_PNW_PCTG2';



        --Get the from and to Period
        SELECT TO_NUMBER (YEAR_FROM || LPAD (MONTH_FROM, 2, 0))
          INTO from_period_special
          FROM BAS_EXT.PNW_APPLICATION
         WHERE APPLICATION_REF = Application_Reference_v;


        --Get the from and to Period
        SELECT TO_NUMBER (YEAR_TO || LPAD (MONTH_TO, 2, 0))
          INTO to_period_special
          FROM BAS_EXT.PNW_APPLICATION
         WHERE APPLICATION_REF = Application_Reference_v;


        --Apply General Waiver
        IF Application_status_v = 'APPROVED' AND waiver_type_v = 'PNW_GEN'
        THEN
            BEGIN
                --Creat a New line for the remaining 30%
                INSERT INTO Siebel.s_invoice (ROW_ID,
                                              CREATED,
                                              CREATED_BY,
                                              LAST_UPD,
                                              LAST_UPD_BY,
                                              MODIFICATION_NUM,
                                              CONFLICT_ID,
                                              INVC_NUM,
                                              INVC_TYPE_CD,
                                              FILE_DEFER_FLG,
                                              DB_LAST_UPD,
                                              DISCOUNT_AMT,
                                              GROSS_AMT,
                                              TAX_AMT,
                                              TTL_INVC_AMT,
                                              TTL_PD_AMT,
                                              ACCNT_ID,
                                              DB_LAST_UPD_SRC,
                                              STATUS_CD,
                                              STMT_SOURCE_CD,
                                              VENDR_INVOICE_NUM,
                                              VOID_DOC_NUM,
                                              VOID_REASON_TEXT,
                                              X_NPS_TOT_AMT,
                                              X_PENALTY_AMT,
                                              X_REMAIN_AMT,
                                              X_RT_MONTH,
                                              X_RT_YEAR,
                                              X_SELECT_FLG)
                    SELECT '1-pnw-g-' || BAS_EXT.PNW_PNLTY_SQ.NEXTVAL,
                           SYSDATE,
                           '0-1',
                           SYSDATE,
                           '0-1',
                           0,
                           0,
                           'eN-Pen-pnw-' || sii.invc_num,
                           'Default',
                           'R',
                           SYSDATE,
                           0,
                           0,
                           0,
                           0,
                           0,
                           sii.ACCNT_ID,
                           'EIM',
                           'Ready for Payment',
                           20,
                           'Correct Penalty',
                           'PostedReturn',
                           'Penalty',
                           0,
                           ROUND (
                                 sii.x_penalty_amt
                               * ((100 - seventy_Percentage_v) / 100),
                               2),
                           0,
                           sii.x_Rt_month,
                           sii.x_rt_year,
                           'N'
                      FROM Siebel.s_invoice sii, Siebel.s_org_ext og
                     WHERE     sii.accnt_id = og.row_id
                           AND og.ou_num = Employer_Number
                           AND sii.Status_cd = 'Ready for Payment'
                           AND sii.void_reason_text = 'Penalty'
                           AND sii.row_id NOT LIKE '1-pnw-g%'
                           AND TO_NUMBER (
                                      (sii.x_rt_year)
                                   || LPAD (sii.x_rt_month, 2, 0)) <=
                               twenty_percent_period_v
                           AND TO_NUMBER (
                                      (sii.x_rt_year)
                                   || LPAD (sii.x_rt_month, 2, 0)) NOT IN
                                   (SELECT TO_NUMBER (PERIODS)
                                      FROM BAS_EXT.PNW_COVID_PERIODS);


                --COMMIT;

                --Waive 100% for Covid Periods
                UPDATE Siebel.s_invoice six
                   SET six.DISCOUNT_AMT =
                           ROUND (
                                 six.x_penalty_amt
                               * (hundred_Percentage_V / 100),
                               2),
                       six.Status_cd = 'Success',
                       six.X_NPS_REJ_REASON = 'Waived_Penalty_100%',
                       six.X_ADJUST_STATUS = 'Approved',
                       six.x_par_invoice_id = Application_Reference
                 WHERE     six.row_id = six.row_id
                       AND six.accnt_id =
                           (SELECT row_id
                              FROM siebel.s_org_ext og
                             WHERE og.ou_num = Employer_Number)
                       AND six.Status_cd = 'Ready for Payment'
                       AND six.row_id NOT LIKE '1-pnw-g%'
                       AND six.void_reason_text = 'Penalty'
                       AND TO_NUMBER (
                               (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) <=
                           twenty_percent_period_v
                       AND TO_NUMBER (
                               (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) IN
                               (SELECT TO_NUMBER (PERIODS)
                                  FROM BAS_EXT.PNW_COVID_PERIODS);
            END;


            --Waive 75% for Periods outside Covid
            UPDATE Siebel.s_invoice six
               SET six.DISCOUNT_AMT =
                       ROUND (
                           six.x_penalty_amt * (seventy_Percentage_v / 100),
                           2),
                   six.Status_cd = 'Success',
                   six.X_NPS_REJ_REASON = 'Waived_Penalty_75%',
                   six.X_REMAIN_AMT =
                       ROUND (
                           (  six.x_penalty_amt
                            * ((100 - seventy_Percentage_v) / 100)),
                           2),
                   six.X_ADJUST_STATUS = 'Approved',
                   six.x_par_invoice_id = Application_Reference
             WHERE     six.Status_cd = 'Ready for Payment'
                   AND six.row_id NOT LIKE '1-pnw-g%'
                   AND six.accnt_id = (SELECT og.row_id
                                         FROM siebel.s_org_ext og
                                        WHERE og.ou_num = Employer_Number)
                   AND six.void_reason_text = 'Penalty'
                   AND TO_NUMBER (
                           (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) <=
                       twenty_percent_period_v
                   AND TO_NUMBER (
                           (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) NOT IN
                           (SELECT TO_NUMBER (PERIODS)
                              FROM BAS_EXT.PNW_COVID_PERIODS);
        -- COMMIT;
        END IF;                                               --General Waiver

        IF Application_status_v = 'APPROVED' AND waiver_type_v = 'PNW_SPC'
        THEN
            --Waive 100% for Special Waiver
            UPDATE Siebel.s_invoice six
               SET six.DISCOUNT_AMT =
                       ROUND (
                           six.x_penalty_amt * (hundred_Percentage_V / 100),
                           2),
                   six.Status_cd = 'Success',
                   six.X_NPS_REJ_REASON = 'Waived_Penalty_100%_Special',
                   six.X_ADJUST_STATUS = 'Approved',
                   six.x_par_invoice_id = Application_Reference
             WHERE     six.row_id = six.row_id
                   AND six.accnt_id = (SELECT row_id
                                         FROM siebel.s_org_ext og
                                        WHERE og.ou_num = Employer_Number)
                   AND six.Status_cd = 'Ready for Payment'
                   --AND six.row_id NOT LIKE '1-pnw-s%'
                   AND six.void_reason_text = 'Penalty'
                   AND TO_NUMBER (
                           (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) <=
                       twenty_percent_period_v
                   AND TO_NUMBER (
                           (six.x_rt_year) || LPAD (six.x_rt_month, 2, 0)) BETWEEN from_period_special
                                                                               AND to_period_special;
        --SELECT* FROM BAS_EXT.PNW_APPLICATION
        END IF;

        COMMIT;

        SELECT Application_Reference, 'Penalties_Waived_Successfully' MESSAGE
          INTO display_message
          FROM DUAL;

        PIPE ROW (display_message);
        RETURN;
    END EXECUTE_PENALLTY_WAIVER;

    FUNCTION LIST_WAIVER_APPLICATIONS (p_status VARCHAR2)
        RETURN LIST_APPLICATIONS_TBL
        PIPELINED
    IS
        --Declare Variables
        list_waiver_apps     LIST_APPLICATIONS_REC;
        ID_v                 PNW_APPLICATION.ID%TYPE;
        APPLICATION_REF_v    PNW_APPLICATION.APPLICATION_REF%TYPE;
        STATUS_v             PNW_APPLICATION.STATUS%TYPE;
        APPL_REASON_V        PNW_APPLICATION.appl_reason%TYPE;
        REASON_V             PNW_CONFIG_PAR.VALUE%TYPE;
        MONTH_FROM_V         PNW_APPLICATION.MONTH_FROM%TYPE;
        MONTH_TO_V           PNW_APPLICATION.MONTH_TO%TYPE;
        YEAR_FROM_V          PNW_APPLICATION.YEAR_FROM%TYPE;
        YEAR_TO_V            PNW_APPLICATION.YEAR_TO%TYPE;
        ATTACHMENT_LINK_V    PNW_APPLICATION.ATTACHMENT_LINK%TYPE;
        CREATED_V            PNW_APPLICATION.CREATED%TYPE;
        CREATED_BY_V         PNW_APPLICATION.CREATED_BY%TYPE;
        LAST_UPDATED_V       PNW_APPLICATION.LAST_UPDATED%TYPE;
        LAST_UPDATED_BY_V    PNW_APPLICATION.LAST_UPDATED_BY%TYPE;
        EMPLOYER_NO_V        PNW_APPLICATION.EMPLOYER_NO%TYPE;
        TYPE_V               PNW_APPLICATION.TYPE%TYPE;
        APPLICATION_TYPE_V   PNW_CONFIG_PAR.VALUE%TYPE;
        EMPLOYER_NAME_V      Siebel.s_org_ext.name%TYPE;
        STATION_CODE_V       SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE;
        STATION_NAME_V       Siebel.s_lst_of_val.name%TYPE;
    BEGIN
        IF p_status = 'All'
        THEN
            FOR I
                IN (SELECT app.ID,
                           app.APPLICATION_REF,
                           app.STATUS,
                           app.appl_reason,
                           pnwrsns.VALUE       Reasons,
                           app.MONTH_FROM,
                           app.MONTH_TO,
                           app.YEAR_FROM,
                           app.YEAR_TO,
                           app.ATTACHMENT_LINK,
                           app.CREATED,
                           app.CREATED_BY,
                           app.LAST_UPDATED,
                           app.LAST_UPDATED_BY,
                           app.EMPLOYER_NO,
                           og.name             Employer_Name,
                           og.PROD_DIST_CD     STATION_CODE,
                           ls.name             STATION_NAME,
                           app.TYPE,
                           pnwtype.VALUE       Application_Type
                      FROM BAS_EXT.PNW_APPLICATION  app,
                           Siebel.s_org_ext         og,
                           BAS_EXT.PNW_CONFIG_PAR   pnwtype,
                           BAS_EXT.PNW_CONFIG_PAR   pnwrsns,
                           siebel.s_lst_of_val      ls
                     WHERE     app.APPL_REASON = pnwrsns.ID
                           AND app.TYPE = pnwtype.ID
                           AND og.ou_num = app.EMPLOYER_NO
                           AND ls.val = og.PROD_DIST_CD
                           AND ls.TYPE = 'NPS_PROC_CTR'
                           AND pnwrsns.TYPE IN
                                   ('NPS_PNW_REASONS', 'NPS_PNW_TYPE')
                           AND pnwtype.TYPE = 'NPS_PNW_TYPE')
            LOOP
                ID_v := I.ID;
                APPLICATION_REF_v := I.APPLICATION_REF;
                STATUS_v := I.STATUS;
                APPL_REASON_V := I.appl_reason;
                REASON_V := I.Reasons;
                MONTH_FROM_V := I.MONTH_FROM;
                MONTH_TO_V := I.MONTH_TO;
                YEAR_FROM_V := I.YEAR_FROM;
                YEAR_TO_V := I.YEAR_TO;
                ATTACHMENT_LINK_V := I.ATTACHMENT_LINK;
                CREATED_V := I.CREATED;
                CREATED_BY_V := I.CREATED_BY;
                LAST_UPDATED_V := I.LAST_UPDATED;
                LAST_UPDATED_BY_V := I.LAST_UPDATED_BY;
                EMPLOYER_NO_V := I.EMPLOYER_NO;
                TYPE_V := I.TYPE;
                APPLICATION_TYPE_V := I.Application_Type;
                EMPLOYER_NAME_V := I.EMPLOYER_NAME;
                STATION_CODE_V := I.STATION_CODE;
                STATION_NAME_V := I.STATION_NAME;

                SELECT ID_v,
                       APPLICATION_REF_v,
                       STATUS_v,
                       APPL_REASON_V,
                       REASON_V,
                       MONTH_FROM_V,
                       MONTH_TO_V,
                       YEAR_FROM_V,
                       YEAR_TO_V,
                       ATTACHMENT_LINK_V,
                       CREATED_V,
                       CREATED_BY_V,
                       LAST_UPDATED_V,
                       LAST_UPDATED_BY_V,
                       EMPLOYER_NO_V,
                       EMPLOYER_NAME_V,
                       STATION_CODE_V,
                       STATION_NAME_V,
                       TYPE_V,
                       APPLICATION_TYPE_V
                  INTO list_waiver_apps
                  FROM DUAL
                 WHERE EMPLOYER_NO_V IS NOT NULL;

                PIPE ROW (list_waiver_apps);
            END LOOP;
        ELSE
            FOR I
                IN (SELECT app.ID,
                           app.APPLICATION_REF,
                           app.STATUS,
                           app.appl_reason,
                           pnwrsns.VALUE       Reasons,
                           app.MONTH_FROM,
                           app.MONTH_TO,
                           app.YEAR_FROM,
                           app.YEAR_TO,
                           app.ATTACHMENT_LINK,
                           app.CREATED,
                           app.CREATED_BY,
                           app.LAST_UPDATED,
                           app.LAST_UPDATED_BY,
                           app.EMPLOYER_NO,
                           og.name             Employer_Name,
                           og.PROD_DIST_CD     STATION_CODE,
                           ls.name             STATION_NAME,
                           app.TYPE,
                           pnwtype.VALUE       Application_Type
                      FROM BAS_EXT.PNW_APPLICATION  app,
                           BAS_EXT.PNW_CONFIG_PAR   pnwtype,
                           BAS_EXT.PNW_CONFIG_PAR   pnwrsns,
                           Siebel.s_org_ext         og,
                           siebel.s_lst_of_val      ls
                     WHERE     app.APPL_REASON = pnwrsns.ID
                           AND app.TYPE = pnwtype.ID
                           AND og.ou_num = app.EMPLOYER_NO
                           AND ls.val = og.PROD_DIST_CD
                           AND ls.TYPE = 'NPS_PROC_CTR'
                           AND pnwrsns.TYPE IN
                                   ('NPS_PNW_REASONS', 'NPS_PNW_TYPE')
                           AND pnwtype.TYPE = 'NPS_PNW_TYPE'
                           AND app.STATUS = p_status)
            LOOP
                ID_v := I.ID;
                APPLICATION_REF_v := I.APPLICATION_REF;
                STATUS_v := I.STATUS;
                APPL_REASON_V := I.appl_reason;
                REASON_V := I.Reasons;
                MONTH_FROM_V := I.MONTH_FROM;
                MONTH_TO_V := I.MONTH_TO;
                YEAR_FROM_V := I.YEAR_FROM;
                YEAR_TO_V := I.YEAR_TO;
                ATTACHMENT_LINK_V := I.ATTACHMENT_LINK;
                CREATED_V := I.CREATED;
                CREATED_BY_V := I.CREATED_BY;
                LAST_UPDATED_V := I.LAST_UPDATED;
                LAST_UPDATED_BY_V := I.LAST_UPDATED_BY;
                EMPLOYER_NO_V := I.EMPLOYER_NO;
                TYPE_V := I.TYPE;
                APPLICATION_TYPE_V := I.Application_Type;
                EMPLOYER_NAME_V := I.EMPLOYER_NAME;
                STATION_CODE_V := I.STATION_CODE;
                STATION_NAME_V := I.STATION_NAME;

                SELECT ID_v,
                       APPLICATION_REF_v,
                       STATUS_v,
                       APPL_REASON_V,
                       REASON_V,
                       MONTH_FROM_V,
                       MONTH_TO_V,
                       YEAR_FROM_V,
                       YEAR_TO_V,
                       ATTACHMENT_LINK_V,
                       CREATED_V,
                       CREATED_BY_V,
                       LAST_UPDATED_V,
                       LAST_UPDATED_BY_V,
                       EMPLOYER_NO_V,
                       EMPLOYER_NAME_V,
                       STATION_CODE_V,
                       STATION_NAME_V,
                       TYPE_V,
                       APPLICATION_TYPE_V
                  INTO list_waiver_apps
                  FROM DUAL
                 WHERE EMPLOYER_NO_V IS NOT NULL;

                PIPE ROW (list_waiver_apps);
            END LOOP;
        END IF;

        RETURN;
    END LIST_WAIVER_APPLICATIONS;

    FUNCTION LIST_APPLCNS_PER_EMP (
        p_status          VARCHAR2,
        Employer_Number   Siebel.s_org_ext.ou_num%TYPE)
        RETURN LIST_APPLCNS_PER_EMP_TBL
        PIPELINED
    IS
        --Declare Variables
        list_waiver_apps     LIST_APPLCNS_PER_EMP_REC;
        ID_v                 PNW_APPLICATION.ID%TYPE;
        APPLICATION_REF_v    PNW_APPLICATION.APPLICATION_REF%TYPE;
        STATUS_v             PNW_APPLICATION.STATUS%TYPE;
        APPL_REASON_V        PNW_APPLICATION.appl_reason%TYPE;
        REASON_V             PNW_CONFIG_PAR.VALUE%TYPE;
        MONTH_FROM_V         PNW_APPLICATION.MONTH_FROM%TYPE;
        MONTH_TO_V           PNW_APPLICATION.MONTH_TO%TYPE;
        YEAR_FROM_V          PNW_APPLICATION.YEAR_FROM%TYPE;
        YEAR_TO_V            PNW_APPLICATION.YEAR_TO%TYPE;
        ATTACHMENT_LINK_V    PNW_APPLICATION.ATTACHMENT_LINK%TYPE;
        CREATED_V            PNW_APPLICATION.CREATED%TYPE;
        CREATED_BY_V         PNW_APPLICATION.CREATED_BY%TYPE;
        LAST_UPDATED_V       PNW_APPLICATION.LAST_UPDATED%TYPE;
        LAST_UPDATED_BY_V    PNW_APPLICATION.LAST_UPDATED_BY%TYPE;
        EMPLOYER_NO_V        PNW_APPLICATION.EMPLOYER_NO%TYPE;
        TYPE_V               PNW_APPLICATION.TYPE%TYPE;
        APPLICATION_TYPE_V   PNW_CONFIG_PAR.VALUE%TYPE;
        EMPLOYER_NAME_V      Siebel.s_org_ext.name%TYPE;
        STATION_CODE_V       SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE;
        STATION_NAME_V       Siebel.s_lst_of_val.name%TYPE;
    BEGIN
        IF p_status = 'All'
        THEN
            FOR I
                IN (SELECT app.ID,
                           app.APPLICATION_REF,
                           app.STATUS,
                           app.appl_reason,
                           pnwrsns.VALUE       Reasons,
                           app.MONTH_FROM,
                           app.MONTH_TO,
                           app.YEAR_FROM,
                           app.YEAR_TO,
                           app.ATTACHMENT_LINK,
                           app.CREATED,
                           app.CREATED_BY,
                           app.LAST_UPDATED,
                           app.LAST_UPDATED_BY,
                           app.EMPLOYER_NO,
                           og.name             Employer_Name,
                           og.PROD_DIST_CD     STATION_CODE,
                           ls.name             STATION_NAME,
                           app.TYPE,
                           pnwtype.VALUE       Application_Type
                      FROM BAS_EXT.PNW_APPLICATION  app,
                           BAS_EXT.PNW_CONFIG_PAR   pnwtype,
                           BAS_EXT.PNW_CONFIG_PAR   pnwrsns,
                           Siebel.s_org_ext         og,
                           siebel.s_lst_of_val      ls
                     WHERE     app.APPL_REASON = pnwrsns.ID
                           AND app.TYPE = pnwtype.ID
                           AND og.ou_num = app.EMPLOYER_NO
                           AND ls.val = og.PROD_DIST_CD
                           AND ls.TYPE = 'NPS_PROC_CTR'
                           AND app.EMPLOYER_NO = Employer_Number
                           AND pnwrsns.TYPE IN
                                   ('NPS_PNW_REASONS', 'NPS_PNW_TYPE')
                           AND pnwtype.TYPE = 'NPS_PNW_TYPE')
            LOOP
                ID_v := I.ID;
                APPLICATION_REF_v := I.APPLICATION_REF;
                STATUS_v := I.STATUS;
                APPL_REASON_V := I.appl_reason;
                REASON_V := I.Reasons;
                MONTH_FROM_V := I.MONTH_FROM;
                MONTH_TO_V := I.MONTH_TO;
                YEAR_FROM_V := I.YEAR_FROM;
                YEAR_TO_V := I.YEAR_TO;
                ATTACHMENT_LINK_V := I.ATTACHMENT_LINK;
                CREATED_V := I.CREATED;
                CREATED_BY_V := I.CREATED_BY;
                LAST_UPDATED_V := I.LAST_UPDATED;
                LAST_UPDATED_BY_V := I.LAST_UPDATED_BY;
                EMPLOYER_NO_V := I.EMPLOYER_NO;
                TYPE_V := I.TYPE;
                APPLICATION_TYPE_V := I.Application_Type;
                EMPLOYER_NAME_V := I.EMPLOYER_NAME;
                STATION_CODE_V := I.STATION_CODE;
                STATION_NAME_V := I.STATION_NAME;

                SELECT ID_v,
                       APPLICATION_REF_v,
                       STATUS_v,
                       APPL_REASON_V,
                       REASON_V,
                       MONTH_FROM_V,
                       MONTH_TO_V,
                       YEAR_FROM_V,
                       YEAR_TO_V,
                       ATTACHMENT_LINK_V,
                       CREATED_V,
                       CREATED_BY_V,
                       LAST_UPDATED_V,
                       LAST_UPDATED_BY_V,
                       EMPLOYER_NO_V,
                       EMPLOYER_NAME_V,
                       STATION_CODE_V,
                       STATION_NAME_V,
                       TYPE_V,
                       APPLICATION_TYPE_V
                  INTO list_waiver_apps
                  FROM DUAL
                 WHERE EMPLOYER_NO_V IS NOT NULL;

                PIPE ROW (list_waiver_apps);
            END LOOP;
        ELSE
            FOR I
                IN (SELECT app.ID,
                           app.APPLICATION_REF,
                           app.STATUS,
                           app.appl_reason,
                           pnwrsns.VALUE       Reasons,
                           app.MONTH_FROM,
                           app.MONTH_TO,
                           app.YEAR_FROM,
                           app.YEAR_TO,
                           app.ATTACHMENT_LINK,
                           app.CREATED,
                           app.CREATED_BY,
                           app.LAST_UPDATED,
                           app.LAST_UPDATED_BY,
                           app.EMPLOYER_NO,
                           og.name             Employer_Name,
                           og.PROD_DIST_CD     STATION_CODE,
                           ls.name             STATION_NAME,
                           app.TYPE,
                           pnwtype.VALUE       Application_Type
                      FROM BAS_EXT.PNW_APPLICATION  app,
                           BAS_EXT.PNW_CONFIG_PAR   pnwtype,
                           BAS_EXT.PNW_CONFIG_PAR   pnwrsns,
                           Siebel.s_org_ext         og,
                           siebel.s_lst_of_val      ls
                     WHERE     app.APPL_REASON = pnwrsns.ID
                           AND app.TYPE = pnwtype.ID
                           AND og.ou_num = app.EMPLOYER_NO
                           AND ls.val = og.PROD_DIST_CD
                           AND ls.TYPE = 'NPS_PROC_CTR'
                           AND pnwrsns.TYPE IN
                                   ('NPS_PNW_REASONS', 'NPS_PNW_TYPE')
                           AND pnwtype.TYPE = 'NPS_PNW_TYPE'
                           AND app.EMPLOYER_NO = Employer_Number
                           AND app.STATUS = p_status)
            LOOP
                ID_v := I.ID;
                APPLICATION_REF_v := I.APPLICATION_REF;
                STATUS_v := I.STATUS;
                APPL_REASON_V := I.appl_reason;
                REASON_V := I.Reasons;
                MONTH_FROM_V := I.MONTH_FROM;
                MONTH_TO_V := I.MONTH_TO;
                YEAR_FROM_V := I.YEAR_FROM;
                YEAR_TO_V := I.YEAR_TO;
                ATTACHMENT_LINK_V := I.ATTACHMENT_LINK;
                CREATED_V := I.CREATED;
                CREATED_BY_V := I.CREATED_BY;
                LAST_UPDATED_V := I.LAST_UPDATED;
                LAST_UPDATED_BY_V := I.LAST_UPDATED_BY;
                EMPLOYER_NO_V := I.EMPLOYER_NO;
                TYPE_V := I.TYPE;
                APPLICATION_TYPE_V := I.Application_Type;
                STATION_CODE_V := I.STATION_CODE;
                STATION_NAME_V := I.STATION_NAME;

                SELECT ID_v,
                       APPLICATION_REF_v,
                       STATUS_v,
                       APPL_REASON_V,
                       REASON_V,
                       MONTH_FROM_V,
                       MONTH_TO_V,
                       YEAR_FROM_V,
                       YEAR_TO_V,
                       ATTACHMENT_LINK_V,
                       CREATED_V,
                       CREATED_BY_V,
                       LAST_UPDATED_V,
                       LAST_UPDATED_BY_V,
                       EMPLOYER_NO_V,
                       EMPLOYER_NAME_V,
                       STATION_CODE_V,
                       STATION_NAME_V,
                       TYPE_V,
                       APPLICATION_TYPE_V
                  INTO list_waiver_apps
                  FROM DUAL
                 WHERE EMPLOYER_NO_V IS NOT NULL;

                PIPE ROW (list_waiver_apps);
            END LOOP;
        END IF;

        RETURN;
    END LIST_APPLCNS_PER_EMP;

    FUNCTION LIST_APPLCNS_PER_REF (P_Application_Reference VARCHAR2)
        RETURN LIST_APPLCNS_PER_REF_TBL
        PIPELINED
    IS
        --Declare Variables
        list_waiver_apps     LIST_APPLCNS_PER_REF_REC;
        ID_v                 PNW_APPLICATION.ID%TYPE;
        APPLICATION_REF_v    PNW_APPLICATION.APPLICATION_REF%TYPE;
        STATUS_v             PNW_APPLICATION.STATUS%TYPE;
        APPL_REASON_V        PNW_APPLICATION.appl_reason%TYPE;
        REASON_V             PNW_CONFIG_PAR.VALUE%TYPE;
        MONTH_FROM_V         PNW_APPLICATION.MONTH_FROM%TYPE;
        MONTH_TO_V           PNW_APPLICATION.MONTH_TO%TYPE;
        YEAR_FROM_V          PNW_APPLICATION.YEAR_FROM%TYPE;
        YEAR_TO_V            PNW_APPLICATION.YEAR_TO%TYPE;
        ATTACHMENT_LINK_V    PNW_APPLICATION.ATTACHMENT_LINK%TYPE;
        CREATED_V            PNW_APPLICATION.CREATED%TYPE;
        CREATED_BY_V         PNW_APPLICATION.CREATED_BY%TYPE;
        LAST_UPDATED_V       PNW_APPLICATION.LAST_UPDATED%TYPE;
        LAST_UPDATED_BY_V    PNW_APPLICATION.LAST_UPDATED_BY%TYPE;
        EMPLOYER_NO_V        PNW_APPLICATION.EMPLOYER_NO%TYPE;
        TYPE_V               PNW_APPLICATION.TYPE%TYPE;
        APPLICATION_TYPE_V   PNW_CONFIG_PAR.VALUE%TYPE;
        EMPLOYER_NAME_V      Siebel.s_org_ext.name%TYPE;
        STATION_CODE_V       SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE;
        STATION_NAME_V       Siebel.s_lst_of_val.name%TYPE;
    BEGIN
        FOR I
            IN (SELECT app.ID,
                       app.APPLICATION_REF,
                       app.STATUS,
                       app.appl_reason,
                       pnwrsns.VALUE       Reasons,
                       app.MONTH_FROM,
                       app.MONTH_TO,
                       app.YEAR_FROM,
                       app.YEAR_TO,
                       app.ATTACHMENT_LINK,
                       app.CREATED,
                       app.CREATED_BY,
                       app.LAST_UPDATED,
                       app.LAST_UPDATED_BY,
                       app.EMPLOYER_NO,
                       og.name             Employer_Name,
                       og.PROD_DIST_CD     STATION_CODE,
                       ls.name             STATION_NAME,
                       app.TYPE,
                       pnwtype.VALUE       Application_Type
                  FROM BAS_EXT.PNW_APPLICATION  app,
                       BAS_EXT.PNW_CONFIG_PAR   pnwtype,
                       BAS_EXT.PNW_CONFIG_PAR   pnwrsns,
                       Siebel.s_org_ext         og,
                       siebel.s_lst_of_val      ls
                 WHERE     app.APPL_REASON = pnwrsns.ID
                       AND app.TYPE = pnwtype.ID
                       AND ls.val = og.PROD_DIST_CD
                       AND app.EMPLOYER_NO = og.ou_num
                       AND ls.TYPE = 'NPS_PROC_CTR'
                       AND pnwrsns.TYPE IN
                               ('NPS_PNW_REASONS', 'NPS_PNW_TYPE')
                       AND pnwtype.TYPE = 'NPS_PNW_TYPE'
                       AND app.APPLICATION_REF = P_Application_Reference)
        LOOP
            ID_v := I.ID;
            APPLICATION_REF_v := I.APPLICATION_REF;
            STATUS_v := I.STATUS;
            APPL_REASON_V := I.appl_reason;
            REASON_V := I.Reasons;
            MONTH_FROM_V := I.MONTH_FROM;
            MONTH_TO_V := I.MONTH_TO;
            YEAR_FROM_V := I.YEAR_FROM;
            YEAR_TO_V := I.YEAR_TO;
            ATTACHMENT_LINK_V := I.ATTACHMENT_LINK;
            CREATED_V := I.CREATED;
            CREATED_BY_V := I.CREATED_BY;
            LAST_UPDATED_V := I.LAST_UPDATED;
            LAST_UPDATED_BY_V := I.LAST_UPDATED_BY;
            EMPLOYER_NO_V := I.EMPLOYER_NO;
            EMPLOYER_NAME_V := I.EMPLOYER_NAME;
            TYPE_V := I.TYPE;
            APPLICATION_TYPE_V := I.Application_Type;
            STATION_CODE_V := I.STATION_CODE;
            STATION_NAME_V := I.STATION_NAME;

            SELECT ID_v,
                   APPLICATION_REF_v,
                   STATUS_v,
                   APPL_REASON_V,
                   REASON_V,
                   MONTH_FROM_V,
                   MONTH_TO_V,
                   YEAR_FROM_V,
                   YEAR_TO_V,
                   ATTACHMENT_LINK_V,
                   CREATED_V,
                   CREATED_BY_V,
                   LAST_UPDATED_V,
                   LAST_UPDATED_BY_V,
                   EMPLOYER_NO_V,
                   EMPLOYER_NAME_V,
                   STATION_CODE_V,
                   STATION_NAME_V,
                   TYPE_V,
                   APPLICATION_TYPE_V
              INTO list_waiver_apps
              FROM DUAL
             WHERE EMPLOYER_NO_V IS NOT NULL;

            PIPE ROW (list_waiver_apps);
        END LOOP;

        RETURN;
    END LIST_APPLCNS_PER_REF;

    FUNCTION Member_Return_List (
        Employer_Number   Siebel.s_org_ext.ou_num%TYPE,
        Year              Siebel.s_invoice.x_Rt_year%TYPE,
        Month             Siebel.s_invoice.x_Rt_month%TYPE)
        RETURN Member_Return_List_TBL
        PIPELINED
    IS
        --Declare Variables
        Return_List         Member_Return_List_REC;
        Employer_Number_v   Siebel.s_org_ext.ou_num%TYPE;
        Year_v              Siebel.s_invoice.x_Rt_year%TYPE;
        Month_v             Siebel.s_invoice.x_rt_month%TYPE;
        SSN_v               Siebel.s_contact.soc_security_num%TYPE;
        NRC_v               Siebel.s_contact.csn%TYPE;
        Last_Name_v         Siebel.s_contact.last_name%TYPE;
        First_Name_v        Siebel.s_contact.fst_name%TYPE;
        Date_of_Birth_v     Siebel.s_contact.birth_dt%TYPE;
        Gross_Amount_v      Siebel.s_invoice_item.gross_amt%TYPE;
        Employee_Share_v    Siebel.s_invoice_item.Item_amt%TYPE;
        Employer_Share_v    Siebel.s_invoice_item.surcharge_amt%TYPE;
    BEGIN
        FOR I
            IN (  SELECT og.ou_num              "Employer_Number",
                         si.x_rt_year           "Year",
                         si.x_rt_month          "Month",
                         sc.soc_security_num    "SSN",
                         sc.csn                 "NRC",
                         sc.fst_name            "First_Name",
                         sc.last_name           "Last_Name",
                         sc.birth_dt            "Date_of_Birth",
                         ii.GROSS_AMT           "Gross_Amount",
                         CASE
                             WHEN ii.element_id = 'PRB'
                             THEN
                                 (ii.item_amt / 0.8)
                             ELSE
                                 ii.item_amt
                         END                    AS "Employee_Share",
                         CASE
                             WHEN ii.element_id = 'PRB'
                             THEN
                                 (ii.surcharge_amt / 0.8)
                             ELSE
                                 ii.surcharge_amt
                         END                    AS "Employer_Share"
                    FROM siebel.s_invoice     si,
                         siebel.s_invoice_item ii,
                         siebel.s_contact     sc,
                         siebel.s_org_ext     og
                   WHERE     si.row_id = ii.invoice_id
                         AND ii.person_id = sc.row_id
                         AND og.row_id = SI.ACCNT_ID
                         --AND si.INVC_TYPE_CD = 'Default'
                         AND si.STATUS_CD IN ('Success', 'Ready for Payment')
                         --AND( si.VENDR_INVOICE_NUM = 'Correct Return' and si.row_id like '1-%-%')
                         AND ii.type_cd = 'Success'
                         AND og.ou_num = Employer_Number
                         AND ii.DTRMN_DISP_CD IS NULL
                         AND TO_NUMBER (
                                 si.x_Rt_year || LPAD (si.x_rt_month, 2, 0)) =
                             TO_NUMBER (Year || LPAD (Month, 2, 0))
                ORDER BY si.x_rt_year, si.x_rt_month)
        LOOP
            Employer_Number_v := I."Employer_Number";
            Year_v := I."Year";
            Month_v := I."Month";
            SSN_v := I."SSN";
            NRC_v := I."NRC";
            Last_Name_v := I."Last_Name";
            First_Name_v := I."First_Name";
            Date_of_Birth_v := I."Date_of_Birth";
            Gross_Amount_v := I."Gross_Amount";
            Employee_Share_v := I."Employee_Share";
            Employer_Share_v := I."Employer_Share";


            SELECT Employer_Number_v,
                   Year_v,
                   Month_v,
                   SSN_v,
                   NRC_v,
                   Last_Name_v,
                   First_Name_v,
                   Date_of_Birth_v,
                   Gross_Amount_v,
                   Employee_Share_v,
                   Employer_Share_v
              INTO Return_List
              FROM DUAL
             WHERE Employer_Number_v IS NOT NULL;

            PIPE ROW (Return_List);
        END LOOP;

        RETURN;
    END Member_Return_List;

    FUNCTION EMP_CONTACT_DETS (Emp_number SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMP_CONTACT_DETS_TBL
        PIPELINED
    IS
        CURSOR EMP_CONTS IS
            (SELECT x."Employer_Number",
                    x."Employer_Name",
                    x."Primary Contact Capacity",
                    x."Primary_Contact_Designation",
                    scy.FST_NAME        "Primary_Contact_First_Name",
                    scy.last_name       "Primary_Contact_Last_Name",
                    scy.CELL_PH_NUM     "Primary_Mobile_Phone",
                    scy.home_ph_num     "Primary_land_line",
                    scy.EMAIL_ADDR      "Primary_Contact_Email_Address",
                    x."Town",
                    x."Postal_Name",
                    x."Box_Number",
                    x."Street",
                    x."Plot_No",
                    x."LandMark",
                    x."Employer_Id",
                    scy.row_id          "row_id_contact",
                    x."row_id_addr",
                    x."Province",
                    x."Province_Code"
               FROM (SELECT a."Employer_Number",
                            a."Employer_Name",
                            b.CAPACITY        "Primary Contact Capacity",
                            b.DESIGNATION     "Primary_Contact_Designation",
                            a."Town",
                            a."Postal_Name",
                            a."Box_Number",
                            a."Street",
                            a."Plot_No",
                            a."LandMark",
                            a."Employer_Id",
                            a."row_id_addr",
                            a."Province",
                            a."Province_Code"
                       FROM (SELECT xddr."Employer_Number",
                                    xddr."Employer_Name",
                                    xddr."Town",
                                    xddr."Postal_Name",
                                    xddr."Box_Number",
                                    xddr."Street",
                                    xddr."Plot_No",
                                    xddr."LandMark",
                                    xddr."Employer_Id",
                                    xddr."row_id_addr",
                                    xddr."Province_Code",
                                    pr.name     "Province"
                               FROM Siebel.s_lst_of_val  pr,
                                    (SELECT og.ou_num
                                                "Employer_Number",
                                            og.name
                                                "Employer_Name",
                                            addx.ADDR_LINE_3
                                                "Town",
                                            addx.ADDR_LINE_2
                                                "Postal_Name",
                                            addx.ADDR
                                                "Box_Number",
                                            addx.CROSS_ST
                                                "Street",
                                            addx.COUNTY
                                                "Plot_No",
                                            addx.ADDR_LINE_5
                                                "LandMark",
                                            og.row_id
                                                "Employer_Id",
                                            addx.ROW_ID
                                                "row_id_addr",
                                            NVL (og.EVT_LOC_CD, '1')
                                                "Province_Code"
                                       FROM Siebel.s_org_ext  og
                                            LEFT JOIN SIEBEL.S_ADDR_per addx
                                                ON og.PR_ADDR_ID =
                                                   addx.row_id) xddr
                              WHERE     pr.val =
                                        NVL (xddr."Province_Code", '1')
                                    AND pr.TYPE = 'NPS_PROV_CODE'
                                    AND xddr."Employer_Number" = Emp_number)
                            a
                            LEFT JOIN BAS_EXT.PNW_CONTACT_DETAILS b
                                ON a."Employer_Number" = b.EMPLOYER_NUMBER) x
                    LEFT JOIN Siebel.s_contact scy
                        ON     x."Employer_Id" = scy.PR_DEPT_OU_ID
                           AND scy.con_cd = ('Point Of Contact'));
    BEGIN
        FOR REC_EMP IN EMP_CONTS
        LOOP
            PIPE ROW (REC_EMP);
        END LOOP;

        RETURN;
    END EMP_CONTACT_DETS;

    FUNCTION EMP_ENTITY_PROF (EMP_NUMBER SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMP_ENTITY_PROF_TBL
        PIPELINED
    IS
        CURSOR EMP_ENTITYY IS
            (SELECT x."Entity_Type",
                    x."Employer_Number",
                    x."Entity_ID",
                    x."Enity_Name",
                    x."Trading As",
                    x."Legal Name",
                    y.TPIN          "ZRA_TPIN",
                    y.FILE_NAME     "File_tpin_name",
                    x."Business_Sector",
                    x."Sector_Code",
                    x."Proprietor_First_Name",
                    x."Proprietor_Last_Name",
                    x."Proprietor_Email_Address",
                    x."Date_Started_Employing",
                    x."Primary_Mobile_Phone",
                    x."Employer_Row_Id",
                    x."row_id_prp"
               FROM (SELECT a."Entity_Type",
                            a."Employer_Number",
                            a."Entity_ID",
                            a."Enity_Name",
                            a."Trading As",
                            a."Legal Name",
                            --''                        "ZRA_TPIN",
                            sec.name     "Business_Sector",
                            sec.val      "Sector_Code",
                            a."Proprietor_First_Name",
                            a."Proprietor_Last_Name",
                            a."Proprietor_Email_Address",
                            a."Date_Started_Employing",
                            a."Primary_Mobile_Phone",
                            a."Employer_Row_Id",
                            a."row_id_prp",
                            a."bus_type_id"
                       FROM (SELECT og.OU_TYPE_CD
                                        "Entity_Type",
                                    og.ou_num
                                        "Employer_Number",
                                    og.VAT_REGN_NUM
                                        "Entity_ID",
                                    og.name
                                        "Enity_Name",
                                    og.name
                                        "Trading As",
                                    og.ALIAS_NAME
                                        "Legal Name",
                                    ''
                                        "ZRA_TPIN",
                                    scx.FST_NAME
                                        "Proprietor_First_Name",
                                    scx.Last_Name
                                        "Proprietor_Last_Name",
                                    scx.EMAIL_ADDR
                                        "Proprietor_Email_Address",
                                    og.REFERENCE_START_DT
                                        "Date_Started_Employing",
                                    scx.CELL_PH_NUM
                                        "Primary_Mobile_Phone",
                                    og.row_id
                                        "Employer_Row_Id",
                                    scx.row_id
                                        "row_id_prp",
                                    NVL (og.ACCNT_TYPE_CD, '6530')
                                        "bus_type_id"
                               FROM siebel.s_org_ext  og
                                    LEFT JOIN siebel.s_contact scx
                                        ON     og.row_id =
                                               NVL (scx.PR_FACILITY_ID,
                                                    scx.PR_DEPT_OU_ID)
                                           AND scx.con_cd = ('Proprietor')
                              WHERE og.ou_num = EMP_NUMBER) a
                            LEFT JOIN siebel.s_lst_of_val sec
                                ON     sec.val =
                                       NVL (a."bus_type_id", '6530')
                                   AND sec.TYPE = 'NPS_BUS_TYPE') x
                    LEFT JOIN BAS_EXT.PNW_TPIN_DETAILS y
                        ON y.EMPLOYER_NUMBER = x."Employer_Number");
    BEGIN
        FOR REC_EMP IN EMP_ENTITYY
        LOOP
            PIPE ROW (REC_EMP);
        END LOOP;

        RETURN;
    END EMP_ENTITY_PROF;

    FUNCTION Employers_flag_counts (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Employers_flag_counts_tbl
        PIPELINED
    IS
        --Delcare Varaiables
        Employer_flags              Employers_flag_counts_rc;
        Unposted_Return_Count_v     NUMBER (27, 7);
        Unbalanced_Return_Count_v   NUMBER (27, 7);
        missing_periods_Count_v     NUMBER (27, 7);
        Unpaid_Periods_Count_v      NUMBER (27, 7);
        Employer_Name_v             Siebel.s_org_ext.name%TYPE;
        total_penalty_v             NUMBER (27, 7);
        waivable_penalty_v          NUMBER (27, 7);
        total_flags_count_v         NUMBER (27, 7);
        terms_flags_v               VARCHAR2 (100);
        terms_flags_count_v         NUMBER (27, 7);
        count_penalties             NUMBER (27, 7);
        agreement_val               NUMBER (22, 7);
        agreement_flag              VARCHAR (100);
    BEGIN
        --Get Employer_Name
        SELECT name
          INTO Employer_Name_v
          FROM siebel.s_org_ext
         WHERE ou_num = Employer_Num;

        --Check if there is any waivable penalties
        SELECT COUNT (1)
          INTO count_penalties
          --INTO total_penalty_v, waivable_penalty_v
          FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY (Employer_Num);

        IF count_penalties > 0
        THEN
            BEGIN
                --Get the oustanding penalty and waivable penalty
                SELECT NVL (OUSTANDING_PENALTY, 0), NVL (WAIVABLE_PENALTY, 0)
                  INTO total_penalty_v, waivable_penalty_v
                  FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY (Employer_Num);
            END;
        END IF;

        IF count_penalties = 0
        THEN
            total_penalty_v := 0;
            waivable_penalty_v := 0;
        END IF;


        --        --Get the
        --        SELECT OUSTANDING_PENALTY, WAIVABLE_PENALTY
        --          INTO total_penalty_v, waivable_penalty_v
        --          FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY (Employer_Num);

        --Check for any Unposted Return on an Employer
        SELECT COUNT (1)
          INTO Unposted_Return_Count_v
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.Emplyr_unposted_Prds_LST (
                       Employer_Num));

        --Check for any Unbalanced Return Periods Per Employer
        SELECT COUNT (1)
          INTO Unbalanced_Return_Count_v
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.Emplyr_unblcd_Prds_LST (
                       Employer_Num));


        --Check for any Missing  Periods Per Employer
        SELECT COUNT (1)
          INTO missing_periods_Count_v
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.Emplyr_Missg_Prds_LST (
                       Employer_Num));

        Unpaid_Periods_Count_v := 0;

        --Check for any Unpaid Periods
        --        SELECT COUNT (1)
        --          INTO Unpaid_Periods_Count_v
        --          FROM TABLE (
        --                   BAS_EXT.PENALTY_WAIVER.Emplyr_unpaid_Prds_LST (
        --                       Employer_Num));


        --Get the terms and conditions flag
        SELECT COUNT (1)
          INTO terms_flags_count_v
          FROM bas_ext.employer_terms_and_conditions
         WHERE EMPLOYER_NUMBER = Employer_Num;


        --Check for Agreements
        SELECT COUNT (1)
          INTO agreement_val
          FROM BAS_EXT.PNW_AGREEMENTS_HEADER
         WHERE status = 'Active' AND EMPLOYER_NUMBER = Employer_Num;



        IF agreement_val > 0
        THEN
            agreement_flag := 'Y';
        ELSE
            agreement_flag := 'N';
        END IF;



        IF terms_flags_count_v > 0
        THEN
            terms_flags_v := 'Y';
        ELSE
            terms_flags_v := 'N';
        END IF;



        total_flags_count_v :=
              Unpaid_Periods_Count_v
            + missing_periods_Count_v
            + Unbalanced_Return_Count_v
            + Unposted_Return_Count_v;


        SELECT Employer_Num                  "Employer_Number",
               Employer_Name_v               "Employer_Name",
               Unposted_Return_Count_v       "Unposted_Return_Count",
               Unbalanced_Return_Count_v     " Unbalanced_Return_Count",
               missing_periods_Count_v       "missing_periods_Count",
               Unpaid_Periods_Count_v        "Unpaid_Periods_Count",
               total_flags_count_v           "total_flags_Count",
               total_penalty_v               "Total_Penalty",
               waivable_penalty_v            "Waiver_Penalty",
               terms_flags_v                 "Terms_and_Conditions_flg",
               agreement_flag                "Agreement_Flag"
          INTO Employer_flags
          FROM DUAL;

        PIPE ROW (Employer_flags);
        RETURN;
    END Employers_flag_counts;

    FUNCTION province_List
        RETURN province_tbl
        PIPELINED
    IS
        CURSOR prov_List IS
            (SELECT name, val
               FROM siebel.s_lst_of_val
              WHERE TYPE = 'NPS_PROV_CODE');
    BEGIN
        FOR REC_EMP IN prov_List
        LOOP
            PIPE ROW (REC_EMP);
        END LOOP;

        RETURN;
    END province_List;

    FUNCTION CHECK_COMPLIANCE (Employer_Number SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN CHECK_COMPLIANCE_TABLE
        PIPELINED
    IS
        Employer_Name         SIEBEL.s_org_ext.name%TYPE;
        Compliance_status     VARCHAR2 (4);
        status                VARCHAR2 (20);
        Employer_compliance   CHECK_COMPLIANCE_REC;
        result_count          NUMBER (10);
        staturoty_contri      NUMBER (10);
        penalty               NUMBER (10);
        unbalanced_ret        NUMBER (10);
        unposted_ret          NUMBER (10);
        inspection_val        NUMBER (10);
        perosecution_val      NUMBER (10);
        agreement_val         NUMBER (10);
        Reason                VARCHAR2 (400);
        Check_Type            VARCHAR2 (400);
        Zone_Number           SIEBEL.S_ORG_EXT.COUNTRY_DIVISION%TYPE;
        Email                 SIEBEL.S_ORG_EXT.EMAIL_ADDR%TYPE;
        Phone                 SIEBEL.S_ORG_EXT.MAIN_PH_NUM%TYPE;
        Address_1             VARCHAR2 (4000);
        Station_Name          Siebel.s_lst_of_val.name%TYPE;
        Station_Code          SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE;
    /* CURSOR Employer_details IS,
         SELECT *
           FROM TABLE (
                    ZPPA_API.SEARCH_EMPLOYER_EXISTENCE (Employer_Number));.*/
    BEGIN
        -- Check if Employer exists
        SELECT zs.Employer_Status, zs.Employer_Name
          INTO status, Employer_Name
          FROM TABLE (
                   BAS_EXT.PENALTY_WAIVER.SEARCH_EMPLOYER_EXISTENCE (
                       Employer_Number)) zs;

        --Get Employer Station_Name and Station_Code
        SELECT ls.val, ls.name
          INTO Station_Code, Station_Name
          FROM Siebel.s_org_ext og, Siebel.s_lst_of_val ls
         WHERE     ls.val = og.PROD_DIST_CD
               AND ls.TYPE = 'NPS_PROC_CTR'
               AND og.ou_num = Employer_Number;

        status := 'Active';

        IF status NOT IN ('Active')
        THEN
            -- Check if Employer is active
            SELECT ae.Employer_Status,
                   ae.Employer_Name,
                   ae.ZONE_NUMBER,
                   ae.EMAIL,
                   ae.PHONE,
                   ae.ADDRESS_1
              INTO status,
                   Employer_Name,
                   Zone_Number,
                   Email,
                   Phone,
                   address_1
              FROM TABLE (
                       BAS_EXT.PENALTY_WAIVER.SEARCH_EMPLOYER_DETAILS (
                           Employer_Number)) ae;

            IF status IN ('Active', 'Registered')
            THEN
                --- Check if Employer is ECIS

                SELECT COUNT (1)
                  INTO result_count
                  FROM TABLE (
                           BAS_EXT.PENALTY_WAIVER.SEARCH_ECIS_EMPLOYER_DETAILS (
                               Employer_Number));

                IF result_count > 0
                THEN
                    SELECT 'ECIS_Employer'       "Employer_Type",
                           'Informal_Sector'     "Reason",
                           'Compliant'           "Compliance_status",
                           Employer_Number       "Employer_Number",
                           Employer_Name         "Employer_Name",
                           'Exempted'            "Penalty_Check",
                           'Exempted'            "Statutory_Payments_Check",
                           'Exempted'            "Unbalanced_Return_Check",
                           'Exempted'            "Unposted_Return_Check",
                           'Exempted'            "Inspection",
                           'Exempted'            "Prosectution",
                           Zone_Number,
                           Email,
                           Phone,
                           Address_1,
                           Station_Name,
                           Station_Code
                      INTO Employer_compliance
                      FROM DUAL;
                ELSE
                    --Check_For_Statutory_Cotributions
                    SELECT COUNT (1)
                      INTO staturoty_contri
                      FROM TABLE (
                               BAS_EXT.PENALTY_WAIVER.EMPLOYER_OUTST_CONTRIB_DETAILS (
                                   Employer_Number));

                    --Check_Oustanding_Penalties
                    SELECT COUNT (1)
                      INTO penalty
                      FROM TABLE (
                               BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY (
                                   Employer_Number));



                    --Check for any Unposted Return on an Employer
                    SELECT COUNT (1)
                      INTO unposted_ret
                      FROM TABLE (
                               BAS_EXT.PENALTY_WAIVER.Emplyr_unposted_Prds_LST (
                                   Employer_Number));

                    --Check for any Unbalanced Return Periods Per Employer
                    SELECT COUNT (1)
                      INTO unbalanced_ret
                      FROM TABLE (
                               BAS_EXT.PENALTY_WAIVER.Emplyr_unblcd_Prds_LST (
                                   Employer_Number));


                    --Check for Inspection
                    inspection_val := 0;
                    --Check for Prosectution
                    perosecution_val := 0;

                    --Check for Agreements
                    SELECT COUNT (1)
                      INTO agreement_val
                      FROM BAS_EXT.PNW_AGREEMENTS_HEADER
                     WHERE     status = 'Active'
                           AND EMPLOYER_NUMBER = Employer_Number;


                    --Check for Prosecutions
                    SELECT COUNT (1)
                      INTO perosecution_val
                      FROM BAS_EXT.INT_PROSECUTION x
                     WHERE     case_status = 'ACTIVE'
                           AND employer_number = Employer_Number;


                    IF agreement_val > 0
                    THEN
                        staturoty_contri := 0;
                        penalty := 0;
                    END IF;

                    IF     staturoty_contri = 0
                       AND penalty = 0
                       AND unbalanced_ret = 0
                       AND unposted_ret = 0
                    THEN
                        --Check_Type,Reason,Compliance_status,Employer_Number,Employer_Name
                        SELECT 'Formal_Employer'
                                   "Employer_Type",
                               'ALL Compliant'
                                   "Reason",
                               'Compliant'
                                   "Compliance_status",
                               Employer_Number
                                   "Employer_Number",
                               Employer_Name
                                   "Employer_Name",
                               DECODE (penalty,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Penalty_Check",
                               DECODE (staturoty_contri,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Statutory_Payments_Check",
                               DECODE (unbalanced_ret,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Unbalanced_Return_Check",
                               DECODE (unposted_ret,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Unposted_Return_Check",
                               DECODE (inspection_val,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Inspection",
                               DECODE (perosecution_val,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Prosectution",
                               Zone_Number,
                               Email,
                               Phone,
                               Address_1,
                               Station_Name,
                               Station_Code
                          INTO Employer_compliance
                          FROM DUAL;
                    --END IF;
                    ELSE
                        SELECT 'Formal_Employer'
                                   "Employer_Type",
                               'Not Compliant'
                                   "Reason",
                               'Not Compliant'
                                   "Compliance_status",
                               Employer_Number
                                   "Employer_Number",
                               Employer_Name
                                   "Employer_Name",
                               DECODE (penalty,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Penalty_Check",
                               DECODE (staturoty_contri,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Statutory_Payments_Check",
                               DECODE (unbalanced_ret,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Unbalanced_Return_Check",
                               DECODE (unposted_ret,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Unposted_Return_Check",
                               DECODE (inspection_val,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Inspection",
                               DECODE (perosecution_val,
                                       1, 'Not Compliant',
                                       'Compliant')
                                   "Prosectution",
                               Zone_Number,
                               Email,
                               Phone,
                               Address_1,
                               Station_Name,
                               Station_Code
                          INTO Employer_compliance
                          FROM DUAL;
                    END IF;
                END IF;
            --            ELSE
            --                --- Employer is not active
            --                SELECT NULL                      "Employer_Type",
            --                       'Employer_Not_Active'     "Reason",
            --                       'Not Compliant'                    "Compliance_status",
            --                       Employer_Number           "Employer_Number",
            --                       Employer_Name             "Employer_Name",
            --                       'Not Compliant'                    "Penalty_Check",
            --                       'Not Compliant'                    "Statutory_Payments_Check",
            --                       'Not Compliant'                    "Unbalanced_Return_Check",
            --                       'Not Compliant'                    "Unposted_Return_Check"
            --                  INTO Employer_compliance
            --                  FROM DUAL;
            END IF;
        ELSE
            IF status IN ('Suspended', 'Ceased')
            THEN
                --- Employer is not active
                SELECT status
                           "Employer_Type",
                       'Employer_is_' || status
                           "Reason",
                       'Not Compliant'
                           "Compliance_status",
                       Employer_Number
                           "Employer_Number",
                       Employer_Name
                           "Employer_Name",
                       'N/A'
                           "Penalty_Check",
                       'N/A'
                           "Statutory_Payments_Check",
                       'N/A'
                           "Unbalanced_Return_Check",
                       'N/A'
                           "Unposted_Return_Check",
                       'N/A'
                           "Inspection",
                       'N/A'
                           "Prosectution",
                       'N/A'
                           Zone_Number,
                       'N/A'
                           Email,
                       'N/A'
                           Phone,
                       'N/A'
                           Address_1,
                       'N/A'
                           Station_Name,
                       'N/A'
                           Station_Code
                  INTO Employer_compliance
                  FROM DUAL;
            ELSE
                -- Employer Doesn't exist
                SELECT 'N/A'
                           "Employer_Type",
                       'Employer_Does_Not_Exists'
                           "Reason",
                       'Not Compliant'
                           "Compliance_status",
                       Employer_Number
                           "Employer_Number",
                       'N/A'
                           "Employer_Name",
                       'N/A'
                           "Penalty_Check",
                       'N/A'
                           "Statutory_Payments_Check",
                       'N/A'
                           "Unbalanced_Return_Check",
                       'N/A'
                           "Unposted_Return_Check",
                       'N/A'
                           "Inspection",
                       'N/A'
                           "Prosectution",
                       'N/A'
                           Zone_Number,
                       'N/A'
                           Email,
                       'N/A'
                           Phone,
                       'N/A'
                           Address_1,
                       'N/A'
                           Station_Name,
                       'N/A'
                           Station_Code
                  INTO Employer_compliance
                  FROM DUAL;
            END IF;
        END IF;

        PIPE ROW (Employer_compliance);
        RETURN;
    END CHECK_COMPLIANCE;

    FUNCTION EMPLOYER_OUTST_CONTRIB_DETAILS (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_OUTST_CONTRIB_TABLE
        PIPELINED
    IS
        CURSOR EMPLOYER_OUTST_CONTRIB IS
            SELECT DISTINCT
                   og.ou_num                       Employer_Number,
                   'Outstanding Contributions'     status
              FROM Siebel.s_org_ext og, siebel.s_invoice si
             WHERE     og.row_id = si.ACCNT_ID
                   AND si.status_cd = 'Ready for Payment'
                   AND og.ou_num = Employer_Number
                   AND si.TTL_PD_AMT > 0;
    BEGIN
        FOR RECORD IN EMPLOYER_OUTST_CONTRIB
        LOOP
            PIPE ROW (RECORD);
        END LOOP;
    END EMPLOYER_OUTST_CONTRIB_DETAILS;

    FUNCTION SEARCH_EMPLOYER_DETAILS (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_SEARCH_TABLE
        PIPELINED
    IS
        CURSOR Employer_details IS
            SELECT og.OU_NUM              Employer_Number,
                   og.NAME                employer_name,
                   og.CUST_STAT_CD        Employer_Status,
                   og.COUNTRY_DIVISION    Zone_Number,
                   og.EMAIL_ADDR          Email,
                   og.MAIN_PH_NUM         Phone,
                      addr.ADDR_LINE_3
                   || ' '
                   || addr.ADDR_LINE_4
                   || ' '
                   || addr.ADDR_LINE_5
                   || ' '
                   || addr.City
                   || ' '
                   || addr.COUNTY
                   || ' '
                   || addr.CROSS_ST
                   || ' '
                   || addr.CROSS_ST
                   || ' '
                   || addr.PROVINCE       Address_1
              FROM siebel.S_ORG_EXT og, SIEBEL.S_ADDR_PER addr
             WHERE     og.PR_ADDR_ID = addr.row_id
                   --AND  og.CUST_STAT_CD IN ('Active', 'Registered')
                   AND og.PR_ADDR_ID = addr.row_id
                   AND og.ou_num = Employer_Number;
    BEGIN
        FOR RECORD IN Employer_details
        LOOP
            PIPE ROW (RECORD);
        END LOOP;

        RETURN;
    END SEARCH_EMPLOYER_DETAILS;

    FUNCTION SEARCH_EMPLOYER_EXISTENCE (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_SEARCH_TABLE
        PIPELINED
    IS
        CURSOR Employer_details IS
            SELECT Employer_Number                             "Employer_Number",
                   (SELECT og.NAME     Employer_Number
                      FROM siebel.S_ORG_EXT og
                     WHERE og.ou_num = Employer_Number)        Employer_name,
                   CASE
                       WHEN (SELECT CUST_STAT_CD
                               FROM siebel.S_ORG_EXT
                              WHERE ou_num = Employer_Number)
                                IS NOT NULL
                       THEN
                           (SELECT CUST_STAT_CD
                              FROM siebel.S_ORG_EXT
                             WHERE ou_num = Employer_Number)
                       ELSE
                           'Not Found'
                   END                                         Employer_Status,
                   (SELECT og.COUNTRY_DIVISION
                      FROM siebel.S_ORG_EXT og
                     WHERE og.ou_num = Employer_Number)        Zone_Number,
                   (SELECT og.EMAIL_ADDR
                      FROM siebel.S_ORG_EXT og
                     WHERE og.ou_num = Employer_Number)        Email,
                   (SELECT og.MAIN_PH_NUM
                      FROM siebel.S_ORG_EXT og
                     WHERE og.ou_num = Employer_Number)        Phone,
                   (SELECT    addr.ADDR_LINE_3
                           || ' '
                           || addr.ADDR_LINE_4
                           || ' '
                           || addr.ADDR_LINE_5
                           || ' '
                           || addr.City
                           || ' '
                           || addr.COUNTY
                           || ' '
                           || addr.CROSS_ST
                           || ' '
                           || addr.CROSS_ST
                           || ' '
                           || addr.PROVINCE
                      FROM Siebel.S_ORG_EXT og, SIEBEL.S_ADDR_PER addr
                     WHERE     og.PR_ADDR_ID = addr.row_id
                           AND og.ou_num = Employer_Number)    Address_1
              FROM DUAL;
    BEGIN
        FOR RECORD IN Employer_details
        LOOP
            PIPE ROW (RECORD);
        END LOOP;

        RETURN;
    END SEARCH_EMPLOYER_EXISTENCE;

    FUNCTION SEARCH_ECIS_EMPLOYER_DETAILS (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN SEARCH_ECIS_EMPLOYER_TABLE
        PIPELINED
    IS
        CURSOR ECIS_EMPLOYER_DETAILS IS
            SELECT og.ou_num Employer_Number, OG.ACCNT_TYPE_CD Sector_code
              FROM SIEBEL.S_LST_OF_VAL ls1, SIEBEL.S_ORG_EXT og
             WHERE     OG.ACCNT_TYPE_CD = LS1.VAL
                   AND ls1.TYPE = 'NPS_BUS_TYPE'
                   AND OG.ACCNT_TYPE_CD IN ('600',
                                            '0210',
                                            '4719',
                                            '4922',
                                            '698')
                   AND og.ou_num IS NOT NULL
                   AND og.ou_num = Employer_Number;
    BEGIN
        FOR RECORD IN ECIS_EMPLOYER_DETAILS
        LOOP
            PIPE ROW (RECORD);
        END LOOP;

        RETURN;
    END SEARCH_ECIS_EMPLOYER_DETAILS;

    FUNCTION Employer_Statement (Employer_Num   Siebel.s_org_ext.ou_num%TYPE,
                                 p_from_Date    DATE,
                                 p_to_Date      DATE)
        RETURN Employer_Statement_Tbl
        PIPELINED
    IS
        CURSOR Employer_Stmnt_list IS
              SELECT z.ou_num,
                     z.name,
                     z.CUST_STAT_CD,
                     z.year,
                     z.month,
                     TO_CHAR (z.year || LPAD (z.month, 2, 0))
                         period,
                     z.ADDR,
                     z.ADDR_LINE_2,
                     z.ADDR_LINE_3,
                     z.ADDR_LINE_5,
                     z.COUNTY,
                     z.CROSS_ST,
                     z.PROVINCE,
                     SUM (z."Employer Share")
                         "Employer Share",
                     SUM (z."Employee Share")
                         "Employee Share",
                     SUM (z."Return Total")
                         "Return Total",
                     SUM (z."Return Paid")
                         "Return Paid",
                     SUM (z."Penalty Total")
                         "Penalty Total",
                     SUM (z."Penalty Paid")
                         "Penalty Paid",
                     SUM (z."Penalty Discount")
                         "Penalty Discount",
                     SUM (z."BF")
                         "BF",
                     SUM (z."CF")
                         "CF"
                FROM (SELECT a.ou_num,
                             a.name,
                             a.CUST_STAT_CD,
                             a.year,
                             TO_CHAR (a.month)     month,
                             a.ADDR,
                             a.ADDR_LINE_2,
                             a.ADDR_LINE_3,
                             ADDR_LINE_5,
                             COUNTY,
                             CROSS_ST,
                             PROVINCE,
                             "Employer Share",
                             "Employee Share",
                             a."Return Total",
                             "Return Paid",
                             "Penalty Total",
                             "Penalty Paid",
                             "Penalty Discount",
                             b."BF",
                             c."CF"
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
                                                 AND b.PR_BL_ADDR_ID = d.row_id(+)
                                                 AND b.ou_num = Employer_Num --:emp_no
                                                 AND TO_NUMBER (
                                                            A.x_rt_year
                                                         || LPAD (A.x_rt_month,
                                                                  2,
                                                                  0)) BETWEEN TO_NUMBER (
                                                                                  TO_CHAR (
                                                                                      p_from_date,
                                                                                      'YYYYMM'))
                                                                          AND TO_NUMBER (
                                                                                  TO_CHAR (
                                                                                      p_to_date,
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
                                       AND b.ou_num = Employer_Num   --:emp_no
                                       AND a.invc_type_cd IN
                                               ('Default', 'Receivable')
                                       AND (   A.VENDR_INVOICE_NUM =
                                               'Correct Return'
                                            OR a.created_by IN ('1-69QUF', '0-1'))
                                       AND TO_NUMBER (
                                                  A.x_rt_year
                                               || LPAD (A.x_rt_month, 2, 0)) <
                                           TO_NUMBER (
                                               TO_CHAR (p_from_date, 'YYYYMM'))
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
                                               AND b.PR_BL_ADDR_ID = d.row_id(+)
                                               AND b.ou_num = Employer_Num -- :emp_no
                                               AND TO_NUMBER (
                                                          A.x_rt_year
                                                       || LPAD (A.x_rt_month,
                                                                2,
                                                                0)) <=
                                                   TO_NUMBER (
                                                       TO_CHAR (p_to_date,
                                                                'YYYYMM')))
                              GROUP BY ou_num) c
                       WHERE     a.ou_num = b.ou_num(+)
                             AND a.ou_num = c.ou_num
                             AND (a."Return Total" + "Return Paid") > 0
                      UNION ALL
                      SELECT b.ou_num,
                             b.name,
                             b.CUST_STAT_CD,
                             YEAR                Year,
                             TO_CHAR (MONTH)     Month,
                             d.ADDR              ADDR,
                             d.ADDR_LINE_2,
                             d.ADDR_LINE_3,
                             d.ADDR_LINE_5,
                             d.COUNTY,
                             d.CROSS_ST,
                             d.PROVINCE,
                             0                   "Employer Share",
                             0                   "Employee Share",
                             0                   "Return Total",
                             0                   "Return Paid",
                             0                   "Penalty Total",
                             0                   "Penalty Paid",
                             0                   "Penalty Discount",
                             0                   "BF",
                             0                   "CF"
                        FROM BAS_EXT.PNW_NILL_RETURN x,
                             siebel.s_org_ext       b,
                             siebel.s_addr_per      d
                       WHERE     b.PR_BL_ADDR_ID = d.row_id(+)
                             AND b.ou_num = x.employer_number
                             AND b.ou_num = Employer_Num             --:emp_no
                                                        ) Z
            GROUP BY z.ou_num,
                     z.name,
                     z.CUST_STAT_CD,
                     z.year,
                     z.year || LPAD (z.month, 2, 0),
                     z.month,
                     z.ADDR,
                     z.ADDR_LINE_2,
                     z.ADDR_LINE_3,
                     z.ADDR_LINE_5,
                     z.COUNTY,
                     z.CROSS_ST,
                     z.PROVINCE
            ORDER BY z.year + 0, z.month + 0;
    BEGIN
        FOR REC_EMP IN Employer_Stmnt_list
        LOOP
            PIPE ROW (REC_EMP);
        END LOOP;

        RETURN;
    END Employer_Statement;

    FUNCTION List_of_Sector_Codes
        RETURN List_of_Sector_Codes_tbl
        PIPELINED
    IS
        CURSOR Sectors_List IS
            SELECT val "Sector_Code", name "Sector_Name"
              FROM Siebel.s_lst_of_val ls
             WHERE ls.TYPE = 'NPS_BUS_TYPE';
    BEGIN
        FOR RECORD IN Sectors_List
        LOOP
            PIPE ROW (RECORD);
        END LOOP;

        RETURN;
    END List_of_Sector_Codes;

    FUNCTION nil_return_reasons
        RETURN nil_return_reasons_tbl
        PIPELINED
    IS
        CURSOR reasons_List IS
            SELECT TYPE ID, VALUE "Reason"
              FROM BAS_EXT.PNW_CONFIG_PAR
             WHERE TYPE IN ('NPS_PNW_NIL_RT1',
                            'NPS_PNW_NIL_RT2',
                            'NPS_PNW_NIL_RT3',
                            'NPS_PNW_NIL_RT4');
    BEGIN
        FOR RECORD IN reasons_List
        LOOP
            PIPE ROW (RECORD);
        END LOOP;

        RETURN;
    END nil_return_reasons;

    FUNCTION Emplyr_Penalty_Lst_w (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_Penalty_Lst_Tbl
        PIPELINED
    IS
        Emplyr_Penalty_Lst_x    Emplyr_Penalty_Lst_Rec;
        Employer_Number_v       SIEBEL.s_org_ext.ou_num%TYPE;
        Employer_Name_v         SIEBEL.s_org_ext.name%TYPE;
        Return_Due_Amount_v     NUMBER (24, 2);
        Return_Paid_Amount_v    NUMBER (24, 2);
        Penalty_Due_v           NUMBER (24, 2);
        Penalty_Paid_v          NUMBER (24, 2);
        PEnalty_Adjusted_v      NUMBER (24, 2);
        PEnaltty_oustanding_v   NUMBER (24, 2);
        Waivable_Penalty_v      NUMBER (24, 2);
        Reduced_Penalty_v       NUMBER (24, 2);
        Seventy_percent         NUMBER (10) := 75;
        Hundred_percent         NUMBER (10) := 100;
        YEAR_v                  VARCHAR2 (4);
        MONTH_v                 VARCHAR2 (2);
        PERIOD_V                VARCHAR2 (10);
        from_covid_period       NUMBER (10) := 202003;
        to_covid_period         NUMBER (10) := 202209;
        twenty_percent_period   NUMBER (10) := 202211;
        napsa_start_period      NUMBER (10) := 200002;
    BEGIN
        --
        --      Return_Due_Amount_v := I.Return_Due;
        --            Return_Paid_Amount_v := I.Return_Paid;
        --            Penalty_Due_v := I.Penalty_Due;


        FOR I
            IN (SELECT y.EMPLOYER_NUMBER,
                       y.EMPLOYER_NAME,
                       y.RETURN_DUE_AMOUNT
                           Return_Due,
                       y.RETURN_PAID_AMOUNT
                           Return_Paid,
                       y.PENALTY_DUE,
                       y.PENALTY_PAID,
                       y.PENALTY_ADJUSTED,
                       y.PENALTTY_OUSTANDING
                           Outstanding_Penalty,
                       x.Waivable_Penalty,
                       (y.PENALTTY_OUSTANDING - x.Waivable_Penalty)
                           Reduced_Penalty,
                       x.month,
                       x.year,
                       y.Period
                  FROM (  SELECT SUM (Penalty_Amount)       Penalty_Amount,
                                 month,
                                 year,
                                 SUM (Waivable_Penalty)     Waivable_Penalty,
                                 Employer_Number,
                                 Employer_Name
                            FROM (SELECT X_PENALTY_AMT    Penalty_Amount,
                                         x_rt_month       month,
                                         x_rt_year        year,
                                         og.ou_num        Employer_Number,
                                         og.name          Employer_Name,
                                         CASE
                                             WHEN TO_NUMBER (
                                                         x_rt_year
                                                      || LPAD (x_rt_month,
                                                               2,
                                                               0)) BETWEEN from_covid_period
                                                                       AND to_covid_period
                                             THEN
                                                 X_PENALTY_AMT * (100 / 100)
                                             WHEN TO_NUMBER (
                                                         x_rt_year
                                                      || LPAD (x_rt_month,
                                                               2,
                                                               0)) BETWEEN   to_covid_period
                                                                           + 1
                                                                       AND twenty_percent_period
                                             THEN
                                                 X_PENALTY_AMT * (75 / 100)
                                             WHEN TO_NUMBER (
                                                         x_rt_year
                                                      || LPAD (x_rt_month,
                                                               2,
                                                               0)) BETWEEN napsa_start_period
                                                                       AND   from_covid_period
                                                                           - 1
                                             THEN
                                                 X_PENALTY_AMT * (75 / 100)
                                             ELSE
                                                 0
                                         END              Waivable_Penalty
                                    FROM Siebel.s_invoice si,
                                         Siebel.s_org_ext og
                                   WHERE     si.accnt_id = og.row_id
                                         AND si.status_cd = 'Ready for Payment'
                                         AND si.row_id NOT LIKE '%-pnw-g-%'
                                         AND og.ou_num = Employer_Num --'1683851'
                                         AND si.VOID_REASON_TEXT = 'Penalty')
                        GROUP BY month,
                                 year,
                                 Employer_Number,
                                 Employer_Name) X,
                       bas_ext.penalty_Waiver.Emplyr_Penalty_Lst (
                           Employer_Number) Y
                 WHERE     X.Employer_Number = Y.Employer_Number
                       AND x.month = y.month
                       AND x.year = y.year)
        -- Select* from Siebel.s_invoice

        LOOP
            Employer_Number_v := I.Employer_Number;
            Employer_Name_v := I.Employer_Name;
            Return_Due_Amount_v := I.Return_Due;
            Return_Paid_Amount_v := I.Return_Paid;
            Penalty_Due_v := I.Penalty_Due;
            Penalty_Paid_v := I.Penalty_Paid;
            PEnalty_Adjusted_v := I.PEnalty_Adjusted;
            PEnaltty_oustanding_v := I.Outstanding_Penalty;
            YEAR_v := I.YEAR;
            MONTH_v := I.MONTH;
            PERIOD_V := I.PERIOD;
            Waivable_Penalty_v := I.Waivable_Penalty;
            Reduced_Penalty_v := I.Reduced_Penalty;



            SELECT Employer_Number_v,
                   Employer_Name_v,
                   Return_Due_Amount_v,
                   Return_Paid_Amount_v,
                   Penalty_Due_v,
                   Penalty_Paid_v,
                   PEnalty_Adjusted_v,
                   PEnaltty_oustanding_v,
                   YEAR_v,
                   MONTH_v,
                   PERIOD_V,
                   Waivable_Penalty_v,
                   Reduced_Penalty_v
              INTO Emplyr_Penalty_Lst_X
              FROM DUAL
             WHERE Employer_Name_v IS NOT NULL;

            --                   AND PEnaltty_oustanding_v > 0
            --                   AND TO_NUMBER (YEAR_v || LPAD (MONTH_v, 2, 0)) NOT IN
            --                           (SELECT TO_NUMBER (
            --                                       x_Rt_year || LPAD (x_Rt_month, 2, 0))
            --                              FROM Siebel.s_invoice
            --                             WHERE     accnt_id =
            --                                       (SELECT row_id
            --                                          FROM Siebel.s_org_ext
            --                                         WHERE ou_num = Employer_Num)
            --                                   AND row_id LIKE '%pnw-g%')
            --                   AND TO_NUMBER (YEAR_v || LPAD (MONTH_v, 2, 0)) NOT IN
            --                           (SELECT TO_NUMBER (
            --                                          x.x_Rt_year
            --                                       || LPAD (x.x_Rt_month, 2, 0))
            --                              FROM Siebel.s_invoice x
            --                             WHERE     x.accnt_id =
            --                                       (SELECT row_id
            --                                          FROM Siebel.s_org_ext
            --                                         WHERE ou_num = Employer_Num)
            --                                   AND x.X_NPS_REJ_REASON IN
            --                                           ('Waived_Penalty_100%',
            --                                            'Waived_Penalty_70%',
            --                                            'Waived_Penalty_75%',
            --                                            'Waived Penalty 70%',
            --                                            'Waived Penalty 100%'));

            PIPE ROW (Emplyr_Penalty_Lst_x);
        END LOOP;

        RETURN;
    END Emplyr_Penalty_Lst_w;

    FUNCTION penalty_check_balanced (
        Employer_num   siebel.s_org_ext.ou_num%TYPE)
        RETURN check_for_penalty_blc_tbl
        PIPELINED
    IS
        penalty_checks         check_for_penalty_blc_rc;
        Employer_Number_v      siebel.s_org_ext.ou_num%TYPE;
        Employer_Name_v        siebel.s_org_ext.name%TYPE;
        Penalty_Check_Flag     VARCHAR2 (100) := 'N';
        penalty_total_stmnt    NUMBER (22, 7);
        penalty_lines_Total    NUMBER (22, 7);
        penlaty_stmnt_counts   NUMBER (22, 7);
    BEGIN
        --Get the value for the oustanding penalty from employer Statement

        SELECT COUNT (1)
          INTO penlaty_stmnt_counts
          FROM TABLE (BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY (Employer_num))
         WHERE EMPLOYER_NUMBER IS NOT NULL;

        IF penlaty_stmnt_counts > 0
        THEN
            SELECT OUSTANDING_PENALTY
              INTO penalty_total_stmnt
              FROM TABLE (
                       BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY (Employer_num))
             WHERE EMPLOYER_NUMBER IS NOT NULL;
        ELSE
            penalty_total_stmnt := 0;
        END IF;


        --Get the value for the oustanding penalty lines
        SELECT NVL (SUM (si.x_penalty_amt), 0)
          INTO penalty_lines_Total
          FROM siebel.s_invoice si, Siebel.s_org_ext og
         WHERE     si.accnt_id = og.row_id
               AND si.status_cd = 'Ready for Payment'
               AND si.void_reason_text = 'Penalty'
               AND og.ou_num = Employer_Num;

        IF     ROUND (penalty_lines_Total, 0) =
               ROUND (penalty_total_stmnt, 0)
           AND ROUND (penalty_total_stmnt, 0) > 0
        THEN
            Penalty_Check_Flag := 'Y';
        ELSE
            Penalty_Check_Flag := 'N';
        END IF;

        FOR i IN (SELECT og.ou_num Employer_Number, og.name Employer_Name
                    FROM Siebel.s_org_Ext og
                   WHERE og.ou_num = Employer_num)
        LOOP
            Employer_Number_v := i.Employer_Number;
            Employer_Name_v := i.Employer_Name;

            SELECT Employer_Number_v,
                   Employer_Name_v,
                   Penalty_Check_Flag,
                   penalty_lines_Total,
                   penalty_total_stmnt
              INTO penalty_checks
              FROM DUAL;

            PIPE ROW (penalty_checks);
        END LOOP;

        RETURN;
    END penalty_check_balanced;
END;
/