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