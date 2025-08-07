CREATE OR REPLACE PROCEDURE SIEBEL.upd_rcpt_no_paymd (vrid   IN VARCHAR2,
                                                      v_pc   IN NUMBER)
IS
   L_LIMIT   PLS_INTEGER := 5000;
BEGIN
   IF v_pc = '20'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_1.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '21'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_2.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '22'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_3.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '23'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_4.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '24'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_5.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '25'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_6.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '26'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_7.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '27'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_8.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '28'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_9.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '29'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_10.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '30'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_11.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '31'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_12.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '32'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_13.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '33'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_14.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '34'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_15.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '35'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_16.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '36'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_17.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '37'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_18.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '38'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_19.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '39'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_20.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '40'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_21.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '41'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_22.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '42'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_23.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '43'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_24.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '44'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_25.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '45'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_26.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '46'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_27.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '47'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_28.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '48'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_29.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '49'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_30.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;

   IF v_pc = '50'
   THEN
      UPDATE siebel.s_src_payment
         SET txn_return_code = v_pc || siebel.rec_s_31.NEXTVAL
       WHERE row_id = vrid;

      COMMIT;
   END IF;
END;
/
