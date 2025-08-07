CREATE OR REPLACE PROCEDURE SIEBEL.CREATE_BANK_FILE_ATC
IS
    /* Get all active claims in the cursor*/
    CURSOR C1 IS
          SELECT REPLACE (D.PRES_MTHD_CD, '/', '')
                     CSN,
                    'L'
                 || TRIM (SUBSTR (A.LIMIT, 1, 1))
                 || REPLACE (D.PRES_MTHD_CD, '/', '')
                 || TO_CHAR (SYSDATE, 'DDMM')
                     UNO,
                 SUBSTR (
                        TRIM (D.BILLER_INTG_NUM)
                     || ' '
                     || TRIM (D.GROUP_INTG_NUM)
                     || ' '
                     || TRIM (D.ABA_NUM),
                     1,
                     50)
                     PNAME,
                 B.X_SWIFT_CODE
                     X_SWIFT_CODE,
                 B.ROUTE_NUM
                     ACC_NO,
                 TO_CHAR (B.X_NPS_SERIAL_CODE)
                     BRANCH,
                 A.INSCLM_ID
                     INSCLM_ID,
                 A.X_MEMBER_ID
                     X_MEMBER_ID,
                 A.LIMIT
                     LIMIT,
                 '0307054500110'
                     BEN_ACC_NO,
                 '010040'
                     SORT_CODE,
                 CASE
                     WHEN B.FINANCE_INST LIKE '%SOUTH AFRICA%'
                     THEN
                         'ZA'
                     WHEN B.FINANCE_INST LIKE '%INDIA%'
                     THEN
                         'IN'
                     WHEN B.FINANCE_INST LIKE '%ALGERIA%'
                     THEN
                         'DZ'
                     WHEN B.FINANCE_INST LIKE '%ANGOLA%'
                     THEN
                         'AO'
                     WHEN B.FINANCE_INST LIKE '%ARGENTINA%'
                     THEN
                         'AR'
                     WHEN B.FINANCE_INST LIKE '%AUSTRALIA%'
                     THEN
                         'AU'
                     WHEN B.FINANCE_INST LIKE '%AUSTRIA%'
                     THEN
                         'AT'
                     WHEN B.FINANCE_INST LIKE '%BANGLADESH%'
                     THEN
                         'BD'
                     WHEN B.FINANCE_INST LIKE '%BELGIUM%'
                     THEN
                         'BE'
                     WHEN B.FINANCE_INST LIKE '%BOLIVIA%'
                     THEN
                         'BO'
                     WHEN B.FINANCE_INST LIKE '%BOTSWANA%'
                     THEN
                         'BW'
                     WHEN B.FINANCE_INST LIKE '%BRAZIL%'
                     THEN
                         'BR'
                     WHEN B.FINANCE_INST LIKE '%BULGARIA%'
                     THEN
                         'BG'
                     WHEN B.FINANCE_INST LIKE '%BURKINA FASO%'
                     THEN
                         'BF'
                     WHEN B.FINANCE_INST LIKE '%BURUNDI%'
                     THEN
                         'BI'
                     WHEN B.FINANCE_INST LIKE '%CAMBODIA%'
                     THEN
                         'KH'
                     WHEN B.FINANCE_INST LIKE '%CAMEROON%'
                     THEN
                         'CM'
                     WHEN B.FINANCE_INST LIKE '%CANADA%'
                     THEN
                         'CA'
                     WHEN B.FINANCE_INST LIKE '%CAPE VERDE%'
                     THEN
                         'CV'
                     WHEN B.FINANCE_INST LIKE '%CENTRAL AFRICAN REPUBLIC%'
                     THEN
                         'CF'
                     WHEN B.FINANCE_INST LIKE '%CHAD%'
                     THEN
                         'TD'
                     WHEN B.FINANCE_INST LIKE '%CHILE%'
                     THEN
                         'CL'
                     WHEN B.FINANCE_INST LIKE '%COLOMBIA%'
                     THEN
                         'CO'
                     WHEN B.FINANCE_INST LIKE '%COMOROS%'
                     THEN
                         'KM'
                     WHEN B.FINANCE_INST LIKE '%CHINA%'
                     THEN
                         'CN'
                     WHEN B.FINANCE_INST LIKE '%EGYPT%'
                     THEN
                         'EG'
                     WHEN B.FINANCE_INST LIKE '%CUBA%'
                     THEN
                         'CU'
                     WHEN B.FINANCE_INST LIKE '%ETHIOPIA%'
                     THEN
                         'ET'
                     WHEN B.FINANCE_INST LIKE '%FRANCE%'
                     THEN
                         'FR'
                     WHEN B.FINANCE_INST LIKE '%GABON%'
                     THEN
                         'GA'
                     WHEN B.FINANCE_INST LIKE '%GERMANY%'
                     THEN
                         'DE'
                     WHEN B.FINANCE_INST LIKE '%GAMBIA%'
                     THEN
                         'GM'
                     WHEN B.FINANCE_INST LIKE '%GHANA%'
                     THEN
                         'GH'
                     WHEN B.FINANCE_INST LIKE '%GREECE%'
                     THEN
                         'GR'
                     WHEN B.FINANCE_INST LIKE '%CÔTE DIVOIRE%'
                     THEN
                         'CI'
                     WHEN B.FINANCE_INST LIKE '%FINLAND%'
                     THEN
                         'FI'
                     WHEN B.FINANCE_INST LIKE '%ECUADOR%'
                     THEN
                         'EC'
                     WHEN B.FINANCE_INST LIKE '%GEORGIA%'
                     THEN
                         'GE'
                     WHEN B.FINANCE_INST LIKE '%COSTA RICA%'
                     THEN
                         'CR'
                     WHEN B.FINANCE_INST LIKE '%SWAZILAND%'
                     THEN
                         'SZ'
                     WHEN B.FINANCE_INST LIKE '%TANZANIA%'
                     THEN
                         'TZ'
                     WHEN B.FINANCE_INST LIKE '%TUNISIA%'
                     THEN
                         'TN'
                     WHEN B.FINANCE_INST LIKE '%TURKEY%'
                     THEN
                         'TR'
                     WHEN B.FINANCE_INST LIKE '%NIGERIA%'
                     THEN
                         'NG'
                     WHEN B.FINANCE_INST LIKE '%ITALY%'
                     THEN
                         'IT'
                     WHEN B.FINANCE_INST LIKE '%UGANDA%'
                     THEN
                         'UG'
                     WHEN B.FINANCE_INST LIKE '%KENYA%'
                     THEN
                         'KE'
                     WHEN B.FINANCE_INST LIKE '%UNITED KINGDOM%'
                     THEN
                         'GB'
                     WHEN B.FINANCE_INST LIKE '%UNITED STATES OF AMERICA%'
                     THEN
                         'US'
                     WHEN B.FINANCE_INST LIKE '%COSTA RICA%'
                     THEN
                         'CR'
                     WHEN B.FINANCE_INST LIKE '%ZIMBABWE%'
                     THEN
                         'ZW'
                     ELSE
                         'ZM'
                 END
                     BANK_CODE_ADDR,
                 ROUND (SUM (A.TOT_COV_LMT_AMT), 2)
                     TOT_COV_LMT_AMT,
                 ROUND (SUM (NVL (A.TOTAL_PAYMENTS, 0)), 2)
                     ARREARS,
                   NVL (ROUND (SUM (A.TOT_COV_LMT_AMT), 2), 0)
                 + NVL (ROUND (SUM (A.TOTAL_PAYMENTS), 2), 0)
                     AS TOTAL_AMT,
                 E.INSCLAIM_NUM
                     INSCLAIM_NUM,
                 c.soc_security_num
                     soc_security_num,
                 c.csn
                     NRC,
                 c.fst_name || ' ' || c.last_name
                     Member_Names,
                 E.CONDITION
                     CONDITION,
                 B.X_NPS_SERIAL_CODE
                     X_NPS_SERIAL_CODE,
                 B.ACCOUNT_NUM
                     ACCOUNT_NUM,
                 E.AMT_WITHHELD
                     AMT_WITHHELD,
                 E.SALVG_TOTALRCVRY
                     SALVG_TOTALRCVRY,
                 (E.AMT_WITHHELD - E.REFERRAL_NUM)
                     INTEREST_AMOUNT,
                 (E.REFERRAL_NUM - E.SALVG_TOTALRCVRY)
                     INDEX_AMOUNT,
                 B.X_BANK_NAME
                     X_BANK_NAME,
                 E.VISIT_TYPE_CD
                     VISIT_TYPE_CD,
                 d.row_id
                     row_id,
                    'L'
                 || TRIM (SUBSTR (A.LIMIT, 1, 1))
                 || REPLACE (D.PRES_MTHD_CD, '/', '')
                 || TO_CHAR (SYSDATE, 'DDMM')
                     REFERENCE_NUMBER,
                 SUBSTR (
                        'L'
                     || TRIM (SUBSTR (A.LIMIT, 1, 1))
                     || REPLACE (d.PRES_MTHD_CD, '/', '')
                     || TO_CHAR (SYSDATE, 'DDMM')
                     || ' '
                     || TRIM (d.BILLER_INTG_NUM)
                     || ' '
                     || TRIM (d.GROUP_INTG_NUM)
                     || ' '
                     || TRIM (d.ABA_NUM),
                     1,
                     50)
                     decr,
                 d.PRES_MTHD_CD
                     PRES_MTHD_CD,
                 d.VALIDATION_URL
                     VALIDATION_URL
            FROM SIEBEL.S_INSCLM_ELMNT A,
                 SIEBEL.S_PAY_METHOD  B,
                 SIEBEL.S_CONTACT     C,
                 SIEBEL.S_PAYEE       D,
                 SIEBEL.S_INS_CLAIM   E
           WHERE     A.X_PAY_METHOD_ID = B.ROW_ID(+)
                 AND A.X_MEMBER_ID = C.ROW_ID(+)
                 AND A.X_PAYEE_ID = D.ROW_ID(+)
                 AND A.INSCLM_ID = E.ROW_ID(+)
                 AND A.STATUS_CD = 'Ready for Payment'
                 AND B.X_SWIFT_CODE IS NOT NULL
                 AND A.LIMIT IN ('PRB')
                 AND E.VISIT_TYPE_CD = 'PRB'
                 AND (SUBSTR (
                             'L'
                          || TRIM (SUBSTR (A.LIMIT, 1, 1))
                          || REPLACE (d.PRES_MTHD_CD, '/', '')
                          || TO_CHAR (SYSDATE, 'DDMM')
                          || ' '
                          || TRIM (d.BILLER_INTG_NUM)
                          || ' '
                          || TRIM (d.GROUP_INTG_NUM)
                          || ' '
                          || TRIM (d.ABA_NUM),
                          1,
                          50)) NOT IN
                         (SELECT CLAIM_NUMBER
                            FROM XXNPS_SIEBEL_OFS_STG_TABLE@XXSBLOFS_prod
                           WHERE CLAIM_TYPE = 'PRB')
                 AND    'L'
                     || TRIM (SUBSTR (A.LIMIT, 1, 1))
                     || REPLACE (D.PRES_MTHD_CD, '/', '')
                     || TO_CHAR (SYSDATE, 'DDMM') NOT IN
                         (SELECT x.REFERENCE_NUMBER
                            FROM BAS_EXT.ATC_PAYMENTS X)
        GROUP BY REPLACE (D.PRES_MTHD_CD, '/', ''),
                    'L'
                 || TRIM (SUBSTR (A.LIMIT, 1, 1))
                 || REPLACE (D.PRES_MTHD_CD, '/', '')
                 || TO_CHAR (SYSDATE, 'DDMMYY'),
                 SUBSTR (
                        TRIM (D.BILLER_INTG_NUM)
                     || ' '
                     || TRIM (D.GROUP_INTG_NUM)
                     || ' '
                     || TRIM (D.ABA_NUM),
                     1,
                     50),
                 B.X_SWIFT_CODE,
                 B.ROUTE_NUM,
                 B.X_NPS_SERIAL_CODE,
                 A.INSCLM_ID,
                 A.X_MEMBER_ID,
                 A.LIMIT,
                 E.SUB_PARTY_CD,
                 B.FINANCE_INST,
                 E.INSCLAIM_NUM,
                 c.soc_security_num,
                 c.csn,
                 c.fst_name || ' ' || c.last_name,
                 E.CONDITION,
                 B.ACCOUNT_NUM,
                 E.AMT_WITHHELD,
                 E.SALVG_TOTALRCVRY,
                 (E.AMT_WITHHELD - E.REFERRAL_NUM),
                 (E.REFERRAL_NUM - E.SALVG_TOTALRCVRY),
                 B.X_BANK_NAME,
                 E.VISIT_TYPE_CD,
                 d.row_id,
                    'L'
                 || TRIM (SUBSTR (A.LIMIT, 1, 1))
                 || REPLACE (D.PRES_MTHD_CD, '/', '')
                 || TO_CHAR (SYSDATE, 'DDMM'),
                 SUBSTR (
                        'L'
                     || TRIM (SUBSTR (A.LIMIT, 1, 1))
                     || REPLACE (d.PRES_MTHD_CD, '/', '')
                     || TO_CHAR (SYSDATE, 'DDMM')
                     || ' '
                     || TRIM (d.BILLER_INTG_NUM)
                     || ' '
                     || TRIM (d.GROUP_INTG_NUM)
                     || ' '
                     || TRIM (d.ABA_NUM),
                     1,
                     50),
                 d.PRES_MTHD_CD,
                    d.BILLER_INTG_NUM
                 || ' '
                 || d.GROUP_INTG_NUM
                 || ' '
                 || d.ABA_NUM,
                 d.VALIDATION_URL;

    N                  NUMBER (10) := 0;
    FILE1              UTL_FILE.FILE_TYPE;
    v_stat_name        VARCHAR2 (30);
    file_name          VARCHAR2 (100);
    V1                 VARCHAR2 (30);
    V2                 VARCHAR2 (30);
    V3                 VARCHAR2 (30);
    V4                 VARCHAR2 (30);
    check_txns_count   NUMBER;
    check_xm_tbl       NUMBER;
BEGIN
    V1 := '20';
    V2 := '20';
    V3 := '20';
    V4 := '20';

    --    SELECT COUNT (1)
    --      INTO check_txns_count
    --      FROM SIEBEL.S_INSCLM_ELMNT x
    --     WHERE     x.STATUS_CD = 'Ready for Payment'
    --           AND x.LIMIT IN ('PRB')
    --           AND LENGTH (ROW_ID) > 4;

    SELECT COUNT (1)
      INTO check_txns_count
      FROM SIEBEL.S_INSCLM_ELMNT  A,
           SIEBEL.S_PAY_METHOD    B,
           SIEBEL.S_CONTACT       C,
           SIEBEL.S_PAYEE         D,
           SIEBEL.S_INS_CLAIM     E
     WHERE     A.X_PAY_METHOD_ID = B.ROW_ID(+)
           AND A.X_MEMBER_ID = C.ROW_ID(+)
           AND A.X_PAYEE_ID = D.ROW_ID(+)
           AND A.INSCLM_ID = E.ROW_ID(+)
           AND A.STATUS_CD = 'Ready for Payment'
           AND B.X_SWIFT_CODE IS NOT NULL
           AND A.LIMIT IN ('PRB')
           AND E.VISIT_TYPE_CD = 'PRB'
           AND LENGTH (A.ROW_ID) > 4
           AND (SUBSTR (
                       'L'
                    || TRIM (SUBSTR (A.LIMIT, 1, 1))
                    || REPLACE (d.PRES_MTHD_CD, '/', '')
                    || TO_CHAR (SYSDATE, 'DDMM')
                    || ' '
                    || TRIM (d.BILLER_INTG_NUM)
                    || ' '
                    || TRIM (d.GROUP_INTG_NUM)
                    || ' '
                    || TRIM (d.ABA_NUM),
                    1,
                    50)) NOT IN
                   (SELECT CLAIM_NUMBER
                      FROM XXNPS_SIEBEL_OFS_STG_TABLE@XXSBLOFS_prod
                     WHERE CLAIM_TYPE = 'PRB')
           AND    'L'
               || TRIM (SUBSTR (A.LIMIT, 1, 1))
               || REPLACE (D.PRES_MTHD_CD, '/', '')
               || TO_CHAR (SYSDATE, 'DDMM') NOT IN
                   (SELECT x.REFERENCE_NUMBER
                      FROM BAS_EXT.ATC_PAYMENTS X);

    --    SELECT COUNT (1)
    --      INTO check_txns_count
    --      FROM SIEBEL.S_INSCLM_ELMNT x
    --     WHERE     x.STATUS_CD = 'Ready for Payment'
    --           AND x.LIMIT IN ('PRB')
    --           AND LENGTH (x.ROW_ID) > 4;


    IF check_txns_count > 0
    THEN
        v_stat_name := 'Head_Office';
        file_name :=
               'mt101'
            || '_'
            || v_stat_name
            || '_'
            || 'PRB'
            || '_'
            || '0_1'
            || '_'
            || REPLACE (
                   REPLACE (
                       REPLACE (TO_CHAR (SYSDATE, 'YYYY-MM-DD HH24:MI:SS'),
                                '-',
                                ''),
                       ':',
                       ''),
                   ' ',
                   '')
            || '.txt';


        FILE1 :=
            UTL_FILE.FOPEN (
                'MT101',
                   'mt101'
                || '_'
                || v_stat_name
                || '_'
                || 'PRB'
                || '_'
                || '0_1'
                || '_'
                || REPLACE (
                       REPLACE (
                           REPLACE (
                               TO_CHAR (SYSDATE, 'YYYY-MM-DD HH24:MI:SS'),
                               '-',
                               ''),
                           ':',
                           ''),
                       ' ',
                       '')
                || '.txt',
                'w');

        UTL_FILE.PUT_LINE (
            FILE1,
            '{1:F01ZNCOZMLUAXXX0001000001}{2:I101ZNCOZMLUXXXXN}{4:');
        --  UTL_FILE.put_line (file1, CHR (13));
        UTL_FILE.PUT_LINE (FILE1, ':20:81');
        --  UTL_FILE.put_line (file1, CHR (13));
        UTL_FILE.PUT_LINE (FILE1, ':21R:' || SIEBEL.MT101_SEQ.NEXTVAL);
        --  UTL_FILE.put_line (file1, CHR (13));
        UTL_FILE.PUT_LINE (FILE1, ':28D:1/1');

        -- UTL_FILE.put_line (file1, CHR (13));

        -- UTL_FILE.put_line (file1, CHR (13));

        FOR J IN C1
        LOOP
            FOR N IN 1 .. 10
            LOOP
                IF N = 1
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':50H:/' || J.BEN_ACC_NO);
                    -- UTL_FILE.put_line (file1, CHR (13));
                    UTL_FILE.PUT_LINE (FILE1, 'Napsa Operations Account');
                    -- UTL_FILE.put_line (file1, CHR (13));
                    UTL_FILE.PUT_LINE (FILE1, ':52A:/ZM' || J.SORT_CODE);
                    -- UTL_FILE.put_line (file1, CHR (13));
                    UTL_FILE.PUT_LINE (FILE1, 'ZNCOZMLUXXX');
                    -- UTL_FILE.put_line (file1, CHR (13));
                    UTL_FILE.PUT_LINE (FILE1,
                                       ':30:' || TO_CHAR (SYSDATE, 'ddmmyy'));
                    -- UTL_FILE.put_line (file1, CHR (13));
                    UTL_FILE.PUT_LINE (FILE1, ':25:customerid/userid');
                    UTL_FILE.PUT_LINE (FILE1, ':21:' || J.UNO);
                --   UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 2
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':23E:RTGS');
                --   UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 3
                THEN
                    UTL_FILE.PUT_LINE (
                        FILE1,
                           ':32B:ZMW'
                        || REPLACE (TO_CHAR (J.TOTAL_AMT), '.', ','));
                -- UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 4
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':57A:/ZM' || J.BRANCH);
                    -- UTL_FILE.put_line (file1, CHR (13));

                    UTL_FILE.PUT_LINE (FILE1,
                                       NVL (J.X_SWIFT_CODE, 'SWIFTCODE'));
                -- UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 5
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':59:/' || J.ACC_NO);
                    UTL_FILE.PUT_LINE (FILE1, J.PNAME);
                    --  UTL_FILE.put_line (file1, CHR (13));
                    UTL_FILE.PUT_LINE (FILE1, 'Default Address');
                    -- UTL_FILE.put_line (file1, CHR (13));
                    UTL_FILE.PUT_LINE (
                        FILE1,
                        J.BANK_CODE_ADDR || '/' || J.BANK_CODE_ADDR);
                --  UTL_FILE.put_line (file1, CHR (13));

                --   UTL_FILE.put_line (file1, j.name);
                -- UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 6
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':70:' || J.PNAME);
                --   UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 7
                THEN
                    UTL_FILE.PUT_LINE (
                        FILE1,
                           ':33B:ZMW'
                        || REPLACE (TO_CHAR (J.TOTAL_AMT), '.', ','));
                --  UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 8
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':71A:OUR');
                -- UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 9
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':25A:/' || J.BEN_ACC_NO);
                --  UTL_FILE.put_line (file1, CHR (13));
                END IF;

                IF N = 10
                THEN
                    UTL_FILE.PUT_LINE (FILE1, ':36:1');
                --  UTL_FILE.put_line (file1, CHR (13));
                END IF;
            -- COMMIT;  ---Rmv ZK
            END LOOP;


            --Insert into Payments
            INSERT INTO BAS_EXT.ATC_PAYMENTS (CREATED_BY,
                                              LAST_UPDATE_BY,
                                              CLAIM_NUMBER,
                                              PAYEE_SNN,
                                              PAYEE_NRC,
                                              PAYEE_NAME,
                                              STATUS,
                                              BANK_SORTCODE,
                                              BANK_SWIFTCODE,
                                              BANK_ACCOUNT,
                                              PAYABLE_AMT,
                                              PAYEE_FILE_NAME,
                                              DATE_PAID,
                                              REFERENCE_NUMBER,
                                              CONTRIBUTION,
                                              INTEREST_AMOUNT,
                                              INDEX_AMOUNT,
                                              BANK_NAME,
                                              CLAIM_TYPE,
                                              PAYEE_ID)
                 VALUES ('0-1',
                         '0-1',
                         J.INSCLAIM_NUM,
                         J.soc_security_num,
                         J.NRC,
                         J.Member_Names,
                         J.CONDITION,
                         J.X_NPS_SERIAL_CODE,
                         J.X_SWIFT_CODE,
                         J.ACCOUNT_NUM,
                         J.AMT_WITHHELD,
                         file_name,
                         SYSDATE,
                         J.REFERENCE_NUMBER,
                         J.SALVG_TOTALRCVRY,
                         J.INTEREST_AMOUNT,
                         J.INDEX_AMOUNT,
                         J.X_BANK_NAME,
                         J.VISIT_TYPE_CD,
                         J.row_id);

            /**
            Start
            Insertint into OFS**/
            INSERT INTO XXNPS_SIEBEL_OFS_STG_TABLE@XXSBLOFS_prod (
                            PROCESSING_CENTER,
                            CLAIM_TYPE,
                            PROC_CENTER_NAME,
                            TRANSACTION_DATE,
                            CLAIM_NUMBER,
                            PAYEE_ID,
                            TRANSACTION_TYPE,
                            ATTRIBUTE2,
                            ATTRIBUTE3,
                            ATTRIBUTE4,
                            ATTRIBUTE1,
                            INDEX_AMOUNT,
                            INTEREST_AMOUNT,
                            CONTRIBUTION_AMOUNT)
                 VALUES ('LSK',
                         J.LIMIT,
                         'HEAD OFFICE',
                         SYSDATE,
                         J.decr,
                         J.row_id,
                         'BENEFITS',
                         J.PRES_MTHD_CD,
                         J.pname,
                         J.INSCLAIM_NUM,
                         J.VALIDATION_URL,
                         J.INDEX_AMOUNT,
                         J.INTEREST_AMOUNT,
                         J.SALVG_TOTALRCVRY);


            /**End INserting into OFS**/


            UPDATE SIEBEL.S_INSCLM_ELMNT
               SET STATUS_CD = 'Paid', ASGN_DT = SYSDATE
             WHERE INSCLM_ID = J.INSCLM_ID AND LIMIT IN ('PRB');
        --COMMIT;  ---Rmv ZK
        END LOOP;

        UTL_FILE.PUT_LINE (FILE1, '-}');
        UTL_FILE.FCLOSE (FILE1);
    END IF;

    COMMIT;
END CREATE_BANK_FILE_ATC;
/

