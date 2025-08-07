/* Formatted on 18/12/2023 9:03:05 am (QP5 v5.391) */
CREATE OR REPLACE PACKAGE BODY ESB.ECIS_BENEFITS_PKG
AS
    --- Compute Funeral Grant
    FUNCTION compute_FGRNT (p_ssno              VARCHAR2,
                            p_beneficiary_rel   VARCHAR2,
                            p_yod               NUMBER)
        RETURN compute_FGRNT_TBL
        PIPELINED
    IS
        PRAGMA AUTONOMOUS_TRANSACTION;
        v_fgrant_mrate   NUMBER (20, 2) := 0.2;
        v_fgrant_drate   NUMBER (20, 2) := 0.1;
        v_fgrant         NUMBER (20, 2);
        x                NUMBER (3);
        x_curr_nae       NUMBER (22, 2);
        v_mths_cont      NUMBER (3) := 0;
        v_int_rate       NUMBER (5, 2);
        v_me_rate        NUMBER;
        v_nae_ctr        NUMBER (22, 2) := 0.00;
        v_index_ratio    NUMBER (20, 4);
        v_IMC            NUMBER (30, 2);
        v_total_IMC      NUMBER (30, 2) := 0.00;
        v_int            NUMBER (30, 2);
        v_total_int      NUMBER (30, 2) := 0.00;
        v_index_amt      NUMBER (30, 2) := 0.00;
        v_total_cont     NUMBER (30, 2) := 0.00;
        v_lumpsum        NUMBER (30, 2) := 0.00;
        v_min_pen        NUMBER (30, 2) := 0.00;
        p_output         compute_FGRNT_RC;
    BEGIN
        FOR I IN (  SELECT SSN,
                           period_year                   cont_year,
                           LPAD (PERIOD_MONTH, 2, 0)     cont_month,
                           SUM (CONTRIBUTION)            cont_amt
                      FROM ESB.CONTRIBUTIONS
                     WHERE SSN = p_SSNO
                  GROUP BY SSN, period_year, LPAD (PERIOD_MONTH, 2, 0))
        LOOP
            IF i.cont_amt >= 50.00
            THEN
                v_mths_cont := v_mths_cont + 1;
            END IF;

            v_total_cont := NVL (v_total_cont, 0) + NVL (i.cont_amt, 0);
        -- NAE for year of contribution
        END LOOP;

        BEGIN
            SELECT NAE,
                   INT_RATE,
                   ME_RATE,
                   MIN_PENSION
              INTO v_nae_ctr,
                   v_int_rate,
                   v_me_rate,
                   v_min_pen
              FROM ESB.ECIS_YEARLY_PARAMETERS
             WHERE year = p_yod;
        END;

        /*********************************************************************
        Funeral Grant - Death of a contributing member or Spouse
        *********************************************************************/
        IF p_beneficiary_rel = 'MEMBER' OR p_beneficiary_rel = 'SPOUSE'
        THEN
            SELECT   NVL (CEILING, 0)
                   * NVL (CONTR_RATE, 0)
                   * NVL (v_fgrant_mrate, 0)
              INTO v_fgrant
              FROM ESB.ECIS_YEARLY_PARAMETERS
             WHERE year = p_yod;
        ELSE
            /*********************************************************************
            Funeral Grant - Death of a child or dependant
            *********************************************************************/
            ---  IF p_beneficiary_id  != 0 or  p_beneficiary_rel != 'SPOUSE' THEN
            SELECT   NVL (CEILING, 0)
                   * NVL (CONTR_RATE, 0)
                   * NVL (v_fgrant_drate, 0)
              INTO v_fgrant
              FROM ESB.ECIS_YEARLY_PARAMETERS
             WHERE year = p_yod;
        END IF;

        v_lumpsum := v_fgrant;

        -- p_output      := (nvl(v_nae_ctr,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_nae_ctr,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        RETURN;
    END compute_FGRNT;
    
      --- Compute Funeral Grant
    FUNCTION Eligibility_FGRNT (p_ssno              VARCHAR2,
                            p_beneficiary_rel   VARCHAR2,
                            p_yod               NUMBER)
        RETURN compute_FGRNT_TBL
        PIPELINED
    IS
        
        v_fgrant_mrate   NUMBER (20, 2) := 0.2;
        v_fgrant_drate   NUMBER (20, 2) := 0.1;
        v_fgrant         NUMBER (20, 2);
        x                NUMBER (3);
        x_curr_nae       NUMBER (22, 2);
        v_mths_cont      NUMBER (3) := 0;
        v_int_rate       NUMBER (5, 2);
        v_me_rate        NUMBER;
        v_nae_ctr        NUMBER (22, 2) := 0.00;
        v_index_ratio    NUMBER (20, 4);
        v_IMC            NUMBER (30, 2);
        v_total_IMC      NUMBER (30, 2) := 0.00;
        v_int            NUMBER (30, 2);
        v_total_int      NUMBER (30, 2) := 0.00;
        v_index_amt      NUMBER (30, 2) := 0.00;
        v_total_cont     NUMBER (30, 2) := 0.00;
        v_lumpsum        NUMBER (30, 2) := 0.00;
        v_min_pen        NUMBER (30, 2) := 0.00;
        p_output         compute_FGRNT_RC;
    BEGIN
        FOR I IN (  SELECT SSN,
                           period_year                   cont_year,
                           LPAD (PERIOD_MONTH, 2, 0)     cont_month,
                           SUM (CONTRIBUTION)            cont_amt
                      FROM ESB.CONTRIBUTIONS
                     WHERE SSN = p_SSNO
                  GROUP BY SSN, period_year, LPAD (PERIOD_MONTH, 2, 0))
        LOOP
            IF i.cont_amt >= 50.00
            THEN
                v_mths_cont := v_mths_cont + 1;
            END IF;

            v_total_cont := NVL (v_total_cont, 0) + NVL (i.cont_amt, 0);
        -- NAE for year of contribution
        END LOOP;

        BEGIN
            SELECT NAE,
                   INT_RATE,
                   ME_RATE,
                   MIN_PENSION
              INTO v_nae_ctr,
                   v_int_rate,
                   v_me_rate,
                   v_min_pen
              FROM ESB.ECIS_YEARLY_PARAMETERS
             WHERE year = p_yod;
        END;

        /*********************************************************************
        Funeral Grant - Death of a contributing member or Spouse
        *********************************************************************/
        IF p_beneficiary_rel = 'MEMBER' OR p_beneficiary_rel = 'SPOUSE'
        THEN
            SELECT   NVL (CEILING, 0)
                   * NVL (CONTR_RATE, 0)
                   * NVL (v_fgrant_mrate, 0)
              INTO v_fgrant
              FROM ESB.ECIS_YEARLY_PARAMETERS
             WHERE year = p_yod;
        ELSE
            /*********************************************************************
            Funeral Grant - Death of a child or dependant
            *********************************************************************/
            ---  IF p_beneficiary_id  != 0 or  p_beneficiary_rel != 'SPOUSE' THEN
            SELECT   NVL (CEILING, 0)
                   * NVL (CONTR_RATE, 0)
                   * NVL (v_fgrant_drate, 0)
              INTO v_fgrant
              FROM ESB.ECIS_YEARLY_PARAMETERS
             WHERE year = p_yod;
        END IF;

        v_lumpsum := v_fgrant;

        -- p_output      := (nvl(v_nae_ctr,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_nae_ctr,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        RETURN;
    END Eligibility_FGRNT;

    FUNCTION compute_contrib (p_ssno IN VARCHAR2)
        RETURN compute_contrib_tbl
        PIPELINED
    IS
        v_fgrant_mrate     NUMBER (20, 2) := 0.2;
        v_fgrant_drate     NUMBER (20, 2) := 0.1;
        v_fgrant           NUMBER (20, 2);
        x                  NUMBER (3);
        x_curr_nae         NUMBER (22, 2);
        v_contigency_nae   NUMBER (22, 2);
        v_mths_cont        NUMBER (3) := 0;
        v_int_rate         NUMBER (5, 2);
        v_me_rate          NUMBER;
        v_nae_ctr          NUMBER (22, 2) := 0.00;
        v_index_ratio      NUMBER (20, 4);
        v_IMC              NUMBER (30, 2);
        v_total_IMC        NUMBER (30, 2) := 0.00;
        v_int              NUMBER (30, 2);
        v_total_int        NUMBER (30, 2) := 0.00;
        v_index_amt        NUMBER (30, 2) := 0.00;
        v_total_cont       NUMBER (30, 2) := 0.00;
        v_lumpsum          NUMBER (30, 2) := 0.00;
        v_min_pen          NUMBER (30, 2) := 0.00;
        p_output           compute_contrib_rc;
    BEGIN
        /*-----------------------------------------
         Retirement Pension Lump Sum ( >= 60 yrs)
        -----------------------------------------*/

        BEGIN
            FOR I IN (  SELECT SSN,
                               period_year                   cont_year,
                               LPAD (PERIOD_MONTH, 2, 0)     cont_month,
                               SUM (CONTRIBUTION)            cont_amt
                          FROM ESB.CONTRIBUTIONS
                         WHERE SSN = p_SSNO
                      GROUP BY SSN, period_year, LPAD (PERIOD_MONTH, 2, 0))
            LOOP
                IF i.cont_amt >= 50.00
                THEN
                    v_mths_cont := v_mths_cont + 1;
                END IF;

                v_total_cont := NVL (v_total_cont, 0) + NVL (i.cont_amt, 0);
            END LOOP;

            COMMIT;
        END;

        --   p_output      := (nvl(v_mths_cont,0)||','||nvl(v_total_cont,0));

        SELECT v_mths_cont, v_total_cont INTO p_output FROM DUAL;

        RETURN;
    END compute_contrib;

    FUNCTION COMPUTE_RLS (p_clm_claim_id   VARCHAR2,
                          p_ssno           VARCHAR2,
                          p_retire_date    DATE)
        RETURN compute_rls_tbl
        PIPELINED
    IS
        PRAGMA AUTONOMOUS_TRANSACTION;
        p_output           compute_rls_rc;
        v_fgrant_mrate     NUMBER (20, 2) := 0.2;
        v_fgrant_drate     NUMBER (20, 2) := 0.1;
        v_fgrant           NUMBER (20, 2);
        x                  NUMBER (3);
        x_curr_nae         NUMBER (22, 2);
        v_contigency_nae   NUMBER (22, 2);
        v_mths_cont        NUMBER (3) := 0;
        v_int_rate         NUMBER (5, 2);
        v_me_rate          NUMBER;
        v_nae_ctr          NUMBER (22, 2) := 0.00;
        v_index_ratio      NUMBER (20, 4);
        v_IMC              NUMBER (30, 2);
        v_total_IMC        NUMBER (30, 2) := 0.00;
        v_int              NUMBER (30, 2);
        v_total_int        NUMBER (30, 2) := 0.00;
        v_index_amt        NUMBER (30, 2) := 0.00;
        v_total_cont       NUMBER (30, 2) := 0.00;
        v_lumpsum          NUMBER (30, 2) := 0.00;
        v_min_pen          NUMBER (30, 2) := 0.00;
    BEGIN
        /*-----------------------------------------
         Retirement Pension Lump Sum ( >= 60 yrs)
        -----------------------------------------*/

        BEGIN
            FOR I IN (  SELECT SSN,
                               period_year                   cont_year,
                               LPAD (PERIOD_MONTH, 2, 0)     cont_month,
                               SUM (CONTRIBUTION)            cont_amt
                          FROM ESB.CONTRIBUTIONS
                         WHERE SSN = p_SSNO
                      GROUP BY SSN, period_year, LPAD (PERIOD_MONTH, 2, 0))
            LOOP
                IF i.cont_amt >= 50.00
                THEN
                    v_mths_cont := v_mths_cont + 1;
                END IF;

                -- NAE for year of contribution
                BEGIN
                    SELECT NAE, INT_RATE, ME_RATE
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM ESB.ECIS_YEARLY_PARAMETERS
                     WHERE year = i.cont_year;
                END;

                BEGIN
                    SELECT NAE
                      INTO x_curr_nae
                      FROM ESB.ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                BEGIN
                    SELECT NAE, MIN_PENSION
                      INTO v_contigency_nae, v_min_pen
                      FROM ESB.ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (
                               TO_CHAR (TO_CHAR (p_retire_date, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (p_retire_date, 'YYYY')) <
                   TO_NUMBER (SUBSTR (i.cont_year, 3, 4))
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
                v_IMC := NVL (i.cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions
                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --months between date of computation and date of contribution for the month

                --       x := (MONTHS_BETWEEN(p_retire_date+1,to_date('01'||SUBSTR(i.PERIOD,1,2)||SUBSTR(i.PERIOD,3,4),'DDMMYYYY')) -1);

                --  To compute interest as at date claim processed
                --x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||LPAD(to_char(i.cont_month),2,'0')||to_char(i.cont_year)),'DDMMYYYY') - 1);

                x :=
                      TRUNC (
                          MONTHS_BETWEEN (
                              SYSDATE,
                              TO_DATE (
                                     '01'
                                  || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                  || TO_CHAR (i.cont_year),
                                  'DDMMYYYY')))
                    - 1;


                --interest
                v_int :=
                    ROUND (
                          (  NVL (i.cont_amt, 0)
                           * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                        - NVL (i.cont_amt, 0),
                        2);


                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont := NVL (v_total_cont, 0) + NVL (i.cont_amt, 0);

                /*
                Insert into computation sheet
                */
                INSERT INTO ESB.ECIS_COMPUTATION_SHEET
                     VALUES (p_clm_claim_id,
                             i.cont_year || LPAD (i.cont_month, 2, 0),
                             NVL (i.cont_amt, 0),
                             NVL (v_IMC, 0),
                             NVL (v_int, 0),
                             SYSDATE,
                             NULL);
            END LOOP;

            COMMIT;
        END;

        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_contigency_nae,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        -----    p_output      := (nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0));
        RETURN;
    END COMPUTE_RLS;
    
        FUNCTION Eligibility_RLS (p_clm_claim_id   VARCHAR2,
                          p_ssno           VARCHAR2,
                          p_retire_date    DATE)
        RETURN compute_rls_tbl
        PIPELINED
    IS
        p_output           compute_rls_rc;
        v_fgrant_mrate     NUMBER (20, 2) := 0.2;
        v_fgrant_drate     NUMBER (20, 2) := 0.1;
        v_fgrant           NUMBER (20, 2);
        x                  NUMBER (3);
        x_curr_nae         NUMBER (22, 2);
        v_contigency_nae   NUMBER (22, 2);
        v_mths_cont        NUMBER (3) := 0;
        v_int_rate         NUMBER (5, 2);
        v_me_rate          NUMBER;
        v_nae_ctr          NUMBER (22, 2) := 0.00;
        v_index_ratio      NUMBER (20, 4);
        v_IMC              NUMBER (30, 2);
        v_total_IMC        NUMBER (30, 2) := 0.00;
        v_int              NUMBER (30, 2);
        v_total_int        NUMBER (30, 2) := 0.00;
        v_index_amt        NUMBER (30, 2) := 0.00;
        v_total_cont       NUMBER (30, 2) := 0.00;
        v_lumpsum          NUMBER (30, 2) := 0.00;
        v_min_pen          NUMBER (30, 2) := 0.00;
    BEGIN
        /*-----------------------------------------
         Retirement Pension Lump Sum ( >= 60 yrs)
        -----------------------------------------*/

        BEGIN
            FOR I IN (  SELECT SSN,
                               period_year                   cont_year,
                               LPAD (PERIOD_MONTH, 2, 0)     cont_month,
                               SUM (CONTRIBUTION)            cont_amt
                          FROM ESB.CONTRIBUTIONS
                         WHERE SSN = p_SSNO
                      GROUP BY SSN, period_year, LPAD (PERIOD_MONTH, 2, 0))
            LOOP
                IF i.cont_amt >= 50.00
                THEN
                    v_mths_cont := v_mths_cont + 1;
                END IF;

                -- NAE for year of contribution
                BEGIN
                    SELECT NAE, INT_RATE, ME_RATE
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM ESB.ECIS_YEARLY_PARAMETERS
                     WHERE year = i.cont_year;
                END;

                BEGIN
                    SELECT NAE
                      INTO x_curr_nae
                      FROM ESB.ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                BEGIN
                    SELECT NAE, MIN_PENSION
                      INTO v_contigency_nae, v_min_pen
                      FROM ESB.ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (
                               TO_CHAR (TO_CHAR (p_retire_date, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (p_retire_date, 'YYYY')) <
                   TO_NUMBER (SUBSTR (i.cont_year, 3, 4))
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
                v_IMC := NVL (i.cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions
                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --months between date of computation and date of contribution for the month

                --       x := (MONTHS_BETWEEN(p_retire_date+1,to_date('01'||SUBSTR(i.PERIOD,1,2)||SUBSTR(i.PERIOD,3,4),'DDMMYYYY')) -1);

                --  To compute interest as at date claim processed
                --x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||LPAD(to_char(i.cont_month),2,'0')||to_char(i.cont_year)),'DDMMYYYY') - 1);

                x :=
                      TRUNC (
                          MONTHS_BETWEEN (
                              SYSDATE,
                              TO_DATE (
                                     '01'
                                  || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                  || TO_CHAR (i.cont_year),
                                  'DDMMYYYY')))
                    - 1;


                --interest
                v_int :=
                    ROUND (
                          (  NVL (i.cont_amt, 0)
                           * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                        - NVL (i.cont_amt, 0),
                        2);


                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont := NVL (v_total_cont, 0) + NVL (i.cont_amt, 0);

                /*
                Insert into computation sheet
                */
--                INSERT INTO ESB.ECIS_COMPUTATION_SHEET
--                     VALUES (p_clm_claim_id,
--                             i.cont_year || LPAD (i.cont_month, 2, 0),
--                             NVL (i.cont_amt, 0),
--                             NVL (v_IMC, 0),
--                             NVL (v_int, 0),
--                             SYSDATE,
--                             NULL);
            END LOOP;

            COMMIT;
        END;

        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_contigency_nae,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        -----    p_output      := (nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0));
        RETURN;
    END Eligibility_RLS;

    --compute maternity  function
    FUNCTION COMPUTE_MGRNT (p_ssno IN VARCHAR2, p_yom NUMBER)
        RETURN COMPUTE_MGRNT_TBL
        PIPELINED
    IS
        p_output         COMPUTE_MGRNT_RC;
        v_mgrant         NUMBER (20, 2);
        v_fgrant_mrate   NUMBER (20, 2) := 0.2;
        v_fgrant_drate   NUMBER (20, 2) := 0.1;
        v_fgrant         NUMBER (20, 2);
        x                NUMBER (3);
        x_curr_nae       NUMBER (22, 2);
        v_mths_cont      NUMBER (3) := 0;
        v_int_rate       NUMBER (5, 2);
        v_me_rate        NUMBER;
        v_nae_ctr        NUMBER (22, 2) := 0.00;
        v_index_ratio    NUMBER (20, 4);
        v_IMC            NUMBER (30, 2);
        v_total_IMC      NUMBER (30, 2) := 0.00;
        v_int            NUMBER (30, 2);
        v_total_int      NUMBER (30, 2) := 0.00;
        v_index_amt      NUMBER (30, 2) := 0.00;
        v_total_cont     NUMBER (30, 2) := 0.00;
        v_lumpsum        NUMBER (30, 2) := 0.00;
        v_min_pen        NUMBER (30, 2) := 0.00;
    BEGIN
        /*********************************************************************
        Maternity Grant - Female member
        *********************************************************************/
        SELECT (NVL (NAE, 0) / 12) * NVL (MATERNITY_RATE, 0)
          INTO v_mgrant
          FROM ECIS_YEARLY_PARAMETERS
         WHERE year = p_yom;

        v_lumpsum := v_mgrant;

        --p_output      := (nvl(v_nae_ctr,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_nae_ctr,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        RETURN;
    END COMPUTE_MGRNT;

    --Eligibility maternity  function
    FUNCTION Eligibility_MGRNT (p_ssno IN VARCHAR2, p_yom NUMBER)
        RETURN COMPUTE_MGRNT_TBL
        PIPELINED
    IS
        p_output         COMPUTE_MGRNT_RC;
        v_mgrant         NUMBER (20, 2);
        v_fgrant_mrate   NUMBER (20, 2) := 0.2;
        v_fgrant_drate   NUMBER (20, 2) := 0.1;
        v_fgrant         NUMBER (20, 2);
        x                NUMBER (3);
        x_curr_nae       NUMBER (22, 2);
        v_mths_cont      NUMBER (3) := 0;
        v_int_rate       NUMBER (5, 2);
        v_me_rate        NUMBER;
        v_nae_ctr        NUMBER (22, 2) := 0.00;
        v_index_ratio    NUMBER (20, 4);
        v_IMC            NUMBER (30, 2);
        v_total_IMC      NUMBER (30, 2) := 0.00;
        v_int            NUMBER (30, 2);
        v_total_int      NUMBER (30, 2) := 0.00;
        v_index_amt      NUMBER (30, 2) := 0.00;
        v_total_cont     NUMBER (30, 2) := 0.00;
        v_lumpsum        NUMBER (30, 2) := 0.00;
        v_min_pen        NUMBER (30, 2) := 0.00;
    BEGIN
        /*********************************************************************
        Maternity Grant - Female member
        *********************************************************************/
        SELECT (NVL (NAE, 0) / 12) * NVL (MATERNITY_RATE, 0)
          INTO v_mgrant
          FROM ECIS_YEARLY_PARAMETERS
         WHERE year = p_yom;

        v_lumpsum := v_mgrant;

        --p_output      := (nvl(v_nae_ctr,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_nae_ctr,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        RETURN;
    END Eligibility_MGRNT;
    
    FUNCTION compute_ILS (p_clm_claim_id      IN VARCHAR2,
                          p_ssno              IN VARCHAR2,
                          p_invalidity_date   IN DATE)
        RETURN compute_ils_tbl
        PIPELINED
    IS
    PRAGMA AUTONOMOUS_TRANSACTION;
        p_output           COMPUTE_ils_RC;
        v_fgrant_mrate     NUMBER (20, 2) := 0.2;
        v_fgrant_drate     NUMBER (20, 2) := 0.1;
        v_fgrant           NUMBER (20, 2);
        x                  NUMBER (3);
        x_curr_nae         NUMBER (22, 2);
        v_contigency_nae   NUMBER (22, 2);
        v_mths_cont        NUMBER (3) := 0;
        v_int_rate         NUMBER (5, 2);
        v_me_rate          NUMBER;
        v_nae_ctr          NUMBER (22, 2) := 0.00;
        v_index_ratio      NUMBER (20, 4);
        v_IMC              NUMBER (30, 2);
        v_total_IMC        NUMBER (30, 2) := 0.00;
        v_int              NUMBER (30, 2);
        v_total_int        NUMBER (30, 2) := 0.00;
        v_index_amt        NUMBER (30, 2) := 0.00;
        v_total_cont       NUMBER (30, 2) := 0.00;
        v_lumpsum          NUMBER (30, 2) := 0.00;
        v_min_pen          NUMBER (30, 2) := 0.00;
    BEGIN
        /*-----------------------------------------
         Retirement Pension Lump Sum ( >= 60 yrs)
        -----------------------------------------*/

        BEGIN
            FOR I IN (  SELECT SSN,
                               period_year                   cont_year,
                               LPAD (PERIOD_MONTH, 2, 0)     cont_month,
                               SUM (CONTRIBUTION)            cont_amt
                          FROM CONTRIBUTIONS
                         WHERE SSN = p_SSNO
                      GROUP BY SSN, period_year, LPAD (PERIOD_MONTH, 2, 0))
            LOOP
                IF i.cont_amt >= 50.00
                THEN
                    v_mths_cont := v_mths_cont + 1;
                END IF;

                -- NAE for year of contribution
                BEGIN
                    SELECT NAE, INT_RATE, ME_RATE
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM ECIS_YEARLY_PARAMETERS
                     WHERE year = i.cont_year;
                END;

                BEGIN
                    SELECT NAE
                      INTO x_curr_nae
                      FROM ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                BEGIN
                    SELECT NAE, MIN_PENSION
                      INTO v_contigency_nae, v_min_pen
                      FROM ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (
                               TO_CHAR (TO_CHAR (p_invalidity_date, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (p_invalidity_date, 'YYYY')) <
                   TO_NUMBER (SUBSTR (i.cont_year, 3, 4))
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
                v_IMC := NVL (i.cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions
                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --months between date of computation and date of contribution for the month

                --       x := (MONTHS_BETWEEN(p_retire_date+1,to_date('01'||SUBSTR(i.PERIOD,1,2)||SUBSTR(i.PERIOD,3,4),'DDMMYYYY')) -1);

                --  To compute interest as at date claim processed
                --x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||LPAD(to_char(i.cont_month),2,'0')||to_char(i.cont_year)),'DDMMYYYY') - 1);

                x :=
                      TRUNC (
                          MONTHS_BETWEEN (
                              SYSDATE,
                              TO_DATE (
                                     '01'
                                  || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                  || TO_CHAR (i.cont_year),
                                  'DDMMYYYY')))
                    - 1;


                --interest
                v_int :=
                    ROUND (
                          (  NVL (i.cont_amt, 0)
                           * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                        - NVL (i.cont_amt, 0),
                        2);


                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont := NVL (v_total_cont, 0) + NVL (i.cont_amt, 0);

                /*
                Insert into computation sheet
                */
                INSERT INTO ECIS_COMPUTATION_SHEET
                     VALUES (p_clm_claim_id,
                             i.cont_year || LPAD (i.cont_month, 2, 0),
                             NVL (i.cont_amt, 0),
                             NVL (v_IMC, 0),
                             NVL (v_int, 0),
                             SYSDATE,
                             NULL);
            END LOOP;

            COMMIT;
        END;

        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_nae_ctr,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        RETURN;
    END compute_ILS;
    
    FUNCTION Eligibility_ILS (p_clm_claim_id      IN VARCHAR2,
                          p_ssno              IN VARCHAR2,
                          p_invalidity_date   IN DATE)
        RETURN compute_ils_tbl
        PIPELINED
    IS

        p_output           COMPUTE_ils_RC;
        v_fgrant_mrate     NUMBER (20, 2) := 0.2;
        v_fgrant_drate     NUMBER (20, 2) := 0.1;
        v_fgrant           NUMBER (20, 2);
        x                  NUMBER (3);
        x_curr_nae         NUMBER (22, 2);
        v_contigency_nae   NUMBER (22, 2);
        v_mths_cont        NUMBER (3) := 0;
        v_int_rate         NUMBER (5, 2);
        v_me_rate          NUMBER;
        v_nae_ctr          NUMBER (22, 2) := 0.00;
        v_index_ratio      NUMBER (20, 4);
        v_IMC              NUMBER (30, 2);
        v_total_IMC        NUMBER (30, 2) := 0.00;
        v_int              NUMBER (30, 2);
        v_total_int        NUMBER (30, 2) := 0.00;
        v_index_amt        NUMBER (30, 2) := 0.00;
        v_total_cont       NUMBER (30, 2) := 0.00;
        v_lumpsum          NUMBER (30, 2) := 0.00;
        v_min_pen          NUMBER (30, 2) := 0.00;
    BEGIN
        /*-----------------------------------------
         Retirement Pension Lump Sum ( >= 60 yrs)
        -----------------------------------------*/

        BEGIN
            FOR I IN (  SELECT SSN,
                               period_year                   cont_year,
                               LPAD (PERIOD_MONTH, 2, 0)     cont_month,
                               SUM (CONTRIBUTION)            cont_amt
                          FROM CONTRIBUTIONS
                         WHERE SSN = p_SSNO
                      GROUP BY SSN, period_year, LPAD (PERIOD_MONTH, 2, 0))
            LOOP
                IF i.cont_amt >= 50.00
                THEN
                    v_mths_cont := v_mths_cont + 1;
                END IF;

                -- NAE for year of contribution
                BEGIN
                    SELECT NAE, INT_RATE, ME_RATE
                      INTO v_nae_ctr, v_int_rate, v_me_rate
                      FROM ECIS_YEARLY_PARAMETERS
                     WHERE year = i.cont_year;
                END;

                BEGIN
                    SELECT NAE
                      INTO x_curr_nae
                      FROM ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (TO_CHAR (TO_CHAR (SYSDATE, 'YYYY')));
                END;

                BEGIN
                    SELECT NAE, MIN_PENSION
                      INTO v_contigency_nae, v_min_pen
                      FROM ECIS_YEARLY_PARAMETERS
                     WHERE year =
                           TO_NUMBER (
                               TO_CHAR (TO_CHAR (p_invalidity_date, 'YYYY')));
                END;

                IF TO_NUMBER (TO_CHAR (p_invalidity_date, 'YYYY')) <
                   TO_NUMBER (SUBSTR (i.cont_year, 3, 4))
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
                v_IMC := NVL (i.cont_amt, 0) * NVL (v_index_ratio, 0);

                --total monthly indexed contributions
                v_total_IMC := NVL (v_total_IMC, 0) + NVL (v_IMC, 0);

                --months between date of computation and date of contribution for the month

                --       x := (MONTHS_BETWEEN(p_retire_date+1,to_date('01'||SUBSTR(i.PERIOD,1,2)||SUBSTR(i.PERIOD,3,4),'DDMMYYYY')) -1);

                --  To compute interest as at date claim processed
                --x := TRUNC(MONTHS_BETWEEN(SYSDATE,to_date('01'||LPAD(to_char(i.cont_month),2,'0')||to_char(i.cont_year)),'DDMMYYYY') - 1);

                x :=
                      TRUNC (
                          MONTHS_BETWEEN (
                              SYSDATE,
                              TO_DATE (
                                     '01'
                                  || LPAD (TO_CHAR (i.cont_month), 2, '0')
                                  || TO_CHAR (i.cont_year),
                                  'DDMMYYYY')))
                    - 1;


                --interest
                v_int :=
                    ROUND (
                          (  NVL (i.cont_amt, 0)
                           * POWER (1 + NVL (v_int_rate, 0) / (12 * 100), x))
                        - NVL (i.cont_amt, 0),
                        2);


                v_total_int := NVL (v_total_int, 0) + NVL (v_int, 0);
                v_total_cont := NVL (v_total_cont, 0) + NVL (i.cont_amt, 0);

                /*
                Insert into computation sheet
                */
--                INSERT INTO ECIS_COMPUTATION_SHEET
--                     VALUES (p_clm_claim_id,
--                             i.cont_year || LPAD (i.cont_month, 2, 0),
--                             NVL (i.cont_amt, 0),
--                             NVL (v_IMC, 0),
--                             NVL (v_int, 0),
--                             SYSDATE,
--                             NULL);
            END LOOP;

            COMMIT;
        END;

        v_index_amt := NVL (v_total_IMC, 0) - NVL (v_total_cont, 0); -- (Index Amount only)
        v_lumpsum := NVL (v_total_IMC, 0) + NVL (v_total_int, 0); --(L = Sc + I)

        -- p_output      := (nvl(v_contigency_nae,0)||','||nvl(v_mths_cont,0)||','||nvl(v_total_cont,0)||','||nvl(v_total_int,2)||','||nvl(v_total_IMC,0)||','||nvl(v_index_amt,0)||','||nvl(v_lumpsum,0)||','||nvl(v_min_pen,0));
        SELECT v_nae_ctr,
               v_mths_cont,
               v_total_cont,
               v_total_int,
               v_total_IMC,
               v_index_amt,
               v_lumpsum,
               v_min_pen
          INTO p_output
          FROM DUAL;

        RETURN;
    END Eligibility_ILS;
    
END;
/
