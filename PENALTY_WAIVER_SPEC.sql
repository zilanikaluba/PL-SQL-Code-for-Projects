CREATE OR REPLACE PACKAGE BAS_EXT.PENALTY_WAIVER
AS
    --- EMPLOYER WEAVER RECORD DEF
    TYPE EMPLOYER_WAIVER_STATUS_RC IS RECORD
    (
        Employer_Number              SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name                SIEBEL.s_org_ext.name%TYPE,
        unposted_Status              VARCHAR2 (100),
        unbalanced_Status            VARCHAR2 (100),
        missing_periods_status       VARCHAR2 (100),
        unpaid_periods_status        VARCHAR2 (100),
        agreement_status             VARCHAR2 (100),
        Employer_Existance_status    VARCHAR2 (100),
        Penalty_Weaver_status        VARCHAR2 (100)
    );

    TYPE EMPLOYER_WAIVER_STATUS_TBL IS TABLE OF EMPLOYER_WAIVER_STATUS_RC;

    --- EMPLOYER WEAVER FUNCTION
    FUNCTION EMPLOYER_WAIVER_STATUS (
        Employer_num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_WAIVER_STATUS_TBL
        PIPELINED;

    --- EMPLOYER KYC RECORD DEF
    TYPE EMPLOYER_KYC_STATUS_RC IS RECORD
    (
        Employer_Number        SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name          SIEBEL.s_org_ext.name%TYPE,
        Contact_Status         VARCHAR2 (100),
        Entity_Status          VARCHAR2 (100),
        Return_Status          VARCHAR2 (100),
        employer_kyc_status    VARCHAR (100)
    );

    TYPE EMPLOYER_KYC_STATUS_TBL IS TABLE OF EMPLOYER_KYC_STATUS_RC;

    --- EMPLOYER KYC FUNCTION
    FUNCTION EMPLOYER_KYC_STATUS (Employer_num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_KYC_STATUS_TBL
        PIPELINED;

    --- EMPLOYER RECORD DEF
    TYPE SEARCH_EMPLOYER_REC IS RECORD
    (
        Employer_Number    SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name      SIEBEL.s_org_ext.name%TYPE,
        Employer_Status    SIEBEL.s_org_ext.CUST_STAT_CD%TYPE,
        Zone_Number        SIEBEL.S_ORG_EXT.COUNTRY_DIVISION%TYPE,
        Station_Name       SIEBEl.s_lst_of_val.name%TYPE,
        Email              SIEBEL.S_ORG_EXT.EMAIL_ADDR%TYPE,
        Phone              SIEBEL.S_ORG_EXT.MAIN_PH_NUM%TYPE
    );

    TYPE SEARCH_EMPLOYER_TABLE IS TABLE OF SEARCH_EMPLOYER_REC;

    ---SEARCH_EMPLOYER
    FUNCTION EMPLOYER_SEARCH (Employer_num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN SEARCH_EMPLOYER_TABLE
        PIPELINED;

    /*OUTSTANDING PENALTIES BEGIN*/
    TYPE EMPLOYER_PENALTIES_REC IS RECORD
    (
        Employer_Number             SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name               SIEBEL.s_org_ext.name%TYPE,
        Oustanding_Penalty          NUMBER (24, 2),
        Oustanding_Penalty_Lines    NUMBER (24, 2),
        waivable_penalty            NUMBER (24, 2)
    );

    TYPE EMPLOYER_PENALTIES_TABLE IS TABLE OF EMPLOYER_PENALTIES_REC;

    FUNCTION EMPLOYER_PENALTY (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_PENALTIES_TABLE
        PIPELINED;

    /*Unposted Return Function*/
    TYPE EMPLOYER_UNPOSTED_REC IS RECORD
    (
        Employer_Number    SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name      SIEBEL.s_org_ext.name%TYPE,
        Unposted_Amount    NUMBER (24, 2)
    );

    TYPE EMPLOYER_UNPOSTED_TBL IS TABLE OF EMPLOYER_UNPOSTED_REC;

    FUNCTION EMPLOYER_UNPOSTED_RT (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_UNPOSTED_TBL
        PIPELINED;

    /*Unbalanced Return Function*/
    TYPE EMPLOYER_UNBALANCED_REC IS RECORD
    (
        Employer_Number       SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name         SIEBEL.s_org_ext.name%TYPE,
        Return_Due_Amount     NUMBER (24, 2),
        Return_Paid_Amount    NUMBER (24, 2),
        Balance               NUMBER (24, 2)
    );

    TYPE EMPLOYER_UNBALANCED_TBL IS TABLE OF EMPLOYER_UNBALANCED_REC;

    FUNCTION EMPLOYER_UNBALANCED_RT (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_UNBALANCED_TBL
        PIPELINED;

    /*List Missing Periods*/
    TYPE Emplyr_Missg_Prds_LST_Rec IS RECORD
    (
        EMPL_ID            Siebel.s_org_ext.row_id%TYPE,
        EMPLOYER_NUMBER    Siebel.s_org_ext.ou_num%TYPE,
        EMPLOYER_NAME      Siebel.s_org_ext.name%TYPE,
        PERIOD             VARCHAR2 (10),
        YEAR               VARCHAR2 (4),
        MONTH              VARCHAR2 (2),
        Member_Missing     NUMBER (22, 7)
    );

    TYPE Emplyr_Missg_Prds_LST_tbl IS TABLE OF Emplyr_Missg_Prds_LST_Rec;

    FUNCTION Emplyr_Missg_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_Missg_Prds_LST_tbl
        PIPELINED;

    /*List Missing Periods*/
    TYPE Emplyr_unpaid_Prds_LST_REC IS RECORD
    (
        EMPL_ID            Siebel.s_org_ext.row_id%TYPE,
        EMPLOYER_NUMBER    Siebel.s_org_ext.ou_num%TYPE,
        EMPLOYER_NAME      Siebel.s_org_ext.name%TYPE,
        PERIOD             VARCHAR2 (10),
        YEAR               VARCHAR2 (4),
        MONTH              VARCHAR2 (2),
        UNPAID_AMOUNT      NUMBER (22, 4),
        RETURN_POSTED      NUMBER (22, 4),
        RETURN_PAID        NUMBER (22, 4)
    );

    TYPE Emplyr_unpaid_Prds_LST_tbl IS TABLE OF Emplyr_unpaid_Prds_LST_REC;

    FUNCTION Emplyr_UNPAID_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_unpaid_Prds_LST_tbl
        PIPELINED;

    /*List Unbalanced Periods*/
    TYPE Emplyr_unblcd_Prds_LST_REC IS RECORD
    (
        Employer_Number       SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name         SIEBEL.s_org_ext.name%TYPE,
        Return_Due_Amount     NUMBER (24, 2),
        Return_Paid_Amount    NUMBER (24, 2),
        Balance               NUMBER (24, 2),
        YEAR                  VARCHAR2 (4),
        MONTH                 VARCHAR2 (2),
        PERIOD                VARCHAR2 (10),
        COUNT_EMPLOYEES       NUMBER
    );

    TYPE Emplyr_unblcd_Prds_LST_tbl IS TABLE OF Emplyr_unblcd_Prds_LST_REC;

    FUNCTION Emplyr_unblcd_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_unblcd_Prds_LST_tbl
        PIPELINED;


    /*List Unposted Periods*/
    TYPE Emplyr_unposted_Prds_LST_REC IS RECORD
    (
        Employer_Number           SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name             SIEBEL.s_org_ext.name%TYPE,
        Unposted_Return_Amount    NUMBER (24, 2),
        YEAR                      VARCHAR2 (4),
        MONTH                     VARCHAR2 (2),
        PERIOD                    VARCHAR2 (10)
    );

    TYPE Emplyr_unposted_Prds_LST_tbl
        IS TABLE OF Emplyr_unposted_Prds_LST_REC;

    FUNCTION Emplyr_unposted_Prds_LST (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_unposted_Prds_LST_tbl
        PIPELINED;

    /*List Periods With Penalties*/
    TYPE Emplyr_Penalty_Lst_Rec IS RECORD
    (
        Employer_Number        SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name          SIEBEL.s_org_ext.name%TYPE,
        Return_Due_Amount      NUMBER (24, 2),
        Return_Paid_Amount     NUMBER (24, 2),
        Penalty_Due            NUMBER (24, 2),
        Penalty_Paid           NUMBER (24, 2),
        PEnalty_Adjusted       NUMBER (24, 2),
        PEnaltty_oustanding    NUMBER (24, 2),
        YEAR                   VARCHAR2 (4),
        MONTH                  VARCHAR2 (2),
        PERIOD                 VARCHAR2 (10),
        Waivable_Penalty       NUMBER (24, 2),
        Reduced_Penalty        NUMBER (24, 2)
    );

    TYPE Emplyr_Penalty_Lst_Tbl IS TABLE OF Emplyr_Penalty_Lst_Rec;

    FUNCTION Emplyr_Penalty_Lst (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_Penalty_Lst_Tbl
        PIPELINED;

    /*Submit Penalty Waiver Application*/
    TYPE SUBMIT_GEN_WAIVER_APPL_REC IS RECORD
    (
        APPLICATION_REF    PNW_APPLICATION.APPLICATION_REF%TYPE,
        STATUS             PNW_APPLICATION.STATUS%TYPE,
        APPL_REASON        PNW_APPLICATION.APPL_REASON%TYPE,
        MONTH_FROM         PNW_APPLICATION.MONTH_FROM%TYPE,
        MONTH_TO           PNW_APPLICATION.MONTH_TO%TYPE,
        YEAR_FROM          PNW_APPLICATION.YEAR_FROM%TYPE,
        YEAR_TO            PNW_APPLICATION.YEAR_TO%TYPE,
        EMPLOYER_NO        PNW_APPLICATION.EMPLOYER_NO%TYPE,
        TYPE               PNW_APPLICATION.TYPE%TYPE
    );

    TYPE SUBMIT_GEN_WAIVER_APPL_TBL IS TABLE OF SUBMIT_GEN_WAIVER_APPL_REC;

    FUNCTION SUBMIT_GEN_WAIVER_APPL (
        Application_Reference   VARCHAR2,
        Waiver_type             VARCHAR2,
        Status                  VARCHAR2,
        Created_id              VARCHAR2,
        Employer_Number         SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN SUBMIT_GEN_WAIVER_APPL_TBL
        PIPELINED;

    /*Descriptive os IDS*/
    TYPE ID_DESC_REC IS RECORD
    (
        ID             PNW_CONFIG_PAR.ID%TYPE,
        Description    PNW_CONFIG_PAR.VALUE%TYPE
    );

    TYPE ID_DESC_TBL IS TABLE OF ID_DESC_REC;

    FUNCTION ID_DESC
        RETURN ID_DESC_TBL
        PIPELINED;

    /*Submit Penalty Waiver Application*/
    TYPE EMPLOYER_ADDRESS_REC IS RECORD
    (
        EMPLOYER_NO           Siebel.s_org_ext.ou_num%TYPE,
        EMPLOYEE_NAME         Siebel.s_org_ext.name%TYPE,
        PACRA_ID              Siebel.s_org_ext.VAT_REGN_NUM%TYPE,
        DATE_INCORPORATED     Siebel.s_org_ext.TRGT_IMPL_DT%TYPE,
        DATE_REGISTERED       Siebel.s_org_ext.CUST_SINCE_DT%TYPE,
        DATE_EMPLOYING        Siebel.s_org_ext.REFERENCE_START_DT%TYPE,
        COTACT_NO             Siebel.s_org_ext.MAIN_PH_NUM%TYPE,
        EMAIL_ADDRESS         Siebel.s_org_ext.MAIN_EMAIL_ADDR%TYPE,
        ADDR                  SIEBEL.S_ADDR_PER.ADDR%TYPE,
        ADDR_LINE_2           SIEBEL.S_ADDR_PER.ADDR_LINE_2%TYPE,
        ADDR_LINE_3           SIEBEL.S_ADDR_PER.ADDR_LINE_3%TYPE,
        ADDR_LINE_5           SIEBEL.S_ADDR_PER.ADDR_LINE_5%TYPE,
        CITY                  SIEBEL.S_ADDR_PER.CITY%TYPE,
        COUNTY                SIEBEL.S_ADDR_PER.COUNTY%TYPE,
        CROSS_ST              SIEBEL.S_ADDR_PER.CROSS_ST%TYPE,
        PROVINCE              SIEBEL.S_ADDR_PER.PROVINCE%TYPE,
        ROW_ID                Siebel.s_org_ext.ROW_ID%TYPE,
        SECTOR_CODE           Siebel.s_org_ext.ACCNT_TYPE_CD%TYPE,
        SECTOR_DESCRIPTION    VARCHAR2 (100),
        STATUS                Siebel.s_org_ext.CUST_STAT_CD%TYPE,
        ZONE_CODE             Siebel.s_org_ext.COUNTRY_DIVISION%TYPE,
        DISTRICT_CODE         Siebel.s_org_ext.DIST_CHANNEL_CD%TYPE,
        DISTRICT_NAME         VARCHAR2 (100),
        PROVINCE_CODE         Siebel.s_org_ext.EVT_LOC_CD%TYPE,
        PROVINCE_NAME         VARCHAR2 (100),
        STATION_CODE          Siebel.s_org_ext.PROD_DIST_CD%TYPE,
        STATION_NAME          VARCHAR2 (100),
        AREA_CODE             Siebel.s_org_ext.COUNTRY_DIVISION%TYPE,
        AREA_NAME             VARCHAR2 (100),
        REGION_CODE           Siebel.s_org_ext.COUNTRY_REGION%TYPE,
        REGION_NAME           VARCHAR2 (100)
    );

    TYPE EMPLOYER_ADDRESS_TBL IS TABLE OF EMPLOYER_ADDRESS_REC;

    FUNCTION EMPLOYER_ADDRESS (Employer_Number SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_ADDRESS_TBL
        PIPELINED;

    /*Descriptive of IDS*/
    TYPE ID_DESC_LIST_REC IS RECORD
    (
        ID             PNW_CONFIG_PAR.ID%TYPE,
        Description    PNW_CONFIG_PAR.VALUE%TYPE
    );

    TYPE ID_DESC_LIST_TBL IS TABLE OF ID_DESC_LIST_REC;

    FUNCTION ID_DESC_LIST (ID_P PNW_CONFIG_PAR.ID%TYPE)
        RETURN ID_DESC_LIST_TBL
        PIPELINED;

    /*Waive Penalty*/
    TYPE EXECUTE_PENALLTY_WAIVER_REC IS RECORD
    (
        Application_Reference    VARCHAR2 (100),
        MESSAGE                  VARCHAR2 (100)
    );

    TYPE EXECUTE_PENALLTY_WAIVER_TBL IS TABLE OF EXECUTE_PENALLTY_WAIVER_REC;


    FUNCTION EXECUTE_PENALLTY_WAIVER (
        Application_Reference   VARCHAR2,
        Employer_Number         SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EXECUTE_PENALLTY_WAIVER_TBL
        PIPELINED;

    /*List the Waiver Applications*/
    TYPE LIST_APPLICATIONS_REC IS RECORD
    (
        ID                  PNW_APPLICATION.ID%TYPE,
        APPLICATION_REF     PNW_APPLICATION.APPLICATION_REF%TYPE,
        STATUS              PNW_APPLICATION.STATUS%TYPE,
        APPL_REASON         PNW_APPLICATION.appl_reason%TYPE,
        REASON              PNW_CONFIG_PAR.VALUE%TYPE,
        MONTH_FROM          PNW_APPLICATION.MONTH_FROM%TYPE,
        MONTH_TO            PNW_APPLICATION.MONTH_TO%TYPE,
        YEAR_FROM           PNW_APPLICATION.YEAR_FROM%TYPE,
        YEAR_TO             PNW_APPLICATION.YEAR_TO%TYPE,
        ATTACHMENT_LINK     PNW_APPLICATION.ATTACHMENT_LINK%TYPE,
        CREATED             PNW_APPLICATION.CREATED%TYPE,
        CREATED_BY          PNW_APPLICATION.CREATED_BY%TYPE,
        LAST_UPDATED        PNW_APPLICATION.LAST_UPDATED%TYPE,
        LAST_UPDATED_BY     PNW_APPLICATION.LAST_UPDATED_BY%TYPE,
        EMPLOYER_NO         PNW_APPLICATION.EMPLOYER_NO%TYPE,
        EMPLOYER_NAME       Siebel.s_org_ext.name%TYPE,
        STATION_CODE        SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE,
        STATION_NAME        Siebel.s_lst_of_val.name%TYPE,
        TYPE                PNW_APPLICATION.TYPE%TYPE,
        APPLICATION_TYPE    PNW_CONFIG_PAR.VALUE%TYPE
    );

    TYPE LIST_APPLICATIONS_TBL IS TABLE OF LIST_APPLICATIONS_REC;

    FUNCTION LIST_WAIVER_APPLICATIONS (p_status VARCHAR2)
        RETURN LIST_APPLICATIONS_TBL
        PIPELINED;

    /*List the Waiver Applications*/
    TYPE LIST_APPLCNS_PER_EMP_REC IS RECORD
    (
        ID                  PNW_APPLICATION.ID%TYPE,
        APPLICATION_REF     PNW_APPLICATION.APPLICATION_REF%TYPE,
        STATUS              PNW_APPLICATION.STATUS%TYPE,
        APPL_REASON         PNW_APPLICATION.appl_reason%TYPE,
        REASON              PNW_CONFIG_PAR.VALUE%TYPE,
        MONTH_FROM          PNW_APPLICATION.MONTH_FROM%TYPE,
        MONTH_TO            PNW_APPLICATION.MONTH_TO%TYPE,
        YEAR_FROM           PNW_APPLICATION.YEAR_FROM%TYPE,
        YEAR_TO             PNW_APPLICATION.YEAR_TO%TYPE,
        ATTACHMENT_LINK     PNW_APPLICATION.ATTACHMENT_LINK%TYPE,
        CREATED             PNW_APPLICATION.CREATED%TYPE,
        CREATED_BY          PNW_APPLICATION.CREATED_BY%TYPE,
        LAST_UPDATED        PNW_APPLICATION.LAST_UPDATED%TYPE,
        LAST_UPDATED_BY     PNW_APPLICATION.LAST_UPDATED_BY%TYPE,
        EMPLOYER_NO         PNW_APPLICATION.EMPLOYER_NO%TYPE,
        EMPLOYER_NAME       Siebel.s_org_ext.name%TYPE,
        STATION_CODE        SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE,
        STATION_NAME        Siebel.s_lst_of_val.name%TYPE,
        TYPE                PNW_APPLICATION.TYPE%TYPE,
        APPLICATION_TYPE    PNW_CONFIG_PAR.VALUE%TYPE
    );

    TYPE LIST_APPLCNS_PER_EMP_TBL IS TABLE OF LIST_APPLCNS_PER_EMP_REC;

    FUNCTION LIST_APPLCNS_PER_EMP (
        p_status          VARCHAR2,
        Employer_Number   Siebel.s_org_ext.ou_num%TYPE)
        RETURN LIST_APPLCNS_PER_EMP_TBL
        PIPELINED;


    /*Application Waiver Per Reference*/
    TYPE LIST_APPLCNS_PER_REF_REC IS RECORD
    (
        ID                  PNW_APPLICATION.ID%TYPE,
        APPLICATION_REF     PNW_APPLICATION.APPLICATION_REF%TYPE,
        STATUS              PNW_APPLICATION.STATUS%TYPE,
        APPL_REASON         PNW_APPLICATION.appl_reason%TYPE,
        REASON              PNW_CONFIG_PAR.VALUE%TYPE,
        MONTH_FROM          PNW_APPLICATION.MONTH_FROM%TYPE,
        MONTH_TO            PNW_APPLICATION.MONTH_TO%TYPE,
        YEAR_FROM           PNW_APPLICATION.YEAR_FROM%TYPE,
        YEAR_TO             PNW_APPLICATION.YEAR_TO%TYPE,
        ATTACHMENT_LINK     PNW_APPLICATION.ATTACHMENT_LINK%TYPE,
        CREATED             PNW_APPLICATION.CREATED%TYPE,
        CREATED_BY          PNW_APPLICATION.CREATED_BY%TYPE,
        LAST_UPDATED        PNW_APPLICATION.LAST_UPDATED%TYPE,
        LAST_UPDATED_BY     PNW_APPLICATION.LAST_UPDATED_BY%TYPE,
        EMPLOYER_NO         PNW_APPLICATION.EMPLOYER_NO%TYPE,
        EMPLOYER_NAME       Siebel.s_org_ext.name%TYPE,
        STATION_CODE        SIEBEL.S_ORG_EXT.PROD_DIST_CD%TYPE,
        STATION_NAME        Siebel.s_lst_of_val.name%TYPE,
        TYPE                PNW_APPLICATION.TYPE%TYPE,
        APPLICATION_TYPE    PNW_CONFIG_PAR.VALUE%TYPE
    );

    TYPE LIST_APPLCNS_PER_REF_TBL IS TABLE OF LIST_APPLCNS_PER_REF_REC;

    FUNCTION LIST_APPLCNS_PER_REF (P_Application_Reference VARCHAR2)
        RETURN LIST_APPLCNS_PER_REF_TBL
        PIPELINED;

    /*List Members on an Unlbalanced Return*/
    TYPE Member_Return_List_REC IS RECORD
    (
        Employer_Number    Siebel.s_org_ext.ou_num%TYPE,
        Year               Siebel.s_invoice.x_Rt_year%TYPE,
        Month              Siebel.s_invoice.x_rt_month%TYPE,
        SSN                Siebel.s_contact.soc_security_num%TYPE,
        NRC                Siebel.s_contact.csn%TYPE,
        Last_Name          Siebel.s_contact.last_name%TYPE,
        First_Name         Siebel.s_contact.fst_name%TYPE,
        Date_of_Birth      Siebel.s_contact.birth_dt%TYPE,
        Gross_Amount       Siebel.s_invoice_item.gross_amt%TYPE,
        Employee_Share     Siebel.s_invoice_item.Item_amt%TYPE,
        Employer_Share     Siebel.s_invoice_item.surcharge_amt%TYPE
    );

    TYPE Member_Return_List_TBL IS TABLE OF Member_Return_List_REC;

    FUNCTION Member_Return_List (
        Employer_Number   Siebel.s_org_ext.ou_num%TYPE,
        Year              Siebel.s_invoice.x_Rt_year%TYPE,
        Month             Siebel.s_invoice.x_Rt_month%TYPE)
        RETURN Member_Return_List_TBL
        PIPELINED;



    TYPE EMP_CONTACT_DETS_REC IS RECORD
    (
        Employer_Number                  VARCHAR2 (4000), -- siebel.s_org_Ext.ou_num%TYPE,
        Employer_name                    VARCHAR2 (4000), --siebel.s_org_Ext.name%TYPE,
        Primary_Contact_Capacity         VARCHAR2 (4000), --siebel.s_contact.JOB_TITLE%TYPE,
        Primary_Contact_Designation      VARCHAR2 (4000), -- siebel.s_contact.JOB_TITLE%TYPE,
        Primary_Contact_First_Name       VARCHAR2 (4000), --siebel.s_contact.fst_name%TYPE,
        Primary_Contact_Last_Name        VARCHAR2 (4000), -- siebel.s_contact.last_name%TYPE,
        Primary_Mobile_Phone             VARCHAR2 (4000), --siebel.s_contact.CELL_PH_NUM%TYPE,
        Primary_land_line                VARCHAR2 (4000), --SIEBEL.S_CONTACT.CELL_PH_NUM%TYPE,
        Primary_Contact_Email_Address    VARCHAR2 (4000), --siebel.s_contact.EMAIL_ADDR%TYPE,
        Town                             VARCHAR2 (4000), --Siebel.S_ADDR_per.ADDR_LINE_3%TYPE,
        Postal_Name                      VARCHAR2 (4000), --Siebel.S_ADDR_per.ADDR_LINE_2%TYPE,
        Box_Number                       VARCHAR2 (4000), --Siebel.S_ADDR_per.ADDR%TYPE,
        Street                           VARCHAR2 (4000), --SIEBEL.S_ADDR_PER.CROSS_ST%TYPE,
        Plot_No                          VARCHAR2 (4000), --SIEBEL.S_ADDR_PER.COUNTY%TYPE,
        Land_Mark                        VARCHAR2 (4000), --SIEBEL.S_ADDR_PER.PROVINCE%TYPE,
        EMployer_Row_Id                  VARCHAR2 (4000), --Siebel.s_org_ext.row_id%TYPE,
        cnt_row_id                       VARCHAR2 (4000), --Siebel.s_org_ext.row_id%TYPE,
        row_id_addr                      VARCHAR2 (4000), --SIEBEL.S_ADDR_PER.row_id%TYPE,
        Province_Name                    VARCHAR2 (4000), --Siebel.s_lst_of_val.name%TYPE,
        Province_Code                    VARCHAR2 (4000) --Siebel.s_org_ext.EVT_LOC_CD%TYPE
    );

    TYPE EMP_CONTACT_DETS_TBL IS TABLE OF EMP_CONTACT_DETS_REC;

    FUNCTION EMP_CONTACT_DETS (Emp_number SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMP_CONTACT_DETS_TBL
        PIPELINED;


    TYPE EMP_ENTITY_PROF_REC IS RECORD
    (
        Entity_Type                 Siebel.s_org_ext.OU_TYPE_CD%TYPE,
        Employer_Number             Siebel.s_org_ext.ou_num%TYPE,
        Entity_ID                   Siebel.s_org_ext.VAT_REGN_NUM%TYPE,
        Entity_Name                 Siebel.s_org_ext.name%TYPE,
        Trading_As                  Siebel.s_org_ext.name%TYPE,
        Legal_Name                  Siebel.s_org_ext.ALIAS_NAME%TYPE,
        ZRA_TPIN                    VARCHAR2 (500),
        FILE_NAME_TPIN              VARCHAR2 (500),
        Business_Sector             Siebel.s_lst_of_val.name%TYPE,
        Sector_Code                 Siebel.s_lst_of_val.val%TYPE,
        Proprietor_First_Name       Siebel.s_contact.fst_name%TYPE,
        Proprietor_Last_Name        Siebel.s_contact.last_name%TYPE,
        Proprietor_Email_Address    Siebel.s_contact.EMAIL_ADDR%TYPE,
        Date_Started_Employing      Siebel.s_org_ext.REFERENCE_START_DT%TYPE,
        Primary_Mobile_Phone        Siebel.s_contact.CELL_PH_NUM%TYPE,
        EMployer_Row_Id             Siebel.s_org_ext.row_id%TYPE,
        prop_row_id                 Siebel.s_org_ext.row_id%TYPE
    );


    TYPE EMP_ENTITY_PROF_TBL IS TABLE OF EMP_ENTITY_PROF_REC;

    FUNCTION EMP_ENTITY_PROF (Emp_number SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMP_ENTITY_PROF_TBL
        PIPELINED;


    TYPE Employers_flag_counts_rc IS RECORD
    (
        Employer_Number            Siebel.s_org_ext.ou_num%TYPE,
        Employer_Name              Siebel.s_org_ext.name%TYPE,
        Unposted_Return_Count      NUMBER (27, 7),
        Unbalanced_Return_Count    NUMBER (27, 7),
        missing_periods_Count      NUMBER (27, 7),
        Unpaid_Periods_Count       NUMBER (27, 7),
        Total_flags_count          NUMBER (27, 7),
        Total_penalty              NUMBER (27, 7),
        Waivable_penalty           NUMBER (27, 7),
        terms_flg                  VARCHAR2 (100),
        Agreements_flag            VARCHAR2 (100)
    );

    TYPE Employers_flag_counts_tbl IS TABLE OF Employers_flag_counts_rc;

    FUNCTION Employers_flag_counts (
        Employer_Num   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Employers_flag_counts_tbl
        PIPELINED;


    TYPE province_rec IS RECORD
    (
        province_name    Siebel.s_lst_of_val.name%TYPE,
        province_code    Siebel.s_lst_of_val.val%TYPE
    );

    TYPE province_tbl IS TABLE OF province_rec;

    FUNCTION province_List
        RETURN province_tbl
        PIPELINED;

    /*CHECK COMPLIANCE BEGINS*/
    TYPE CHECK_COMPLIANCE_REC
        IS RECORD
    --   --Check_Type,Reason,Compliance_status,Employer_Number,Employer_Name
     (
        Employer_Type                  VARCHAR2 (400),
        Reason                         VARCHAR2 (400),
        Compliance_status              VARCHAR2 (400),
        Employer_Number                SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name                  SIEBEL.s_org_ext.name%TYPE,
        Penalty_Check                  VARCHAR2 (400),
        Statutory_Payments_Check       VARCHAR2 (400),
        Unbalanced_Return_Check        VARCHAR2 (400),
        Unposted_Return_Check          VARCHAR2 (400),
        inspection_Check               VARCHAR2 (400),
        prosecution_Check              VARCHAR2 (400),
        missing_contributions_check    VARCHAR2 (400),
        contacts_check                 VARCHAR2 (400),
        entity_check                   VARCHAR2 (400),
        Zone_Number                    SIEBEL.S_ORG_EXT.COUNTRY_DIVISION%TYPE,
        Email                          SIEBEL.S_ORG_EXT.EMAIL_ADDR%TYPE,
        Phone                          SIEBEL.S_ORG_EXT.MAIN_PH_NUM%TYPE,
        Address_1                      VARCHAR2 (4000)
    --Station_Name                VARCHAR2 (500),
    --Station_Code                VARCHAR2 (500)
    );

    /*CHECK COMPLIANCE BEGINS*/
    TYPE CHECK_COMPLIANCE_TABLE IS TABLE OF CHECK_COMPLIANCE_REC;

    FUNCTION CHECK_COMPLIANCE (Employer_Number SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN CHECK_COMPLIANCE_TABLE
        PIPELINED;

    /*EMPLOYER OUTSTANDING CONTRIBUTIONS BEGIN */
    TYPE EMPLOYER_OUTST_CONTRIB_REC IS RECORD
    (
        Employer_Number    SIEBEL.s_org_ext.ou_num%TYPE,
        STATUS             VARCHAR2 (30)
    );

    TYPE EMPLOYER_OUTST_CONTRIB_TABLE IS TABLE OF EMPLOYER_OUTST_CONTRIB_REC;

    FUNCTION EMPLOYER_OUTST_CONTRIB_DETAILS (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_OUTST_CONTRIB_TABLE
        PIPELINED;

    --- EMPLOYER RECORD DEF
    TYPE SEARCH_EMPLOYER_RECORD IS RECORD
    (
        Employer_Number    SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name      SIEBEL.s_org_ext.name%TYPE,
        Employer_Status    SIEBEL.s_org_ext.CUST_STAT_CD%TYPE,
        Zone_Number        SIEBEL.S_ORG_EXT.COUNTRY_DIVISION%TYPE,
        Email              SIEBEL.S_ORG_EXT.EMAIL_ADDR%TYPE,
        Phone              SIEBEL.S_ORG_EXT.MAIN_PH_NUM%TYPE,
        Address_1          VARCHAR2 (4000)
    --select* from SIEBEL.S_ADDR_PER
    );

    TYPE EMPLOYER_SEARCH_TABLE IS TABLE OF SEARCH_EMPLOYER_RECORD;

    ---SEARCH_ENAPSA_MEMBER_DETAILS

    FUNCTION SEARCH_EMPLOYER_DETAILS (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_SEARCH_TABLE
        PIPELINED;

    --- SEARCH EMPLOYER EXISTENCE
    FUNCTION SEARCH_EMPLOYER_EXISTENCE (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN EMPLOYER_SEARCH_TABLE
        PIPELINED;

    /*ECIS EMPLOYER SEARCH BEGIN */
    TYPE ECIS_EMPLOYER_RECORD IS RECORD
    (
        Employer_Number    SIEBEL.s_org_ext.ou_num%TYPE,
        Sector_code        SIEBEL.S_ORG_EXT.ACCNT_TYPE_CD%TYPE
    );

    TYPE SEARCH_ECIS_EMPLOYER_TABLE IS TABLE OF ECIS_EMPLOYER_RECORD;

    FUNCTION SEARCH_ECIS_EMPLOYER_DETAILS (
        Employer_Number   SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN SEARCH_ECIS_EMPLOYER_TABLE
        PIPELINED;

    --Employer Statement Definition
    TYPE Employer_Statement_REC IS RECORD
    (
        Employer_Number     SIEBEL.s_org_ext.ou_num%TYPE,
        Employer_Name       SIEBEL.s_org_ext.name%TYPE,
        Employer_Status     SIEBEL.S_ORG_EXT.CUST_STAT_CD%TYPE,
        Year_x              SIEBEL.s_invoice.x_rt_year%TYPE,
        Month_x             VARCHAR2 (100),
        Period_x            VARCHAR2 (100),
        Address_Line_1      VARCHAR2 (500),
        Address_Line_2      VARCHAR2 (500),
        Address_Line_3      VARCHAR2 (500),
        Address_Line_5      VARCHAR2 (500),
        Address_Line_6      VARCHAR2 (500),
        Street_1            VARCHAR2 (500),
        Street_2            VARCHAR2 (500),
        Employer_Share      NUMBER (22, 7),
        Employee_Share      NUMBER (22, 7),
        Return_Total        NUMBER (22, 7),
        Return_Paid         NUMBER (22, 7),
        Penalty_Total       NUMBER (22, 7),
        Penalty_Paid        NUMBER (22, 7),
        Penalty_Discount    NUMBER (22, 7),
        Balance_Forward     NUMBER (22, 7),
        Caried_Forward      NUMBER (22, 7)
    );

    TYPE Employer_Statement_tbl IS TABLE OF Employer_Statement_REC;

    FUNCTION Employer_Statement (Employer_Num   Siebel.s_org_ext.ou_num%TYPE,
                                 p_from_date    DATE,
                                 p_to_date      DATE)
        RETURN Employer_Statement_Tbl
        PIPELINED;



    --Sector Code Definition
    TYPE List_of_Sector_Codes_REC IS RECORD
    (
        Sector_Code    Siebel.s_lst_of_val.val%TYPE,
        Sector_Name    Siebel.s_lst_of_val.name%TYPE
    );

    TYPE List_of_Sector_Codes_tbl IS TABLE OF List_of_Sector_Codes_REC;

    FUNCTION List_of_Sector_Codes
        RETURN List_of_Sector_Codes_tbl
        PIPELINED;

    --Reasons
    TYPE nil_return_reasons_rec IS RECORD
    (
        ID        VARCHAR2 (500),
        Reason    VARCHAR2 (500)
    );

    TYPE nil_return_reasons_tbl IS TABLE OF nil_return_reasons_rec;

    FUNCTION nil_return_reasons
        RETURN nil_return_reasons_tbl
        PIPELINED;

    FUNCTION Emplyr_Penalty_Lst_w (Employer_Num SIEBEL.s_org_ext.ou_num%TYPE)
        RETURN Emplyr_Penalty_Lst_Tbl
        PIPELINED;

    --Reasons
    TYPE check_for_penalty_blc_rc IS RECORD
    (
        Employer_Number        siebel.s_org_ext.ou_num%TYPE,
        Employer_Name          siebel.s_org_ext.name%TYPE,
        Penalty_Check_Flag     VARCHAR2 (100),
        penalty_total_stmnt    NUMBER (22, 7),
        penalty_lines_Total    NUMBER (22, 7)
    );

    TYPE check_for_penalty_blc_tbl IS TABLE OF check_for_penalty_blc_rc;

    FUNCTION penalty_check_balanced (
        Employer_num   siebel.s_org_ext.ou_num%TYPE)
        RETURN check_for_penalty_blc_tbl
        PIPELINED;
END PENALTY_WAIVER;
/