UPDATE  siebel.s_srv_req
SET X_SUS_END_DATE='',X_SUS_START_DATE=''
WHERE cst_ou_id in (select row_id from  siebel.s_org_ext where ou_num='2192820')

update siebel.s_org_ext
set X_SUSP_END_DATE='',X_SUSP_START_DATE='',name_1=''
where ou_num='2192820'

update  siebel.s_srv_req
set X_SUS_END_DATE='',X_SUS_START_DATE=''
 where row_id=(select name_1 from  siebel.s_org_ext where ou_num='2192820')
 
 edit siebel.s_org_ext where ou_num='2192820'
 
 edit siebel.s_srv_req where cst_ou_id=(select row_id from   siebel.s_org_ext where ou_num='2192820')
 
