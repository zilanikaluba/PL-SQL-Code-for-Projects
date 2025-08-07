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