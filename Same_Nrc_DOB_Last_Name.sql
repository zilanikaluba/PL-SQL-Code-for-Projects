/* Formatted on 31/08/2022 8:47:52 am (QP5 v5.354) */
  SELECT scx.CSN "Nrc", scx.BIRTH_DT "Date_of_Birth", scx.LAST_NAME "Last_Name"
    FROM SIEBEL.s_contact scx
   WHERE     scx.con_cd = 'Member'
         AND scx.Member_flg = 'Y'
         AND (scx.csn, scx.birth_dt, scx.last_name) IN
                 (  SELECT sc.CSN, sc.BIRTH_DT, sc.LAST_NAME
                      FROM Siebel.s_contact sc
                     WHERE     sc.con_cd = 'Member'
                           AND sc.Member_flg = 'Y'
                           AND sc.CSN IS NOT NULL
                           AND sc.CSN NOT LIKE '00%'
                    HAVING COUNT (sc.CSN || sc.BIRTH_DT || sc.LAST_NAME) > 1
                  GROUP BY sc.CSN, sc.BIRTH_DT, sc.LAST_NAME)
ORDER BY scx.CSN ASC


alter user "008913" identified by "Napsa123" account unlock