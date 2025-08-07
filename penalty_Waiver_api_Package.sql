
--Address Details
select ADDR "Box_Number",ADDR_LINE_2 "Postal_Name",ADDR_LINE_3  "Town",COUNTY "Plot_No",CROSS_ST "Street_Name",PROVINCE "Residential_Area"  from SIEBEL.S_ADDR_per where row_id='1-RWV52'--PR_ADDR_ID in org table

--Contact Person Details
Select   scy.FST_NAME "First_Name",scy.last_name "Last_Name", scy.csn "NRC",scy.JOB_TITLE "Title",scy.X_EMP_NATION "Nationality",scy.CELL_PH_NUM "Phone_Number",scy.EMAIL_ADDR "Email_Address"  from siebel.s_contact scy where scy.con_cd in ('Point Of Contact')  and scy.PR_DEPT_OU_ID='1-RWV51'--Contact Peson

--Propriotor Details
Select scx.FST_NAME "First_Name",scx.last_name "Last_Name", scx.csn "NRC",scx.JOB_TITLE "Title",scx.X_EMP_NATION "Nationality",scx.CELL_PH_NUM "Phone_Number",scx.EMAIL_ADDR "Email_Address" from siebel.s_contact scx where scx.con_cd in ('Proprietor')  and scx.PR_DEPT_OU_ID='1-RWV51'--Propriator

--Main Employer Details
select PR_ADDR_ID ,
og.ACCNT_TYPE_CD,
og.COUNTRY_DIVISION,
og.COUNTRY_REGION,
og.DIST_CHANNEL_CD,
og.EVT_LOC_CD,
og.PROD_DIST_CD,
og.route,row_id from Siebel.s_org_ext og where ou_num='100005'



Select scx.FST_NAME "First_Name",scx.last_name "Last_Name", scx.csn "NRC",scx.JOB_TITLE "Title",scx.X_EMP_NATION "Nationality",scx.CELL_PH_NUM "Phone_Number",scx.EMAIL_ADDR "Email_Address" from siebel.s_contact scx where scx.con_cd in ('Proprietor')  and scx.PR_DEPT_OU_ID='1-I2-344'--Propriator



PR_ADDR_ID	ACCNT_TYPE_CD	COUNTRY_DIVISION	COUNTRY_REGION	DIST_CHANNEL_CD	EVT_LOC_CD	PROD_DIST_CD	ROUTE
1-JT-1216	  6530	        91001	            600	            105	            3	         91             	1
   


Select* from Siebel.s_lst_of_val where type='NPS_'


Region--600
Province--3
Area--2
Distrinct--109
Station--31
Town--109



select stn.name,stn.val from  siebel.s_lst_of_val stn  where type='NPS_PROC_CTR'

select rgn.name,rgn.val  from  siebel.s_lst_of_val rgn where type='NPS_REGION_CODE'

select are.name,are.val  from  siebel.s_lst_of_val are where type='NPS_AREA_CODE'

select twn.name,twn.val  from  siebel.s_lst_of_val twn where type='NPS_TOWN_CODE'

select dis.name,dis.val   from  siebel.s_lst_of_val dis where type='NPS_DIS_CODE'

select sec.name,sec.val  from  siebel.s_lst_of_val sec where type='NPS_BUS_TYPE'



Select og.REFERENCE_START_DT from siebel.s_org_ext og where og.ou_num='5088973'

og.REFERENCE_START_DT--Date_Started_Employing
og.TRGT_IMPL_DT   --Date_Incorparated
og.CUST_SINCE_DT--Date_Registered
og.ALIAS_NAME--Legal_Name
og.name--Trading_Name
og.MAIN_EMAIL_ADDR--Email_address
og.MAIN_PH_NUM--Phone_Number
og.OU_TYPE_CD--Entity_Type
og.ACCNT_TYPE_CD--Sector
og.COUNTRY_DIVISION--Zone
og.COUNTRY_REGION--600
og.DIST_CHANNEL_CD--Distict
og.EVT_LOC_CD--Province
og.PROD_DIST_CD--Station
og.route--Area
og.VAT_REGN_NUM--Pacra_id


Select og.OU_TYPE_CD "Entity_Type",og.ou_num "Entity_ID",og.name "Enity_Name",og.name "Trading As", og.ALIAS_NAME "Legal Name",'' "ZRA_TPIN",sec.name "Business_Sector",sec.val "Sector_Code" ,scx.FST_NAME||'  '||scx.last_name "Proprietor_Name",scx.EMAIL_ADDR "Proprietor_Email_Address",og.REFERENCE_START_DT "Date_Started_Employing" from siebel.s_org_ext og , siebel.s_lst_of_val sec,siebel.s_contact scx  where    sec.type='NPS_BUS_TYPE'
and sec.val=nvl(og.ACCNT_TYPE_CD,'6530') and   scx.con_cd=('Proprietor')
--  and og.row_id=nvl(scx.PR_DEPT_OU_ID,'1-I2-344') 
and og.row_id=scx.PR_DEPT_OU_ID
and og.ou_num='5088973' 
 

Select * from siebel.s_org_ext og where og.ou_num='5088973'


 
	
	--Entiy Profile
	Entity Type
	Entity ID
	Entity Name
	Trading AS
	ZRA TPIN
	Business Sector
	Prioprietor Name:
	Propriator Email:
	Date Started Employing:
	
	Selet
	
	--Contact Details
	Primary Contact Capacity
	Primary Contact Designation
	Primary Contact Name
	Primary Mobile Phone
	Primary Landline Phone
	Primary Contact Email
	Physical Address
	Town
	Postal Name
	Box No
	Street
	Area
	LandMark
	Postal Address
	 Province
	 Town
	 Box No
	 Street
	 Area
	 Lanmark
	 
/* Formatted on 04/09/2023 7:06:04 am (QP5 v5.391) */
SELECT og.ou_num
           "Employer_Number",
       og.name
           "Employer_Name",
       scy.JOB_TITLE
           "Primary Contact Capacity",
       scy.JOB_TITLE
           "Primary_Contact_Designation",
       scy.FST_NAME || ' ' || scy.last_name
           "Primary_Contact_Name",
       scy.CELL_PH_NUM
           "Primary_Mobile_Phone",
       scy.CELL_PH_NUM
           "Primary_land_line",
       scy.EMAIL_ADDR
           "Primary_Contact_Email_Address",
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
       addx.PROVINCE
           "LandMark"
  FROM SIEBEL.S_ADDR_per addx, Siebel.s_org_ext og, siebel.s_contact scy
 WHERE     scy.con_cd IN ('Point Of Contact')
       AND og.PR_ADDR_ID = addx.row_id
       AND scy.PR_DEPT_OU_ID = og.row_id
       AND og.ou_num = '5088973'
	 


/* Formatted on 04/09/2023 7:06:58 am (QP5 v5.391) */
SELECT og.OU_TYPE_CD                             "Entity_Type",
       og.ou_num                                 "Entity_ID",
       og.name                                   "Enity_Name",
       og.name                                   "Trading As",
       og.ALIAS_NAME                             "Legal Name",
       ''                                        "ZRA_TPIN",
       sec.name                                  "Business_Sector",
       sec.val                                   "Sector_Code",
       scx.FST_NAME || '  ' || scx.last_name     "Proprietor_Name",
       scx.EMAIL_ADDR                            "Proprietor_Email_Address",
       og.REFERENCE_START_DT                     "Date_Started_Employing"
  FROM siebel.s_org_ext og, siebel.s_lst_of_val sec, siebel.s_contact scx
 WHERE     sec.TYPE = 'NPS_BUS_TYPE'
       AND sec.val = NVL (og.ACCNT_TYPE_CD, '6530')
       AND scx.con_cd = ('Proprietor')
       AND og.row_id = scx.PR_DEPT_OU_ID
       AND og.ou_num = '5088973'


 siebel.s_contact scy where scy.con_cd in ('Point Of Contact')  and scy.PR_DEPT_OU_ID='1-RWV51'-
	 