Select *  from Siebel.s_invoice where accnt_id=(select row_id from Siebel.s_org_ext where ou_num='1726752') --and status_cd='Ready for Payment' and  TTL_PD_AMT>0


(SELECT og.OU_NUM               Employer_Number,
                       og.name                 Employer_Name,
                       og.CUST_STAT_CD         Employer_Status,
                       og.COUNTRY_DIVISION     Zone_Number,
                       lst.name                Station_Name,
                       og.EMAIL_ADDR           Email,
                       og.MAIN_PH_NUM          Phone
                  FROM Siebel.s_org_ext og, siebel.s_lst_of_val lst
                 WHERE     lst.val = NVL (og.PROD_DIST_CD, '91')
                       AND lst.TYPE = 'NPS_PROC_CTR'
                       AND og.ou_num = '2698080')
                       
                       edit  Siebel.s_org_ext og where  og.ou_num='2698080' --and og.PROD_DIST_CD
                       
                      edit    Siebel.s_org_ext og where   PROD_DIST_CD='95'
                       
                      
                      202504506
                      
                      
                      
                      


--Check for Employer Existance
SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_SEARCH('2698080') WHERE EMPLOYER_NUMBER is not null


SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMP_CONTACT_DETS('2698080')


SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMP_ENTITY_PROF('2698080')

Select* from Siebel.s_org_ext where ou_num='6465330'

SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMP_CONTACT_DETS('2698080')
 

--Check for oustanding Penalty on an Employer
SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY ('2698080') WHERE EMPLOYER_NUMBER is not null

--Check for any Unposted Return on an Employer
SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_UNPOSTED_RT ('2698080') WHERE EMPLOYER_NUMBER is not null 

--Check for any Unbalanced Return Periods Per Employer
SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_UNBALANCED_RT('1726752') WHERE EMPLOYER_NUMBER is not null 

--Check for any Unbalanced Return Periods Per Employer
SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_UNBALANCED_RT('1726752') WHERE EMPLOYER_NUMBER is not null 

--List Missing Periods for An Employer
SELECT* fROM BAS_EXT.PENALTY_WAIVER.Emplyr_Missg_Prds_LST('1726752')


SELECT* FROM Siebel.s_contact

Select* from Siebel.s_cb3


update Siebel.s_invoice
set status_cd='Cancelled'
where row_id in (select* from Siebel.s_cb3)


insert into Siebel.s_cb3
Select row_id  from Siebel.s_invoice where accnt_id=(select row_id from Siebel.s_org_ext where ou_num='1726752') and status_cd='Ready for Payment' and  TTL_PD_AMT>0


--List unpaid Periods for An Employer
SELECT* fROM BAS_EXT.PENALTY_WAIVER.Emplyr_unpaid_Prds_LST('5697807')

--List unbalanced Periods for An Employer
SELECT* fROM BAS_EXT.PENALTY_WAIVER.Emplyr_unblcd_Prds_LST ('1726752')

--List Unposted Periods for an Employer
SELECT* fROM BAS_EXT.PENALTY_WAIVER.Emplyr_unposted_Prds_LST ('1726752') --1202305  1793998
 
--List Unposted Periods for an Employer
SELECT* fROM BAS_EXT.PENALTY_WAIVER.Emplyr_Penalty_Lst ('5746849') 


Select* from BAS_EXT.PNW_COMPLIANCE_CERT_DETAILS where employer_number='1726752'

SELECT* FROM Siebel.s_invoice where accnt_id=(select row_id from siebel.s_org_ext where ou_num='1726752') and row_id like '1-%-%'



SELECT* FROM Siebel.s_invoice where accnt_id=(select row_id from siebel.s_org_ext where ou_num='1726752') and not row_id like '1-%-%'

update Siebel.s_invoice
set accnt_id=accnt_id||'x'
where row_id in (SELECT row_id FROM Siebel.s_invoice where accnt_id=(select row_id from siebel.s_org_ext where ou_num='1726752') and not row_id like '1-%-%')

update Siebel.s_invoice
set accnt_id='1-HE-1730'
where row_id in (SELECT row_id FROM Siebel.s_invoice where accnt_id='1-HE-1730x' and not row_id like '1-%-%')



update Siebel.s_invoice
set status_cd='Ready for Payment'
where row_id in (Select* from Siebel.s_cb3)




1-HE-1730


788251

6482239
6324209

--Check the outstanding Penalt
SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_PENALTY ('791068') WHERE EMPLOYER_NUMBER is not null

--Check for Cmpliance Status
SELECT* fROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_WAIVER_STATUS('6469136')

--Check for Cmpliance Status
SELECT* fROM BAS_EXT.PENALTY_WAIVER_DEV.EMPLOYER_WAIVER_STATUS('2596779')




--Chec Overall KYC Status
SELECT* fROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_KYC_STATUS('6469136')

--Check Return Status items
SELECT* fROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_WAIVER_STATUS('100005')

--KYC Table with Sample Data
SELECT* FROM BAS_EXT.PNW_KYC

BAS_EXT.PENALTY_WAIVER.EMPLOYER_KYC


SELECT* FROM  BAS_EXT.PENALTY_WAIVER_DEV.EXECUTE_PENALLTY_WAIVER('G120230520221221103622','1202305')

SELECT* FROM  BAS_EXT.PENALTY_WAIVER.EXECUTE_PENALLTY_WAIVER('G120230520221221103622','1202305')

G80721020221221095332

807210

edit BAS_EXT.PNW_APPLICATION WHERE employer_no='1293426' 

SELECT* FROM SIEBEl.s_invoice where accnt_id=(select row_id from siebel.s_org_ext where ou_num='5746849') and x_rt_year='2022' and x_rt_month='11'


--Agreements Table
SELECT* FROM BAS_EXT.AGREEM_AGREEMENTS_HEADER

--5086042 Pass
--969587  Fail
--100005  Fail

--
SELECT* FROM  TABLE(BAS_EXT.PENALTY_WAIVER.ID_DESC)


DBMS_STATS.GATHER_TABLE_STATS


SELECT ID, TYPE,VALUE from  BAS_EXT.PNW_CONFIG_PAR WHERE TYPE='NPS_PNW_TYPE'


SELECT* FROM BAS_EXT.PENALTY_WAIVER.ID_DESC_LIST('PNW_GEN')

CASE WHEN USERID IS NULL THEN USERID ELSE 

       AND  USERID_COLUNM = CASE WHEN :USERID__Param is NULL THEN USERID_COLUNM ELSE 

EDIT BAS_EXT.PNW_APPLICATION WHERE EMPLOYER_NO='823851'


G82385120221221082626  823851

823851

SELECT * FROM  BAS_EXT.PNW_CONFIG_PAR

SELECT ID TYPE,VALUE from  BAS_EXT.PNW_CONFIG_PAR

insert All 
INTO BAS_EXT.PNW_APPLICATION (APPLICATION_REF,STATUS,TYPE,APPL_REASON,MONTH_FROM,MONTH_TO,YEAR_FROM,YEAR_TO,ATTACHMENT_LINK,CREATED,CREATED_BY,LAST_UPDATED,LAST_UPDATED_BY,EMPLOYER_NO)
values ('789456123369852','Submitted','PNW_GEN','PNW_GEN','1','11','2020','2022','12116101555343434_3rtrtrt_3434_343434.txt',sysdate,'0-1',sysdate,'0-1','1161015')
SELECT* FROM DUAL;


TYPE     DESCRIPTION
PNW_GEN	 General Waiver
PNW_SPC	 Special Waiver



 TYPE                        VALUE
 NPS_ENACTMENT_START_DATE        6-DEC-2022                                     EDT_START
 NPS_ENACTMENT_END_DATE                                                                    EDT_END
 NPS_COVID_FROM_DATE         14-MAR-2022                                    CFDT
 NPS_COVID_TO_DATE           8-SEP-2022                                     CTDT
 NPS_PNW_TYPE                General,Special                                PNW_GEN,PNW_SPC
 NPS_PNW_REASONS             Disaster,Liquidation,Business Rescue           PNW_DIS,PNW_LIQ,PNW_BUS
 NPS_PNW_PCTG1               100                                            PCTG1 
 NPS_PNW_PCTG2               70                                             PCTG2 


SELECT* FROM  BAS_EXT.PNW_CONFIG_PAR WHERE ID IN('EDT_START','EDT_END')

SELECT* FROM  BAS_EXT.PNW_APPLICATION


SELECT* FROM  TABLE(BAS_EXT.PENALTY_WAIVER.ID_DESC)

(APPLICATION_REF  BAS_EXT.PNW_APPLICATION.APPLICATION_REF%TYPE,
STATUS  BAS_EXT.PNW_APPLICATION.STATUS%TYPE,
APPL_REASON BAS_EXT.PNW_APPLICATION.APPL_REASON%TYPE,
MONTH_FROM BAS_EXT.PNW_APPLICATION.MONTH_FROM%TYPE,
MONTH_TO BAS_EXT.PNW_APPLICATION.MONTH_TO%TYPE,
YEAR_FROM BAS_EXT.PNW_APPLICATION.YEAR_FROM%TYPE,
YEAR_TO BAS_EXT.PNW_APPLICATION.YEAR_TO%TYPE,
EMPLOYER_NO BAS_EXT.PNW_APPLICATION.EMPLOYER_NO%TYPE,
TYPE BAS_EXT.PNW_APPLICATION.TYPE%TYPE)


application_ref,status,


SELECT ID,VALUE  Description FROM  BAS_EXT.PNW_CONFIG_PAR WHERE TYPE IN ('NPS_PNW_TYPE','NPS_PNW_REASONS')

SELECT* FROM Siebel.s_contact where csn in ('304622/67/1','219665/68/1','313270/61/1')


--
SELECT* FROM BAS_EXT.PENALTY_WAIVER.SUBMIT_GEN_WAIVER_APPL('1117741178585789111','PNW_GEN','APPROVED','0-2','472441')


SELECT* FROM BAS_EXT.PNW_APPLICATION WHERE employer_no='2707742'


SELECT* FROM 

472441

--Employer address Details
SELECT* FROM BAS_EXT.PENALTY_WAIVER_DEV.EMPLOYER_ADDRESS('100005')

--Employer address Details
SELECT* FROM BAS_EXT.PENALTY_WAIVER.EMPLOYER_ADDRESS('6458728')


SELECT* FROM BAS_EXT.PENALTY_WAIVER_DEV.SUBMIT_GEN_WAIVER_APPL(Reference_number,waiver_type_id,status,created_id,employer_number)

SELECT* FROM BAS_EXT.PENALTY_WAIVER.SUBMIT_GEN_WAIVER_APPL(Reference_number,waiver_type_id,status,created_id,employer_number)


SELECT* FROM BAS_EXT.PART_WITH_DRW.MEM_BANK_DETAILS('100880183')


EDIT BAS_EXT.PNW_APPLICATION WHERE employer_no='807210'




(SELECT MIN (TO_NUMBER (x_rt_year || LPAD (x_Rt_month, 2, 0))),
                       x_rt_year,
                       x_Rt_month
                  FROM siebel.s_invoice si, Siebel.s_org_ext og
                 WHERE     og.row_id = si.accnt_id
                       AND og.ou_num = '903899'
                       AND si.Status_cd = 'Ready for Payment'
                       AND x_penalty_amt > 0
                       AND void_reason_text = 'Penalty'
                       GROUP BY   x_rt_year,
                       x_Rt_month)
                       
                       
                       SELECT* FROM siebel.s_invoice si, Siebel.s_org_ext og WHERE og.row_id=si.accnt_id and og.ou_num='903899'
                       
                       
                       SELECT * FROM SADMIN.INSPECTOR_EMP_PROFILE WHERE EMPLOYER_NO = '2110351'