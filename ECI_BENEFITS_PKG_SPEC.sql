/* Formatted on 18/12/2023 9:08:42 am (QP5 v5.391) */
CREATE OR REPLACE PACKAGE ESB.ECIS_BENEFITS_PKG
AS
    --- Funeral Grant Computation Record
    TYPE compute_FGRNT_RC IS RECORD
    (
        nae           NUMBER (22, 7),
        mths_cont     NUMBER (22, 7),
        total_cont    NUMBER (22, 7),
        total_int     NUMBER (22, 7),
        total_IMC     NUMBER (22, 7),
        index_amt     NUMBER (22, 7),
        lumpsum       NUMBER (22, 7),
        min_pen       NUMBER (22, 7)
    );

    TYPE compute_FGRNT_TBL IS TABLE OF compute_FGRNT_RC;

    --- Funeral Grant Computation function
    FUNCTION compute_FGRNT (p_ssno              VARCHAR2,
                            p_beneficiary_rel   VARCHAR2,
                            p_yod               NUMBER)
        RETURN compute_FGRNT_TBL
        PIPELINED;

    --Eligibility Function
    FUNCTION Eligibility_FGRNT (p_ssno              VARCHAR2,
                                p_beneficiary_rel   VARCHAR2,
                                p_yod               NUMBER)
        RETURN compute_FGRNT_TBL
        PIPELINED;

    ---- contributions Record
    TYPE compute_contrib_rc IS RECORD
    (
        mths_cont     NUMBER (22, 7),
        total_cont    NUMBER (22, 7)
    );

    TYPE compute_contrib_tbl IS TABLE OF compute_contrib_rc;

    --contributions function
    FUNCTION compute_contrib (p_ssno IN VARCHAR2)
        RETURN compute_contrib_tbl
        PIPELINED;

    ---- compute maternity Record
    TYPE COMPUTE_MGRNT_RC IS RECORD
    (
        contigency_nae    NUMBER (22, 7),
        mths_cont         NUMBER (22, 7),
        total_cont        NUMBER (22, 7),
        total_int         NUMBER (22, 7),
        total_IMC         NUMBER (22, 7),
        index_amt         NUMBER (22, 7),
        lumpsum           NUMBER (22, 7),
        min_pen           NUMBER (22, 7)
    );

    TYPE COMPUTE_MGRNT_TBL IS TABLE OF COMPUTE_MGRNT_RC;

    --compute maternity  function
    FUNCTION COMPUTE_MGRNT (p_ssno IN VARCHAR2, p_yom NUMBER)
        RETURN COMPUTE_MGRNT_TBL
        PIPELINED;

    --Eligibility maternity  function
    FUNCTION Eligibility_MGRNT (p_ssno IN VARCHAR2, p_yom NUMBER)
        RETURN COMPUTE_MGRNT_TBL
        PIPELINED;

    --RLS Record
    TYPE compute_rls_rc IS RECORD
    (
        contigency_nae    NUMBER (22, 7),
        mths_cont         NUMBER (22, 7),
        total_cont        NUMBER (22, 7),
        total_int         NUMBER (22, 7),
        total_IMC         NUMBER (22, 7),
        index_amt         NUMBER (22, 7),
        lumpsum           NUMBER (22, 7),
        min_pen           NUMBER (22, 7)
    );

    TYPE compute_rls_tbl IS TABLE OF compute_rls_rc;

    --Compute RLS
    FUNCTION COMPUTE_RLS (p_clm_claim_id   VARCHAR2,
                          p_ssno           VARCHAR2,
                          p_retire_date    DATE)
        RETURN compute_rls_tbl
        PIPELINED;

    --Eligibility RLS
    FUNCTION Eligibility_RLS (p_clm_claim_id   VARCHAR2,
                              p_ssno           VARCHAR2,
                              p_retire_date    DATE)
        RETURN compute_rls_tbl
        PIPELINED;

    --ILS Record
    TYPE compute_ILS_rc IS RECORD
    (
        contigency_nae    NUMBER (22, 7),
        mths_cont         NUMBER (22, 7),
        total_cont        NUMBER (22, 7),
        total_int         NUMBER (22, 7),
        total_IMC         NUMBER (22, 7),
        index_amt         NUMBER (22, 7),
        lumpsum           NUMBER (22, 7),
        min_pen           NUMBER (22, 7)
    );

    TYPE compute_ils_tbl IS TABLE OF compute_ils_rc;

    --Compute ILS
    FUNCTION compute_ILS (p_clm_claim_id      IN VARCHAR2,
                          p_ssno              IN VARCHAR2,
                          p_invalidity_date   IN DATE)
        RETURN compute_ils_tbl
        PIPELINED;

    --Eligibility ILS
    FUNCTION Eligibility_ILS (p_clm_claim_id      IN VARCHAR2,
                              p_ssno              IN VARCHAR2,
                              p_invalidity_date   IN DATE)
        RETURN compute_ils_tbl
        PIPELINED;
END ECIS_BENEFITS_PKG;
/
